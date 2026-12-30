#!/bin/bash
# Vercel tidak punya Flutter, jadi Flutter diunduh dulu lalu aplikasi di-build.
set -e
git clone --depth 1 -b stable https://github.com/flutter/flutter.git _flutter
export PATH="$PWD/_flutter/bin:$PATH"
git config --global --add safe.directory "$PWD/_flutter"

# kunci.json tidak ada di GitHub tetapi terdaftar di assets, jadi buat yang kosong.
# Selalu ditimpa supaya kunci asli tidak pernah ikut ke hasil build web.
echo '{}' > kunci.json

flutter pub get
flutter build web --release --dart-define=GEMINI_PROXY=/api/gemini
