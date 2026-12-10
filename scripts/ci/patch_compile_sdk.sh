#!/usr/bin/env bash
set -euo pipefail

TARGET_SDK=36

# flutter create 3.50 menulis compileSdkVersion = flutter.compileSdkVersion (34).
# Plugin transitif (flutter_plugin_android_lifecycle lewat file_picker) minta 36.
# Patch keras ke 36, idempotent, aman dijalankan berkali-kali.
for f in android/app/build.gradle android/app/build.gradle.kts; do
  [ -f "$f" ] || continue
  sed -i -E "s|compileSdkVersion[[:space:]]*=?[[:space:]]*flutter\.compileSdkVersion|compileSdkVersion = $TARGET_SDK|g" "$f"
  sed -i -E "s|compileSdk[[:space:]]*=[[:space:]]*flutter\.compileSdkVersion|compileSdk = $TARGET_SDK|g" "$f"
  sed -i -E "s|compileSdkVersion[[:space:]]+[0-9]+|compileSdkVersion $TARGET_SDK|g" "$f"
  sed -i -E "s|compileSdk[[:space:]]*=[[:space:]]*[0-9]+|compileSdk = $TARGET_SDK|g" "$f"
  echo "--- $f compileSdk line ---"
  grep -nE 'compileSdk' "$f" || true
done
