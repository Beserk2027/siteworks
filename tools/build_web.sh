#!/usr/bin/env bash
# Builds every app for the web under <base>/<app>/ and the site pages.
# Usage: tools/build_web.sh <base_path e.g. /siteworks/> <contact_email> <apk_base_url>
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
base="${1:-/}"; email="${2:-contact@example.com}"; apk="${3-}"
out="$root/dist/site"
rm -rf "$out" && mkdir -p "$out"
python3 "$root/tools/build_site.py" "$out" "$email" "$apk"
python3 "$root/tools/build_market.py" "$out" "$email" "${GITHUB_REPOSITORY:-Beserk2027/siteworks}"
for app in $(ls "$root/apps"); do
  (cd "$root/apps/$app" && flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --base-href "${base}${app}/" >/dev/null)
  cp -r "$root/apps/$app/build/web" "$out/$app"
  echo "web $app"
done
touch "$out/.nojekyll"
