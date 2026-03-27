#!/bin/bash
# Launch Mollar TPV in dev mode on macOS
set -e

cd "$(dirname "$0")"

echo "Bootstrapping monorepo..."
melos bootstrap

echo "Running code generation..."
melos run generate

echo "Launching app on macOS (dev)..."
cd app
flutter run -t lib/main_dev.dart -d macos
