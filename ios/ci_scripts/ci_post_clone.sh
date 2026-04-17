#!/bin/sh

set -e

# Install Flutter
curl -o flutter.zip https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_arm64_3.41.6-stable.zip
unzip -q flutter.zip
export PATH="$PWD/flutter/bin:$PATH"

# Get dependencies
flutter pub get

# Install pods
cd ios && pod install
