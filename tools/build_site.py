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

STYLE = """
body{font-family:system-ui,-apple-system,Segoe UI,Roboto,Noto Sans,Noto Sans Arabic,sans-serif;margin:0;color:#1d2330;background:#f6f7f9}
header{background:#1d2330;color:#fff;padding:40px 20px;text-align:center}
header h1{margin:0 0 8px;font-size:28px} header p{margin:0;opacity:.85} .wide{max-width:800px}
main{max-width:1000px;margin:0 auto;padding:24px 16px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(290px,1fr));gap:16px}
.card{background:#fff;border-radius:14px;padding:18px;box-shadow:0 1px 3px rgba(0,0,0,.08);display:flex;flex-direction:column}
.card img{width:56px;height:56px;border-radius:12px}
.card h2{font-size:18px;margin:10px 0 2px} .ar{direction:rtl;text-align:right;color:#444}
.tag{font-size:12px;background:#eef1f6;border-radius:99px;padding:2px 10px;align-self:flex-start;margin:6px 0}
.card p{font-size:14px;line-height:1.5;margin:6px 0}
.btns{margin-top:auto;display:flex;gap:8px;flex-wrap:wrap;padding-top:10px}
a.btn{text-decoration:none;font-size:14px;padding:8px 12px;border-radius:8px;background:#1d2330;color:#fff}
a.btn.alt{background:#fff;color:#1d2330;border:1px solid #c9ced8}
footer{text-align:center;font-size:13px;color:#667;padding:24px}
article{background:#fff;border-radius:14px;padding:24px;line-height:1.6}
"""

def page(title, body, lang='en'):
    return f"""<!DOCTYPE html><html lang="{lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)}</title><style>{STYLE}</style></head><body>{body}
<footer>Contact: <a href="mailto:{html.escape(email)}">{html.escape(email)}</a></footer></body></html>"""

cards = []
for a in apps:
    i = a['id']
    cards.append(f"""<div class="card"><img src="icons/{i}.png" alt="">
<h2>{html.escape(a['name'])}</h2><div class="ar">{html.escape(a['ar'])}</div>
<span class="tag">{html.escape(a['model'])}</span>
<p>{html.escape(a['en_desc'])}</p><p class="ar">{html.escape(a['ar_desc'])}</p>
<div class="btns"><a class="btn" href="{i}/">Open app · افتح</a>
{f'<a class="btn alt" href="{apk_base}/{i}.apk">Android APK</a>' if apk_base else ''}
<a class="btn alt" href="privacy/{i}.html">Privacy</a></div></div>""")
open(os.path.join(out, 'index.html'), 'w', encoding='utf-8').write(page('SiteWorks apps', f"""
<header><h1>SiteWorks apps</h1><p>Practical tools for contracting and trading companies, and for everyday life · أدوات عملية لشركات المقاولات والتجارة وللحياة اليومية</p><p style="margin-top:14px"><a href="market/" style="color:#fff">DevSouq: apps from independent developers · ديف سوق: تطبيقات من مطورين مستقلين</a></p></header>
<main><div class="grid">{''.join(cards)}</div>
<p style="font-size:14px;color:#556;margin-top:24px">Open any app in your browser, then choose "Install" or "Add to Home screen" to use it like a phone app, even offline.
افتح أي تطبيق في المتصفح ثم اختر «تثبيت» أو «إضافة إلى الشاشة الرئيسية» لاستخدامه كتطبيق، حتى دون إنترنت.</p></main>"""))

