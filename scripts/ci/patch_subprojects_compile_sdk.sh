#!/usr/bin/env bash
set -euo pipefail

GRADLE_FILE="android/build.gradle.kts"
MARKER="asaTestCompileSdkPatched"

if [ ! -f "$GRADLE_FILE" ]; then
  echo "android/build.gradle.kts belum ada, skip."
  exit 0
fi

if grep -q "$MARKER" "$GRADLE_FILE"; then
  echo "Patch subprojects sudah ada, skip."
  exit 0
fi

cat >> "$GRADLE_FILE" << 'GRADLE_EOF'

// Marker: asaTestCompileSdkPatched
// Plugin lama seperti file_picker 8.x meng-hardcode compileSdk 34 di
// android/build.gradle internal mereka. Blok ini menyelaraskan semua
// subproject ke compileSdk 36 agar checkReleaseAarMetadata lolos.
subprojects {
    afterEvaluate {
        extensions.findByName("android")?.let { ext ->
            try {
                val current = ext.javaClass.getMethod("getCompileSdkVersion").invoke(ext) as? String
                if (current != null && current.removePrefix("android-").toIntOrNull() ?: 0 < 36) {
                    ext.javaClass.getMethod("setCompileSdkVersion", Int::class.java).invoke(ext, 36)
                }
            } catch (_: Throwable) {
                // Biarkan Gradle melaporkan jika ada API yang tidak cocok.
            }
        }
    }
}
GRADLE_EOF

echo "Subprojects compileSdk patch ditambahkan."
