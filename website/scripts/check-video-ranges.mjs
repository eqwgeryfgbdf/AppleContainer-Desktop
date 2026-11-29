import assert from 'node:assert/strict';
import {serveTutorial} from '../src/worker.mjs';
const bytes=new Uint8Array([0,1,2,3,4,5,6,7,8,9]);
const assets={fetch:async request=>{
 assert.equal(request.headers.has('Range'),false);assert.equal(request.headers.has('If-Range'),false);
 return new Response(request.method==='HEAD'?null:bytes,{headers:{'Content-Type':'video/mp4','Content-Length':'10','ETag':'"test"','Last-Modified':'Sun, 29 Nov 2026 00:00:00 GMT'}});
}};
async function get(range,extras={},method='GET') {return serveTutorial(new Request('https://example.test/tutorial.mp4',{method,headers:{...(range?{Range:range}:{}),...extras}}),assets)}
for(const [range,status,body,header] of [
 ['bytes=0-1',206,[0,1],'bytes 0-1/10'],['bytes=8-',206,[8,9],'bytes 8-9/10'],['bytes=-3',206,[7,8,9],'bytes 7-9/10'],['bytes=8-99',206,[8,9],'bytes 8-9/10'],['bytes=-99',206,[...bytes],'bytes 0-9/10'],['bytes=10-',416,[],'bytes */10'],['bytes=5-2',416,[],'bytes */10'],['bytes=-0',416,[],'bytes */10'],['bytes=99999999999999999-',416,[],'bytes */10'],['bytes=0-1,5-6',200,[...bytes],null],['invalid',200,[...bytes],null]]) {
 const res=await get(range);assert.equal(res.status,status,range);assert.deepEqual([...new Uint8Array(await res.arrayBuffer())],body,range);assert.equal(res.headers.get('Content-Range'),header,range);
}
assert.equal((await get('bytes=0-1',{'If-Range':'"test"'})).status,206);
assert.equal((await get('bytes=0-1',{'If-Range':'"old"'})).status,200);
assert.equal((await get('bytes=0-1',{'If-Range':'W/"test"'})).status,200);
assert.equal((await get('bytes=0-1',{'If-Range':'Mon, 30 Nov 2026 00:00:00 GMT'})).status,206);
const head=await get('bytes=0-1',{},'HEAD');assert.equal(head.status,200);assert.equal(await head.text(),'');assert.equal(head.headers.get('Content-Length'),'10');
assert.equal((await get(null,{},'POST')).status,405);
console.log('PASS: byte ranges, suffix/open/clamped ranges, 416 bounds, validators, HEAD and methods.');
