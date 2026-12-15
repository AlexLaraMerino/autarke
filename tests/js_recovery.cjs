/* Fictional-only cross-language and synthetic boundary tests. No production test API. */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
const { webcrypto, createHash } = require('node:crypto');
const { spawnSync } = require('node:child_process');
const root = path.resolve(__dirname, '..');
const source = fs.readFileSync(path.join(root, 'recovery/engine.js'), 'utf8');
const productionExports = 'return Object.freeze({ ready, normalizeDomain, validateUsername, recover });';
assert.equal(source.split(productionExports).length, 2);
const context = { TextEncoder, Uint8Array, DataView, Map, Object, Error };
vm.createContext(context);
vm.runInContext(source.replace(productionExports,
  'return Object.freeze({ ready, normalizeDomain, validateUsername, recover, ByteStream, sample, decodeMnemonic, prefixFor });'), context);
const words = fs.readFileSync(path.join(root, 'reference/python/english.txt'), 'utf8');
const engine = context.createRecoveryEngine(webcrypto, words);
const project = result => Object.fromEntries(['protocol','normalization','domain','username','revision','profile','warnings','password'].map(k => [k,result[k]]));
function adapter(command, requests) {
  const proc = spawnSync(command[0], command.slice(1), {input:requests.map(r => JSON.stringify(r)).join('\n')+'\n', encoding:'utf8', maxBuffer:16*1024*1024});
  assert.equal(proc.status,0, 'Reference adapter exited unsuccessfully');
  return proc.stdout.trim().split('\n').map(line => JSON.parse(line));
}
function plain(value) { return JSON.parse(JSON.stringify(value)); }
async function main() {
  await engine.ready;
  const fixtures = JSON.parse(fs.readFileSync(path.join(root,'tests/vectors/derivation-v1.json'))).vectors;
  const requests = fixtures.map(v => v.request);
  const python = adapter([path.join(root,'.venv/bin/python'),path.join(root,'reference/python/autarke.py'),'--public-test-vectors'], requests);
  const rust = adapter([path.join(root,'core/target/debug/autarke-core'),'--public-test-vectors'], requests);
  for (let i=0;i<fixtures.length;i++) {
    const result = plain(await engine.recover(requests[i]));
    const expected = project(fixtures[i].expected.result);
    assert.deepEqual(result, expected, `Frozen vector ${i}`);
    assert.deepEqual(result, project(python[i].result));
    assert.deepEqual(result, project(rust[i].result));
    assert.equal(Object.keys(result).length,8);
  }
  console.log('27 frozen vectors: JavaScript / Python / Rust PASS (password and recovery metadata; no JS traces)');
  const syntheticProfiles = [ ['standard-v1',24,72,216],['extended-v1',32,72,216],['compatible-v1',16,62,248],['pin-v1',6,10,250] ];
  for (const [profile,length,size,threshold] of syntheticProfiles) {
    const counts = Array(size).fill(0);
    const alphabet = profile === 'pin-v1' ? '0123456789' : 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789' + (size===72?'!@#$%&*+-_':'');
    for (let b=0;b<256;b++) {
      const values = [b,0,26,52,62,...Array(40).fill(0)]; let offset=0;
      const password = await engine.sample(profile,{next:async()=>values[offset++]});
      if (b<threshold) { assert.equal(password[0],alphabet[b%size]); counts[b%size]++; }
      else assert.equal(password[0], 'A' === alphabet[0] ? 'A':'0');
    }
    assert(counts.every(n=>n===threshold/size));
    assert.equal(length, (await engine.sample(profile, { next: (()=>{let i=0; const values=[0,26,52,62,...Array(40).fill(0)]; return async()=>values[i++];})() })).length);
  }
  let offset=0; const candidates = [...Array(24).fill(0),0,26,52,62,...Array(20).fill(0)];
  assert.equal(await engine.sample('standard-v1',{next:async()=>candidates[offset++]}),'Aa0!'+ 'A'.repeat(20));
  assert.equal(offset,48);
  const key = await webcrypto.subtle.importKey('raw',new Uint8Array(32).fill(1),{name:'HMAC',hash:'SHA-256'},false,['sign']);
  const stream = new engine.ByteStream(key,new TextEncoder().encode('public fixture'));
  stream.counter=0xffffffff;
  const bytes=[];for(let i=0;i<32;i++) bytes.push(await stream.next());
  assert.equal(Buffer.from(bytes).toString('hex'),'4be6c8a0c1ddba770aa09a46043767e8c9af55926e988ea793d28de361bb9e10');
  await assert.rejects(()=>stream.next(),/counter_exhausted/);stream.clear();
  const final = new engine.ByteStream(key,new Uint8Array());
  final.counter=0x100000000;final.block=Uint8Array.from({length:32},(_,i)=>i);final.offset=26;
  assert.equal(await engine.sample('pin-v1',final),'678901');
  await assert.rejects(()=>final.next(),/counter_exhausted/);final.clear();
  const frame = Buffer.from(engine.prefixFor('a','é',1,'pin-v1')).toString('hex');
  assert.equal(frame,'0000001561757461726b652f76312f63726564656e7469616c000000016100000002c3a9000000010000000670696e2d7631');
  console.log('1024 sampler byte cases, composition continuity, exact framing and final-counter boundaries: PASS');
  const base={mnemonic:'abandon '.repeat(23)+'art',domain:'example.test',username:'a'};
  const negative=[];
  for (let i=0;i<32;i++) negative.push([{...base,username:'a'+String.fromCharCode(i)},'invalid_username']);
  for (let i=127;i<=159;i++) negative.push([{...base,username:String.fromCharCode(i)},'invalid_username']);
  for (const username of ['😀'.repeat(256)+'a','\ud800','\udfff']) negative.push([{...base,username},'invalid_username']);
  for (const revision of [0,-1,4294967296,true,null,1.1,'1']) negative.push([{...base,revision},'invalid_revision']);
  for (const profile of ['',null,'standard','__proto__']) negative.push([{...base,profile},'invalid_profile']);
  for (const domain of ['','a..b','http://[::1]','127.0.0.1','example.test..','ftp://a','a:0','a:65536','a:','-a','a-','a'.repeat(64), ' a','a\u00a0','a/é','a/\\x','http://u:p@a','//a']) negative.push([{...base,domain},'invalid_domain']);
  negative.push([{...base,domain:'www.127.0.0.1',strip_www:true},'invalid_domain']);
  for (const mnemonic of ['abandon '.repeat(24),'abandon '.repeat(23),'abandon\u00a0'.repeat(23)+'art','abandon\v'.repeat(23)+'art']) negative.push([{...base,mnemonic},'invalid_mnemonic']);
  for (const [request,error] of negative) await assert.rejects(()=>engine.recover(request), new RegExp('^Error: '+error+'$'));
  const maxHost=['a'.repeat(63),'b'.repeat(63),'c'.repeat(63),'d'.repeat(61)].join('.');
  assert.equal(engine.normalizeDomain(maxHost+'.:65535'),maxHost+':65535');
  assert.throws(()=>engine.normalizeDomain(maxHost+'a'),/invalid_domain/);
  const upper={...base,mnemonic:' \t\r\n'+('abandon '.repeat(23)+'art').toUpperCase().split(' ').join('\t\r\n')+'\n '};
  assert.equal((await engine.recover(upper)).password,(await engine.recover(base)).password);
  assert.notEqual((await engine.recover({...base,username:'é'})).password,(await engine.recover({...base,username:'e\u0301'})).password);
  await assert.rejects(()=>engine.recover(base,()=>true),/cancelled/);
  console.log(`${negative.length} invalid-input cases, mnemonic separators, cancellation and Unicode limits: PASS`);
  const corpus = Array.from({length:128},(_,i)=>({...base,domain:`https://WWW.service-${i}.example.test:00${i+1}/path?x#f`,
    username:['','Alice',' alice ','é','e\u0301','a\u200bb','😀'.repeat(256),'\u00a0a'][i%8],
    revision:[1,2,4294967295][i%3],profile:syntheticProfiles[i%4][0],strip_www:!!(i%2)}));
  const py=adapter([path.join(root,'.venv/bin/python'),path.join(root,'reference/python/autarke.py'),'--public-test-vectors'],corpus);
  const rs=adapter([path.join(root,'core/target/debug/autarke-core'),'--public-test-vectors'],corpus);
  for (let i=0;i<corpus.length;i++) {
    const result = plain(await engine.recover(corpus[i]));
    assert.deepEqual(result,project(py[i].result));assert.deepEqual(result,project(rs[i].result));
  }
  console.log('128 additional three-language derivations: PASS');
  const damaged=context.createRecoveryEngine(webcrypto,words.replace('abandon','abandoz'));
  await assert.rejects(()=>damaged.ready,/wordlist_integrity/);
  console.log('Bundled wordlist integrity failure: PASS');
}
main().catch(error=>{console.error(error.message);process.exitCode=1;});
