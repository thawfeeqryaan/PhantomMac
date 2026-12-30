#!/bin/bash
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
bundle="$tmp/PhantomMac.app"
mkdir -p "$bundle/Contents/MacOS"
bash compiler.sh Sources/*.swift -o "$bundle/Contents/MacOS/PhantomMac"
mkdir -p build/Phantom.iconset "$bundle/Contents/Resources"
bash compiler.sh Tools/Icon.swift -o build/icon
build/icon
cp build/Phantom.icns "$bundle/Contents/Resources/Phantom.icns"
bash compiler.sh Tools/Lighting.swift -o build/lighting
build/lighting
cp Assets/Phantom2.png Assets/Fox.png build/Shell.png build/LEDs.png "$bundle/Contents/Resources/"
cat > "$bundle/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.thawfeeqryaan.PhantomMac</string>
<key>CFBundleIconFile</key><string>Phantom.icns</string>
<key>CFBundleName</key><string>PhantomMac</string>
<key>CFBundleExecutable</key><string>PhantomMac</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.4.1</string>
<key>CFBundleVersion</key><string>8</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
</dict></plist>
PLIST
codesign --force --sign - "$bundle"
codesign --verify --strict "$bundle"
ditto --norsrc "$bundle" build/PhantomMac.app
codesign --verify build/PhantomMac.app
ditto -c -k --keepParent --norsrc "$bundle" build/PhantomMac-macOS.zip
