// Simulate a release change without writing to a packaged build or a user profile.
// node tools/qa_web_update.cjs <unpacked web package> <output folder> [previous 0.17.0 package]
'use strict';
const fs = require('node:fs'), path = require('node:path');
const assert = require('node:assert/strict');
const {chromium} = require('playwright');
const {createServer} = require('node:http');
const [root, out, previous] = process.argv.slice(2);
const {bundle} = JSON.parse(fs.readFileSync(path.join(root, 'build.json'), 'utf8'));
const base = '/spiele/ein-shop-zwei-welten/';
const prior = previous ? JSON.parse(fs.readFileSync(path.join(previous, 'build.json'), 'utf8')).bundle : bundle + '-prior';
let phase = 'preview';
const types = {'.png':'image/png','.jpg':'image/jpeg','.js':'text/javascript','.css':'text/css',
  '.html':'text/html; charset=utf-8','.webmanifest':'application/manifest+json','.wasm':'application/wasm'};
const server = createServer((req, res) => {
  const url = new URL(req.url, 'http://localhost');
  const name = url.pathname.slice(base.length) || 'index.html';
  const old = phase === 'old' || name.startsWith(prior);
  const file = old && previous ? path.join(previous, base, name) : path.join(root, base, name.replace(prior, bundle));
  if(!url.pathname.startsWith(base) || !/^[\w.-]+$/.test(name) || !fs.existsSync(file) || !fs.statSync(file).isFile()) {
    res.writeHead(404);
    return res.end();
  }
  if(phase === 'broken' && name === bundle + '.pck') {
    res.writeHead(503);
    return res.end();
  }
  const ext = path.extname(name);
  let data = fs.readFileSync(file);
  if(old && !previous && ['.html','.webmanifest','.js'].includes(ext)) {
    data = Buffer.from(data.toString('utf8').replaceAll(bundle, prior));
  }
  res.writeHead(200, {'Content-Type': types[ext] || 'application/octet-stream',
    'Cache-Control':'no-store','Content-Length':data.length});
  res.end(data);
});
async function motionProfiles(browser,url) {
  for (const [threads,memory,expected] of [[4,8,'still'],[8,4,'still'],[8,8,'animate']]) {
    const page = await browser.newPage({reducedMotion:'no-preference'});
    try {
      await page.addInitScript(([threads,memory])=>{
        Object.defineProperty(navigator,'hardwareConcurrency',{value:threads});
        Object.defineProperty(navigator,'deviceMemory',{value:memory});
      },[threads,memory]);
      await page.goto(url+'test.html');
      assert.equal(await page.locator('#motion input:checked').inputValue(),'auto');
      assert.equal(await page.locator('html').getAttribute('data-effects'),expected);
      await page.emulateMedia({reducedMotion:'reduce'});
      await page.locator('html[data-effects=still]').waitFor();
      await page.locator('button[data-light=room]').click();
      assert.equal(await page.locator('#shelf').evaluate(e=>e.getAnimations({subtree:true}).length),0);
    } finally { await page.close(); }
  }
}
async function run() {
  const browser = await chromium.launch({channel:'chrome',headless:true,args:['--enable-unsafe-swiftshader']});
  try {
    const url = 'http://127.0.0.1:' + server.address().port + base;
    await motionProfiles(browser,url);
    const context = await browser.newContext({viewport:{width:375,height:667},hasTouch:true,acceptDownloads:true});
    const page = await context.newPage();
    const shot = name => page.screenshot({path:path.join(out,name+'.png')});
    const app = page.locator('#app-open');
    const ready = () => page.locator('#app-open[data-offline=ready]').waitFor({timeout:45000});
    const build = () => page.evaluate(() => JSON.parse(document.getElementById('config').textContent).executable);
    const requests = [];
    page.on('request',req=>requests.push(req.url()));
    // Isolate report text from the OS clipboard.
    await page.addInitScript(()=>Object.defineProperty(navigator,'clipboard',{value:{writeText:s=>window.reportCopy=s}}));
    await page.goto(url + 'test.html');
    await shot('test-phone');
    assert.equal(await page.evaluate(()=>document.body.scrollWidth),375);
    await page.locator('#shelf img').evaluate(img=>img.decode());
    assert.equal(await page.locator('#shelf img').evaluate(img=>img.naturalWidth),900);
    await page.emulateMedia({reducedMotion:'reduce'});
    await page.locator('html[data-effects=still]').waitFor();
    await page.locator('button[data-light=book]').tap();
    assert.match(await page.locator('#effect').innerText(),/Zeilen/);
    await page.locator('button[data-light=room]').tap();
    assert.match(await page.locator('#effect').innerText(),/Vorlesen/);
    await page.locator('#leselicht').evaluate(e=>e.scrollIntoView());
    await shot('test-magic');
    await page.locator('#motion label').filter({hasText:'Animiert'}).tap();
    await page.locator('html[data-effects=animate]').waitFor();
    await page.locator('button[data-light=none]').tap();
    await page.locator('button[data-light=book]').tap();
    assert.equal(await page.locator('#lights [aria-pressed=true]').count(),1);
    await page.locator('#motion label').filter({hasText:'Ruhig'}).tap();
    await page.emulateMedia({reducedMotion:'no-preference'});
    await page.locator('html[data-effects=still]').waitFor();
    assert.equal(await page.evaluate(()=>document.body.scrollWidth),375);
    assert.equal(requests.filter(url=>url.includes('.jahr-')).length,2);
    await page.getByRole('button',{name:'Winter'}).tap();
    assert.match(await page.locator('#highlights').innerText(),/Die Nacht der tausend Sterne/);
    assert.match(await page.locator('#highlights').innerText(),/Wollstoff/);
    assert.equal(await page.locator('#highlights .year-time:visible').count(),0);
    await page.locator('#highlights img').evaluateAll(images=>Promise.all(images.map(i=>i.decode())));
    await page.locator('#year').evaluate(e=>e.scrollIntoView());
    await shot('test-year');
    assert.equal(await page.evaluate(()=>document.body.scrollWidth),375);
    await page.locator('#year summary').tap();
    assert.ok(await page.locator('#year details p').isVisible());
    await page.locator('a[href="#feedback"]').tap();
    await page.locator('#report').fill('Test an der Werkbank');
    await page.locator('#copy').tap();
    assert.match(await page.evaluate(()=>window.reportCopy),/Web-Beta .*\nTest an der Werkbank/);
    assert.ok(!requests.some(url=>/\.(pck|wasm)$/.test(url)));
    await page.setViewportSize({width:1280,height:806});
    await page.locator('#leselicht').evaluate(e=>e.scrollIntoView());
    await shot('test-book');
    await page.evaluate(()=>scrollTo(0,0));
    await shot('test-page');
    phase = 'old';
    await page.locator('.play').click();
    await ready();
    assert.equal(await build(),prior);
    assert.equal(await page.locator('#back').getAttribute('href'),'test.html');
    await page.evaluate(()=>caches.open('independent-site'));
    await page.waitForTimeout(1400);
    const tap = async(x,y) => {
      const box = await page.locator('#canvas').boundingBox();
      await page.touchscreen.tap(box.x+x*box.width/1280,box.y+y*box.height/720);
      await page.waitForTimeout(470);
    };
    // Start a real save. Updates must wait for the player to leave the game.
    await tap(214,483);
    await tap(1060,533);
    await app.tap();
    phase = 'broken';
    await page.locator('#check').tap();
    await page.locator('#update-status').filter({hasText:/unterbrochen/}).waitFor();
    assert.equal(await build(),prior);
    phase = 'current';
    await page.locator('#check').tap();
    const apply = page.locator('#apply');
    await apply.waitFor();
    assert.ok(await apply.isDisabled());
    await page.locator('#app-close').tap();
    await page.locator('#escape').tap();
    await page.waitForTimeout(2100);
    const read = async name => {
      const [download] = await Promise.all([page.waitForEvent('download'), tap(989,670)]);
      const file = path.join(out,name+'.json');
      await download.saveAs(file);
      return JSON.parse(fs.readFileSync(file,'utf8'));
    };
    const before = await read('before');
    await app.tap();
    await shot('update');
    await Promise.all([page.waitForEvent('load'), apply.tap()]);
    await ready();
    assert.equal(await build(),bundle);
    const caches = await page.evaluate(()=>window.caches.keys());
    assert.ok(caches.includes('independent-site') && !caches.some(k=>k.endsWith(prior)));
    await page.waitForTimeout(1700);
    if(previous) assert.equal(before.format_version,15);
    assert.deepEqual(await read('after'),previous ? {...before,format_version:16,skills:{...before.skills,enchant:0},magic:{jobs:{},fern:{}}} : before);
    assert.equal(await page.locator('html').getAttribute('data-effects'),'still');
    assert.equal(await page.locator('#motion input:checked').inputValue(),'still');
    await app.tap();
    await page.locator('#motion input:checked').focus();
    await page.keyboard.press('ArrowRight');
    await page.locator('html[data-effects=animate]').waitFor();
    await page.locator('#app-close').tap();
    await page.locator('#year-open').click();
    assert.match(await page.locator('#highlights').innerText(),/Tag 1 · In 42 Tagen/);
    await page.locator('#year-close').click();
    console.log('OK interactive light, motion settings, feedback, interrupted download, manual update, savegame and cache separation');
  } finally { await browser.close(); }
}
fs.mkdirSync(out,{recursive:true});
server.listen(0,'127.0.0.1',()=>run().catch(e=>{console.error(e);process.exitCode=1;}).finally(()=>server.close()));
