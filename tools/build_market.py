"""Builds the DevSouq app marketplace under <out_dir>/market/.

Pages: the catalogue (search, categories, English/Arabic switch), one page per
app, a "List your app" page for developers and the developer terms.
Listings come from site/market/listings.json (written by tools/market_bot.py)
plus the SiteWorks apps from site/apps.json.

Usage: python build_market.py <out_dir> <contact_email> <repo e.g. owner/name>
"""
import html
import json
import os
import shutil
import sys
from urllib.parse import quote

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
out_root, email, repo = sys.argv[1], sys.argv[2], sys.argv[3]
mdir = os.path.join(root, 'site', 'market')
cfg = json.load(open(os.path.join(mdir, 'config.json'), encoding='utf-8'))
listings = json.load(open(os.path.join(mdir, 'listings.json'), encoding='utf-8'))
house = json.load(open(os.path.join(root, 'site', 'apps.json'), encoding='utf-8'))
out = os.path.join(out_root, 'market')
os.makedirs(os.path.join(out, 'app'), exist_ok=True)
os.makedirs(os.path.join(out, 'icons'), exist_ok=True)
if os.path.isdir(os.path.join(mdir, 'icons')):
    shutil.copytree(os.path.join(mdir, 'icons'), os.path.join(out, 'icons'), dirs_exist_ok=True)

E = html.escape
NAME, NAME_AR = cfg['name'], cfg['name_ar']
CATS = {c[0]: (c[1], c[2]) for c in cfg['categories']}
PCT = cfg['commission_percent']
NEW_ISSUE = f"https://github.com/{repo}/issues/new?template=list-app.yml"
REPORT = f"https://github.com/{repo}/issues/new?template=report-app.yml"
PRICE = {'free': ('Free', 'مجاني'), 'freemium': ('Free + upgrades', 'مجاني مع ترقيات'), 'paid': ('Paid', 'مدفوع')}
LINKS = [  # key, English label, Arabic label, primary?
    ('buy', 'Buy', 'اشترِ', True),
    ('web', 'Open web app', 'افتح التطبيق', True),
    ('play', 'Google Play', 'جوجل بلاي', False),
    ('appstore', 'App Store', 'آب ستور', False),
    ('windows', 'Microsoft Store', 'متجر مايكروسوفت', False),
]


# SiteWorks apps that are not construction tools.
CATEGORY = {'healthkitchen': 'health', 'hikaya': 'lifestyle', 'globeline': 'lifestyle', 'siteask': 'ai'}


def house_listing(a):
    model = a['model'].lower()
    price = 'paid' if model.startswith('paid') or 'subscription' in model else 'free'
    if 'free tier' in model or 'free:' in model:
        price = 'freemium'
    return {
        'id': 'siteworks-' + a['id'], 'name': a['name'], 'name_ar': a['ar'], 'developer': 'SiteWorks',
        'developer_url': '../../', 'category': CATEGORY.get(a['id'], 'construction'), 'price': price, 'price_text': a['model'], 'price_text_ar': a.get('model_ar'),
        'desc': a['en_desc'], 'desc_ar': a['ar_desc'], 'links': {'web': f"../../{a['id']}/"},
        'icon': f"../icons/{a['id']}.png", 'featured': False, 'house': True, 'about': a['id'],
    }


apps = [l for l in listings if not l.get('hidden')]
apps.sort(key=lambda l: l.get('added', ''), reverse=True)  # newest first
apps.sort(key=lambda l: not l.get('featured'))  # then featured on top (stable)
apps += [house_listing(a) for a in house]


def icon_src(a, prefix):
    return prefix + a['icon'] if a.get('icon') else ''


