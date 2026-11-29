import { chromium } from '@playwright/test';
import assert from 'node:assert/strict';
const base=process.env.SITE_URL||'http://localhost:8796';
const browser=await chromium.launch({executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',headless:true});
try {
 for(const width of [1440,390]) for(const path of ['/','/en/','/zh-Hans/']) {
  const page=await browser.newPage({viewport:{width,height:1000},reducedMotion:'reduce'});
  await page.addInitScript(()=>localStorage.setItem('container-desk.language.v1',location.pathname.startsWith('/en')?'en':location.pathname.startsWith('/zh-Hans')?'zh-Hans':'zh-Hant'));
  await page.goto(base+path,{waitUntil:'networkidle'});
  const video=page.locator('#tutorial-video');await video.scrollIntoViewIfNeeded();
  await page.waitForFunction(()=>document.querySelector('video').readyState>=1);
  assert.equal(await video.getAttribute('autoplay'),null);
  assert(await video.evaluate(v=>v.paused && v.controls));
  assert(Math.abs(await video.evaluate(v=>v.duration)-136)<.1);
  assert.equal(await page.locator('[data-video-time]').count(),7);
  assert.deepEqual(await page.locator('track').evaluateAll(xs=>xs.map(x=>x.srclang)),['en','zh-Hant','zh-Hans']);
  for(let i=0;i<3;i++) {
   await video.evaluate((v,i)=>{v.textTracks[i].mode='hidden'},i);
   await page.waitForFunction(i=>document.querySelector('video').textTracks[i].cues?.length===18,i);
  }
  await video.evaluate(v=>v.muted=true);
  const chapter=page.locator('[data-video-time="55"]');await chapter.focus();await chapter.press('Enter');
  await page.waitForFunction(()=>{const v=document.querySelector('video');return !v.paused&&v.currentTime>=55&&v.currentTime<60});
  // Wait for decoded playback rather than assuming a fixed network buffering time.
  await page.waitForFunction(()=>{const v=document.querySelector('video');return !v.paused&&v.currentTime>55.1&&v.currentTime<65});
  await video.evaluate(v=>v.pause());
  assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
  assert(await video.evaluate(v=>v.videoWidth===1920&&v.videoHeight===1080));
  assert(await page.locator('.tutorial-links a[download]').getAttribute('href'));
  await page.close();
 }
 const context=await browser.newContext();
 const response=await context.request.get(base+'/media/Container-Desk-1.1.0-Tutorial.zh-Hant.mp4',{headers:{Range:'bytes=0-1023'}});
 assert.equal(response.status(),206);assert.equal((await response.body()).length,1024);
 assert.match(response.headers()['content-type'],/video\/mp4/);
 await context.close();
 console.log('PASS: 6 video viewport/language cases; no autoplay; keyboard chapter playback; 18 cues in each of 3 tracks; 1080p/136s metadata; range delivery.');
} finally {await browser.close()}
