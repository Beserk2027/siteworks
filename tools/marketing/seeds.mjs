// Example data for the store pictures. All people, companies and prices are
// made up. Everything is entered through the apps' own storage format, so the
// pictures show the real screens.
const day = (n, h = 10) => { const d = new Date(); d.setDate(d.getDate() - n); d.setHours(h, 0, 0, 0); return d; };
const iso = (n, h) => day(n, h).toISOString();
const ymd = d => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
const J = JSON.stringify;

// `skip` moves the site diary back a day, so that today is still to be filled in.
export const seeds = (img, skip = 0) => ({
  sitequote: {
    sq_company: J({ n: 'Al Bina Contracting', p: '+971 4 000 0000', e: 'info@albina.example', a: 'Al Quoz, Dubai, UAE', t: '100000000000003', c: 'AED', v: 5, tr: 'Payment: 40% advance, 60% on completion.', l: img.logo }),
    sq_docs: J([
      { id: 'a', k: 'quote', n: 'Q-2026-0012', dt: iso(0), c: 'Villa 21 owner', cp: '+971 50 000 0000', p: 'Villa 21 repainting and tiling', dp: 5, vp: 5, vd: 15, no: 'Materials and labour included. Work starts within 5 days of approval.',
        i: [{ d: 'Wall preparation and 2 coats of emulsion paint', u: 'm²', q: 320, r: 14 }, { d: 'Ceiling paint, 2 coats', u: 'm²', q: 110, r: 12 }, { d: 'Supply and fix porcelain floor tiles 60x60', u: 'm²', q: 85, r: 95 }, { d: 'Skirting, porcelain', u: 'm', q: 72, r: 22 }, { d: 'Doors and frames, enamel paint', u: 'no', q: 9, r: 140 }] },
      { id: 'b', k: 'quote', n: 'Q-2026-0011', dt: iso(2), c: 'Gulf Star Trading', cp: '', p: 'Office tiling, 2nd floor', dp: 0, vp: 5, vd: 15, no: '', i: [{ d: 'Supply and fix floor tiles', u: 'm²', q: 140, r: 88 }] },
      { id: 'c', k: 'quote', n: 'Q-2026-0010', dt: iso(5), c: 'Mr. Faisal', cp: '', p: 'AC maintenance, 6 units', dp: 0, vp: 5, vd: 15, no: '', i: [{ d: 'Split AC service', u: 'no', q: 6, r: 150 }] },
      { id: 'd', k: 'quote', n: 'Q-2026-0009', dt: iso(8), c: 'Palm Cafe', cp: '', p: 'Kitchen plumbing', dp: 0, vp: 5, vd: 15, no: '', i: [{ d: 'Pipework and fixtures', u: 'lot', q: 1, r: 7400 }] },
      { id: 'e', k: 'quote', n: 'Q-2026-0008', dt: iso(11), c: 'Marina Heights', cp: '', p: 'Lobby repainting', dp: 0, vp: 5, vd: 15, no: '', i: [{ d: 'Lobby walls', u: 'm²', q: 480, r: 16 }] },
      { id: 'f', k: 'invoice', n: 'INV-2026-0007', dt: iso(3), c: 'Marina Heights', cp: '', p: 'Lobby repainting', dp: 0, vp: 5, vd: 15, no: '', i: [{ d: 'Lobby walls', u: 'm²', q: 480, r: 16 }] },
    ]),
  },
  punchpro: {
    pp_projects: J([
      { id: 'p', n: 'Villa 21 handover', c: 'Private owner', pl: img.plan, d: [
        { id: '1', t: 'Water leak under kitchen sink', l: 'Kitchen, ground floor', tr: 3, p: 2, s: 'open', x: .27, y: .22, ph: [img.leak], n: 'Tighten the trap joint and test for 24 hours.', c: iso(1), d: iso(-3) },
        { id: '2', t: 'Cracked floor tile', l: 'Living room', tr: 1, p: 2, s: 'open', x: .5, y: .56, ph: [img.crack], n: '', c: iso(1), d: iso(-3) },
        { id: '3', t: 'Socket not working', l: 'Bedroom 2', tr: 2, p: 1, s: 'progress', x: .92, y: .72, ph: [], n: '', c: iso(2), d: null },
        { id: '4', t: 'Door hinge loose', l: 'Bedroom 1', tr: 5, p: 0, s: 'closed', x: .8, y: .52, ph: [], n: '', c: iso(4), d: null },
        { id: '5', t: 'Paint touch-up on wall', l: 'Hall', tr: 0, p: 0, s: 'closed', x: .61, y: .72, ph: [], n: '', c: iso(4), d: null },
        { id: '6', t: 'AC grille not fixed', l: 'Bedroom 1', tr: 4, p: 1, s: 'progress', x: .71, y: .2, ph: [], n: '', c: iso(3), d: null }] },
      { id: 'q', n: 'Marina Heights, floor 12', c: 'Gulf Star Real Estate', pl: null, d: ['open', 'open', 'open', 'closed', 'closed', 'closed', 'closed'].map((s, i) => ({ id: 'q' + i, t: 'Item ' + i, tr: 0, p: 1, s, c: iso(3) })) },
      { id: 'r', n: 'Office fit-out, Tower B', c: 'Gulf Star Trading', pl: null, d: ['open', 'closed', 'closed', 'closed'].map((s, i) => ({ id: 'r' + i, t: 'Item ' + i, tr: 0, p: 1, s, c: iso(3) })) },
    ]),
  },
  crewclock: (() => {
    const W = [['Ahmed Karim', 'Mason', 120], ['Ravi Kumar', 'Carpenter', 115], ['Joseph Mensah', 'Steel fixer', 115], ['Imran Ali', 'Labour', 80], ['Sunil Perera', 'Electrician', 130], ['Mohan Das', 'Plumber', 125], ['Bilal Hussain', 'Painter', 105], ['Samuel Osei', 'Labour', 80]];
    const e = [];
    const today = new Date();
    for (let d = 1; d <= today.getDate(); d++) {
      const dt = new Date(today.getFullYear(), today.getMonth(), d);
      if (dt.getDay() === 0) continue;
      W.forEach((_, i) => {
        let m = 'present', o = (d * 7 + i * 3) % 5 === 0 ? 2 : 0;
        if (d === today.getDate()) { m = ['present', 'present', 'present', 'absent', 'present', 'half', 'present', 'leave'][i]; o = [2, 0, 0, 0, 2, 0, 0, 0][i]; }
        else if ((d * 5 + i * 11) % 23 === 0) { m = 'absent'; o = 0; }
        e.push({ d: ymd(dt), w: 'w' + i, s: 'Tower B', m, o });
      });
    }
    return {
      cc_workers: J(W.map(([n, t, w], i) => ({ id: 'w' + i, n, b: 'ID-10' + i, t, w, p: '', a: true }))),
      cc_entries: J(e), cc_rules: J({ h: 8, o: 1.25, f: 7, fm: 1.5, c: 'AED' }), cc_sites: J([{ n: 'Tower B' }, { n: 'Villa 21' }]), cc_last_site: 'Tower B',
    };
  })(),
  sitebook: {
    sb_company: 'Al Bina Contracting',
    sb_sites: J([{ id: 's', n: 'Tower B', c: 'Gulf Star Real Estate', p: 42 }, { id: 't', n: 'Villa 21', c: 'Private owner', p: 78 }, { id: 'u', n: 'Warehouse 7', c: 'Palm Logistics', p: 15 }, { id: 'v', n: 'Marina Heights lobby', c: 'Marina Heights', p: 93 }]),
    sb_diary: J([
      ['Blockwork level 3, east side. Electrical conduits in slab level 4.', 'Lift delivery moved to Thursday.', '200 cement bags, 5 t rebar 12 mm', 'site', 42],
      ['Rebar fixing for level 4 slab. Formwork 70% done.', '', '3 t rebar 16 mm', 'pour', 40],
      ['Concrete pour, level 3 columns, 18 m³.', '', '18 m³ ready-mix C35', 'pour', 38],
      ['Plaster to internal walls, level 1.', 'Water supply off for 2 hours.', '', 'site', 36],
      ['Blockwork level 2 completed.', '', '', 'site', 34],
      ['Scaffolding raised to level 4.', '', '', 'site', 33],
    ].map(([wk, i, m, ph, p], n) => ({ id: 'e' + n, s: 's', d: iso(n + skip), w: 0, c: [8, 4, 3, 5, 2, 1, 0, 1], wk, i, m, v: '', ph: n === 0 ? [img.site, img.pour] : [img[ph]], p }))),
  },
  siteask: (() => {
    const c = (id, expert, title, u, a) => ({ id, expert, title, updated: Date.now(), messages: [{ role: 'user', text: u }, { role: 'assistant', text: a }] });
    return { siteask_chats: J([
      c('1', 'quote', 'Quote for painting a 3-bedroom apartment', 'Quote for painting a 3-bedroom apartment. Client supplies the paint.', '**Quotation: painting a 3-bedroom apartment**\n\n**Scope of work**\n• Fill cracks, sand and prime\n• 2 coats of emulsion on walls and ceilings\n• Protect floors and furniture, clean daily\n\n**Line items**\n1. Walls: 320 m² × AED 9 = AED 2,880\n2. Ceilings: 110 m² × AED 10 = AED 1,100\n3. Doors and frames: 9 × AED 60 = AED 540\n\nSubtotal: AED 4,520\nVAT 5%: AED 226\n**Total: AED 4,746**\n\n**Payment:** 40% advance, 60% on completion\n**Valid for:** 15 days'),
      c('2', 'message', 'Late payment reminder', 'Remind my client that invoice 1042 is 30 days late. Polite but firm.', '**WhatsApp message**\n\nGood morning [Client name], I hope you are well. Invoice **#1042** for AED [amount] was due 30 days ago and is still open.\n\nCould you please confirm the payment date today? I can send the invoice again if you need it.\n\nThank you.\n\n**If there is no reply in 7 days**\n\nDear [Client name], this is our second reminder for invoice #1042. Please settle it by [date] so we can keep your project on schedule.'),
      c('3', 'trade', 'Tiles from China to Dubai', 'I buy tiles FOB from China. What other costs until my Dubai warehouse?', 'With **FOB**, the seller pays until the goods are on the ship. You then pay:\n\n1. **Ocean freight** to Jebel Ali\n2. **Marine insurance**\n3. **Port and handling charges**\n4. **Customs duty**, usually 5% of the CIF value\n5. **VAT**, 5%\n6. **Customs clearing agent**\n7. **Truck** from the port to your warehouse\n\n**Landed cost** = goods + freight + insurance + duty + port, clearing and transport costs.\n\nCheck the HS code and duty with your clearing agent before you order.'),
    ]) };
  })(),
  globeline: {
    mj_langs: 'en',
    mj_updated: new Date().toISOString(),
    mj_social: J([{ p: 'x', u: 'example', n: 'Football club' }, { p: 'facebook', u: 'example', n: 'Neighbourhood group' }, { p: 'instagram', u: 'example', n: 'Travel photos' }, { p: 'tiktok', u: 'example', n: 'Street food' }, { p: 'youtube', u: 'example', n: 'Science channel', src: 'x' }, { p: 'snapchat', u: 'example', n: 'My city' }]),
  },
  pricewatch: {
    pw_prices: J([
      ...[13.9, 14.2, 14.0, 14.6, 14.4, 13.6].map((p, i) => ({ m: 'Cement 50 kg', s: ['Supplier A', 'Supplier B', 'Supplier C'][i % 3], p, u: 'bag', c: 'AED', d: iso(75 - i * 14) })),
      ...[2480, 2450, 2510, 2390, 2360].map((p, i) => ({ m: 'Rebar 12 mm', s: ['Steel yard 1', 'Steel yard 2'][i % 2], p, u: 't', c: 'AED', d: iso(70 - i * 15) })),
      ...[3.1, 3.0, 2.9].map((p, i) => ({ m: 'Blocks 20 cm', s: ['Block factory', 'Supplier B', 'Supplier C'][i], p, u: 'pc', c: 'AED', d: iso(50 - i * 20) })),
      ...[62, 58].map((p, i) => ({ m: 'Washed sand', s: ['Quarry 1', 'Quarry 2'][i], p, u: 'm³', c: 'AED', d: iso(40 - i * 25) })),
      ...[41, 38.5].map((p, i) => ({ m: 'Plywood 18 mm', s: ['Timber store', 'Supplier A'][i], p, u: 'sheet', c: 'AED', d: iso(30 - i * 20) })),
    ]),
  },
  tradedocs: {
    td_seller: J({ name: 'Al Bina Trading', address: 'Deira, Dubai, UAE', phone: '+971 4 000 0000', email: 'sales@albina.example' }),
    td_docs: J([
      { id: 'a', t: 'proforma', n: 'PI-2026-0007', d: iso(0), f: { buyer: 'Al Noor Building Materials', incoterm: 'CIF Shuwaikh', port_loading: 'Jebel Ali', port_discharge: 'Shuwaikh', origin: 'UAE', payment: '30% advance, 70% against documents', currency: 'USD' }, l: [{ d: 'Rebar 12 mm B500B', h: '7214', q: 50, u: 't', p: 610, n: 50000, g: 50200, k: 25 }, { d: 'Binding wire', h: '7217', q: 2, u: 't', p: 900, n: 2000, g: 2050, k: 80 }] },
      { id: 'b', t: 'packing', n: 'PL-2026-0004', d: iso(3), f: { buyer: 'Desert Tiles LLC', currency: 'USD' }, l: [{ d: 'Porcelain tiles', h: '6907', q: 1200, u: 'm²', p: 10.8, n: 26000, g: 26800, k: 24 }] },
      { id: 'c', t: 'commercial', n: 'CI-2026-0005', d: iso(4), f: { buyer: 'Desert Tiles LLC', currency: 'USD' }, l: [{ d: 'Porcelain tiles', h: '6907', q: 1200, u: 'm²', p: 10.8, n: 26000, g: 26800, k: 24 }] },
      { id: 'd', t: 'quotation', n: 'QT-2026-0011', d: iso(6), f: { buyer: 'Coral Bay Hardware', currency: 'USD' }, l: [{ d: 'PVC pipe 110 mm', h: '3917', q: 900, u: 'pcs', p: 7.4, n: 5400, g: 5600, k: 30 }] },
      { id: 'e', t: 'proforma', n: 'PI-2026-0006', d: iso(9), f: { buyer: 'Oasis Paints', currency: 'USD' }, l: [{ d: 'Emulsion paint 18 L', h: '3209', q: 400, u: 'pcs', p: 21, n: 9600, g: 10000, k: 10 }] },
    ]),
  },
  buildcalc: {}, converter: {}, sitesafe: { ss_site: 'Tower B', ss_presenter: 'Site engineer', ss_names: 'Ahmed Karim\nRavi Kumar\nJoseph Mensah\nImran Ali' }, toolpick: {}, hikaya: {}, 
    // This plan leaves out the two dishes whose photos need a credit line.
    healthkitchen: { welcome: 'yes', people: 2, conditions: JSON.stringify(['diabetes', 'bp']), plan: JSON.stringify({ '0_b': 'overnight_oats', '0_l': 'lentil_soup', '0_d': 'salmon_sweet_potato', '1_b': 'egg_white_omelette', '1_l': 'fattoush', '1_d': 'lemon_chicken_quinoa', '2_b': 'yogurt_bowl', '2_l': 'greek_chickpea_salad', '2_d': 'turkey_kofta' }) },
});