STYLE = """
:root{--ink:#14202e;--muted:#5b6676;--line:#dde2ea;--bg:#f5f6f8;--acc:#0b7a5c;--acc2:#e9f6f1}
*{box-sizing:border-box}
body{font-family:system-ui,-apple-system,Segoe UI,Roboto,Noto Sans,Noto Sans Arabic,sans-serif;margin:0;color:var(--ink);background:var(--bg);line-height:1.5}
a{color:var(--acc)}
.top{background:var(--ink);color:#fff}
.bar{max-width:1080px;margin:0 auto;padding:14px 16px;display:flex;align-items:center;gap:16px;flex-wrap:wrap}
.logo{font-weight:700;font-size:20px;color:#fff;text-decoration:none}
.bar nav{display:flex;gap:14px;margin-inline-start:auto;align-items:center;flex-wrap:wrap}
.bar nav a{color:#cfd6e0;text-decoration:none;font-size:14px}
.bar nav a:hover{color:#fff}
button.lang{background:none;border:1px solid #4b5a6d;color:#fff;border-radius:8px;padding:4px 10px;font:inherit;font-size:14px;cursor:pointer}
.hero{max-width:1080px;margin:0 auto;padding:28px 16px 34px}
.hero h1{margin:0 0 6px;font-size:30px;line-height:1.2}
.hero p{margin:0;color:#c3cbd6;max-width:640px}
main{max-width:1080px;margin:0 auto;padding:20px 16px 40px}
.tools{display:flex;gap:10px;flex-wrap:wrap;margin-bottom:14px}
.tools input,.tools select{font:inherit;padding:9px 12px;border:1px solid var(--line);border-radius:10px;background:#fff}
.tools input{flex:1;min-width:200px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:14px}
.card{background:#fff;border:1px solid var(--line);border-radius:14px;padding:16px;display:flex;gap:12px;text-decoration:none;color:inherit}
.card:hover{border-color:#b9c2cf}
.card img,.ph{width:52px;height:52px;border-radius:12px;flex:none;object-fit:cover}
.ph{background:var(--acc2);color:var(--acc);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:22px}
.card h3{margin:0;font-size:16px}
.card .dev{font-size:13px;color:var(--muted)}
.card .d{font-size:13px;color:#3b4554;margin-top:4px;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
.pill{display:inline-block;font-size:12px;border-radius:99px;padding:1px 9px;background:#eef1f5;color:#3b4554;margin-top:6px}
.pill.f{background:var(--acc2);color:var(--acc)}
.empty{color:var(--muted);padding:30px 0;text-align:center}
.panel{background:#fff;border:1px solid var(--line);border-radius:14px;padding:22px;margin-bottom:16px}
.panel h2{margin-top:0;font-size:20px}
.head{display:flex;gap:16px;align-items:center}
.head img,.head .ph{width:84px;height:84px;border-radius:18px;font-size:34px}
.head h1{margin:0;font-size:26px}
.btns{display:flex;gap:8px;flex-wrap:wrap;margin-top:16px}
a.btn{text-decoration:none;font-size:15px;padding:9px 16px;border-radius:10px;background:var(--acc);color:#fff;font-weight:600}
a.btn.alt{background:#fff;color:var(--ink);border:1px solid var(--line);font-weight:500}
.steps{counter-reset:s;list-style:none;padding:0}
.steps li{counter-increment:s;padding-inline-start:38px;position:relative;margin-bottom:12px}
.steps li:before{content:counter(s);position:absolute;inset-inline-start:0;top:0;width:26px;height:26px;border-radius:50%;background:var(--acc2);color:var(--acc);font-weight:700;display:flex;align-items:center;justify-content:center;font-size:14px}
video{width:100%;border-radius:10px;background:var(--ink);display:block;margin-bottom:14px}
.shots{display:flex;gap:10px;overflow-x:auto;padding-bottom:8px} .shots img{height:400px;width:auto;border-radius:10px}
.small{font-size:13px;color:var(--muted)}
footer{max-width:1080px;margin:0 auto;padding:10px 16px 30px;font-size:13px;color:var(--muted);display:flex;gap:16px;flex-wrap:wrap}
[lang-ar]{display:none}
html[dir=rtl] [lang-en]{display:none}
html[dir=rtl] [lang-ar]{display:revert}
"""

