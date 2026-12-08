const { chromium } = require('playwright');
(async () => {
  const [,, url, out, ts] = process.argv;
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1080, height: 1350 } });
  p.on('pageerror', e => console.log('ERR', e.message));
  await p.goto(url); await p.waitForFunction(() => window.ready);
  for (const t of ts.split(',')) { await p.evaluate(x => renderFrame(+x), t); await p.locator('canvas').screenshot({ path: out.replace('%', t) }); }
  await b.close();
})();