NETWORK = {
    'buildcalc': ['advertising (Google AdMob, Android app only)'],
    'converter': ['advertising (Google AdMob, Android app only)', 'daily currency rates from ExchangeRate-API (open.er-api.com); no personal data is sent'],
    'sitequote': ['licence key check with Payhip when you unlock the full version'],
    'punchpro': ['licence key check with Payhip when you unlock the full version'],
    'crewclock': ['licence key check with Payhip when you unlock the full version'],
    'sitesafe': ['advertising (Google AdMob, Android app only)'],
    'toolpick': ['a small settings file from this website with store links; opening a store link takes you to that store, which has its own privacy policy'],
    'pricewatch': ['the monthly price file and supplier list from this website'],
    'tradedocs': ['a small file from this website with partner links; partner sites have their own privacy policies'],
    'sitebook': ['licence key check with Payhip for your subscription, about once a week'],
    'siteask': ['sending the messages you type to an AI service to get the answer (see "AI answers" below)', 'advertising (Google AdMob, Android app only)', 'licence key check with Payhip if you buy Pro', 'a small settings file from this website with expert packs and partner suggestions'],
    'hikaya': ['the drama catalog file from this website', 'poster pictures from YouTube (i.ytimg.com), which receives your IP address like any website',
               'opening an episode, a store or a submission form takes you to YouTube, Gumroad, Payhip or GitHub, which have their own privacy policies'],
    'globeline': ['advertising (Google AdMob, Android app only)',
               'news headlines from this website and from the news sites, YouTube channels and social accounts you choose to follow; opening a story takes you to the publisher, which has its own privacy policy',
               'licence key check with Payhip when you buy Pro'],
    'healthkitchen': ['advertising (Google AdMob, Android app only)', 'recipe updates and partner links from this website; no personal or health data is sent', 'licence key check with Payhip when you unlock the full version'],
}
AI_NOTE = {
    'siteask': '<h3>AI answers</h3><p>When you send a message, the conversation of that chat (your messages, earlier answers and the selected expert\'s instructions) is sent to an AI service to write the answer. By default it goes through our relay on Cloudflare Workers to one of these services: Google Gemini API, Groq, Cerebras, OpenRouter or Cloudflare Workers AI. Our relay does not store your messages. Those services process them under their own terms; free AI services may keep messages and use them to improve their products, and staff may review them. <b>Do not type passwords, bank details, ID numbers or other sensitive personal information.</b> If you add your own key, messages go straight from your device to the service you chose, under your own account. Your chats are saved only on your device.</p>',
}
AUDIENCE = {'hikaya': 'Hikaya is meant for viewers aged 13 and over. Series marked 18+ are hidden unless you turn them on. It is not directed at children under 13.'}
CHILDREN = {'healthkitchen': 'The app is meant for adults. It is not directed at children.'}
HEALTH = ('<h3>Health information</h3><p>The health conditions you tick, your favourites, meal plan and shopping list are stored only on your device. '
          'They are never sent to us, to advertisers or to anyone else. The app gives general information, not medical advice.</p>')
for a in apps:
    i = a['id']
    net = ''.join(f'<li>{html.escape(n)}</li>' for n in NETWORK[i])
    ads = 'advertising' in ' '.join(NETWORK[i])
    body = f"""<header><h1>{html.escape(a['name'])} privacy policy</h1><p>Last updated: 19 December 2026</p></header><main><article>
<p>{html.escape(a['name'])} is made to keep your work on your own device. We do not run accounts or servers that store your data, and we do not sell data.</p>
<h3>What the app stores</h3><p>Everything you enter or save (for example projects, quotes, workers, photos, notes or your saved dramas) is saved only on your device or in your browser's storage. If you uninstall the app or clear browser data, it is deleted. Files you share (PDF or spreadsheet) go only where you send them.</p>
{'' if i == 'hikaya' else '<h3>Camera and photos</h3><p>If you add photos, the app uses the camera or gallery only when you tap the button, and keeps the photos on your device.</p>'}
<h3>Internet use</h3><p>The app connects to the internet only for:</p><ul>{net}</ul>
{AI_NOTE.get(i, '')}
{'<h3>Advertising</h3><p>The free Android app shows ads from Google AdMob. Google may use your device advertising ID to show and measure ads. You can reset or limit this in your phone settings. See <a href="https://policies.google.com/technologies/ads">how Google uses data in ads</a>. The web version shows no ads.</p>' if ads else ''}
<h3>Children</h3><p>{html.escape(AUDIENCE.get(i, CHILDREN.get(i, 'The app is meant for adults working in construction and trade. It is not directed at children.')))}</p>
{HEALTH if i == 'healthkitchen' else ''}
<h3>Contact</h3><p>Questions: <a href="mailto:{html.escape(email)}">{html.escape(email)}</a></p>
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
