#!/usr/bin/env bash
set -euo pipefail

export CI=true
FLUTTER_DIR="/tmp/flutter"

if [ ! -d "$FLUTTER_DIR" ]; then
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

git config --global --add safe.directory "$FLUTTER_DIR" || true
"$FLUTTER_DIR/bin/flutter" --version < /dev/null
"$FLUTTER_DIR/bin/flutter" precache --web < /dev/null
"$FLUTTER_DIR/bin/flutter" pub get < /dev/null
