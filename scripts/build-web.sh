#!/bin/sh
# Build the Flutter web app on Render (static site). Render has no Flutter,
# so the pinned SDK is cloned once and kept in the build cache.
set -e
FLUTTER_VERSION=3.38.6
FLUTTER_HOME="${XDG_CACHE_HOME:-$HOME/.cache}/flutter-$FLUTTER_VERSION"

if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_HOME"
fi
export PATH="$FLUTTER_HOME/bin:$PATH"

flutter config --no-analytics --no-cli-animations >/dev/null
flutter pub get
flutter build web --release --dart-define=API_BASE_URL="$API_BASE_URL"