SCRIPT = """
(function(){var d=document.documentElement;function set(l){d.lang=l;d.dir=l=='ar'?'rtl':'ltr';try{localStorage.setItem('ds-lang',l)}catch(e){}
document.querySelectorAll('[data-ph-en]').forEach(function(i){i.placeholder=i.getAttribute('data-ph-'+l)})}
var s=null;try{s=localStorage.getItem('ds-lang')}catch(e){}
set(s||((navigator.language||'').slice(0,2)=='ar'?'ar':'en'));
document.querySelectorAll('button.lang').forEach(function(b){b.onclick=function(){set(d.dir=='rtl'?'en':'ar')}});
var q=document.getElementById('q'),c=document.getElementById('cat'),p=document.getElementById('price');
if(!q)return;var cards=[].slice.call(document.querySelectorAll('.card')),empty=document.getElementById('empty');
function f(){var t=q.value.trim().toLowerCase(),n=0;cards.forEach(function(e){var ok=(!t||e.getAttribute('data-s').indexOf(t)>=0)&&(!c.value||e.getAttribute('data-c')==c.value)&&(!p.value||e.getAttribute('data-p')==p.value);e.style.display=ok?'':'none';if(ok)n++});empty.style.display=n?'none':''}
q.oninput=c.onchange=p.onchange=f;var h=new URLSearchParams(location.search);if(h.get('q')){q.value=h.get('q');f()}})();
"""


def t(en, ar):
    """Text in both languages; CSS shows the one for the current direction."""
    return f'<span lang-en>{en}</span><span lang-ar>{ar}</span>'


def page(title, body, prefix, desc=''):
    return f"""<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{E(title)}</title><meta name="description" content="{E(desc or 'Discover apps from independent developers. Free to list, developers pay only when they sell.')}">
<meta property="og:title" content="{E(title)}"><meta property="og:description" content="{E(desc)}">
<style>{STYLE}</style></head><body>
<div class="top"><div class="bar"><a class="logo" href="{prefix}./">{E(NAME)}</a>
<nav><a href="{prefix}./">{t('Apps', 'التطبيقات')}</a><a href="{prefix}developers.html">{t('List your app', 'أضف تطبيقك')}</a>
<a href="{prefix}terms.html">{t('Terms', 'الشروط')}</a><button class="lang" type="button">{t('العربية', 'English')}</button></nav></div>
{body[0]}</div><main>{body[1]}</main>
<footer><span>© {E(NAME)}</span><a href="mailto:{E(email)}">{E(email)}</a><a href="{REPORT}">{t('Report an app', 'الإبلاغ عن تطبيق')}</a>
<a href="{prefix}terms.html">{t('Terms and privacy', 'الشروط والخصوصية')}</a></footer>
<script>{SCRIPT}</script></body></html>"""


def icon(a, prefix, cls=''):
    src = icon_src(a, prefix)
    if src:
        return f'<img src="{E(src)}" alt="" loading="lazy">'
    return f'<div class="ph">{E(a["name"][:1].upper())}</div>'


def pname(a):
    return t(E(a['name']), E(a.get('name_ar') or a['name']))


def price_label(a):
    en, ar = PRICE[a['price']]
    return t(en, ar)


# Catalogue
cards = []
for a in apps:
    cat_en, cat_ar = CATS.get(a['category'], CATS['other'])
    search = ' '.join([a['name'], a.get('name_ar', ''), a['developer'], a['desc'], a.get('desc_ar', ''), cat_en, cat_ar]).lower()
    href = f"app/{a['id']}.html"
    cards.append(f"""<a class="card" href="{href}" data-s="{E(search)}" data-c="{E(a['category'])}" data-p="{a['price']}">{icon(a, '')}
<div><h3>{pname(a)}</h3><div class="dev">{E(a['developer'])}</div>
<div class="d">{t(E(a['desc']), E(a.get('desc_ar') or a['desc']))}</div>
<span class="pill">{price_label(a)}</span> {'<span class="pill f">' + t('Featured', 'مميز') + '</span>' if a.get('featured') else ''}</div></a>""")
cat_opts = ''.join(f'<option value="{k}">{E(v[0])} · {E(v[1])}</option>' for k, v in CATS.items())
hero = f"""<div class="hero"><h1>{t('Apps from independent developers', 'تطبيقات من مطورين مستقلين')}</h1>
<p>{t('Web, Android, iPhone and Windows apps, each linked to its official store or the developer’s own checkout.',
      'تطبيقات ويب وأندرويد وآيفون وويندوز، كل منها مرتبط بمتجره الرسمي أو بصفحة الدفع الخاصة بالمطور.')}</p></div>"""
