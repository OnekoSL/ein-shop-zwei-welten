// End-to-end test of the packaged beta. Requires Playwright in the local test environment.
// node tools/qa_web.cjs <out> <qa_journal run folder> [chrome|firefox|webkit|msedge] [legacy-save.json]
'use strict';
const fs = require('node:fs'), path = require('node:path');
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const { chromium, firefox, webkit } = require('playwright');
const [out, fixtures, browserName = 'chrome', legacyPath] = process.argv.slice(2);
if (!out || !fixtures) throw Error('Ausgabe und Ergebnisordner von qa_journal fehlen.');
const fixture = name => path.join(fixtures,name,'savegame.json');
const read = file => JSON.parse(fs.readFileSync(file, 'utf8').replace(/^\uFEFF/,''));
const nativeFile = fixture('show');
const desktop = read(nativeFile);
fs.mkdirSync(out, {recursive: true});
const file = name => path.join(out, browserName + '-' + name);
const legacyFile = legacyPath || file('legacy.json');
if(!legacyPath) {
  const prior = {...structuredClone(desktop),format_version:15};
  delete prior.magic;
  delete prior.skills.enchant;
  fs.writeFileSync(legacyFile,JSON.stringify(prior));
}
const version = fs.readFileSync('game/project.godot', 'utf8').match(/^config\/version="([\d.]+)"/m)[1];
const port = Number(process.env.SHOP_QA_PORT || 8462);
const url = 'http://127.0.0.1:' + port + '/spiele/ein-shop-zwei-welten/';
const server = spawn(process.execPath, ['tools/serve_web.mjs', version, String(port)], {windowsHide:true,stdio:['ignore','pipe','inherit']});
const errors = [];
let browser, page;
async function shot(name) { await page.screenshot({path:file(name + '.png')}); }
async function calendar(state, name, touch=false) {
  const activate = locator => touch ? locator.tap() : locator.click();
  await activate(page.locator('#year-open'));
  const selected = page.locator('#seasons [aria-pressed=true]');
  const labels = page.locator('#highlights .year-time:visible');
  if(state) {
    const text = await labels.allTextContents();
    assert.ok(text[0].startsWith('Tag '+state.worlds.real.day+' · '));
    assert.ok(text[1].startsWith('Tag '+state.worlds.fantasy.day+' · '));
  } else assert.equal(await labels.count(),0);
  if(name === 'year-active') {
    assert.equal(await selected.innerText(),'Herbst');
    assert.equal(await page.locator('#seasons .today').innerText(),'Herbst');
    assert.equal(await page.locator('#highlights .today').count(),1);
    assert.match(await labels.nth(1).innerText(),/In 183 Tagen/);
  }
  const dates = [[43,57],[134,148],[225,239],[330,344]];
  const seasons = ['Frühling','Sommer','Herbst','Winter'];
  for (const [index, season] of seasons.entries()) {
    await activate(page.locator('#seasons button').nth(index));
    assert.equal(await selected.innerText(),season);
    assert.deepEqual(await page.locator('#highlights .year-date').allTextContents(),
      dates[index].map((day,i)=>(i?'Fantasywelt':'Unsere Welt')+' · Tag '+day+'–'+(day+6)));
    const images = await page.locator('#highlights img').evaluateAll(async images=>{
      await Promise.all(images.map(image=>image.decode()));
      return images.map(image=>image.naturalWidth);
    });
    assert.deepEqual(images,[640,640]);
    assert.ok(await page.locator('#year').evaluate(e=>e.scrollWidth<=e.clientWidth));
    if(index===2) await shot(name);
  }
  await activate(page.locator('#year-close'));
  assert.ok(await page.locator('#year').isHidden());
}
async function openGame(context) {
  page = await context.newPage();
  page.setDefaultTimeout(11000);
  page.on('pageerror', e => {console.error(e.message); errors.push(e.message);});
  page.on('console', m => {
    if (/SCRIPT ERROR|ERROR:/.test(m.text())) {errors.push(m.text()); console.error(m.text());}
  });
  await page.goto(url);
  await page.locator('#loader').waitFor({state:'hidden',timeout:45000});
  await page.locator('#weekly').waitFor({timeout:20000});
  await page.waitForTimeout(1700);
}
async function offline(context,started) {
  const manifestURL = await page.locator('link[rel=manifest]').getAttribute('href');
  const response = await context.request.get(new URL(manifestURL,url).href);
  assert.match(response.headers()['content-type'],/application\/manifest\+json/);
  const manifest = await response.json();
  assert.equal(manifest.display,'standalone');
  assert.equal(manifest.scope,'./');
  assert.deepEqual(manifest.icons.map(icon=>icon.sizes),['192x192','512x512']);
  await page.locator('#app-open[data-offline=ready]').waitFor({timeout:45000});
  await page.locator('#app-open').click();
  await page.locator('#check').click();
  await page.getByText('Die neueste Ausgabe ist bereits installiert.').waitFor();
  await page.locator('#motion label').filter({hasText:'Ruhig'}).click();
  await shot('offline-ready');
  await page.locator('#app-close').click();
  await page.close();
  await context.setOffline(true);
  try {
    await openGame(context);
    assert.equal(await page.locator('html').getAttribute('data-effects'),'still');
    assert.equal(await page.locator('#motion input:checked').inputValue(),'still');
    await calendar(started,'year-offline');
    assert.deepEqual(await download('offline'),started);
    await click(224,401);
    await shot('offline-worlds');
    await press('Escape');
    assert.deepEqual(await download('offline-return'),started);
  } finally { await context.setOffline(false); }
  console.log('Install manifest and offline reopening checked');
}
// A short dated test fixture exercises both the game's ledger evaluation
// and the opt-in table. It lives in the disposable browser profile only.
async function scores(week) {
  const goal = structuredClone(week);
  goal.inheritance.letter_read = true;
  goal.money = {eur_cent:4000,fantasy_pfennig:5000};
  const zero = {eur_cent:0,fantasy_pfennig:0};
  for (const world of ['real','fantasy']) {
    goal.worlds[world].day = 8;
    const price = world === 'real' ? 4000 : 5000;
    const variant = world === 'real' ? 'pine,real_iron_nails' : 'fantasy_iron_nails,spruce';
    goal.ledger.entries.push([world,1,'shop',price,0,0,0,0,0,[['kitchen_chair:'+variant,price,1]]]);
    for(let day=2;day<=7;day++) goal.ledger.entries.push([world,day,'library',0,0,0,0,0,0]);
  }
  goal.last_summary = {world_id:'fantasy',location_id:'library',day:7,start_money:goal.money,
    end_money:goal.money,sales:[],transactions:[],costs:zero,income:zero};
  const path = file('score-sample.json');
  fs.writeFileSync(path,JSON.stringify(goal));
  await upload(path);
  await page.locator('#weekly').click();
  assert.match(await page.locator('#week-progress').innerText(),/Ziel erreicht/);
  assert.equal(await page.locator('#results tr').count(),0);
  await page.locator('#record').click();
  assert.equal(await page.locator('#results tr').count(),1);
  await page.locator('#sort').selectOption('fantasy');
  assert.match(await page.locator('#results').innerText(),/50,00/);
  await shot('scores');
  await page.locator('#week-close').click();
  await page.locator('#weekly').click();
  assert.ok(await page.locator('#record').isHidden());
  page.once('dialog',d=>d.accept());
  await page.locator('#clear').click();
  assert.equal(await page.locator('#results tr').count(),0);
  await page.locator('#week-close').click();
  assert.deepEqual(await download('after-clear'),goal);
  await click(132,670);
  await press('Tab');
  await press('Enter');
  await page.waitForTimeout(1700);
  assert.deepEqual(await download('before-score'),week);
  console.log('Weekly ledger evaluation, opt-in and separate deletion checked');

  // The restored desk and chair must count even in the same shop. A
  // previously examined chair is not a completed second commission.
  await page.clock.setSystemTime(new Date('2027-05-10T00:00:00Z'));
  await page.locator('#weekly').click();
  assert.match(await page.locator('#week-goal').innerText(),/Doppelauftrag/);
  goal.event_seed = Number((await page.locator('#week-key').innerText()).match(/Startwert (\d+)/)[1]);
  await page.locator('#week-close').click();
  goal.skills.repair = 1;
  goal.ledger.entries[3] = ['real',4,'shop',0,0,0,0,0,0,[]];
  goal.ledger.entries[4] = ['real',5,'shop',0,0,0,0,0,0,[]];
  goal.restoration.jobs = {oskar:{route:0,day:4},tarek:{route:-1,day:5}};
  goal.journal.pages.restored_oskar = 3;
  for (const route of [-1,0]) {
    goal.restoration.jobs.tarek.route = route;
    if(route === 0) goal.journal.pages.restored_tarek = 4;
    const sample = file('repairs-'+route+'.json');
    fs.writeFileSync(sample,JSON.stringify(goal));
    await upload(sample);
    await page.locator('#weekly').click();
    assert.match(await page.locator('#week-progress').innerText(),route < 0 ? /Reparaturen 1\/2/ : /Ziel erreicht/);
    assert.equal(await page.locator('#record').isVisible(),route === 0);
    await page.locator('#week-close').click();
  }
  await upload(file('week.json'));
  console.log('Shared workshop and two completed repairs checked');
}
async function press(key) { await page.keyboard.press(key); await page.waitForTimeout(370); }
async function click(x,y,touch=false) {
  const box = await page.locator('#canvas').boundingBox();
  const target = [box.x+x*box.width/1280,box.y+y*box.height/720];
  if(touch) await page.touchscreen.tap(...target);
  else await page.mouse.click(...target,{delay:75});
  await page.waitForTimeout(400);
}
async function download(name,touch=false) {
  const [dl] = await Promise.all([page.waitForEvent('download'),click(989,670,touch)]);
  await dl.saveAs(file(name+'.json'));
  return JSON.parse(fs.readFileSync(file(name+'.json'),'utf8'));
}
async function upload(fixture,confirm=true) {
  const [picker] = await Promise.all([page.waitForEvent('filechooser'),click(806,670)]);
  await picker.setFiles(fixture);
  await page.waitForTimeout(570);
  if (typeof fixture === 'string') {
    await shot('confirmation');
    if(confirm) await press('Tab');
    await press('Enter');
    await page.waitForTimeout(1900);
  }
}
async function slots(context,original,extra) {
  await click(920,580);
  await click(214,475);
  await click(1060,533);
  await press('Escape');
  await page.waitForTimeout(1700);
  const impossible = await download('impossible');
  assert.equal(impossible.inheritance.difficulty,'impossible');
  await click(1120,580);
  if(extra) {
    // Let file timestamps keep advancing. A frozen Date suppresses IDBFS
    // updates when two consecutive writes have the same timestamp.
    await page.clock.setSystemTime(new Date('2027-01-01T05:00:00Z'));
    await page.locator('#weekly').click();
    assert.match(await page.locator('#week-key').innerText(),/202653/);
    await page.locator('#week-close').click();
    await page.clock.setSystemTime(new Date('2027-02-22T00:00:00Z'));
  }
  await page.locator('#weekly').click();
  if(extra) assert.match(await page.locator('#week-goal').innerText(),/Stuhlwoche/);
  await shot('week');
  const seed = Number((await page.locator('#week-key').innerText()).match(/Startwert (\d+)/)[1]);
  assert.match(await page.locator('#week-new').innerText(),/Platz 3/);
  await page.locator('#week-new').click();
  await page.waitForTimeout(400);
  await press('Tab');
  await press('Enter');
  await press('Escape');
  await page.waitForTimeout(1700);
  const week = await download('week');
  assert.equal(week.inheritance.difficulty,'normal');
  assert.equal(week.event_seed,seed);
  if(extra) await scores(week);
  await upload(nativeFile);
  await click(132,670);
  await press('Tab');
  await press('Enter');
  await page.waitForTimeout(1700);
  assert.deepEqual(await download('restored'),week);
  await page.close();
  await openGame(context);
  await shot('slots');
  assert.deepEqual(await download('third-reopened'),week);
  await click(920,580);
  assert.deepEqual(await download('second-reopened'),impossible);
  await click(712,580);
  assert.deepEqual(await download('first-reopened'),original);
  console.log('Three independent slots, weekly start, restore and last slot checked');
}
// Play the full magic week on a phone. Compare two endings of the same
// seventh day, using an ordinary export to return to the start of that day.
async function magicWeek() {
  const tap = (x,y) => click(x,y,true);
  async function visit(world,library=false) {
    await tap(world==='real' ? 244 : 884, library ? 573 : 533);
    if (library) await tap(1009,620);
    else await tap(557,290);
    await tap(190,570);
  }
  async function finish(first=false) {
    await tap(190,570);
    if(first) await tap(580,585);
    await page.waitForTimeout(1200);
    await tap(190,570);
  }
  async function menu() {
    await page.locator('#escape').tap();
    await page.waitForTimeout(1700);
  }
  async function bench(second=false) {
    await tap(198,270);
    await tap(1130,100);
    if (second) await tap(650,130);
  }
  async function leaveBench(confirm) {
    await tap(945,confirm ? 510 : 570);
    await tap(1185,60);
    await finish();
  }
  await page.clock.setSystemTime(new Date('2027-06-07T00:00:00Z'));
  await tap(1120,580);
  await page.locator('#weekly').tap();
  assert.match(await page.locator('#week-goal').innerText(),/Ein Licht für beide Läden/);
  await page.locator('#week-new').tap();
  await page.waitForTimeout(500);
  await press('Tab');
  await press('Enter');
  await press('Enter');
  await visit('fantasy',true);
  await tap(530,435);
  await finish(true);
  await visit('fantasy');
  await bench();
  await page.locator('#app-open').tap();
  await page.locator('#motion label').filter({hasText:'Animiert'}).tap();
  await page.locator('#app-close').tap();
  const box = await page.locator('#canvas').boundingBox();
  const artwork = () => page.screenshot({clip:{
    x:box.x+box.width*.05,y:box.y+box.height*.32,width:box.width*.41,height:box.height*.45,
  }});
  await tap(945,510);
  await tap(130,660);
  const before = await artwork();
  await shot('magic-before');
  await tap(340,660);
  const glowing = await artwork();
  assert.ok(!before.equals(glowing));
  await shot('magic-after');
  await page.waitForTimeout(330);
  assert.ok(!glowing.equals(await artwork()),'The heat effect must move when enabled');
  await page.locator('#app-open').tap();
  await page.locator('#motion label').filter({hasText:'Ruhig'}).tap();
  await page.locator('#app-close').tap();
  await tap(945,570);
  await tap(945,510);
  const quiet = await artwork();
  assert.ok(!before.equals(quiet));
  await shot('magic-still');
  await page.waitForTimeout(330);
  assert.ok(quiet.equals(await artwork()),'The heat effect must stay still in quiet mode');
  await leaveBench(true);
  await visit('fantasy');
  await bench(true);
  await tap(945,570);
  await shot('magic-chest');
  await leaveBench(true);
  for (let d=4; d<=7; d++) {
    await visit('fantasy');
    await finish();
  }
  for (let d=1; d<=6; d++) {
    await visit('real');
    await finish(d===1);
  }
  await menu();
  const earlier = await download('magic-six',true);
  assert.equal(earlier.event_seed,202723);
  assert.equal(earlier.skills.enchant,1);
  assert.equal(earlier.ledger.entries.length,13);
  assert.deepEqual(earlier.magic.jobs,{
    watch:{day:2,choice:0,followup:3},
    chest:{day:3,choice:1,followup:4},
  });
  assert.equal(earlier.journal.pages.enchanted_watch,1);
  assert.equal(earlier.journal.pages.enchanted_chest,2);
  await tap(224,401);
  await visit('real');
  await bench(true);
  await tap(945,570);
  await shot('magic-shelf');
  await leaveBench(false);
  await menu();
  const skipped = await download('magic-canceled',true);
  assert.deepEqual(skipped.magic,earlier.magic);
  assert.equal(skipped.ledger.entries.length,14);
  await page.locator('#weekly').tap();
  assert.equal(await page.locator('#week-progress').innerText(),'Ziel verfehlt · Unsere Welt');
  assert.ok(await page.locator('#record').isHidden());
  await page.locator('#week-close').tap();
  await upload(file('magic-six.json'));
  await tap(224,401);
  await visit('real');
  await bench();
  await tap(945,510);
  await shot('magic-lotta');
  await leaveBench(true);
  await menu();
  const completed = await download('magic-both',true);
  assert.deepEqual(completed.magic.jobs,{...earlier.magic.jobs,lotta:{day:7,choice:0,followup:0}});
  assert.equal(completed.journal.pages.enchanted_lotta,13);
  assert.equal(completed.ledger.entries.length,14);
  await page.locator('#weekly').tap();
  assert.match(await page.locator('#week-progress').innerText(),/Ziel erreicht/);
  await page.locator('#record').tap();
  assert.equal(await page.locator('#results tr').count(),1);
  await shot('magic-score');
  await page.locator('#week-close').tap();
  console.log('Magic week played on mobile, both reunions, declined preview, one-world rejection and final score checked');
}
async function tablet() {
  const touch = await browser.newContext({viewport:{width:768,height:1024},hasTouch:true,acceptDownloads:true});
  await openGame(touch);
  assert.ok(await page.locator('#rotate').isVisible());
  await shot('tablet-portrait');
  await calendar(null,'year-tablet',true);
  await page.setViewportSize({width:1024,height:768});
  await page.waitForTimeout(500);
  assert.ok(!await page.locator('#rotate').isVisible());
  await shot('tablet-landscape');
  await page.locator('#weekly').tap();
  await page.locator('#week-close').tap();
  await page.setViewportSize({width:844,height:390});
  await page.waitForTimeout(400);
  await shot('phone');
  await calendar(null,'year-phone',true);
  await click(920,580,true);
  await page.locator('#zoom').tap();
  await click(214,475,true);
  assert.equal(await page.locator('#zoom').innerText(),'Gesamt');
  await page.locator('#larger').tap();
  assert.match(await page.locator('#pan-tip').innerText(),/200 %/);
  const corner = await page.locator('#canvas').boundingBox();
  await page.locator('#pan').tap({position:{x:92,y:4}});
  const moved = await page.locator('#canvas').boundingBox();
  assert.ok(moved.x < corner.x && moved.y > corner.y);
  await page.locator('#pan').tap({position:{x:4,y:45}});
  await page.locator('#smaller').tap();
  await shot('phone-zoom');
  await click(214,475,true);
  await page.locator('#zoom').tap();
  await click(1060,533,true);
  await shot('phone-letter');
  await page.locator('#escape').tap();
  await page.waitForTimeout(500);
  const chair = await download('tablet',true);
  assert.equal(chair.inheritance.difficulty,'impossible');
  // Give this isolated mobile test a learned skill and enough beech for
  // Oskar. Exercise the workshop itself through taps at two zoom levels.
  chair.inheritance.letter_read = true;
  chair.skills.repair = 1;
  chair.inventory.materials.beech = 1;
  const fixture = file('mobile-start.json');
  fs.writeFileSync(fixture,JSON.stringify(chair));
  await upload(fixture);
  const tap = (x,y) => click(x,y,true);
  await tap(224,401);
  await tap(263,573);
  await tap(557,290);
  await tap(200,569);
  await tap(198,270);
  await shot('phone-bench');
  await tap(613,311);
  await page.locator('#zoom').tap();
  await tap(1010,455);
  await tap(1010,462);
  await shot('phone-repair');
  await page.locator('#zoom').tap();
  await tap(200,569);
  await tap(590,590);
  await page.waitForTimeout(1400);
  await tap(200,569);
  await page.locator('#escape').tap();
  await page.waitForTimeout(1800);
  const repaired = await download('mobile-repaired',true);
  assert.deepEqual(repaired.restoration.jobs.oskar,{day:1,route:0});
  assert.equal(repaired.journal.pages.restored_oskar,0);
  assert.equal(repaired.inventory.materials.beech,undefined);
  console.log('Tablet and phone, magnified repair, journal, Back and export checked');
  await magicWeek();
  await touch.close();
}
async function test(){
  const launcher = { firefox, webkit }[browserName] || chromium;
  const opts = launcher === chromium ? {channel:browserName,args:['--enable-unsafe-swiftshader']} :
    launcher === firefox ? {firefoxUserPrefs:{'webgl.force-enabled':true,'webgl.disabled':false}} : {};
  if (process.env.SHOP_QA_BROWSER) {
    delete opts.channel;
    opts.executablePath = process.env.SHOP_QA_BROWSER;
  }
  browser = await launcher.launch({headless:true,...opts});
  console.log(browserName, browser.version());
  const context = await browser.newContext({viewport:{width:1280,height:806},acceptDownloads:true});
  // Edge can close its last browser window when the only tab is closed.
  // Keep a blank tab across the cold reloads. It has no game or site lock.
  await context.newPage();
  await openGame(context);
  await shot('menu');
  if (launcher === chromium && await page.locator('#fullscreen').isVisible()) {
    await page.locator('#fullscreen').click();
    await page.getByRole('button',{name:'Vollbild verlassen'}).waitFor();
    await page.locator('#fullscreen').click();
    await page.waitForTimeout(500);
  }
  const second = await context.newPage();
  const requests = [];
  second.on('request',req=>requests.push(req.url()));
  await second.goto(url);
  await second.locator('#retry').waitFor({state:'visible', timeout:7000});
  assert.match(await second.locator('#state').innerText(),/anderen Tab/);
  assert.ok(!requests.some(url=>/\.(pck|wasm)$/.test(url)));
  await second.close();
  await page.bringToFront();
  console.log('Second tab locked');
  await click(214,483);
  await shot('difficulty');
  await press('Enter');
  await shot('letter');
  await press('Enter');
  await shot('worlds');
  await press('Escape');
  await page.waitForTimeout(1900);
  const started = await download('new');
  assert.equal(started.inheritance.difficulty,'normal');
  assert.equal(started.inheritance.letter_read,true);
  console.log('Game started, letter read, saved');
  await page.close();
  await openGame(context);
  assert.deepEqual(await download('reopened'),started);
  console.log('Reload preserved game');
  if (launcher === chromium) await offline(context,started);
  await slots(context,started,launcher === chromium);
  await upload({name:'invalid.json',mimeType:'application/json',buffer:Buffer.from('{')});
  assert.deepEqual(await download('after-invalid'), started);
  await upload({name:'too-big.json',mimeType:'application/json',buffer:Buffer.alloc(8388609)});
  assert.deepEqual(await download('after-oversize'),started);
  await upload(legacyFile,false);
  assert.deepEqual(await download('after-cancel'), started);
  await upload(legacyFile);
  const old = JSON.parse(fs.readFileSync(legacyFile,'utf8').replace(/^\uFEFF/,''));
  const upgraded = await download('migrated');
  assert.equal(old.format_version,15);
  assert.deepEqual(upgraded,{...old,format_version:16,skills:{...old.skills,enchant:0},magic:{jobs:{},fern:{}}});
  console.log('Invalid, cancelled and legacy imports checked');
  // Two independent clocks, including an active autumn event. No choices
  // are made by the guide, so the complete save must survive unchanged.
  const active = structuredClone(started);
  active.worlds.real.day = 225;
  active.worlds.fantasy.day = 56;
  fs.writeFileSync(file('active.json'), JSON.stringify(active));
  await upload(file('active.json'));
  await calendar(active,'year-active');
  assert.deepEqual(await download('year-unchanged'),active);
  console.log('Annual guide and independent local dates checked');
  await upload(nativeFile);
  assert.equal(desktop.worlds.fantasy.day,14);
  assert.deepEqual(await download('roundtrip'),desktop);
  await page.close();
  await openGame(context);
  assert.deepEqual(await download('reloaded-import'),desktop);
  console.log('Native import and re-open match on all fields');
  await click(224,401);
  await click(882,45);
  await shot('book');
  await press('Escape');
  await click(803,530);
  await shot('map');
  let dialog = false;
  page.once('dialog', async d=>{dialog = d.type()==='confirm';await d.dismiss();});
  await page.locator('#back').click();
  assert.ok(dialog);
  await shot('after-cancel-back');
  // qa_journal's "show" fixture has a market in the fantasy world on day 14.
  await click(191,408);
  await click(191,572);
  await shot('visit');
  await click(191,572);
  await page.waitForTimeout(1400);
  await shot('report');
  await click(191,572);
  await shot('return');
  await press('Escape');
  await page.waitForTimeout(1700);
  const market = await download('market');
  assert.equal(market.worlds.fantasy.day,15);
  assert.equal(market.worlds.real.day,desktop.worlds.real.day);
  assert.deepEqual(market.ledger.entries.at(-1).slice(0,3),['fantasy',14,'weekly']);
  assert.deepEqual(market.money,desktop.money);
  assert.deepEqual(market.inventory,desktop.inventory);
  assert.deepEqual(market,read(fixture('market')));
  await page.close();
  await openGame(context);
  assert.deepEqual(await download('market-reopened'),market);
  console.log('Market matches native game, journal, exit warning and resume checked');
  for(const first of ['real','fantasy']){
    await upload(fixture('due'));
    await click(224,401);
    await shot('due');
    await click(first==='real'?254:857,568);
    await shot('paid-'+first);
    await click(273,592);
    await shot('second-'+first);
    await click(first==='real'?857:254,568);
    await shot('ending-'+first);
    await press('Escape');
    await page.waitForTimeout(1700);
    assert.deepEqual(await download('end-'+first),read(fixture('end-'+first)));
  }
  console.log('Both settlement orders match native game');
  await upload(nativeFile);
  await click(224,401);
  await click(180,530);
  page.once('dialog', d=>d.accept());
  await page.locator('#back').click();
  await page.waitForURL('**/de.html#spiele');
  await context.close();
  const blocked = await browser.newContext({viewport:{width:1280,height:806},acceptDownloads:true});
  await blocked.addInitScript(()=>{
    Object.defineProperty(window,'indexedDB',{value:undefined});
    Object.defineProperty(window,'localStorage',{get:()=>{throw new Error('Storage disabled');}});
  });
  await openGame(blocked);
  assert.match(await page.locator('#warning').innerText(),/nicht dauerhaft/);
  await page.locator('#app-open').click();
  await page.locator('#motion label').filter({hasText:'Ruhig'}).click();
  assert.match(await page.locator('#effect-status').innerText(),/nur für diese Seite/);
  assert.equal(await page.locator('html').getAttribute('data-effects'),'still');
  await page.locator('#app-close').click();
  await click(214,483);
  await press('Enter');
  await press('Enter');
  await press('Escape');
  assert.equal((await download('no-storage')).inheritance.letter_read,true);
  console.log('External return and export with unavailable storage checked');
  await blocked.close();
  if (launcher === chromium) await tablet();
  assert.deepEqual(errors,[]);
  console.log('OK '+browserName);
}
server.on('exit', code=> {if(code) process.exitCode=1;});
server.on('error', error=> {console.error(error);process.exitCode=1;});
server.stdout.once('data',async()=>{
  try {await test();}
  catch(e) { if(page&&!page.isClosed()) await shot('failed').catch(()=>{}); console.error(String(e).slice(0,800),e.stack?.split('\n').slice(-5));process.exitCode=1;}
  finally {await browser?.close();server.kill();}
});
