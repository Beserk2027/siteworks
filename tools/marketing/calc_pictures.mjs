// Turns the BuildCalc drawings (art/calcs/*.svg) into the PNG files the app uses.
import { createRequire } from 'module';
import fs from 'fs';
const { chromium } = createRequire(import.meta.url)('playwright');
const src = new URL('./art/calcs/', import.meta.url), out = new URL('../../apps/buildcalc/assets/calcs/', import.meta.url);
const b = await chromium.launch();
const p = await b.newPage({ viewport: { width: 240, height: 240 } });
for (const f of fs.readdirSync(src)) {
  await p.setContent(`<body style="margin:0">${fs.readFileSync(new URL(f, src))}</body>`);
  await p.screenshot({ path: new URL(f.replace('.svg', '.png'), out).pathname, omitBackground: true });
}
await b.close();
