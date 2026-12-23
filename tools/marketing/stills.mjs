// Draws the covers, banners and captioned screenshots.
// Usage: node stills.mjs <raw pictures folder> <output folder> [app ...]
import { createRequire } from 'module';
import fs from 'fs';
import path from 'path';
import { fileURLToPath, pathToFileURL } from 'url';
import { apps } from './copy.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const here = path.dirname(fileURLToPath(import.meta.url));
const [raw, out, ...only] = process.argv.slice(2);
const url = f => pathToFileURL(path.resolve(f)).href;
export const css = `
@font-face{font-family:A;src:url(${url(path.join(here, 'fonts/Archivo-latin.woff2'))});font-weight:400 900;font-stretch:100% 125%}
@font-face{font-family:R;src:url(${url(path.join(here, 'fonts/Alexandria-arabic.woff2'))});font-weight:400 800;unicode-range:U+0600-06FF,U+200C-200F}
*{box-sizing:border-box;margin:0}body{font-family:R,A,sans-serif;overflow:hidden}`;
const b = await chromium.launch();
const page = await b.newPage();
const tmp = path.join(path.resolve(out), '.page.html');
fs.mkdirSync(out, { recursive: true });
async function draw(html, w, h, file) {
  await page.setViewportSize({ width: w, height: h });
  fs.writeFileSync(tmp, `<!doctype html><meta charset=utf-8><style>${css}</style>${html}`);
  await page.goto(url(tmp));
  await page.evaluate(() => Promise.all([document.fonts.ready, ...[...document.images].map(i => i.decode())]));
  const over = await page.evaluate(() => [...document.querySelectorAll('[data-fit]')].filter(e => e.scrollWidth > e.clientWidth + 1 || e.getBoundingClientRect().bottom > innerHeight).map(e => e.textContent));
  if (over.length) console.log('TOO LONG', file, over);
  await page.screenshot({ path: path.join(out, file), type: file.endsWith('jpg') ? 'jpeg' : 'png', ...(file.endsWith('jpg') ? { quality: 92 } : {}) });
}
for (const [id, a] of Object.entries(apps)) {
  if (only.length && !only.includes(id)) continue;
  if (!a.shots.length) continue;
  const ink = a.ink || '#fff', icon = url(path.join(here, `../../store/icons/${id}-icon-512.png`));
  const img = s => url(path.join(raw, s === '@paper' ? `${id}-paper.png` : `${id}-${s}.png`));
  const first = a.shots[0][0], second = a.paper ? '@paper' : a.second || a.shots[1][0];
  const paper = !!a.paper;
  const bg = a.photo ? `url(${url(path.join(here, '../..', a.photo))}) center/cover` : a.deep;
  const look = (w, h, u) => `
<style>
body{width:${w}px;height:${h}px;background:${a.bg};color:${ink};position:relative}
.block{position:absolute;right:0;top:0;width:${u.block}px;height:100%;background:${bg}}
.t{position:absolute;left:${u.x}px;top:${u.y}px;width:${u.tw}px}
.brand{display:flex;align-items:center;gap:${u.g}px;font-weight:700;font-size:${u.bs}px}.brand img{width:${u.ic}px;border-radius:22%;box-shadow:0 0 0 ${u.g / 5}px #ffffff2e}
h1{font-size:${u.h1}px;line-height:1.02;font-weight:800;font-stretch:112%;letter-spacing:-.02em;margin-top:${u.mt}px;text-wrap:balance}
.s{font-size:${u.s}px;line-height:1.35;margin-top:${u.g * 1.4}px;opacity:.92;max-width:31ch;text-wrap:pretty}
.ar{font-size:${u.ar}px;font-weight:600;line-height:1.5;direction:rtl;text-align:left;margin-top:${u.g * 1.4}px;color:${a.ink ? ink : a.accent}}
.im{position:absolute;overflow:hidden;background:#fff;box-shadow:0 ${u.g}px ${u.g * 3}px #0006}.im img{width:100%;display:block}
</style><div class=block></div>
<div class=t><div class=brand><img src="${icon}">${a.name}</div><h1 data-fit>${a.head}</h1><p class=s data-fit>${a.sub}</p>${u.noar ? '' : `<p class=ar data-fit>${a.ar}</p>`}</div>
<div class=im style="left:${u.p.x}px;top:${u.p.y}px;width:${u.p.w}px;height:${u.p.h}px;border-radius:${paper ? 6 : u.r}px"><img src="${img(second)}"></div>
<div class=im style="left:${u.q.x}px;top:${u.q.y}px;width:${u.q.w}px;height:${u.q.h}px;border-radius:${u.r}px"><img src="${img(first)}"></div>`;
  // Cover for the Payhip product page and link previews (safe in the middle when cropped).
  await draw(look(1600, 1200, { block: 560, x: 90, y: 130, tw: 720, bs: 40, ic: 92, g: 24, h1: 92, mt: 64, s: 35, ar: 36, r: 30,
    p: paper ? { x: 880, y: 90, w: 660, h: 930 } : { x: 1130, y: 90, w: 410, h: 757 }, q: { x: paper ? 800 : 830, y: 330, w: 420, h: 775 } }), 1600, 1200, `${id}-cover.png`);
  // Store banner (Google Play feature graphic, AppGallery and Uptodown header).
  await draw(look(1024, 500, { block: 350, x: 48, y: 44, tw: 480, bs: 23, ic: 52, g: 13, h1: 50, mt: 28, s: 20, ar: 22, r: 16,
    p: paper ? { x: 660, y: 34, w: 330, h: 520 } : { x: 780, y: 34, w: 214, h: 395 }, q: { x: paper ? 560 : 556, y: 82, w: 214, h: 395 } }), 1024, 500, `${id}-banner.png`);
  // Captioned screenshots.
  let n = 0;
  for (const [s, cap, ar] of a.shots) {
    const light = n % 2 === 1, isPaper = s === '@paper';
    await draw(`<style>body{width:1080px;height:1920px;background:${light ? a.tint : a.bg};color:${light ? '#16202b' : ink};position:relative}
.b{position:absolute;left:0;right:0;bottom:0;height:900px;background:${light ? '#fff8' : a.deep}}
h1{position:absolute;left:70px;right:70px;top:64px;height:250px;display:flex;align-items:center;justify-content:center;text-align:center;font-size:76px;line-height:1.06;font-weight:800;font-stretch:112%;letter-spacing:-.02em;text-wrap:balance}
.im{position:absolute;left:50%;transform:translateX(-50%);top:360px;overflow:hidden;background:#fff;box-shadow:0 24px 70px #0005}.im img{display:block;width:100%}</style><div class=b></div><h1 data-fit><span>${cap}</span></h1>
<div class=im style="${isPaper ? 'width:980px;height:1386px;border-radius:8px;top:400px' : 'width:812px;height:1499px;border-radius:44px'}"><img src="${img(s)}"></div>`, 1080, 1920, `${id}-${++n}.png`);
  }
  console.log('drawn', id);
}
fs.rmSync(tmp);
await b.close();
