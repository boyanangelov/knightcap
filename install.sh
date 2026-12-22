#!/usr/bin/env bash
# Build Knightcap and install it into ~/Applications, then launch it.
set -euo pipefail
cd "$(dirname "$0")"
./scripts/build-app.sh
pkill -x Knightcap 2>/dev/null || true
mkdir -p "$HOME/Applications"
rm -rf /Applications/Knightcap.app "$HOME/Applications/Knightcap.app"
cp -R Knightcap.app "$HOME/Applications/"
open "$HOME/Applications/Knightcap.app"
echo "Installed $HOME/Applications/Knightcap.app"
