"""Builds the static website: landing page, privacy policy per app and the
remote config files. The Flutter web builds are copied in by build_web.sh.

Usage: python build_site.py <out_dir> <contact_email> <apk_base_url>
"""
import html
import json
import os
import shutil
import sys

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
out, email, apk_base = sys.argv[1], sys.argv[2], sys.argv[3].rstrip('/')
apps = json.load(open(os.path.join(root, 'site', 'apps.json'), encoding='utf-8'))
os.makedirs(os.path.join(out, 'privacy'), exist_ok=True)
os.makedirs(os.path.join(out, 'icons'), exist_ok=True)
shutil.copytree(os.path.join(root, 'site', 'config'), os.path.join(out, 'config'), dirs_exist_ok=True)
for a in apps:
    shutil.copy(os.path.join(root, 'store', 'icons', f"{a['id']}-icon-512.png"), os.path.join(out, 'icons', f"{a['id']}.png"))

# Pictures and videos made by tools/marketing. An app without some of them simply shows less.
STORE = os.path.join(root, 'store')
steps = json.load(open(os.path.join(root, 'packages', 'site_core', 'assets', 'howto.json'), encoding='utf-8'))
buy = {k.rsplit('_', 1)[0]: v.get('buy_url') for k, v in json.load(open(os.path.join(root, 'site', 'config', 'licences.json'), encoding='utf-8')).items() if isinstance(v, dict)}
media = {}


def publish(src, *dst):
    """Copies a store file into the site if it exists and returns its site path."""
    src = os.path.join(STORE, *src)
    if not os.path.exists(src):
        return None
    os.makedirs(os.path.join(out, *dst[:-1]), exist_ok=True)
    shutil.copy(src, os.path.join(out, *dst))
    return '/'.join(dst)


for a in apps:
    i = a['id']
    media[i] = {
        'banner': publish(('banners', f'{i}.png'), 'media', f'{i}-banner.png'),
        'promo': publish(('videos', f'{i}-promo.mp4'), 'media', f'{i}-promo.mp4'),
        'how': publish(('videos', f'{i}-how.mp4'), 'howto', f'{i}.mp4'),  # the apps play howto/<id>.mp4
        'shots': [p for n in range(1, 9) if (p := publish(('screenshots', f'{i}-{n}.png'), 'media', f'{i}-{n}.png'))],
    }

STYLE = """
body{font-family:system-ui,-apple-system,Segoe UI,Roboto,Noto Sans,Noto Sans Arabic,sans-serif;margin:0;color:#1d2330;background:#f6f7f9}
header{background:#1d2330;color:#fff;padding:40px 20px;text-align:center}
header h1{margin:0 0 8px;font-size:28px} header p{margin:0;opacity:.85} .wide{max-width:800px}
main{max-width:1000px;margin:0 auto;padding:24px 16px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(290px,1fr));gap:16px}
.card{background:#fff;border-radius:14px;padding:18px;box-shadow:0 1px 3px rgba(0,0,0,.08);display:flex;flex-direction:column}
.card img{width:56px;height:56px;border-radius:12px}
.card .top{display:block;margin:-18px -18px 14px} .card .top img{width:100%;height:auto;aspect-ratio:1024/500;border-radius:14px 14px 0 0;display:block}
video{width:100%;border-radius:14px;background:#1d2330;display:block}
.shots{display:flex;gap:12px;overflow-x:auto;padding:4px 0 14px;scroll-snap-type:x proximity} .shots img{height:440px;width:auto;border-radius:12px;scroll-snap-align:start;box-shadow:0 1px 4px rgba(0,0,0,.18)}
.how{display:grid;grid-template-columns:minmax(0,300px) minmax(0,1fr);gap:24px;align-items:start} .how ol{margin:0;padding-inline-start:22px} .how li{margin-bottom:14px} @media(max-width:640px){.how{grid-template-columns:1fr}}
h2.sec{font-size:22px;margin:32px 0 12px}
.card h2{font-size:18px;margin:10px 0 2px} .ar{direction:rtl;text-align:right;color:#444}
.tag{font-size:12px;background:#eef1f6;border-radius:99px;padding:2px 10px;align-self:flex-start;margin:6px 0}
.card p{font-size:14px;line-height:1.5;margin:6px 0}
.btns{margin-top:auto;display:flex;gap:8px;flex-wrap:wrap;padding-top:10px}
a.btn{text-decoration:none;font-size:14px;padding:8px 12px;border-radius:8px;background:#1d2330;color:#fff}
a.btn.alt{background:#fff;color:#1d2330;border:1px solid #c9ced8}
.card .top{position:relative} .play{position:absolute;inset:0;margin:auto;width:64px;height:64px;border-radius:50%;background:rgba(214,40,40,.94);box-shadow:0 2px 12px rgba(0,0,0,.35)} .play::after{content:"";position:absolute;left:25px;top:19px;border-left:22px solid #fff;border-top:13px solid transparent;border-bottom:13px solid transparent}
a.btn.watch{background:#d62828}
dialog{border:0;border-radius:16px;padding:14px;max-width:min(92vw,460px);box-sizing:border-box} dialog::backdrop{background:rgba(10,14,24,.7)} dialog video{max-height:74vh;width:auto;max-width:100%;margin:auto} dialog .bar{display:flex;justify-content:space-between;align-items:center;gap:12px;margin-bottom:10px;font-weight:600} dialog button{font:inherit;border:0;border-radius:8px;padding:8px 14px;background:#eef1f6;cursor:pointer}
footer{text-align:center;font-size:13px;color:#667;padding:24px}
article{background:#fff;border-radius:14px;padding:24px;line-height:1.6}
"""

