#!/usr/bin/env bash
set -euo pipefail

# flutter create . di Flutter 3.50 regenerate widget_test.dart dengan
# template baru yang import package:material_ui (belum ada di pubspec).
# Test kita sendiri (scoring_utils_test.dart) tidak tersentuh karena
# flutter create tidak overwrite file yang sudah ada.
if [ -f test/widget_test.dart ]; then
  echo "Menghapus template default test/widget_test.dart"
  rm -f test/widget_test.dart
fi

echo "--- test/ contents ---"
ls -1 test/ 2>/dev/null || echo "(kosong)"
