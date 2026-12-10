#!/usr/bin/env bash
set -euo pipefail

MANIFEST="android/app/src/main/AndroidManifest.xml"
if [ ! -f "$MANIFEST" ]; then
  echo "AndroidManifest.xml belum ada, skip."
  exit 0
fi

if ! grep -q 'android.permission.INTERNET' "$MANIFEST"; then
  python3 - << PYEOF
import re
path = "android/app/src/main/AndroidManifest.xml"
with open(path) as f:
    content = f.read()
content = content.replace(
    "<application",
    '<uses-permission android:name="android.permission.INTERNET"/>\n    <application',
    1,
)
with open(path, "w") as f:
    f.write(content)
PYEOF
  echo "INTERNET permission ditambahkan."
else
  echo "INTERNET permission sudah ada."
fi

echo "--- Manifest head ---"
head -20 "$MANIFEST"