def page(title, body, lang='en', head=''):
    return f"""<!DOCTYPE html><html lang="{lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)}</title>{head}<style>{STYLE}</style></head><body>{body}
<footer>Contact: <a href="mailto:{html.escape(email)}">{html.escape(email)}</a></footer></body></html>"""

cards = []
for a in apps:
    i = a['id']
    pic = media[i]['banner']
    how = media[i]['how']
    watch = f' data-video="{how}" data-name="{html.escape(a["name"])} · {html.escape(a["ar"])}"' if how else ''
    play = '<span class="play" aria-hidden="true"></span>' if how else ''
    top = f'<a class="top" href="about/{i}.html"{watch} aria-label="Watch how {html.escape(a["name"])} works"><img src="{pic}" alt="{html.escape(a["name"])}" loading="lazy">{play}</a>' if pic else f'<img src="icons/{i}.png" alt="">'
    cards.append(f"""<div class="card">{top}
<h2>{html.escape(a['name'])}</h2><div class="ar">{html.escape(a['ar'])}</div>
<span class="tag">{html.escape(a['model'])}</span>
<p>{html.escape(a['en_desc'])}</p><p class="ar">{html.escape(a['ar_desc'])}</p>
<div class="btns"><a class="btn" href="{i}/">Open app · افتح</a>
<a class="btn watch" href="about/{i}.html"{watch}>▶ Watch how it works · شاهد</a>
<a class="btn alt" href="about/{i}.html">Pictures and details · التفاصيل</a>
{f'<a class="btn alt" href="{apk_base}/{i}.apk">Android APK</a>' if apk_base else ''}
<a class="btn alt" href="privacy/{i}.html">Privacy</a></div></div>""")
open(os.path.join(out, 'index.html'), 'w', encoding='utf-8').write(page('SiteWorks apps', f"""
<header><h1>SiteWorks apps</h1><p>Practical tools for contracting and trading companies, and for everyday life · أدوات عملية لشركات المقاولات والتجارة وللحياة اليومية</p><p style="margin-top:14px"><a href="market/" style="color:#fff">DevSouq: apps from independent developers · ديف سوق: تطبيقات من مطورين مستقلين</a></p></header>
<main><div class="grid">{''.join(cards)}</div>
<p style="font-size:14px;color:#556;margin-top:24px">Open any app in your browser, then choose "Install" or "Add to Home screen" to use it like a phone app, even offline.
افتح أي تطبيق في المتصفح ثم اختر «تثبيت» أو «إضافة إلى الشاشة الرئيسية» لاستخدامه كتطبيق، حتى دون إنترنت.</p></main>
<dialog id="watch"><div class="bar"><span></span><button type="button">Close · إغلاق</button></div><video controls playsinline></video></dialog>
<script>
// The watch buttons play the video here; without this script they open the app's page.
const d = document.getElementById('watch'), v = d.querySelector('video');
document.querySelectorAll('[data-video]').forEach(a => a.addEventListener('click', e => {{
  if (e.ctrlKey || e.metaKey) return;
  e.preventDefault();
  d.querySelector('span').textContent = a.dataset.name;
  v.src = a.dataset.video; d.showModal(); v.play().catch(() => {{}});
}}));
d.addEventListener('close', () => {{ v.pause(); v.removeAttribute('src'); v.load(); }});
d.addEventListener('click', e => {{ if (e.target === d || e.target.tagName === 'BUTTON') d.close(); }});
</script>"""))

