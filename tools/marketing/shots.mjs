// Which screens to photograph, and how to reach them in the app. The entry
// with `how` is recorded tap by tap for the "how to use it" video; its steps
// follow packages/site_core/assets/howto.json.
const json = (r, o) => r.fulfill({ contentType: 'application/json', headers: { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*' }, body: JSON.stringify(o) });
const ago = h => new Date(Date.now() - h * 36e5).toISOString();

// Example content for the apps that read from the internet, so no real
// newspaper, creator or AI answer is shown in the pictures.
export const routes = {
  globeline: async (p, base) => {
    const src = [['w', 'World Desk', 'world'], ['g', 'Gulf Business Page', 'business'], ['t', 'Tech Notebook', 'tech'], ['s', 'Sports Corner', 'sports'], ['c', 'Science Room', 'science'], ['e', 'City Report', 'asia']];
    const sug = [['x', 'worlddesk', 'World Desk'], ['youtube', 'scienceroom', 'Science Room'], ['instagram', 'travelnotes', 'Travel Notebook'], ['facebook', 'sportscorner', 'Sports Corner']].map(([p, u, n]) => ({ p, u, n, lang: 'en' }));
    await p.route('**/config/feeds.json', r => json(r, { digest_url: `${base}/digest.json`, social_suggestions: sug, sources: src.map(([id, name, cat]) => ({ id, name, type: 'rss', url: `https://example.com/${id}`, lang: 'en', cat, on: true })) }));
    const it = (s, t, d, i, h) => ({ s, t, d, l: `https://example.com/${s}/${h}`, i: i && `${base}/art/news/${i}.jpg`, p: ago(h) });
    await p.route('**/digest.json', r => json(r, { updated: ago(0), items: [
      it('w', 'New container port opens with room for the largest ships', 'The terminal can handle twice as many containers as before.', 'port', .2),
      it('c', 'Rocket carries new weather satellite into orbit', 'The satellite will send a fresh picture every ten minutes.', 'space', .5),
      it('s', 'Late goal decides the final in front of a full stadium', 'The home side scored in the last minute of extra time.', 'stadium', .9),
      it('g', 'Solar park starts sending power to the grid', 'The first stage covers the needs of thousands of homes.', 'solar', 1.4),
      it('e', 'City adds night buses on its busiest routes', 'Buses will run every fifteen minutes until sunrise.', 'city', 2),
      it('g', 'New container port opens and shipping lines sign up', '', null, .6),
      it('e', 'Container port opens: what changes for the city roads', '', null, 1.1),
      it('t', 'Inside the new container port and its driverless cranes', '', null, 1.6),
      it('t', 'Weather satellite rocket reaches orbit after launch', '', null, 1.2),
      it('w', 'Solar park power reaches the grid ahead of plan', '', null, 2.4),
    ] }));
  },
  hikaya: async (p, base, jpg) => {
    const S = (id, title, title_ar, synopsis, genres, img, episodes, featured) => ({ id, title, title_ar, synopsis, synopsis_ar: '', creator: 'Sample Studio', genres, language: 'en', trailer: `sample_${img}`.padEnd(11, '_').slice(0, 11), free: [{ title: 'The Letter', youtube: 'sampleaaaa1' }, { title: 'The Secret', youtube: 'sampleaaaa2' }], episodes, price: '$4.99', buy_url: 'https://example.com', added: '2026-12-20', featured, tools: '' });
    const list = [
      S('1', 'The Last Heir', 'الوريث الأخير', 'A hotel cleaner finds out she is the lost heir to a shipping family, and her cruel boss is the cousin who stole it.', ['romance', 'revenge'], 'heir', 40, true),
      S('2', 'Signal from Europa', 'إشارة من أوروبا', 'Alone on an icy moon, an engineer hears a voice that knows her name.', ['scifi', 'mystery'], 'signal', 12),
      S('3', 'The Garden Gate', 'بوابة الحديقة', 'Every full moon, an old gate opens on a different year.', ['fantasy', 'romance'], 'garden', 24),
      S('4', 'Platform Nine at Night', 'الرصيف التاسع', 'The last train never appears on the timetable.', ['thriller', 'mystery'], 'station', 18),
    ];
    await p.route('**/config/dramas.json', r => json(r, { commission_pct: 20, submit_url: 'https://example.com', report_url: 'https://example.com', series: list }));
    await p.route('**/i.ytimg.com/**', r => { const id = r.request().url().split('/')[4].slice(7, 10); const k = ['heir', 'signal', 'garden', 'station'].find(x => x.startsWith(id)) || 'heir'; return r.fulfill({ contentType: 'image/jpeg', headers: { 'access-control-allow-origin': '*' }, body: jpg[`/art/posters/${k}.jpg`] }); });
  },
  siteask: async p => {
    const { seeds } = await import('./seeds.mjs');
    const answer = JSON.parse(seeds({}).siteask.siteask_chats)[0].messages[1].text;
    await p.route('**/v1/chat/completions', r => r.request().method() === 'OPTIONS' ? json(r, {}) : json(r, { choices: [{ message: { content: answer } }] }));
  },
};

export const shots = {
  sitequote: [
    { id: 'list' },
    { id: 'doc', do: async u => { await u.tap(/Q-2026-0012/); } },
    { id: 'total', do: async u => { await u.tap(/Q-2026-0012/); await u.scroll(3000); } },
    { id: 'currency', do: async u => { await u.tap(/Q-2026-0012/); await u.tap(/^Currency/); } },
    { id: 'pdf', noshot: true, do: async u => { await u.tap(/Q-2026-0012/); await u.pdf('sitequote.pdf', () => u.tap(/^PDF$/, { el: 1 })); } },
    { id: 'ar', lang: 'ar' },
    { id: 'how', how: true, do: async u => {
      await u.tap(/New quote/); await u.tap(/Client name/); await u.type('Villa 21 owner'); await u.next();
      await u.xy(354, 292); await u.tap(/^Add item/); await u.tap(/^Description/); await u.type('Supply and fix floor tiles'); await u.tap(/^Unit/); await u.type('m²'); await u.tap(/^Qty/); await u.type('85', true); await u.tap(/^Rate/); await u.type('95', true); await u.tap(/^Save$/); await u.next();
      await u.tap(/^Discount/); await u.type('5', true); await u.tap(/^VAT/); await u.type('5', true); await u.scroll(3000); await u.next();
      await u.tap(/^PDF$/, { el: 1 });
    } },
  ],
  punchpro: [
    { id: 'list' },
    { id: 'plan', do: async u => { await u.tap(/Villa 21/); } },
    { id: 'item', do: async u => { await u.tap(/Villa 21/); await u.tap(/Water leak/); } },
    { id: 'photo', do: async u => { await u.tap(/Villa 21/); await u.tap(/Water leak/); await u.scroll(3000); } },
    { id: 'pdf', noshot: true, do: async u => { await u.tap(/Villa 21/); await u.xy(362, 28); await u.pdf('punchpro.pdf', () => u.tap(/All items/)); } },
    { id: 'ar', lang: 'ar', do: async u => { await u.tap(/Villa 21/); } },
    { id: 'how', how: true, do: async u => {
      await u.tap(/Villa 21/); await u.next();
      await u.fab(); await u.tap(/What is wrong/); await u.type('Window glass scratched'); await u.tap(/Location/); await u.type('Bedroom 1'); await u.next();
      await u.tap(/^High$/); await u.scroll(3000); await u.xy(318, 505); await u.next();
      await u.xy(368, 28); await u.xy(362, 28);
    } },
  ],
  crewclock: [
    { id: 'today' },
    { id: 'workers', do: async u => { await u.tap(/^Workers/); } },
    { id: 'report', do: async u => { await u.tap(/^Reports/); } },
    { id: 'currency', do: async u => { await u.xy(222, 28); await u.tap(/^Currency/); } },
    { id: 'pdf', noshot: true, do: async u => { await u.tap(/^Reports/); await u.scroll(3000); await u.pdf('crewclock.pdf', () => u.tap(/^PDF$/, { el: 1 })); } },
    { id: 'ar', lang: 'ar' },
    { id: 'how', how: true, clear: ['cc_entries'], do: async u => {
      await u.tap(/Mark all present/); await u.next();
      await u.tap(/Imran Ali/); await u.xy(362, 490); await u.next();
      await u.tap(/^Workers/); await u.tap(/Add worker/, { el: 1 }); await u.p.waitForTimeout(500); await u.tap(/^Name/); await u.type('Yusuf Khan'); await u.tap(/^Trade/); await u.type('Mason'); await u.tap(/^Daily wage/); await u.type('120'); await u.next();
    } },
    { id: 'how2', how: true, append: true, step: 3, do: async u => { await u.tap(/^Reports/); await u.scroll(3000); } },
  ],
  sitebook: [
    { id: 'list' },
    { id: 'diary', do: async u => { await u.tap(/Tower B/); } },
    { id: 'entry', do: async u => { await u.tap(/Tower B/); await u.tap(/Blockwork level 3/); } },
    { id: 'photos', do: async u => { await u.tap(/Tower B/); await u.tap(/Blockwork level 3/); await u.scroll(3000); } },
    { id: 'pdf', noshot: true, do: async u => { await u.tap(/Tower B/); await u.xy(362, 28); await u.pdf('sitebook.pdf', () => u.tap(/7 days|week/i)); } },
    { id: 'ar', lang: 'ar', do: async u => { await u.tap(/Tower B/); } },
    { id: 'how', how: true, data: 'yesterday', do: async u => {
      await u.tap(/Tower B/); await u.tap(/^Today$/, { el: 1 }); await u.next();
      await u.tap(/^Cloudy$/); await u.xy(354, 262); await u.xy(354, 262); await u.next();
      await u.scroll(3000); await u.p.waitForTimeout(600);
      // The browser build only takes typing here after another box had the focus.
      await u.p.touchscreen.tap(195, 385); await u.p.waitForTimeout(700); await u.tap(/^Work done/); await u.type('Plaster to level 2 corridor.'); await u.next();
      await u.xy(28, 28); await u.xy(362, 28);
    } },
  ],
  siteask: [
    { id: 'home' },
    { id: 'quote', do: async u => { await u.tap(/^Chats/); await u.tap(/Quote for painting/); } },
    { id: 'message', do: async u => { await u.tap(/^Chats/); await u.tap(/Late payment/); } },
    { id: 'trade', do: async u => { await u.tap(/^Chats/); await u.tap(/Tiles from China/); } },
    { id: 'ar', lang: 'ar' },
    { id: 'how', how: true, do: async u => {
      await u.tap(/^Quotation writer/); await u.next();
      await u.tap(/^Ask in/); await u.type('Quote for painting a 3-bedroom apartment'); await u.xy(362, 690); await u.p.waitForTimeout(1200); await u.next();
      await u.next();
    } },
  ],
  globeline: [
    { id: 'feed' },
    { id: 'top', do: async u => { await u.tap(/^Top stories/); await u.tap(/container port/i); } },
    { id: 'social', do: async u => { await u.tap(/^Social/); } },
    { id: 'ar', lang: 'ar', data: { mj_langs: 'en' } },
    { id: 'how', how: true, do: async u => {
      await u.tap(/^World$/); await u.tap(/^All$/); await u.next();
      await u.tap(/^Top stories/); await u.tap(/container port/i); await u.next();
      await u.tap(/^Feed/); await u.xy(354, 160); await u.next();
      await u.tap(/^Social/); await u.next();
      await u.tap(/^Add an account/); await u.tap(/^Platform/); await u.tap(/Facebook$/); await u.tap(/^User name/); await u.type('citynewsdesk'); await u.tap(/^Label/); await u.type('City news page'); await u.next();
      await u.tap(/^Add$/);
    } },
  ],
  healthkitchen: [
    { id: 'recipe', do: async u => { await u.tap(/Search/); await u.type('salmon'); await u.tap(/^Baked salmon/); } },
    { id: 'list', do: async u => { await u.tap(/^Main meals/); } },
    { id: 'video', do: async u => { await u.tap(/Search/); await u.type('tabbouleh'); await u.tap(/^Tabbouleh/); } },
    { id: 'plan', do: async u => { await u.tap(/^Meal plan/); } },
    { id: 'shopping', do: async u => { await u.tap(/^Shopping/); } },
    { id: 'health', do: async u => { await u.tap(/^My health/); } },
    { id: 'ar', lang: 'ar', do: async u => { await u.tap(/^الأطباق الرئيسية/); } },
    { id: 'how', how: true, clear: ['conditions', 'plan'], do: async u => {
      await u.tap(/^My health/); await u.tap(/^Type 2 diabetes/); await u.tap(/^High blood pressure/); await u.next();
      await u.tap(/^Recipes/); await u.tap(/^Main meals/); await u.next();
      await u.tap(/^Baked salmon/); await u.next();
      await u.xy(28, 28); await u.tap(/^Meal plan/); await u.tap(/^Plan my week/); await u.next();
      await u.tap(/^Shopping/);
    } },
  ],
  buildcalc: [
    { id: 'home' },
    { id: 'slab', do: async u => { await u.tap(/^Concrete slab/); } },
    { id: 'tiles', do: async u => { await u.tap(/Search/); await u.type('tile'); await u.tap(/^(Floor|Wall|Tiles|Tiling).*\n/i); } },
    { id: 'list', do: async u => { await u.tap(/^Concrete slab/); await u.tap(/Add to list/); await u.xy(28, 28); await u.scroll(300); await u.tap(/^Block or brick/); await u.scroll(3000); await u.tap(/Add to list/); await u.xy(28, 28); await u.tap(/^My list/); await u.p.waitForTimeout(8500); } },
    { id: 'ar', lang: 'ar' },
    { id: 'how', how: true, do: async u => {
      await u.tap(/Search/); await u.type('slab'); await u.next();
      await u.tap(/^Concrete slab/); await u.tap(/^Length/); await u.type('12', true); await u.tap(/^Width/); await u.type('8', true); await u.next();
      await u.scroll(3000); await u.tap(/Add to list/); await u.p.waitForTimeout(300); await u.next();
      await u.xy(28, 28); await u.tap(/^My list/);
    } },
  ],
  converter: [
    { id: 'units', do: async u => { await u.tap(/^Value/); await u.type('250', true); } },
    { id: 'steel', do: async u => { await u.tap(/^Steel/); } },
    { id: 'cargo', do: async u => { await u.tap(/^Cargo/); } },
    { id: 'terms', do: async u => { await u.tap(/^Terms/); } },
    { id: 'ar', lang: 'ar' },
    { id: 'how', how: true, do: async u => {
      await u.tap(/^Value/); await u.type('250', true); await u.next();
      await u.tap(/^Steel/); await u.next();
      await u.tap(/^Cargo/); await u.tap(/^Carton length/); await u.type('50', true); await u.next();
      await u.tap(/^Terms/);
    } },
  ],
  sitesafe: [
    { id: 'talk' },
    { id: 'lists', do: async u => { await u.tap(/^Checklists/); } },
    { id: 'check', do: async u => { await u.tap(/^Checklists/); await u.tap(/^Scaffolding/); for (const y of [121, 205, 292]) await u.xy(60, y); await u.xy(130, 376); await u.xy(60, 483); } },
    { id: 'report', do: async u => { await u.tap(/^Incidents/); await u.tap(/New report/, { el: 1 }); await u.tap(/^What happened/); await u.type('A brick fell from level 2. Nobody was hurt.'); await u.tap(/^Where/); await u.type('East side, scaffold bay 3'); await u.tap(/^Immediate action/); await u.type('Area closed. Toe boards fitted.'); await u.tap(/^Reported by/); await u.type('Site engineer'); } },
    { id: 'pdf', noshot: true, do: async u => { await u.scroll(300); await u.pdf('sitesafe.pdf', () => u.tap(/Attendance sheet/)); } },
    { id: 'ar', lang: 'ar' },
    { id: 'how', how: true, do: async u => {
      await u.next();
      await u.scroll(300); await u.tap(/Attendance sheet/); await u.next();
      await u.tap(/^Checklists/); await u.tap(/^Scaffolding/); await u.xy(60, 130); await u.xy(130, 226); await u.next();
      await u.xy(28, 28); await u.tap(/^Incidents/); await u.tap(/New report/, { el: 1 });
    } },
  ],
  toolpick: [
    { id: 'home' },
    { id: 'guide', do: async u => { await u.tap(/^Drill driver/); await u.tap(/Every day on site/); } },
    { id: 'laser', do: async u => { await u.tap(/^Laser level/); } },
    { id: 'rent', do: async u => { await u.tap(/^Rent or buy/); await u.scroll(3000); } },
    { id: 'ar', lang: 'ar' },
    { id: 'how', how: true, do: async u => {
      await u.tap(/^Drill driver/); await u.next();
      await u.tap(/Every day on site/); await u.next();
      await u.scroll(3000); await u.next();
      await u.xy(28, 28); await u.tap(/^Rent or buy/); await u.tap(/^Days used/); await u.type('60', true); await u.scroll(3000);
    } },
  ],
  pricewatch: [
    { id: 'mine', do: async u => { await u.tap(/^My prices/); } },
    { id: 'open', do: async u => { await u.tap(/^My prices/); await u.tap(/Cement/); } },
    { id: 'add', do: async u => { await u.tap(/^My prices/); await u.tap(/Log a price/, { el: 1 }); await u.tap(/^Material/); await u.type('Rebar 12 mm'); await u.tap(/^Supplier$/); await u.type('Steel yard 2'); await u.tap(/^Price$/); await u.type('2340'); await u.tap(/^Unit/); await u.type('t'); } },
    { id: 'currency', do: async u => { await u.tap(/^Currency/); } },
    { id: 'ar', lang: 'ar', do: async u => { await u.tap(/^أسعاري/); } },
    { id: 'how', how: true, do: async u => {
      await u.tap(/^My prices/); await u.tap(/Log a price/, { el: 1 }); await u.tap(/^Material/); await u.type('Rebar 12 mm'); await u.tap(/^Supplier$/); await u.type('Steel yard 2'); await u.tap(/^Price$/); await u.type('2340'); await u.tap(/^Unit/); await u.type('t'); await u.next();
      await u.tap(/^Save$/); await u.next();
      await u.tap(/Rebar/);
    } },
  ],
  tradedocs: [
    { id: 'list' },
    { id: 'doc', do: async u => { await u.tap(/PI-2026-0007/); } },
    { id: 'hs', do: async u => { await u.tap(/^HS codes/); await u.tap(/Describe/); await u.type('tiles'); } },
    { id: 'landed', do: async u => { await u.tap(/^Landed cost/); await u.scroll(3000); } },
    { id: 'currency', do: async u => { await u.tap(/PI-2026-0007/); await u.tap(/^Currency/); } },
    { id: 'pdf', noshot: true, do: async u => { await u.tap(/PI-2026-0007/); await u.pdf('tradedocs.pdf', () => u.tap(/^PDF$/, { el: 1 })); } },
    { id: 'ar', lang: 'ar' },
    { id: 'how', how: true, do: async u => {
      await u.xy(320, 595); await u.tap(/^PROFORMA/); await u.next();
      await u.tap(/^Buyer/); await u.type('Al Noor Building Materials'); await u.tap(/^Port of loading/); await u.type('Jebel Ali');
      await u.tap(/^Add goods line$/, { el: 1 }); await u.tap(/^Description/); await u.type('Porcelain tiles 60x60'); await u.tap(/^Quantity/); await u.type('1200', true); await u.tap(/^Unit price/); await u.type('7', true); await u.tap(/^Save$/); await u.next();
      await u.xy(322, 28); await u.p.waitForTimeout(300); await u.next();
      await u.p.keyboard.press('Escape'); await u.p.waitForTimeout(500); await u.tap(/^PDF$/, { el: 1 });
    } },
  ],
  hikaya: [
    { id: 'home' },
    { id: 'series', do: async u => { await u.tap(/The Last Heir/); } },
    { id: 'create', do: async u => { await u.tap(/^Creators/); } },
    { id: 'ar', lang: 'ar' },
    { id: 'how', how: true, do: async u => {
      await u.tap(/^Romance$/); await u.next();
      await u.tap(/The Last Heir/); await u.next();
      await u.xy(366, 28); await u.next();
      await u.xy(28, 28); await u.tap(/^Creators/);
    } },
  ],
};
