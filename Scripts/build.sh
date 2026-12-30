#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export CLANG_MODULE_CACHE_PATH="${TMPDIR:-/tmp}/gpt-bridge-modules"
build="$PWD/.build"
mkdir -p "$build"
if [[ "${1:-}" = test ]]; then
    xcrun swiftc Sources/Proxy.swift Sources/ProxySockets.swift Tests/main.swift -o "$build/tests"
    "$build/tests"
    xcrun swiftc -typecheck Sources/*.swift
    exit 0
fi
stage=$(mktemp -d "${TMPDIR:-/tmp}/bridge.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
app="$stage/dist/GPT Bridge.app"
mkdir -p "$app/Contents/"{MacOS,Resources} "$stage/Bridge.iconset"
cp Resources/Info.plist "$app/Contents/"
xcrun swift Scripts/Icon.swift "$stage/Bridge.iconset" "$app/Contents/Resources/Bridge.icns"
for arch in arm64 x86_64; do
    xcrun swiftc -O -target "$arch-apple-macosx13.0" Sources/*.swift -o "$stage/$arch"
done
lipo -create "$stage/arm64" "$stage/x86_64" -output "$app/Contents/MacOS/Launcher"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
lipo -archs "$app/Contents/MacOS/Launcher"
ditto --noextattr "$app" "$build/GPT Bridge.app"
if [[ "${1:-}" = dmg ]]; then
    ln -s /Applications "$stage/dist/Applications"
    cp README*.md LICENSE "$stage/dist/"
    hdiutil create -volname 'GPT Bridge' -srcfolder "$stage/dist" -format UDZO -fs HFS+ "$stage/GPT-Bridge.dmg"
    hdiutil verify "$stage/GPT-Bridge.dmg"
    cp "$stage/GPT-Bridge.dmg" "$build/"
    (cd "$build" && shasum -a 256 GPT-Bridge.dmg > SHA256.txt)
fi
