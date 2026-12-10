#!/usr/bin/env bash
set -euo pipefail

if [ ! -d android ]; then
  echo "android/ belum ada, tidak ada yang dinormalisasi."
  exit 0
fi

TARGET_ID="com.asatest.asatest"
OLD_IDS=("com.example.exercise_app" "com.example.asatest" "com.example")

for f in android/app/build.gradle android/app/build.gradle.kts; do
  [ -f "$f" ] || continue
  for old in "${OLD_IDS[@]}"; do
    sed -i "s|${old}|${TARGET_ID}|g" "$f"
  done
done

if [ -f android/app/src/main/AndroidManifest.xml ]; then
  for old in "${OLD_IDS[@]}"; do
    sed -i "s|${old}|${TARGET_ID}|g" android/app/src/main/AndroidManifest.xml
  done
fi

KOTLIN_ROOT="android/app/src/main/kotlin"
if [ -d "$KOTLIN_ROOT/com/example" ]; then
  mkdir -p "$KOTLIN_ROOT/com/asatest/asatest"
  find "$KOTLIN_ROOT/com/example" -name "*.kt" -exec mv {} "$KOTLIN_ROOT/com/asatest/asatest/" \; 2>/dev/null || true
  rm -rf "$KOTLIN_ROOT/com/example"
fi

if [ -d "$KOTLIN_ROOT/com/asatest/asatest" ]; then
  find "$KOTLIN_ROOT/com/asatest/asatest" -name "*.kt" -exec sed -i "s|package com\.example\.exercise_app|package ${TARGET_ID}|g" {} \;
fi

echo "Android package dinormalisasi ke ${TARGET_ID}"
