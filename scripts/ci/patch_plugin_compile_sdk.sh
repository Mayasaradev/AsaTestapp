#!/usr/bin/env bash
set -euo pipefail

TARGET_SDK=36
COUNT=0

patch_file() {
  local f="$1"
  [ -f "$f" ] || return 0
  grep -qE 'compileSdk' "$f" 2>/dev/null || return 0

  # Tangani semua bentuk: compileSdk = 34, compileSdkVersion 34,
  # compileSdk = flutter.compileSdkVersion, dan varian .kts
  sed -i -E "s|compileSdk[[:space:]]*=[[:space:]]*flutter\.compileSdkVersion|compileSdk = $TARGET_SDK|g" "$f"
  sed -i -E "s|compileSdkVersion[[:space:]]*=?[[:space:]]*flutter\.compileSdkVersion|compileSdkVersion = $TARGET_SDK|g" "$f"
  sed -i -E "s|compileSdk[[:space:]]*=[[:space:]]*[0-9]+|compileSdk = $TARGET_SDK|g" "$f"
  sed -i -E "s|compileSdkVersion[[:space:]]+[0-9]+|compileSdkVersion $TARGET_SDK|g" "$f"

  COUNT=$((COUNT + 1))
  echo "Patched: $f"
}

# 1. App module
patch_file "android/app/build.gradle.kts"
patch_file "android/app/build.gradle"

# 2. Semua plugin di pub-cache (termasuk file_picker dan
#    flutter_plugin_android_lifecycle)
PUB_CACHE="${PUB_CACHE:-$HOME/.pub-cache}"
if [ -d "$PUB_CACHE/hosted/pub.dev" ]; then
  while IFS= read -r f; do
    patch_file "$f"
  done < <(find "$PUB_CACHE/hosted/pub.dev" -type f \( -name "build.gradle" -o -name "build.gradle.kts" \) -path "*/android/*")
fi

echo "Total file dipatch: $COUNT"
