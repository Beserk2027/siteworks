#!/usr/bin/env bash
# Builds signed release APKs (for Galaxy Store / direct download) and App
# Bundles for every app into dist/android. STORE=play makes the Google Play
# version (sells through Play, no Payhip) as a bundle in dist/play instead.
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
export PATH=/opt/fl/flutter/bin:$PATH ANDROID_HOME=${ANDROID_HOME:-/opt/android}
export SITEWORKS_KEY_PROPERTIES=${SITEWORKS_KEY_PROPERTIES:-/home/user/keys/key.properties}
mkdir -p "$root/dist/android" "$root/dist/play"
for app in ${APPS:-$(ls "$root/apps")}; do
  cd "$root/apps/$app"
  define=""; [ -n "${SITE_BASE:-}" ] && define="--dart-define=SITE_BASE=$SITE_BASE"
  if [ "${STORE:-}" = play ]; then
    if flutter build appbundle --release $define --dart-define=STORE=play >"/tmp/build-$app.log" 2>&1; then
      cp build/app/outputs/bundle/release/app-release.aab "$root/dist/play/$app.aab"
      echo "OK $app (Google Play)"
    else
      echo "FAIL $app (see /tmp/build-$app.log)"
    fi
    continue
  fi
  if flutter build apk --release $define --target-platform android-arm,android-arm64 >"/tmp/build-$app.log" 2>&1 \
     && flutter build appbundle --release $define >>"/tmp/build-$app.log" 2>&1; then
    cp build/app/outputs/flutter-apk/app-release.apk "$root/dist/android/$app.apk"
    cp build/app/outputs/bundle/release/app-release.aab "$root/dist/android/$app.aab"
    echo "OK $app"
  else
    echo "FAIL $app (see /tmp/build-$app.log)"
  fi
done