# One page per app: promo video, pictures, and how to use it (watch or read).
os.makedirs(os.path.join(out, 'about'), exist_ok=True)
for a in apps:
    i, m = a['id'], media[a['id']]
    E = html.escape
    en = ''.join(f'<li>{E(s[0])}</li>' for s in steps.get(i, []))
    ar = ''.join(f'<li>{E(s[1])}</li>' for s in steps.get(i, []))
    poster = f' poster="../{m["banner"]}"' if m['banner'] else ''
    how = f'<video controls playsinline preload="metadata" src="../{m["how"]}#t=0.5"></video>' if m['how'] else ''
    body = f"""<header><h1>{E(a['name'])}</h1><p>{E(a['ar'])}</p></header><main>
{f'<video controls playsinline preload="none"{poster} src="../{m["promo"]}"></video>' if m['promo'] else f'<img style="width:100%;border-radius:14px" src="../{m["banner"]}" alt="">' if m['banner'] else ''}
<p style="font-size:17px;line-height:1.6">{E(a['en_desc'])}</p><p class="ar" style="font-size:17px;line-height:1.7">{E(a['ar_desc'])}</p>
<div class="btns"><a class="btn" href="../{i}/">Open app · افتح التطبيق</a>
{f'<a class="btn alt" href="{E(buy[i])}">Buy the full version · النسخة الكاملة</a>' if buy.get(i) else ''}
{f'<a class="btn alt" href="{apk_base}/{i}.apk">Android APK</a>' if apk_base else ''}</div>
{'<h2 class="sec">Pictures · صور</h2><div class="shots">' + ''.join(f'<img src="../{p}" alt="{E(a["name"])} screen" loading="lazy">' for p in m['shots']) + '</div>' if m['shots'] else ''}
<h2 class="sec">How to use it · طريقة الاستخدام</h2><div class="how">{how}<div><ol>{en}</ol><ol class="ar">{ar}</ol></div></div>
<p style="margin-top:28px"><a href="../">All apps · كل التطبيقات</a></p></main>"""
    head = f'<meta name="description" content="{E(a["en_desc"])}"><meta property="og:title" content="{E(a["name"])}"><meta property="og:description" content="{E(a["en_desc"])}">'
    open(os.path.join(out, 'about', f'{i}.html'), 'w', encoding='utf-8').write(page(a['name'], body, head=head))

# One page that a "testers wanted" post can link to. It gives the three steps
# to join a Google Play closed test. Add an app to site/testing.json once its
# test is live, and take it out when the app is public.
test = json.load(open(os.path.join(root, 'site', 'testing.json'), encoding='utf-8'))
testing = [a for a in apps if a['id'] in test['apps']]
if testing:
    E = html.escape
    group = f"https://groups.google.com/g/{test['group']}"

    def test_steps(name, join, become, install):
        rows = ''.join(f"""<h3>{E(a[name])}</h3><div class="btns"><a class="btn" href="https://play.google.com/apps/testing/app.siteworks.{a['id']}">{become}</a>
<a class="btn alt" href="https://play.google.com/store/apps/details?id=app.siteworks.{a['id']}">{install}</a></div>""" for a in testing)
        return f'<div class="btns" style="margin-bottom:8px"><a class="btn" href="{group}">{join}</a></div>{rows}'

    en = test_steps('name', '1. Join the testers group', '2. Become a tester', '3. Install from Google Play')
    ar = test_steps('ar', '1. انضم إلى مجموعة المختبرين', '2. كن مختبراً', '3. ثبّت من Google Play')
    os.makedirs(os.path.join(out, 'test'), exist_ok=True)
    open(os.path.join(out, 'test', 'index.html'), 'w', encoding='utf-8').write(page('Test our Android apps', f"""
<header><h1>Test our Android apps</h1><p>ساعدنا في اختبار تطبيقاتنا على أندرويد</p></header><main class="wide">
<article><p>We need at least 12 people with Android phones before Google lets us publish. It is free and takes about two minutes. Use the same Google account for every step, the one on your phone.</p>
{en}
<ul><li>Stay in the test for <b>14 days in a row</b> and open the app a few times.</li>
<li>If a link says the app is not found, finish the earlier steps, wait an hour and try again.</li>
<li>Tell us what is wrong or missing: <a href="mailto:{E(email)}">{E(email)}</a>. That helps most.</li>
<li>The app shows ads. Please tap one only if it really interests you.</li></ul></article>
<article class="ar" style="margin-top:16px"><p>نحتاج إلى 12 شخصاً على الأقل لديهم هواتف أندرويد قبل أن تسمح لنا Google بالنشر. الاختبار مجاني ويستغرق نحو دقيقتين. استخدم حساب Google نفسه في كل الخطوات، وهو الحساب الموجود على هاتفك.</p>
{ar}
<ul><li>ابقَ في الاختبار <b>14 يوماً متتالياً</b> وافتح التطبيق عدة مرات.</li>
<li>إذا ظهر أن التطبيق غير موجود، فأكمل الخطوات السابقة وانتظر ساعة ثم حاول مجدداً.</li>
<li>أخبرنا بما لا يعمل أو ينقص: <a href="mailto:{E(email)}">{E(email)}</a>. هذا أكثر ما يساعدنا.</li>
<li>يعرض التطبيق إعلانات. اضغط على الإعلان فقط إذا كان يهمك فعلاً.</li></ul></article></main>"""))