main = f"""<div class="tools"><input id="q" type="search" data-ph-en="Search apps" data-ph-ar="ابحث عن تطبيق" placeholder="Search apps">
<select id="cat"><option value="">All categories · كل الفئات</option>{cat_opts}</select>
<select id="price"><option value="">Any price · أي سعر</option><option value="free">Free · مجاني</option>
<option value="freemium">Free + upgrades · مجاني مع ترقيات</option><option value="paid">Paid · مدفوع</option></select></div>
<div class="grid">{''.join(cards)}</div><div id="empty" class="empty" style="display:none">{t('No apps match.', 'لا توجد تطبيقات مطابقة.')}</div>
<div class="panel" style="margin-top:24px"><h2>{t('Made an app?', 'صنعت تطبيقاً؟')}</h2>
<p>{t(f'List it free. You pay nothing upfront: we earn a {PCT}% commission only when someone buys through {NAME}.',
      f'أضفه مجاناً. لا تدفع شيئاً مقدماً: نحصل على عمولة {PCT}% فقط عندما يشتري أحد عبر {NAME_AR}.')}</p>
<div class="btns"><a class="btn" href="developers.html">{t('List your app', 'أضف تطبيقك')}</a></div></div>"""
open(os.path.join(out, 'index.html'), 'w', encoding='utf-8').write(
    page(f'{NAME} · apps from independent developers', (hero, main), ''))

# One page per app
for a in apps:
    cat_en, cat_ar = CATS.get(a['category'], CATS['other'])
    btns = []
    for key, en, ar, primary in LINKS:
        url = a['links'].get(key)
        if url:
            rel = '' if a.get('house') else ' rel="sponsored noopener"' if key == 'buy' else ' rel="noopener"'
            btns.append(f'<a class="btn{"" if primary else " alt"}" href="{E(url)}"{rel}>{t(en, ar)}</a>')
    dev = E(a['developer'])
    if a.get('developer_url'):
        dev = f'<a href="{E(a["developer_url"])}" rel="noopener">{dev}</a>'
    note = '' if a.get('house') else f"""<p class="small">{t(
        f'Links open the official store or the developer’s checkout. {NAME} does not host app files. Something wrong with this app? <a href="{REPORT}&amp;title={quote("Report: " + a["id"])}">Report it</a>.',
        f'الروابط تفتح المتجر الرسمي أو صفحة الدفع الخاصة بالمطور. لا يستضيف {NAME_AR} ملفات التطبيقات. هل هناك مشكلة؟ <a href="{REPORT}&amp;title={quote("Report: " + a["id"])}">أبلغنا</a>.')}</p>"""
    media = ''
    if a.get('about'):  # our own apps: pictures and videos published by build_site.py
        i, have = a['about'], lambda f: os.path.exists(os.path.join(out_root, 'media', f))
        poster = f' poster="../../media/{i}-banner.png"' if have(f'{i}-banner.png') else ''
        if have(f'{i}-promo.mp4'):
            media += f'<video controls playsinline preload="none"{poster} src="../../media/{i}-promo.mp4"></video>'
        pics = ''.join(f'<img src="../../media/{i}-{n}.png" alt="" loading="lazy">' for n in range(1, 9) if have(f'{i}-{n}.png'))
        media = f'<div class="panel">{media}<div class="shots">{pics}</div></div>' if media or pics else ''
        btns.append(f'<a class="btn alt" href="../../about/{i}.html">{t("How to use it", "طريقة الاستخدام")}</a>')
    body = f"""<div class="panel"><div class="head">{icon(a, '../')}<div><h1>{pname(a)}</h1>
<div class="dev">{dev}</div><span class="pill">{t(E(cat_en), E(cat_ar))}</span> <span class="pill">{price_label(a)}</span></div></div>
<div class="btns">{''.join(btns)}</div></div>{media}
<div class="panel"><h2>{t('About this app', 'عن التطبيق')}</h2><p style="white-space:pre-line">{t(E(a['desc']), E(a.get('desc_ar') or a['desc']))}</p>
{f'<p class="small">{t(E(a["price_text"]), E(a.get("price_text_ar") or a["price_text"]))}</p>' if a.get('price_text') else ''}{note}</div>
<p><a href="../">{t('← All apps', 'كل التطبيقات →')}</a></p>"""
    hero = '<div class="hero" style="padding:6px"></div>'
    html_ = page(f"{a['name']} · {NAME}", (hero, body), '../', a['desc'][:160])
    open(os.path.join(out, 'app', f"{a['id']}.html"), 'w', encoding='utf-8').write(html_)

