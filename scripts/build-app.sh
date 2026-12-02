#!/bin/bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"
CONFIGURATION="${CONFIGURATION:-release}"
# Release defaults to Universal. A native-only development build can override RESTFLOW_ARCHS.
export MACOSX_DEPLOYMENT_TARGET=13.0
read -r -a BUILD_ARCHS <<< "${RESTFLOW_ARCHS:-arm64 x86_64}"
BINARIES=()
SLICE_PATH="$PROJECT_ROOT/.build/app-slices/$CONFIGURATION"
mkdir -p "$SLICE_PATH"
for BUILD_ARCH in "${BUILD_ARCHS[@]}"; do
    case "$BUILD_ARCH" in arm64|x86_64) ;; *) echo "Unsupported architecture: $BUILD_ARCH" >&2; exit 1 ;; esac
    swift build -c "$CONFIGURATION" --arch "$BUILD_ARCH" --product RestFlow
    BIN_PATH="$(swift build -c "$CONFIGURATION" --arch "$BUILD_ARCH" --show-bin-path)"
    # SwiftPM's Xcode backend can reuse the same output directory for both architectures.
    cp "$BIN_PATH/RestFlow" "$SLICE_PATH/RestFlow-$BUILD_ARCH"
    BINARIES+=("$SLICE_PATH/RestFlow-$BUILD_ARCH")
done
APP_PATH="$PROJECT_ROOT/dist/RestFlow.app"
# Recreate generated output so repeated builds cannot retain old resources.
rm -rf "$APP_PATH"
mkdir -p "$APP_PATH/Contents/MacOS" "$APP_PATH/Contents/Resources" "$APP_PATH/Contents/Frameworks"
lipo -create "${BINARIES[@]}" -output "$APP_PATH/Contents/MacOS/RestFlow"
./scripts/verify-architectures.sh "$APP_PATH/Contents/MacOS/RestFlow" "${BUILD_ARCHS[@]}"
cp Resources/Info.plist "$APP_PATH/Contents/Info.plist"
ditto Resources/Audio "$APP_PATH/Contents/Resources/Audio"
cp Resources/Lottie-LICENSE.txt LICENSE THIRD_PARTY_NOTICES.md "$APP_PATH/Contents/Resources/"
for LOCALIZATION in Resources/*.lproj; do
    ditto "$LOCALIZATION" "$APP_PATH/Contents/Resources/$(basename "$LOCALIZATION")"
done

# SwiftPM links the official prebuilt framework; the app must carry its own copy.
LOTTIE_FRAMEWORK="$(find .build/artifacts -type d -path '*/macos-arm64_x86_64/Lottie.framework' -print -quit)"
if [[ -z "$LOTTIE_FRAMEWORK" ]]; then
    echo "Could not locate the macOS Lottie framework." >&2
    exit 1
fi
ditto "$LOTTIE_FRAMEWORK" "$APP_PATH/Contents/Frameworks/Lottie.framework"
./scripts/verify-architectures.sh "$APP_PATH/Contents/Frameworks/Lottie.framework/Lottie" "${BUILD_ARCHS[@]}"

# The icon is drawn with AppKit, without requiring Xcode or external image tools.
swift scripts/make-icon.swift "$PROJECT_ROOT/dist/AppIcon.iconset"
iconutil -c icns dist/AppIcon.iconset -o "$APP_PATH/Contents/Resources/AppIcon.icns"

codesign --force --sign - "$APP_PATH/Contents/Frameworks/Lottie.framework"
codesign --force --sign - "$APP_PATH"
codesign --verify --deep --strict "$APP_PATH"
echo "Built: $APP_PATH"
