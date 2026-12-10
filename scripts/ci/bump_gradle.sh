#!/usr/bin/env bash
set -euo pipefail

AGP_VERSION="8.7.2"
KOTLIN_VERSION="2.0.20"
GRADLE_VERSION="8.9"

if [ -f android/settings.gradle ]; then
  sed -i -E "s|(id \"com\.android\.application\" version )\"[^\"]*\"|\1\"${AGP_VERSION}\"|" android/settings.gradle
  sed -i -E "s|(id \"org\.jetbrains\.kotlin\.android\" version )\"[^\"]*\"|\1\"${KOTLIN_VERSION}\"|" android/settings.gradle
fi

if [ -f android/settings.gradle.kts ]; then
  sed -i -E "s|(id\(\"com\.android\.application\"\) version )\"[^\"]*\"|\1\"${AGP_VERSION}\"|" android/settings.gradle.kts
  sed -i -E "s|(id\(\"org\.jetbrains\.kotlin\.android\"\) version )\"[^\"]*\"|\1\"${KOTLIN_VERSION}\"|" android/settings.gradle.kts
fi

if [ -f android/gradle/wrapper/gradle-wrapper.properties ]; then
  sed -i -E "s|distributionUrl=.*|distributionUrl=https\\\\://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-all.zip|" android/gradle/wrapper/gradle-wrapper.properties
fi

echo "--- settings.gradle ---"
cat android/settings.gradle 2>/dev/null || cat android/settings.gradle.kts 2>/dev/null || true
echo "--- gradle-wrapper.properties ---"
cat android/gradle/wrapper/gradle-wrapper.properties 2>/dev/null || true
