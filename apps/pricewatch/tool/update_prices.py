"""Builds prices.json for MaterialPrice Watch from the World Bank's free
monthly commodity price data ("Pink Sheet"). Runs monthly in a free GitHub
Actions job; the app downloads the JSON from GitHub Pages.

Usage: python update_prices.py out/prices.json
"""
import io
import json
import re
import sys
import urllib.request

import openpyxl

PAGE = "https://www.worldbank.org/en/research/commodity-markets"
# Column header in the "Monthly Prices" sheet -> (id, English, Arabic, unit)
SERIES = {
    "Copper": ("copper", "Copper", "النحاس", "USD/t"),
    "Aluminum": ("aluminium", "Aluminium", "الألمنيوم", "USD/t"),
    "Iron ore, cfr spot": ("iron_ore", "Iron ore", "خام الحديد", "USD/dmt"),
    "Zinc": ("zinc", "Zinc", "الزنك", "USD/t"),
    "Nickel": ("nickel", "Nickel", "النيكل", "USD/t"),
    "Lead": ("lead", "Lead", "الرصاص", "USD/t"),
    "Sawnwood, Malaysian": ("sawnwood", "Sawn timber", "الخشب المنشور", "USD/m³"),
    "Crude oil, average": ("crude", "Crude oil", "النفط الخام", "USD/bbl"),
}


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": "pricewatch-updater"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()


def find_xlsx():
    html = fetch(PAGE).decode("utf-8", "ignore")
    m = re.search(r'https://[^"\']+CMO-Historical-Data-Monthly\.xlsx', html)
    if not m:
        raise SystemExit("Monthly data link not found on the World Bank page")
    return m.group(0)


def main(out):
    wb = openpyxl.load_workbook(io.BytesIO(fetch(find_xlsx())), read_only=True, data_only=True)
    ws = wb["Monthly Prices"]
    rows = list(ws.iter_rows(values_only=True))
    header_idx = next(i for i, r in enumerate(rows) if r and any(str(c).strip() == "Copper" for c in r if c))
    header = [str(c).strip() if c else "" for c in rows[header_idx]]
    cols = {name: header.index(name) for name in SERIES if name in header}
    series = {SERIES[n][0]: {"en": SERIES[n][1], "ar": SERIES[n][2], "unit": SERIES[n][3], "points": []} for n in cols}
    for r in rows[header_idx + 1:]:
        label = str(r[0] or "")
        m = re.match(r"(\d{4})M(\d{2})", label)
        if not m:
            continue
        month = f"{m.group(1)}-{m.group(2)}"
        for name, c in cols.items():
            v = r[c]
            if isinstance(v, (int, float)):
                series[SERIES[name][0]]["points"].append([month, round(float(v), 2)])
    for s in series.values():
        s["points"] = s["points"][-60:]  # last five years
    data = {"source": "World Bank Commodity Price Data (The Pink Sheet), CC BY 4.0", "series": series}
    with open(out, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False)
    print(f"wrote {out}: {', '.join(series)}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "prices.json")
