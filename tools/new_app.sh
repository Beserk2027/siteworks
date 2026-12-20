#!/usr/bin/env bash
# Creates a new app in apps/<name> wired to the shared core.
set -euo pipefail
name="$1"
root="$(cd "$(dirname "$0")/.." && pwd)"
export PATH=/opt/fl/flutter/bin:$PATH
cd "$root/apps"
[ -d "$name" ] || flutter create --org app.siteworks --platforms android,web --project-name "$name" "$name" >/dev/null 2>&1
cd "$name"
python3 - "$PWD/pubspec.yaml" <<'PY'
import sys
p=sys.argv[1]; s=open(p).read()
if 'site_core' not in s:
    s=s.replace("dependencies:\n  flutter:\n    sdk: flutter\n","dependencies:\n  flutter:\n    sdk: flutter\n  site_core:\n    path: ../../packages/site_core\n  intl: any\n  pdf: any\n  http: any\n",1)
open(p,'w').write(s)
PY
rm -f test/widget_test.dart
flutter pub get >/dev/null 2>&1
echo "created $name"
