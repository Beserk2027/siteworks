"""Checks YouTube video candidates with YouTube's public oEmbed endpoint and
writes tool/video_check.json: title, channel and whether each one can be played."""
import json, os, time, urllib.parse, urllib.request, urllib.error
here = os.path.dirname(os.path.abspath(__file__))
cands = json.load(open(os.path.join(here, 'video_candidates.json')))
out = {}
for rid, ids in cands.items():
    out[rid] = []
    for vid in ids:
        url = 'https://www.youtube.com/oembed?format=json&url=' + urllib.parse.quote(f'https://www.youtube.com/watch?v={vid}')
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'HealthKitchenVideoCheck/1.0'}), timeout=20) as r:
                j = json.load(r)
            out[rid].append(dict(id=vid, ok=True, title=j.get('title'), channel=j.get('author_name'), w=j.get('width'), h=j.get('height')))
        except urllib.error.HTTPError as e:
            out[rid].append(dict(id=vid, ok=False, status=e.code))
        except Exception as e:  # noqa: BLE001
            out[rid].append(dict(id=vid, ok=False, error=str(e)))
        time.sleep(0.3)
    print(rid, [(v['id'], v.get('title', v.get('status'))) for v in out[rid]])
json.dump(out, open(os.path.join(here, 'video_check.json'), 'w'), indent=1, ensure_ascii=False)