NETWORK = {
    'buildcalc': [],
    'converter': ['daily currency rates from ExchangeRate-API (open.er-api.com); no personal data is sent'],
    'sitequote': ['licence key check with Payhip when you unlock the full version'],
    'punchpro': ['licence key check with Payhip when you unlock the full version'],
    'crewclock': ['licence key check with Payhip when you unlock the full version'],
    'sitesafe': [],
    'toolpick': ['a small settings file from this website with store links; opening a store link takes you to that store, which has its own privacy policy'],
    'pricewatch': ['the monthly price file and supplier list from this website', 'daily currency rates from ExchangeRate-API (open.er-api.com); no personal data is sent'],
    'tradedocs': ['a small file from this website with partner links; partner sites have their own privacy policies'],
    'sitebook': ['licence key check with Payhip for your subscription, about once a week'],
    'siteask': ['sending the messages you type to an AI service to get the answer (see "AI answers" below)', 'licence key check with Payhip if you buy Pro', 'a small settings file from this website with expert packs and partner suggestions'],
    'hikaya': ['the drama catalog file from this website', 'poster pictures from YouTube (i.ytimg.com), which receives your IP address like any website',
               'opening an episode, a store or a submission form takes you to YouTube, Gumroad, Payhip or GitHub, which have their own privacy policies'],
    'globeline': ['news headlines from this website and from the news sites, YouTube channels and social accounts you choose to follow; opening a story takes you to the publisher, which has its own privacy policy',
               'licence key check with Payhip when you buy Pro; the Google Play version sells Pro through Google Play instead'],
    'healthkitchen': ['recipe updates and partner links from this website; no personal or health data is sent', 'opening a cooking video takes you to YouTube, which has its own privacy policy', 'licence key check with Payhip when you unlock the full version'],
}
AI_NOTE = {
    'siteask': '<h3>AI answers</h3><p>When you send a message, the conversation of that chat (your messages, earlier answers and the selected expert\'s instructions) is sent to an AI service to write the answer. By default it goes through our relay on Cloudflare Workers to one of these services: Google Gemini API, Groq, Cerebras, OpenRouter or Cloudflare Workers AI. Our relay does not store your messages. Those services process them under their own terms; free AI services may keep messages and use them to improve their products, and staff may review them. <b>Do not type passwords, bank details, ID numbers or other sensitive personal information.</b> If you add your own key, messages go straight from your device to the service you chose, under your own account. Your chats are saved only on your device.</p><p>If you report an answer, that question and answer are sent to us so we can check them. They are kept for 90 days, without your name or address.</p>',
}
AUDIENCE = {'hikaya': 'Hikaya is meant for viewers aged 13 and over. Series marked 18+ are hidden unless you turn them on. It is not directed at children under 13.'}
CHILDREN = {'healthkitchen': 'The app is meant for adults. It is not directed at children.'}
HEALTH = ('<h3>Health information</h3><p>The health conditions you tick, your favourites, meal plan and shopping list are stored only on your device. '
          'They are never sent to us, to advertisers or to anyone else. The app gives general information, not medical advice.</p>')
