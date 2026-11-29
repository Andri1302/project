#!/usr/bin/env bash
set -euo pipefail

echo '[1/3] Downloading Flutter SDK'
git clone https://github.com/flutter/flutter.git -b stable --depth 1
echo '[2/3] Enabling Flutter Web'
./flutter/bin/flutter config --enable-web
echo '[3/3] Building Flutter Web'
./flutter/bin/flutter build web --release
