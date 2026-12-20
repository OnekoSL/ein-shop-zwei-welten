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
  const prior = {...desktop,format_version:10};
  delete prior.journal;
  fs.writeFileSync(legacyFile,JSON.stringify(prior));
}
const version = fs.readFileSync('game/project.godot', 'utf8').match(/^config\/version="([\d.]+)"/m)[1];
const port = Number(process.env.SHOP_QA_PORT || 8462);
const url = 'http://127.0.0.1:' + port + '/spiele/ein-shop-zwei-welten/';
const server = spawn(process.execPath, ['tools/serve_web.mjs', version, String(port)], {windowsHide:true,stdio:['ignore','pipe','inherit']});
const errors = [];
let browser, page;
async function shot(name) { await page.screenshot({path:file(name + '.png')}); }
async function openGame(context) {
  page = await context.newPage();
  page.setDefaultTimeout(11000);
  page.on('pageerror', e => {console.error(e.message); errors.push(e.message);});
  page.on('console', m => {
    if (/SCRIPT ERROR|ERROR:/.test(m.text())) {errors.push(m.text()); console.error(m.text());}
  });
  await page.goto(url);
  await page.locator('#loader').waitFor({state:'hidden',timeout:45000});
  await page.waitForTimeout(1700);
}
async function press(key) { await page.keyboard.press(key); await page.waitForTimeout(370); }
async function click(x,y) {
  const box = await page.locator('#canvas').boundingBox();
  await page.mouse.click(box.x+x*box.width/1280,box.y+y*box.height/720,{delay:75});
  await page.waitForTimeout(400);
}
async function download(name) {
  const [dl] = await Promise.all([page.waitForEvent('download'),click(1010,673)]);
  await dl.saveAs(file(name+'.json'));
  return JSON.parse(fs.readFileSync(file(name+'.json'),'utf8'));
}
async function upload(fixture,confirm=true) {
  const [picker] = await Promise.all([page.waitForEvent('filechooser'),click(806,673)]);
  await picker.setFiles(fixture);
  await page.waitForTimeout(570);
  if (typeof fixture === 'string') {
    await shot('confirmation');
    if(confirm) await press('Tab');
    await press('Enter');
    await page.waitForTimeout(1900);
  }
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
  await openGame(context);
  await shot('menu');
  if (launcher === chromium && await page.locator('#fullscreen').isVisible()) {
    await page.locator('#fullscreen').click();
    await page.getByRole('button',{name:'Vollbild verlassen'}).waitFor();
    await page.locator('#fullscreen').click();
    await page.waitForTimeout(500);
  }
  const second = await context.newPage();
  await second.goto(url);
  await second.locator('#retry').waitFor({state:'visible', timeout:7000});
  assert.match(await second.locator('#state').innerText(),/anderen Tab/);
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
  await upload({name:'invalid.json',mimeType:'application/json',buffer:Buffer.from('{')});
  assert.deepEqual(await download('after-invalid'), started);
  await upload({name:'too-big.json',mimeType:'application/json',buffer:Buffer.alloc(8388609)});
  assert.deepEqual(await download('after-oversize'),started);
  await upload(legacyFile,false);
  assert.deepEqual(await download('after-cancel'), started);
  await upload(legacyFile);
  const old = JSON.parse(fs.readFileSync(legacyFile,'utf8').replace(/^\uFEFF/,''));
  const upgraded = await download('migrated');
  assert.equal(upgraded.format_version,11);
  assert.deepEqual(upgraded.money,old.money);
  assert.deepEqual(upgraded.ledger,old.ledger);
  console.log('Invalid, cancelled and legacy imports checked');
  await upload(nativeFile);
  assert.equal(desktop.worlds.fantasy.day,14);
  assert.deepEqual(await download('roundtrip'),desktop);
  await page.close();
  await openGame(context);
  assert.deepEqual(await download('reloaded-import'),desktop);
  console.log('Native import and re-open match on all fields');
  await click(224,416);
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
    await click(224,416);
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
  await click(224,416);
  await click(180,530);
  page.once('dialog', d=>d.accept());
  await page.locator('#back').click();
  await page.waitForURL('**/de.html#spiele');
  await context.close();
  const blocked = await browser.newContext({viewport:{width:1280,height:806},acceptDownloads:true});
  await blocked.addInitScript(()=>Object.defineProperty(window,'indexedDB',{value:undefined}));
  await openGame(blocked);
  assert.match(await page.locator('#warning').innerText(),/nicht dauerhaft/);
  await click(214,483);
  await press('Enter');
  await press('Enter');
  await press('Escape');
  assert.equal((await download('no-storage')).inheritance.letter_read,true);
  console.log('External return and export with unavailable storage checked');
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
