/* Exercise the actual standalone file. Public fixtures only. */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {pathToFileURL} = require('node:url');
const {createRequire} = require('node:module');
const requireTools = createRequire(path.join(process.env.AUTARKE_BROWSER_TOOLS || path.join(process.env.HOME,'.cache/autarke-m3'), 'package.json'));
const {chromium,firefox,webkit} = requireTools('playwright');
const root=path.resolve(__dirname,'..');
const fixtures=JSON.parse(fs.readFileSync(path.join(root,'tests/vectors/derivation-v1.json'))).vectors;
const url=pathToFileURL(path.join(root,'recovery.html')).href;
const output=path.join(process.env.HOME,'.cache/autarke-m3');
fs.mkdirSync(output,{recursive:true});
async function recover(page,request) {
  await page.locator('#mnemonic').fill(request.mnemonic);
  await page.locator('#domain').fill(request.domain);
  await page.locator('#www').selectOption(request.strip_www?'strip':'keep');
  await page.locator('#username').fill(request.username);
  await page.locator('#revision').fill(String(request.revision ?? 1));
  await page.locator('#profile').selectOption(request.profile ?? 'standard-v1');
  await page.locator('#recover').click();
  await page.locator('#result-panel').waitFor({state:'visible'});
  return page.locator('#result').inputValue();
}
async function test(name,launcher,options) {
  const browser=await launcher.launch({headless:true,timeout:20000,...options});
  console.log(`${name}: ${browser.version()}`);
  const context=await browser.newContext({viewport:{width:980,height:1200}});
  const page=await context.newPage();
  const appRequests=[];
  page.on('request',req=>{if(!req.url().startsWith('file:'))appRequests.push(req.url());});
  const errors=[];page.on('pageerror',error=>errors.push(error.message));
  await page.goto(url);
  await page.locator('#recover').waitFor({state:'visible'});
  await page.waitForFunction(()=>!document.querySelector('#recover').disabled);
  assert.equal(await page.locator('html').getAttribute('lang'),'es');
  assert.match(await page.locator('h1').innerText(),/Recupera/);
  await page.locator('#language').selectOption('en');
  assert.match(await page.locator('h1').innerText(),/Recover/);
  await page.screenshot({path:path.join(output,`${name}-desktop.png`),fullPage:true});
  for(const vector of fixtures) {
    assert.equal(await recover(page,vector.request),vector.expected.result.password,`${name} ${vector.id}`);
    assert.equal(await page.locator('#canonical').innerText(),vector.expected.result.domain);
    assert.equal(await page.locator('#mnemonic').inputValue(),'');
    assert.equal(await page.locator('#result').getAttribute('type'),'password');
  }
  assert.deepEqual(errors,[]);
  assert.deepEqual(appRequests,[],'Application must make no remote requests');
  console.log(`${name}: file:// Web Crypto, bilingual UI and 27 frozen vectors PASS; no application remote requests`);
  // Test local clipboard through a real explicit click, then sanitize the clipboard.
  const expected=fixtures[0].expected.result.password;
  await recover(page,fixtures[0].request);
  await page.locator('#show').click();
  assert.equal(await page.locator('#result').getAttribute('type'),'text');
  await page.locator('#show').click();
  assert.equal(await page.locator('#result').getAttribute('type'),'password');
  await page.locator('#copy').click();
  await page.waitForFunction(()=>/copied|does not permit/.test(document.querySelector('#status').textContent));
  const clipboard=await page.locator('#status').innerText();
  console.log(`${name}: clipboard ${clipboard.startsWith('Password copied')?'write accepted':'permission/API denied; explicit manual-copy message'}`);
  await page.locator('#clear-clipboard').click();
  await page.waitForFunction(()=>/overwritten|does not permit/.test(document.querySelector('#status').textContent));
  await page.locator('#domain').fill('other.example.test');
  assert.equal(await page.locator('#result').inputValue(),'');
  assert.equal(await page.locator('#result-panel').isVisible(),false);
  await page.locator('#clear').click();
  assert.equal(await page.locator('#username').inputValue(),'');
  assert.equal(await page.locator('#domain').inputValue(),'');
  // Invalid seed and input must never retain an old result.
  await page.locator('#mnemonic').fill('abandon '.repeat(24));
  await page.locator('#domain').fill('example.test');
  await page.locator('#recover').click();
  await page.waitForFunction(()=>document.querySelector('#status').textContent.startsWith('Invalid mnemonic'));
  assert.equal(await page.locator('#result').inputValue(),'');
  assert.equal(await page.locator('#mnemonic').inputValue(),'');
  await page.locator('#revision').fill('1.0');
  await page.locator('#recover').click();
  await page.waitForFunction(()=>document.querySelector('#status').textContent.startsWith('Invalid revision'));
  await page.locator('#domain').fill('example.test');
  await page.locator('#revision').fill('1');
  await page.locator('#username').fill('a\nb');
  assert.equal(await page.locator('#username').inputValue(),'a\nb');
  await page.locator('#recover').click();
  await page.waitForFunction(()=>document.querySelector('#status').textContent.startsWith('Invalid username'));
  await page.locator('#username').fill('a');
  await page.locator('#domain').fill('example.test\n');
  await page.locator('#recover').click();
  await page.waitForFunction(()=>document.querySelector('#status').textContent.startsWith('Invalid domain'));
  // Timers are tested through the browser clock, without waiting minutes.
  await page.clock.install();
  await recover(page,fixtures[0].request);
  await page.locator('#show').click();
  await page.clock.fastForward(31000);
  assert.equal(await page.locator('#result').getAttribute('type'),'password');
  await page.clock.fastForward(120001);
  assert.equal(await page.locator('#result').inputValue(),'');
  assert.equal(await page.locator('#username').inputValue(),'');
  // A pagehide clears fields synchronously even with an in-flight recovery.
  await recover(page,fixtures[0].request);
  await page.evaluate(()=>window.dispatchEvent(new Event('pagehide')));
  assert.equal(await page.locator('#result').inputValue(),'');
  assert.equal(await page.locator('#domain').inputValue(),'');
  assert.equal(await page.evaluate(()=>document.cookie),'');
  const storage=await page.evaluate(()=>{
    const count=fn=>{try{return fn();}catch{return 'unavailable';}};
    return {local:count(()=>localStorage.length),session:count(()=>sessionStorage.length)};
  });
  assert([0,'unavailable'].includes(storage.local));assert([0,'unavailable'].includes(storage.session));
  await page.setViewportSize({width:390,height:844});
  assert(await page.evaluate(()=>document.documentElement.scrollWidth<=document.documentElement.clientWidth));
  await page.screenshot({path:path.join(output,`${name}-mobile.png`),fullPage:true});
  console.log(`${name}: show/hide, invalidation, clear, auto-hide/inactivity, pagehide and mobile layout PASS`);
  await page.clock.resume();
  // Probe actual enforced CSP. DevTools evaluation drives tests; appended scripts are subject to page CSP.
  await page.evaluate(()=>{
    window.cspViolations=[];
    document.addEventListener('securitypolicyviolation',event=>window.cspViolations.push(event.effectiveDirective));
    const script=document.createElement('script');script.textContent='window.unauthorizedInlineRan=true';document.head.append(script);
    const style=document.createElement('style');style.textContent='body{display:none!important}';document.head.append(style);
    const image=document.createElement('img');image.src='https://example.invalid/csp-image';document.body.append(image);
    const base=document.createElement('base');base.href='https://example.invalid/';document.head.append(base);
    fetch('https://example.invalid/csp-connect').catch(()=>{});

  });
  await page.waitForFunction(()=>['script-src-elem','style-src-elem','img-src','base-uri','connect-src'].every(d=>window.cspViolations.includes(d)), null, {timeout:5000}).catch(async error=>{throw new Error('CSP observed: '+JSON.stringify(await page.evaluate(()=>window.cspViolations)));});
  assert.equal(await page.evaluate(()=>window.unauthorizedInlineRan),undefined);
  assert.notEqual(await page.evaluate(()=>getComputedStyle(document.body).display),'none');
  assert.equal(page.url(),url);
  console.log(`${name}: enforced CSP blocks injected scripts/styles, images, base URL and fetch PASS`);
  // Tampering with the inline script without changing its CSP hash must disable it.
  const tampered=path.join(output,`${name}-tampered.html`);
  fs.writeFileSync(tampered,fs.readFileSync(path.join(root,'recovery.html'),'utf8').replace('const text = {','const text /* altered for public CSP test */ = {'));
  console.log(`${name}: testing altered-script hash enforcement`);
  const probe=await context.newPage();await probe.goto(pathToFileURL(tampered).href);
  assert.equal(await probe.locator('#recover').isDisabled(),true);
  await probe.close();fs.unlinkSync(tampered);
  await page.evaluate(()=>{ const form=document.querySelector('form');form.action='https://example.invalid/csp-form';form.submit(); });
  await page.waitForFunction(()=>window.cspViolations.includes('form-action'),null,{timeout:5000});
  assert.equal(page.url(),url);
  console.log(`${name}: altered-script hash and form-action CSP enforcement PASS`);
  await browser.close();
  console.log(`${name}: browser test completed`);
}
(async()=>{
  const requested=process.argv.slice(2);
  const cases=[['chromium',chromium,{executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',args:['--disable-background-networking','--disable-component-update']}],['firefox',firefox,{}],['webkit',webkit,{}]];
  for(const [name,launcher,options] of cases) if(!requested.length||requested.includes(name)) await test(name,launcher,options);
})().catch(error=>{console.error(error.stack);process.exit(1);});
