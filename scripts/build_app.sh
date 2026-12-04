#!/usr/bin/env bash
# Build ProxyDog.app (release) into build/ProxyDog.app
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/env.sh"

cd "$ROOT"

# Build a universal binary so the same app runs on Apple Silicon and Intel Macs.
# Set PROXYDOG_NATIVE_ONLY=1 to build just this machine's slice (faster iteration).
NATIVE_ONLY="${PROXYDOG_NATIVE_ONLY:-0}"
HOST_ARCH="$(uname -m)"
INTEL_TRIPLE="x86_64-apple-macosx14.0"
ARM_TRIPLE="arm64-apple-macosx14.0"

bin_path() {
  "$SWIFT_BIN" build "${PD_FLAGS[@]}" -c release --product ProxyDog "$@" --show-bin-path 2>/dev/null | tail -1
}

# Build the cross slice first: the last build wins the `.build/release` symlink, so
# the native build comes last and leaves the usual layout intact.
CROSS_TRIPLE=""
[[ "$HOST_ARCH" == "arm64" ]] && CROSS_TRIPLE="$INTEL_TRIPLE"
[[ "$HOST_ARCH" == "x86_64" ]] && CROSS_TRIPLE="$ARM_TRIPLE"

CROSS_EXECUTABLE=""
if [[ "$NATIVE_ONLY" != "1" && -n "$CROSS_TRIPLE" ]]; then
  if "$SWIFT_BIN" build "${PD_FLAGS[@]}" -c release --product ProxyDog --triple "$CROSS_TRIPLE" >/dev/null 2>&1; then
    CROSS_EXECUTABLE="$(bin_path --triple "$CROSS_TRIPLE")/ProxyDog"
    [[ -f "$CROSS_EXECUTABLE" ]] || CROSS_EXECUTABLE=""
  fi
  [[ -n "$CROSS_EXECUTABLE" ]] || echo "warning: $CROSS_TRIPLE slice build failed, shipping a $HOST_ARCH-only binary"
fi

"$SWIFT_BIN" build "${PD_FLAGS[@]}" -c release --product ProxyDog
EXECUTABLE="$(bin_path)/ProxyDog"

if [[ -n "$CROSS_EXECUTABLE" && -f "$CROSS_EXECUTABLE" ]]; then
  UNIVERSAL="$ROOT/.build/ProxyDog-universal"
  if /usr/bin/lipo -create "$EXECUTABLE" "$CROSS_EXECUTABLE" -output "$UNIVERSAL"; then
    EXECUTABLE="$UNIVERSAL"
    echo "Universal binary: $(/usr/bin/lipo -archs "$EXECUTABLE")"
  else
    echo "warning: lipo failed, shipping a $HOST_ARCH-only binary"
  fi
fi

APP="$ROOT/build/ProxyDog.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$EXECUTABLE" "$APP/Contents/MacOS/ProxyDog"
cp "$ROOT/Support/Info.plist" "$APP/Contents/Info.plist"
# Merge Localizable.strings fragments per language into the bundle.
LOCSRC="$ROOT/Resources/Localization"
if [ -d "$LOCSRC" ]; then
  for lang in en zh-Hans; do
    mkdir -p "$APP/Contents/Resources/$lang.lproj"
    MERGED="$APP/Contents/Resources/$lang.lproj/Localizable.strings"
    cat "$LOCSRC"/*."$lang".strings > "$MERGED" 2>/dev/null || true
    if [ -s "$MERGED" ]; then
      plutil -lint "$MERGED" >/dev/null || echo "warning: invalid strings file $MERGED"
    fi
  done
fi

if [ -f "$ROOT/Support/AppIcon.icns" ]; then
  cp "$ROOT/Support/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
  /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" "$APP/Contents/Info.plist" 2>/dev/null || true
fi
# Inject build-time configuration (Aptabase app key) into the bundle Info.plist.
# The key lives in Support/AppConfig.plist, which is gitignored: it is supplied by
# whoever builds the app, not asked from end users at runtime.
CONFIG_PLIST="$ROOT/Support/AppConfig.plist"
if [ ! -f "$CONFIG_PLIST" ]; then
  cp "$ROOT/Support/AppConfig.plist.example" "$CONFIG_PLIST"
  echo "note: created Support/AppConfig.plist from the template — analytics stays disabled until you fill in the Aptabase App Key."
fi
APP_KEY="$(/usr/libexec/PlistBuddy -c "Print :AptabaseAppKey" "$CONFIG_PLIST" 2>/dev/null || true)"
/usr/libexec/PlistBuddy -c "Delete :ProxyDogAptabaseAppKey" "$APP/Contents/Info.plist" >/dev/null 2>&1 || true
if [ -n "$APP_KEY" ]; then
  /usr/libexec/PlistBuddy -c "Add :ProxyDogAptabaseAppKey string $APP_KEY" "$APP/Contents/Info.plist"
  echo "Aptabase analytics: enabled"
else
  echo "Aptabase analytics: disabled (no key in Support/AppConfig.plist)"
fi

/usr/bin/codesign --force --sign - "$APP" >/dev/null 2>&1 || true
echo "Built $APP"
