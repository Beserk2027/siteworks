// Takes the raw app pictures used by render.mjs.
// Usage: node shoot.mjs <folder with the web builds> <output folder> [app ...]
// Set ONLY=how to retake just the pictures whose name starts with "how".
import { createRequire } from 'module';
import fs from 'fs';
import http from 'http';
import path from 'path';
import { fileURLToPath } from 'url';
import { seeds } from './seeds.mjs';
import { routes, shots } from './shots.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const here = path.dirname(fileURLToPath(import.meta.url));
const [web, out, ...only] = process.argv.slice(2);
const config = path.join(here, '../../site/config');
const type = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png', '.jpg': 'image/jpeg', '.svg': 'image/svg+xml' };
const jpg = {};
const server = http.createServer((q, r) => {
  const p = decodeURIComponent(q.url.split('?')[0]);
  let f = p.startsWith('/config/') ? path.join(config, p.slice(8)) : p.startsWith('/art/') ? path.join(here, p) : path.join(web, p);
  if (f.endsWith('/')) f += 'index.html';
  if (jpg[p]) { r.writeHead(200, { 'content-type': 'image/jpeg' }); return r.end(jpg[p]); }
  fs.readFile(f, (e, b) => { r.writeHead(e ? 404 : 200, { 'content-type': type[path.extname(f)] || 'application/octet-stream' }); r.end(e ? '' : b); });
}).listen(0);
await new Promise(r => server.on('listening', r));
const base = `http://localhost:${server.address().port}`;
const b = await chromium.launch();
// The example photos and plan go into the apps as JPEG, as a phone would store them.
const pg = await b.newPage();
const img = {};
for (const f of fs.readdirSync(path.join(here, 'art'), { recursive: true }).filter(f => f.endsWith('.svg') && !/^(tools|calcs)/.test(f))) {
  const n = f.slice(0, -4), png = n === 'logo';
  const s = 'data:image/svg+xml;base64,' + fs.readFileSync(path.join(here, 'art', f)).toString('base64');
  img[n] = await pg.evaluate(async ([s, t]) => { const i = new Image(); i.src = s; await i.decode(); const c = document.createElement('canvas'); c.width = i.width; c.height = i.height; c.getContext('2d').drawImage(i, 0, 0); return c.toDataURL(t, .85).split(',')[1]; }, [s, png ? 'image/png' : 'image/jpeg']);
  jpg[`/art/${n}.jpg`] = Buffer.from(img[n], 'base64');
}
await pg.close();
const today = seeds(img), yesterday = seeds(img, 1);
fs.mkdirSync(out, { recursive: true });
for (const [app, list] of Object.entries(shots)) {
  if (only.length && !only.includes(app)) continue;
  if (!fs.existsSync(path.join(web, app))) { console.log('no build for', app); continue; }
  for (const s of list) {
    if (process.env.ONLY && !s.id.startsWith(process.env.ONLY)) continue;
    const ctx = await b.newContext({ viewport: { width: 390, height: s.h || 720 }, deviceScaleFactor: 2.5, hasTouch: true, acceptDownloads: true });
    await ctx.addInitScript(o => { if (localStorage.getItem('seeded')) return; localStorage.setItem('seeded', '1'); for (const [k, v] of Object.entries(o)) localStorage.setItem('flutter.' + k, JSON.stringify(v)); },
      { pro: true, ads_removed: true, disclaimer: 'yes', howto_closed: 'yes', lang: s.lang || 'en', [`currency_${app}`]: 'AED', ...Object.fromEntries(Object.entries((s.data === 'yesterday' ? yesterday : today)[app]).filter(([k]) => !s.clear?.includes(k))), ...(s.data === 'yesterday' ? {} : s.data) });
    const p = await ctx.newPage();
    if (routes[app]) await routes[app](p, base, jpg);
    await p.goto(`${base}/${app}/`);
    await p.locator('flt-semantics-placeholder').waitFor({ state: 'attached', timeout: 60000 });
    await p.locator('flt-semantics-placeholder').evaluate(e => e.click());
    await p.waitForTimeout(1200);
    const frames = [];
    const snap = async () => { const f = `${app}-${s.id}-${frames.length}.png`; await p.screenshot({ path: path.join(out, f) }); return f; };
    let step = s.step || 0;
    const press = async (x, y, el) => {
      if (s.how) frames.push({ file: await snap(), step, tap: [x, y] });
      // A floating button can sit over a list row, which would take the tap.
      if (el) await p.evaluate(() => window.__hit.click());
      else await p.touchscreen.tap(x, y);
      await p.waitForTimeout(750);
    };
    // Finds the smallest thing on screen with this text, as a person would.
    const find = async t => {
      for (let i = 0; i < 25; i++) {
        const box = await p.evaluate(([src, fl]) => {
          const re = new RegExp(src, fl); let best = null;
          for (const e of document.querySelectorAll('flt-semantics, flt-semantics-host input, flt-semantics-host textarea')) {
            const text = `${e.getAttribute('aria-label') || ''}\n${e.childElementCount ? '' : e.textContent}`.trim();
            if (!re.test(text)) continue;
            const r = e.getBoundingClientRect();
            if (r.width < 2 || r.height < 2 || r.top > innerHeight - 4 || r.bottom < 4) continue;
            if (!best || r.width * r.height < best.width * best.height) { best = { x: r.x, y: r.y, width: r.width, height: r.height }; window.__hit = e; }
          }
          return best;
        }, [t.source, t.flags]);
        if (box) return box;
        await p.waitForTimeout(200);
      }
      throw new Error(`not on screen: ${t}`);
    };
    const u = {
      p,
      tap: async (t, o = {}) => { const r = await find(t); await press(r.x + (o.x ?? r.width / 2), r.y + (o.y ?? r.height / 2), o.el); },
      xy: press,
      // The round + button has no text, so take the last button on the screen.
      fab: async () => { const r = await p.evaluate(() => { const l = [...document.querySelectorAll('flt-semantics[role=button]')].map(e => [e, e.getBoundingClientRect()]).filter(([, r]) => r.x > 300 && r.y > 600 && r.width < 80); const [e, r] = l[l.length - 1]; window.__hit = e; return { x: r.x + r.width / 2, y: r.y + r.height / 2 }; }); await press(r.x, r.y, true); },
      scroll: async dy => { await p.mouse.move(195, 420); await p.mouse.wheel(0, dy); await p.waitForTimeout(600); },
      type: async (t, clear) => { if (clear) { await p.keyboard.press('Control+A'); await p.keyboard.press('Backspace'); } await p.keyboard.type(t, { delay: 12 }); await p.waitForTimeout(350); },
      // Moves the how-to video on to the next written step.
      next: async () => { frames.push({ file: await snap(), step }); step++; },
      pdf: async (name, f) => { const [d] = await Promise.all([p.waitForEvent('download', { timeout: 30000 }), f()]); await d.saveAs(path.join(out, name)); },
    };
    try {
      if (s.do) await s.do(u);
      await p.waitForTimeout(500);
      if (s.how) { frames.push({ file: await snap(), step }); const f = path.join(out, `${app}-how.json`); fs.writeFileSync(f, JSON.stringify([...(s.append ? JSON.parse(fs.readFileSync(f)) : []), ...frames])); }
      else if (!s.noshot) await p.screenshot({ path: path.join(out, `${app}-${s.id}.png`) });
      console.log('ok', app, s.id);
    } catch (e) {
      await p.screenshot({ path: path.join(out, `ERR-${app}-${s.id}.png`) });
      console.log('FAIL', app, s.id, String(e.message).split('\n')[0]);
      if (process.env.TREE) console.log(await p.evaluate(() => [...document.querySelectorAll('flt-semantics[role],flt-semantics[aria-label]')].map(e => (e.getAttribute('role') || '') + ':' + (e.getAttribute('aria-label') || e.textContent).slice(0, 60)).join('\n')));
    }
    await ctx.close();
  }
}
await b.close();
server.close();