# Developers page
featured = ''
if cfg.get('featured_buy_url'):
    featured = f"""<div class="panel"><h2>{t('Featured spot (optional)', 'مكان مميز (اختياري)')}</h2>
<p>{t('Once your app is listed and you like the results, you can buy a Featured spot at the top of the catalogue.',
      'بعد إدراج تطبيقك ورضاك عن النتائج، يمكنك شراء مكان مميز في أعلى القائمة.')}</p>
<div class="btns"><a class="btn alt" href="{E(cfg['featured_buy_url'])}">{t('Get Featured', 'اجعله مميزاً')}</a></div></div>"""
dev_hero = f"""<div class="hero"><h1>{t('List your app free', 'أضف تطبيقك مجاناً')}</h1>
<p>{t(f'No signup fee and no monthly fee. We earn {PCT}% only on sales we send you.',
      f'بلا رسوم تسجيل وبلا رسوم شهرية. نحصل على {PCT}% فقط من المبيعات التي نرسلها لك.')}</p></div>"""
dev_main = f"""<div class="panel"><h2>{t('How it works', 'كيف يعمل')}</h2><ol class="steps">
<li>{t('Fill in the listing form on GitHub: name, description, category and your links (Google Play, App Store, Microsoft Store, your web app, or your checkout page).',
       'املأ نموذج الإدراج على GitHub: الاسم والوصف والفئة وروابطك (جوجل بلاي، آب ستور، متجر مايكروسوفت، تطبيق الويب أو صفحة الدفع).')}</li>
<li>{t('Our robot checks the links within minutes. Apps on Google Play, the App Store or the Microsoft Store are published straight away because those stores already review apps for malware.',
       'يفحص الروبوت الروابط خلال دقائق. تُنشر التطبيقات الموجودة على جوجل بلاي أو آب ستور أو متجر مايكروسوفت فوراً لأن هذه المتاجر تفحصها مسبقاً.')}</li>
<li>{t(f'Selling your app yourself? Sell it through Lemon Squeezy, Gumroad or Payhip and turn on their affiliate programme at {PCT}% or more. We join it, and your Buy button carries our affiliate link. The platform pays our share automatically, so you never send us an invoice or a payment.',
       f'تبيع تطبيقك بنفسك؟ بِعه عبر Lemon Squeezy أو Gumroad أو Payhip وفعّل برنامج التسويق بالعمولة بنسبة {PCT}% أو أكثر. ننضم إليه ويحمل زر الشراء رابطنا. تدفع المنصة حصتنا تلقائياً، فلا فواتير ولا تحويلات بيننا.')}</li>
<li>{t('Free apps are listed free, with no commission.', 'التطبيقات المجانية تُدرج مجاناً وبلا عمولة.')}</li></ol>
<div class="btns"><a class="btn" href="{NEW_ISSUE}">{t('Open the listing form', 'افتح نموذج الإدراج')}</a></div>
<p class="small">{t(f'You need a free GitHub account. No GitHub? Email the same details to <a href="mailto:{E(email)}">{E(email)}</a>.',
                   f'تحتاج حساباً مجانياً على GitHub. لا تملك حساباً؟ أرسل التفاصيل نفسها إلى <a href="mailto:{E(email)}">{E(email)}</a>.')}</p></div>
<div class="panel"><h2>{t('What we list', 'ما نقبله')}</h2><ul>
<li>{t('Apps you own, with a working link.', 'تطبيقات تملكها وبرابط يعمل.')}</li>
<li>{t('No APK or EXE files hosted by us, and no direct download links from file hosts.', 'لا نستضيف ملفات APK أو EXE ولا روابط تحميل مباشرة من مواقع الملفات.')}</li>
<li>{t('No gambling, adult content, crypto schemes, hacking tools or copies of other people’s apps.', 'لا قمار ولا محتوى للبالغين ولا مخططات عملات رقمية ولا أدوات اختراق ولا نسخ لتطبيقات الآخرين.')}</li></ul></div>
{featured}"""
open(os.path.join(out, 'developers.html'), 'w', encoding='utf-8').write(page(f'List your app · {NAME}', (dev_hero, dev_main), ''))

