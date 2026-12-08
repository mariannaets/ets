const { chromium } = require('playwright'); const { spawn } = require('child_process');
(async () => {
  const [,, url, out, dur = '10'] = process.argv; const FPS = 30, N = Math.round(+dur * FPS);
  const ff = spawn('ffmpeg', ['-y','-f','image2pipe','-framerate',String(FPS),'-i','-','-f','lavfi','-i','anullsrc=r=48000:cl=stereo','-shortest',
    '-c:v','libx264','-preset','slow','-crf','16','-pix_fmt','yuv420p','-c:a','aac','-b:a','64k','-movflags','+faststart', out], { stdio: ['pipe','ignore','inherit'] });
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1080, height: 1350 } });
  await p.goto(url); await p.waitForFunction(() => window.ready);
  for (let i = 0; i < N; i++) { await p.evaluate(x => renderFrame(x), i / FPS); const buf = await p.locator('canvas').screenshot({ type: 'png' });
    if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r)); }
  ff.stdin.end(); await new Promise(r => ff.on('close', r)); await b.close();
})();
