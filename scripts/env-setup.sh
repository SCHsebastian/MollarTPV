#!/bin/zsh
# Mollar TPV — environment setup
# Source this file to add required tools to your PATH:
#   source scripts/env-setup.sh

# Dart pub global packages (melos, etc.)
export PATH="$HOME/.pub-cache/bin:$PATH"

# Flutter SDK
export PATH="$HOME/flutter_learning/flutter/bin:$PATH"

echo "✓ Mollar TPV environment ready (melos, flutter, dart)"
