// Simulate a release change without writing to a packaged build or a user profile.
// node tools/qa_web_update.cjs <unpacked web package> <output folder>
'use strict';
const fs = require('node:fs'), path = require('node:path');
const assert = require('node:assert/strict');
const {chromium} = require('playwright');
const {createServer} = require('node:http');
const [root, out] = process.argv.slice(2);
const {bundle} = JSON.parse(fs.readFileSync(path.join(root, 'build.json'), 'utf8'));
const base = '/spiele/ein-shop-zwei-welten/';
const prior = bundle + '-prior';
let phase = 'old';
const types = {'.png':'image/png','.jpg':'image/jpeg','.js':'text/javascript','.css':'text/css',
  '.html':'text/html; charset=utf-8','.webmanifest':'application/manifest+json','.wasm':'application/wasm'};
const server = createServer((req, res) => {
  const url = new URL(req.url, 'http://localhost');
  const name = url.pathname.slice(base.length) || 'index.html';
  const file = path.join(root, base, name.replace(prior, bundle));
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
  if((phase === 'old' || name.startsWith(prior)) && ['.html','.webmanifest','.js'].includes(ext)) {
    data = Buffer.from(data.toString('utf8').replaceAll(bundle, prior));
  }
  res.writeHead(200, {'Content-Type': types[ext] || 'application/octet-stream',
    'Cache-Control':'no-store','Content-Length':data.length});
  res.end(data);
});
async function run() {
  const browser = await chromium.launch({channel:'chrome',headless:true,args:['--enable-unsafe-swiftshader']});
  try {
    const url = 'http://127.0.0.1:' + server.address().port + base;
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
    await page.locator('a[href="#feedback"]').tap();
    await page.locator('#report').fill('Test an der Werkbank');
    await page.locator('#copy').tap();
    assert.match(await page.evaluate(()=>window.reportCopy),/Web-Beta .*\nTest an der Werkbank/);
    assert.ok(!requests.some(url=>/\.(pck|wasm)$/.test(url)));
    await page.setViewportSize({width:1280,height:806});
    await page.evaluate(()=>scrollTo(0,0));
    await shot('test-page');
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
    assert.deepEqual(await read('after'),before);
    console.log('OK test page, feedback, interrupted download, manual update, savegame and cache separation');
  } finally { await browser.close(); }
}
fs.mkdirSync(out,{recursive:true});
server.listen(0,'127.0.0.1',()=>run().catch(e=>{console.error(e);process.exitCode=1;}).finally(()=>server.close()));