# Terms and privacy
terms_main = f"""<div class="panel"><h2>{t('Developer terms', 'شروط المطورين')}</h2><ol>
<li>{t('Listing is free. There are no signup, listing or monthly fees.', 'الإدراج مجاني بلا رسوم تسجيل أو إدراج أو اشتراك.')}</li>
<li>{t(f'For apps sold through a checkout link on {NAME}, you agree to keep an affiliate programme of at least {PCT}% open to us for as long as the app is listed. The checkout platform pays the commission; we never handle your customers’ money.',
       f'للتطبيقات المباعة عبر رابط دفع في {NAME_AR}، توافق على إبقاء برنامج عمولة لا يقل عن {PCT}% مفتوحاً لنا طوال مدة الإدراج. منصة الدفع تدفع العمولة، ولا نتعامل مع أموال عملائك.')}</li>
<li>{t('You confirm you own the app and the rights to its name, icon and text, and that it contains no malware, hidden tracking or misleading claims.',
       'تؤكد أنك تملك التطبيق وحقوق اسمه وأيقونته ونصوصه، وأنه خالٍ من البرمجيات الضارة والتتبع الخفي والادعاءات المضللة.')}</li>
<li>{t('We may hide or remove any listing at any time, for example after a report or when its link stops working. Ask for removal by commenting on your listing issue.',
       'يحق لنا إخفاء أي إدراج أو حذفه في أي وقت، مثلاً بعد بلاغ أو عند توقف الرابط. اطلب الحذف بالتعليق على طلب الإدراج.')}</li>
<li>{t('Customer support, refunds and updates are your responsibility, through your store or checkout platform.',
       'الدعم الفني والاسترداد والتحديثات مسؤوليتك عبر متجرك أو منصة الدفع.')}</li></ol></div>
<div class="panel"><h2>{t('Privacy', 'الخصوصية')}</h2>
<p>{t(f'{NAME} has no accounts and sets no tracking cookies. Your language choice is saved in your browser only. When you open a store or checkout link, that site’s own privacy policy applies. Listing requests are public GitHub issues, so do not put private details in them.',
      f'لا يحتوي {NAME_AR} على حسابات ولا ملفات تتبع. يُحفظ اختيار اللغة في متصفحك فقط. عند فتح رابط متجر أو صفحة دفع تنطبق سياسة خصوصية ذلك الموقع. طلبات الإدراج عامة على GitHub فلا تضع فيها معلومات خاصة.')}</p>
<p class="small">{t('Some links are affiliate links: we may earn a commission when you buy, at no extra cost to you.',
                   'بعض الروابط روابط عمولة: قد نحصل على عمولة عند الشراء دون أي تكلفة إضافية عليك.')}</p></div>"""
open(os.path.join(out, 'terms.html'), 'w', encoding='utf-8').write(
    page(f'Terms and privacy · {NAME}', ('<div class="hero" style="padding:6px"></div>', terms_main), ''))
print(f'market: {len(apps)} apps written to {out}')
