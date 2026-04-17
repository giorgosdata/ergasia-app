#!/bin/sh

set -e

# Install Homebrew if needed
which brew || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Flutter via git
git clone https://github.com/flutter/flutter.git --depth 1 --branch 3.29.3 "$HOME/flutter"
export PATH="$HOME/flutter/bin:$PATH"

# Disable analytics
flutter config --no-analytics

# Get dependencies (run from repo root)
cd "$CI_PRIMARY_REPOSITORY_PATH"
flutter pub get

# Install pods
cd ios
pod install
