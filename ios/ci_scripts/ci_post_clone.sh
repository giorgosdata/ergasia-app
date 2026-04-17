#!/bin/sh

set -e

# Install Flutter SDK
FLUTTER_VERSION="3.29.3"
FLUTTER_HOME="$HOME/flutter"

if [ ! -d "$FLUTTER_HOME" ]; then
  git clone https://github.com/flutter/flutter.git \
    --depth 1 \
    --branch "$FLUTTER_VERSION" \
    "$FLUTTER_HOME"
fi

export PATH="$FLUTTER_HOME/bin:$PATH"

flutter config --no-analytics
flutter precache --ios

# Dependencies
cd "$CI_PRIMARY_REPOSITORY_PATH"
flutter pub get

# CocoaPods
cd ios
pod install --repo-update
