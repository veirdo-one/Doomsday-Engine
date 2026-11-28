#!/bin/bash
# Builds Doomsday for Apple Silicon (arm64) and produces a self-contained Doomsday.app.
#
# Prerequisites (Homebrew): cmake ninja qt@5 sdl2 sdl2_mixer sdl3 glib fluid-synth pkgconf
# The assimp submodule must be present: git submodule update --init doomsday/external/assimp
#
# Usage: doomsday/build/macx/build_arm64.sh [build-number]
set -euo pipefail

BUILD_NUMBER="${1:-3870}"
SRC="$(cd "$(dirname "$0")/../.." && pwd)"
ROOT="$(cd "$SRC/.." && pwd)"
BUILD="$ROOT/build"
PREFIX="$ROOT/install"
BREW="$(brew --prefix)"

# The build scripts use the python2.7 interpreter name, but they run fine with Python 3.
SHIM="$(mktemp -d)"
trap 'rm -rf "$SHIM"' EXIT
printf '#!/bin/sh\nexec /usr/bin/python3 "$@"\n' > "$SHIM/python2.7"
chmod +x "$SHIM/python2.7"
export PATH="$SHIM:$PATH"

# Keg-only readline is needed by SDL2_mixer's pkg-config chain.
export PKG_CONFIG_PATH="$BREW/opt/readline/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

cmake -S "$SRC" -B "$BUILD" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DQMAKE="$BREW/opt/qt@5/bin/qmake" \
    -DCMAKE_PREFIX_PATH="$BREW/opt/qt@5;$BREW" \
    -DDENG_BUILD="$BUILD_NUMBER" \
    -DDENG_ENABLE_TURBO=OFF \
    -DDENG_ENABLE_COTIRE=OFF \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build "$BUILD"

rm -rf "$PREFIX"
cmake --install "$BUILD" --prefix "$PREFIX" > "$BUILD/install.log"

# sdl2-compat loads SDL3 at runtime from next to itself, so the installer doesn't pick it up.
FW="$PREFIX/Doomsday.app/Contents/Frameworks"
cp -L "$BREW/opt/sdl3/lib/libSDL3.0.dylib" "$FW/libSDL3.dylib"
chmod u+w "$FW/libSDL3.dylib"
install_name_tool -id @rpath/libSDL3.dylib "$FW/libSDL3.dylib" 2>/dev/null

# License files travel with the app.
RES="$PREFIX/Doomsday.app/Contents/Resources"
cp "$SRC/gpl-3.0.txt" "$RES/GPL-3.0.txt"
cp "$SRC/lgpl-3.0.txt" "$RES/LGPL-3.0.txt"
cp "$SRC/build/macx/license/README.txt" "$SRC/build/macx/license/THIRD-PARTY-NOTICES.txt" "$RES/"

python3 "$SRC/build/macx/fix_bundle_deps.py" "$PREFIX/Doomsday.app"
codesign --force --deep -s - "$PREFIX/Doomsday Shell.app"

echo "Built: $PREFIX/Doomsday.app"
