#!/usr/bin/env bash
set -euo pipefail

# Script ini hanya melaporkan versi Gradle/AGP/Kotlin yang dipakai.
# Tidak mengubah apa pun, karena Flutter 3.50.2 sudah punya default
# yang compatible. Kalau kita paksa turun, `flutter-gradle-plugin`
# akan menolak dengan error "Gradle X lower than minimum Y".
#
# Nama file dipertahankan supaya workflow tidak perlu diubah total,
# tapi fungsinya berubah dari "bump" ke "report".

echo "=== Versi Android toolchain (dari flutter create) ==="

if [ -f android/gradle/wrapper/gradle-wrapper.properties ]; then
  echo "--- gradle-wrapper.properties ---"
  cat android/gradle/wrapper/gradle-wrapper.properties
fi

if [ -f android/settings.gradle ]; then
  echo "--- settings.gradle (plugin versions) ---"
  grep -E 'com\.android\.application|org\.jetbrains\.kotlin' android/settings.gradle || true
fi

if [ -f android/settings.gradle.kts ]; then
  echo "--- settings.gradle.kts (plugin versions) ---"
  grep -E 'com\.android\.application|org\.jetbrains\.kotlin' android/settings.gradle.kts || true
fi

if [ -f android/app/build.gradle.kts ]; then
  echo "--- compileSdk / minSdk / targetSdk ---"
  grep -E 'compileSdk|minSdk|targetSdk' android/app/build.gradle.kts || true
fi

if [ -f android/app/build.gradle ]; then
  echo "--- compileSdk / minSdk / targetSdk ---"
  grep -E 'compileSdk|minSdk|targetSdk' android/app/build.gradle || true
fi

echo "=== Selesai ==="
