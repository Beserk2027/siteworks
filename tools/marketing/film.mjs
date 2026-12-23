// Films the promo videos and the "how to use it" videos from the app pictures.
// Usage: node film.mjs <raw pictures folder> <output folder> <promo|tall|how> [app ...]
// promo = 1920x1080, tall = 1080x1920, how = 720x1280 with English and Arabic captions.
// Needs music.wav in the output folder for promo and tall (see music.py).
import { createRequire } from 'module';
import { spawn } from 'child_process';
import fs from 'fs';
import path from 'path';
import { fileURLToPath, pathToFileURL } from 'url';
import { apps } from './copy.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const here = path.dirname(fileURLToPath(import.meta.url));
const [raw, out, mode, ...only] = process.argv.slice(2);
const FPS = 30;
const url = f => pathToFileURL(path.resolve(f)).href;
const howto = JSON.parse(fs.readFileSync(path.join(here, '../../packages/site_core/assets/howto.json')));
const still = Number(process.env.STILL || 0); // STILL=5 saves only the picture at 5 seconds.
fs.mkdirSync(out, { recursive: true });
const b = await chromium.launch();

// Runs in the page: draws the moment t. Returns a key; the same key means the same picture.
function setup(d) {
  const $ = q => document.querySelector(q), ease = x => 1 - Math.pow(1 - Math.min(1, Math.max(0, x)), 3);
  const imgs = [...document.querySelectorAll('.f')], ring = $('.ring');
  // Shows one step of a recording inside the phone, with a ring where the finger taps.
  const play = (frames, t) => {
    let i = 0;
    while (i < frames.length - 1 && t >= frames[i].t + frames[i].d) i++;
    const f = frames[i], in_ = t - f.t, fade = i && f.fade !== 0 ? Math.min(1, in_ / .18) : 1;
    imgs.forEach(e => { e.style.visibility = 'hidden'; e.style.opacity = 1; });
    if (fade < 1) { imgs[frames[i - 1].n].style.visibility = 'visible'; }
    const e = imgs[f.n]; e.style.visibility = 'visible'; e.style.opacity = fade; e.parentNode.appendChild(e);
    let k = -1;
    if (f.tap) { k = (in_ - (f.d - .5)) / .5; }
    if (k > 0 && k < 1) {
      ring.style.visibility = 'visible';
      ring.style.left = f.tap[0] / 390 * 100 + '%'; ring.style.top = f.tap[1] / 720 * 100 + '%';
      ring.style.transform = `translate(-50%,-50%) scale(${1.5 - ease(k) * .7})`; ring.style.opacity = Math.min(1, k * 4);
    } else { ring.style.visibility = 'hidden'; k = -1; }
    return `${i},${fade < 1 ? fade.toFixed(2) : 1},${k > 0 ? k.toFixed(2) : ''}`;
  };
  window.seek = t => {
    let s = 0;
    while (s < d.scenes.length - 1 && t >= d.scenes[s].t + d.scenes[s].d) s++;
    const sc = d.scenes[s], q = t - sc.t;
    document.querySelectorAll('.scene').forEach(e => { e.style.display = +e.dataset.s === s ? '' : 'none'; });
    let key = s + ':';
    document.querySelectorAll(`.scene[data-s="${s}"] .in`).forEach(e => {
      const k = ease((q - e.dataset.w) / .55); e.style.opacity = k; e.style.transform = `translateY(${(1 - k) * 40}px)`; key += k.toFixed(3) + ' ';
    });
    const ph = $('.phone');
    if (ph) {
      ph.style.display = sc.frames ? '' : 'none';
      if (sc.frames) {
        ph.classList.toggle('paper', !!sc.paper);
        const k = sc.enter ? ease(q / .6) : 1;
        ph.style.transform = `translateY(${(1 - k) * 90}px)`; ph.style.opacity = k;
        key += k.toFixed(3) + play(sc.frames, q);
        const bar = $('.bar'); if (bar) { const p = (t / d.total * 100).toFixed(1); bar.style.width = p + '%'; }
      }
    }
    return key;
  };
}

