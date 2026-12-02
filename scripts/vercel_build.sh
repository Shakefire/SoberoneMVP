#!/usr/bin/env bash
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.44.8}"
FLUTTER_HOME="${VERCEL_FLUTTER_DIR:-$HOME/flutter}"

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
    echo "Installing Flutter SDK $FLUTTER_VERSION into $FLUTTER_HOME..."
    rm -rf "$FLUTTER_HOME"
    git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_HOME"
  fi
  export PATH="$FLUTTER_HOME/bin:$PATH"
fi

git config --global --add safe.directory "$FLUTTER_HOME" || true

echo "Flutter version:"
flutter --version

flutter config --enable-web --no-analytics
flutter pub get
flutter build web --release --base-href /
