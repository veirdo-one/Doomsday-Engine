#!/bin/bash
# Packages the app built by build_arm64.sh into a DMG, with the license files
# at the top level of the disk image.
#
# Usage: doomsday/build/macx/make_dmg.sh [build-number]
set -euo pipefail

BUILD_NUMBER="${1:-3869}"
SRC="$(cd "$(dirname "$0")/../.." && pwd)"
ROOT="$(cd "$SRC/.." && pwd)"
PREFIX="$ROOT/install"
DIST="$ROOT/dist"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

mkdir -p "$DIST"
ditto "$PREFIX/Doomsday.app" "$STAGE/Doomsday.app"
ditto "$PREFIX/Doomsday Shell.app" "$STAGE/Doomsday Shell.app"
ln -s /Applications "$STAGE/Applications"
cp "$SRC/gpl-3.0.txt" "$STAGE/GPL-3.0.txt"
cp "$SRC/lgpl-3.0.txt" "$STAGE/LGPL-3.0.txt"
cp "$SRC/build/macx/license/README.txt" "$SRC/build/macx/license/THIRD-PARTY-NOTICES.txt" "$STAGE/"

codesign -v --deep "$STAGE/Doomsday.app"

OUT="$DIST/doomsday_2.3.2-build${BUILD_NUMBER}_arm64.dmg"
hdiutil create -volname "Doomsday 2.3.2 build $BUILD_NUMBER (arm64)" \
    -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$OUT"
shasum -a 256 "$OUT"