for (const [id, a] of Object.entries(apps)) {
  if (only.length && !only.includes(id)) continue;
  const recFile = path.join(raw, `${id}-how.json`);
  if (!fs.existsSync(recFile)) { console.log('no recording for', id); continue; }
  const rec = JSON.parse(fs.readFileSync(recFile)).slice(a.skip || 0);
  const files = [], num = f => { let i = files.indexOf(f); if (i < 0) i = files.push(f) - 1; return i; };
  const ink = a.ink || '#fff', icon = url(path.join(here, `../../store/icons/${id}-icon-512.png`));
  const how = mode === 'how', tall = mode === 'tall';
  const [W, H] = how ? [720, 1280] : tall ? [1080, 1920] : [1920, 1080];
  const scenes = []; let html = '', T = 0;
  const add = (d, body, x = {}) => { html += `<div class=scene data-s=${scenes.length}>${body}</div>`; scenes.push({ t: T, d, ...x }); T += d; };
  const timed = (list, hold, tapHold, last) => { let t = 0; return list.map((f, i) => { const d = i === list.length - 1 ? last : f.tap ? tapHold : hold; const r = { n: num(f.file), t, d, tap: f.tap }; t += d; return r; }); };
  if (how) {
    const steps = howto[id];
    steps.forEach(([en, ar], i) => {
      let list = rec.filter(f => f.step === i);
      // Two equal pictures in a row (end of a step, start of the next) are shown once.
      const typed = list.length > 5;
      let fr = timed(list, .9, typed ? .95 : 1.15, 1.7);
      if (i === (a.paperStep || steps.length) - 1 && a.paper) { const e = fr[fr.length - 1]; const hold = e.tap ? 1.1 : 1.1; e.d = hold; fr.push({ n: num(`${id}-paper.png`), t: e.t + hold, d: 2.6 }); }
      let len = fr[fr.length - 1].t + fr[fr.length - 1].d;
      const min = Math.max(4, (en.split(' ').length) * .38 + 1.6);
      if (len < min) { const add_ = min - len; fr[0].d += add_ / 2; for (let j = 1; j < fr.length; j++) fr[j].t += add_ / 2; fr[fr.length - 1].d += add_ / 2; len = min; }
      add(len, `<div class=cap><b>${i + 1}</b><div><p class=en>${en}</p><p class=arb>${ar}</p></div></div>`, { frames: fr });
    });
  } else {
    add(2.9, `<div class=big><h2 class=in data-w=.1>${a.hook[0]}</h2><h2 class="in hi" data-w=1.05>${a.hook[1]}</h2></div>`);
    const side = (k, body) => `<div class=side>${k}${body}</div>`;
    const brand = `<div class="brand"><img src="${icon}">${a.name}</div>`;
    // The app in use, played from the recording.
    const n = rec.length, live = rec.slice(0, Math.min(n, a.live || 9));
    const fr = timed(live, .55, .72, 1.1);
    const len = fr[fr.length - 1].t + fr[fr.length - 1].d;
    add(len, side(`<div class=in data-w=0>${brand}</div>`, `<h1 class=in data-w=.15>${a.head}</h1><p class="s in" data-w=.5>${a.sub}</p>`), { frames: fr, enter: 1 });
    for (const [s, cap] of a.shots.filter(s => !s[2]).slice(0, 4)) {
      const paper = s === '@paper';
      add(2.7, side(brand, `<h1 class=in data-w=.05>${cap}</h1>`), { frames: [{ n: num(paper ? `${id}-paper.png` : `${id}-${s}.png`), t: 0, d: 9 }], enter: 1, paper });
    }
    add(3.4, `<div class=end><img class=in data-w=0 src="${icon}"><h1 class=in data-w=.15>${a.name}</h1><p class="ar in" data-w=.4>${a.ar}</p><p class="s in" data-w=.65>${a.end}</p></div>`);
  }
  const ph = how ? { w: 520, x: 100, y: 268 } : tall ? { w: 760, x: 160, y: 560 } : { w: 540, x: 1230, y: 42 };
  const ratio = 720 / 390;
  const css = `
@font-face{font-family:A;src:url(${url(path.join(here, 'fonts/Archivo-latin.woff2'))});font-weight:400 900;font-stretch:100% 125%}
@font-face{font-family:R;src:url(${url(path.join(here, 'fonts/Alexandria-arabic.woff2'))});font-weight:400 800;unicode-range:U+0600-06FF,U+200C-200F}
*{box-sizing:border-box;margin:0}body{width:${W}px;height:${H}px;overflow:hidden;font-family:R,A,sans-serif;background:${a.bg};color:${ink};position:relative}
.block{position:absolute;background:${a.photo ? `url(${url(path.join(here, '../..', a.photo))}) center/cover` : a.deep};${how ? 'left:0;right:0;bottom:0;height:640px' : tall ? 'left:0;right:0;bottom:0;height:900px' : 'right:0;top:0;width:660px;height:100%'}}
.phone{position:absolute;left:${ph.x}px;top:${ph.y}px;width:${ph.w}px;height:${ph.w * ratio}px;border-radius:${ph.w * .06}px;overflow:hidden;background:#fff;box-shadow:0 20px 60px #0006}
.phone.paper{border-radius:8px}
.f{position:absolute;left:0;top:0;width:100%}
.ring{position:absolute;width:15%;aspect-ratio:1;border-radius:50%;background:${a.ink ? '#1d233044' : a.bg + '55'};border:${ph.w * .009}px solid ${a.ink ? '#1d2330' : a.bg};z-index:9}
.bar{position:absolute;left:0;bottom:0;height:8px;background:${a.accent}}
.cap{position:absolute;left:36px;right:36px;top:0;height:268px;display:flex;align-items:center;gap:24px}
.cap b{flex:none;width:76px;height:76px;border-radius:50%;background:${a.accent};color:${a.ink ? '#fff' : '#1b1b1b'};display:grid;place-items:center;font:800 42px A}
.cap div{flex:1}.en{font-size:33px;line-height:1.2;font-weight:700}.arb{font-size:29px;line-height:1.5;font-weight:500;direction:rtl;text-align:right;margin-top:12px}
.big{position:absolute;inset:0;padding:${tall ? '0 90px' : '0 180px'};display:flex;flex-direction:column;justify-content:center;gap:${tall ? 50 : 36}px}
h1,h2{font-weight:800;font-stretch:112%;letter-spacing:-.02em;line-height:1.05;text-wrap:balance}
${a.photo ? (tall ? '.big{justify-content:flex-start;padding-top:260px}' : '.big{padding:0 720px 0 120px}') : ''}
.big h2{font-size:${tall ? 104 : 118}px}.hi{color:${a.ink ? '#8a1c00' : a.accent}}
.side{position:absolute;${tall ? 'left:80px;right:80px;top:70px' : 'left:120px;width:1010px;top:0;height:100%;display:flex;flex-direction:column;justify-content:center'}}
.brand{display:flex;align-items:center;gap:22px;font-weight:700;font-size:${tall ? 40 : 40}px}.brand img{width:${tall ? 80 : 84}px;border-radius:22%;box-shadow:0 0 0 4px #ffffff2e}
.side h1{font-size:${tall ? 84 : 104}px;margin-top:${tall ? 36 : 56}px}.s{font-size:${tall ? 36 : 40}px;line-height:1.35;margin-top:26px;opacity:.92;max-width:34ch;text-wrap:pretty}
.end{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;padding:0 100px;background:${a.deep};z-index:20}
.end img{width:220px;border-radius:22%;box-shadow:0 0 0 8px #ffffff2e}.end h1{font-size:${tall ? 100 : 118}px;margin-top:50px}.ar{font-size:54px;font-weight:600;direction:rtl;margin-top:30px;color:${a.ink ? ink : a.accent}}
`;
  const page = await b.newPage({ viewport: { width: W, height: H } });
  const tmp = path.join(path.resolve(out), `.${mode}-${id}.html`);
  fs.writeFileSync(tmp, `<!doctype html><meta charset=utf-8><style>${css}</style><div class=block></div><div class=phone>${files.map(f => `<img class=f src="${url(path.join(raw, f))}">`).join('')}<div class=ring></div></div>${html}${how ? '<div class=bar></div>' : ''}`);
  await page.goto(url(tmp));
  await page.evaluate(() => Promise.all([document.fonts.ready, ...[...document.images].map(i => i.decode())]));
  await page.evaluate(setup, { scenes, total: T });
  if (still) {
    await page.evaluate(t => window.seek(t), still); await page.screenshot({ path: path.join(out, `${id}-${mode}-still.png`) });
  } else {
    const file = path.join(out, `${id}-${mode}.mp4`);
    const sound = how ? [] : ['-i', path.join(out, 'music.wav'), '-af', `afade=t=out:st=${(T - 2).toFixed(2)}:d=2`, '-c:a', 'aac', '-b:a', '128k'];
    const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', String(FPS), '-c:v', 'mjpeg', '-i', '-', ...sound, '-t', T.toFixed(3), '-c:v', 'libx264', '-preset', 'veryfast', '-threads', '2', '-crf', how ? '25' : '20', '-vf', 'scale=out_range=tv,format=yuv420p', '-movflags', '+faststart', file], { stdio: ['pipe', 'inherit', 'inherit'] });
    let last = '', buf, shot = 0;
    for (let i = 0; i < Math.round(T * FPS); i++) {
      const key = await page.evaluate(t => window.seek(t), i / FPS);
      if (key !== last) { buf = await page.screenshot({ type: 'jpeg', quality: 92 }); last = key; shot++; }
      if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r));
    }
    ff.stdin.end(); await new Promise(r => ff.on('close', r));
    console.log(id, mode, T.toFixed(1) + ' s', shot, 'pictures');
  }
  fs.rmSync(tmp); await page.close();
}
await b.close();
