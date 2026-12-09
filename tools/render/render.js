const { chromium } = require('playwright');
const fs = require('fs');
(async () => {
  const [dir, outdir, animsCsv, size, elev, half, cy, yawsCsv, framesMode] = process.argv.slice(2);
  fs.mkdirSync(outdir, { recursive: true });
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const p = await b.newPage({ viewport: { width: +size, height: +size } });
  p.on('console', m => { if (m.type() === 'error') console.log('console:', m.text()); });
  p.on('pageerror', e => console.log('pageerror', e.message));
  await p.goto(`http://localhost:8765/viewer.html?dir=${dir}&size=${size}&elev=${elev}&half=${half}&cy=${cy}`);
  await p.waitForFunction('window.ready===true', null, { timeout: 60000 });
  const info = await p.evaluate('window.info');
  const yaws = (yawsCsv || '0').split(',').map(Number);
  for (const an of animsCsv.split(',')) {
    const n = info[an].n;
    const idx = framesMode === 'first' ? [0] : [...Array(n).keys()];
    for (const y of yaws) for (const f of idx) {
      await p.evaluate(([a, f, y]) => window.draw(a, f, y), [an, f, y]);
      await p.locator('canvas').screenshot({ path: `${outdir}/${an}_y${y}_f${String(f).padStart(2, '0')}.png`, omitBackground: true });
    }
  }
  await b.close();
})();