for a in apps:
    i = a['id']
    # Every app can show ads to people who have not bought it.
    common = ['advertising (Google AdMob, Android app only)', 'a small file from this website with suggestions of our other apps and of partners; nothing about you is sent, and tapping one opens its website']
    net = ''.join(f'<li>{html.escape(n)}</li>' for n in common + NETWORK[i])
    body = f"""<header><h1>{html.escape(a['name'])} privacy policy</h1><p>Last updated: 26 December 2026</p></header><main><article>
<p>{html.escape(a['name'])} is made to keep your work on your own device. We do not run accounts or servers that store your data, and we do not sell data.</p>
<h3>What the app stores</h3><p>Everything you enter or save (for example projects, quotes, workers, photos, notes or your saved dramas) is saved only on your device or in your browser's storage. If you uninstall the app or clear browser data, it is deleted. Files you share (PDF or spreadsheet) go only where you send them.</p>
{'' if i == 'hikaya' else '<h3>Camera and photos</h3><p>If you add photos, the app uses the camera or gallery only when you tap the button, and keeps the photos on your device.</p>'}
<h3>Internet use</h3><p>The app connects to the internet only for:</p><ul>{net}</ul>
{AI_NOTE.get(i, '')}
<h3>Advertising</h3><p>The free Android app may show ads from Google AdMob. Google may use your device advertising ID to show and measure ads. You can reset or limit this in your phone settings. Where the law requires it, the app asks for your consent first, and you can change your answer in the app's settings. See <a href="https://policies.google.com/technologies/ads">how Google uses data in ads</a>. The web version shows no Google ads. Suggestions marked "Sponsored" are links to partners, and we may earn a fee if you use them. Buying the full version or removing ads turns all of this off.</p>
<h3>Children</h3><p>{html.escape(AUDIENCE.get(i, CHILDREN.get(i, 'The app is meant for adults working in construction and trade. It is not directed at children.')))}</p>
{HEALTH if i == 'healthkitchen' else ''}
<h3 id="contact">Contact</h3><p>Questions: <a href="mailto:{html.escape(email)}">{html.escape(email)}</a></p>
<hr><div class="ar"><h3>الخصوصية باختصار</h3><p>يحفظ التطبيق بياناتك على جهازك فقط، ولا نبيع أي بيانات. يتصل بالإنترنت فقط للأغراض المذكورة أعلاه.</p></div>
</article></main>"""
    open(os.path.join(out, 'privacy', f'{i}.html'), 'w', encoding='utf-8').write(page(f"{a['name']} privacy policy", body))

# Hikaya creator terms, linked from the app and the submission form.
pct = json.load(open(os.path.join(root, 'site', 'config', 'dramas.json'), encoding='utf-8')).get('commission_pct', 20)
terms = f"""<header><h1>Hikaya creator terms</h1><p>شروط المبدعين في حكاية</p></header><main><article>
<h3>How it works</h3><p>Hikaya lists AI-made short dramas for free. You keep your videos on YouTube and sell the full series from your own Gumroad or Payhip store. The "Unlock" button in Hikaya opens your store through our affiliate link, so the store records which sales came from Hikaya.</p>
<h3>Our share</h3><p>Hikaya's share is <b>{pct}%</b> of each sale made through a Hikaya affiliate link, during the store's tracking window (usually 30 days). Sales you make anywhere else are all yours. There are no listing fees and nothing to pay upfront. On Gumroad, the store splits each sale and pays our share automatically. On Payhip, the store's monthly affiliate report shows the amount, which you pay to us by PayPal within 15 days of that report. If a share is not paid, the series is removed.</p>
<h3>Changes to the share</h3><p>We may change the share for new sales with 30 days' notice on this page. Your own store's affiliate setting decides what is actually paid.</p>
<h3>Your content</h3><p>You keep all rights in your series. You confirm that you own or have licensed everything in it, including the story, images, characters, voices, music and likenesses, and that you followed the terms of the AI tools you used. You may not show a real person without their consent, impersonate anyone, or publish hateful, violent, illegal or sexual content involving minors. Adult themes must be marked 18+.</p>
<h3>Reports and takedowns</h3><p>Anyone can report a series from the app. Reports about copyright, a real person, or illegal content hide the series straight away while we review it. Rights holders can also email us with a link to the original work. Repeated or serious breaches remove all of your series.</p>
<h3>Taking your series down</h3><p>Close your submission issue at any time and the series leaves Hikaya within about 15 minutes.</p>
<h3>No guarantee</h3><p>Hikaya is a free showcase. We do not promise any number of views or sales, and we are not the seller of your series. Buyers' purchases, refunds and delivery are between them, you and your store.</p>
<hr><div class="ar"><h3>بالعربية باختصار</h3><p>النشر في حكاية مجاني. تحتفظ بفيديوهاتك على يوتيوب وتبيع المسلسل كاملاً من متجرك على Gumroad أو Payhip. حصتنا {pct}% فقط من المبيعات التي تأتي عبر رابط حكاية، وكل مبيعاتك الأخرى لك. يجب أن تملك حقوق كل ما في مسلسلك، ولا يُسمح بإظهار أشخاص حقيقيين دون موافقتهم أو بأي محتوى ضار. البلاغات عن الحقوق أو المحتوى غير القانوني تخفي المسلسل فوراً حتى المراجعة.</p></div>
</article></main>"""
open(os.path.join(out, 'creators.html'), 'w', encoding='utf-8').write(page('Hikaya creator terms', terms))
print(f'site written to {out}')
