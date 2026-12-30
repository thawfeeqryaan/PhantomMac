#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
bash test.sh
bash build.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/stage"
ditto --norsrc build/PhantomMac.app "$tmp/stage/PhantomMac.app"
codesign --verify --strict "$tmp/stage/PhantomMac.app"
ln -s /Applications "$tmp/stage/Applications"
printf '%s\n' 'Drag PhantomMac into Applications, then open the copy in Applications.' 'Requires macOS 14 or later. Locally signed and not notarized.' 'Shortcuts are optional and require Accessibility access.' > "$tmp/stage/Install.txt"
hdiutil makehybrid -hfs -hfs-volume-name PhantomMac -o "$tmp/base.dmg" "$tmp/stage"
bash compiler.sh Tools/Catalog.swift -o build/catalog
build/catalog "$tmp/base.dmg"
hdiutil convert "$tmp/base.dmg" -format UDZO -o "$tmp/PhantomMac.dmg"
hdiutil verify "$tmp/PhantomMac.dmg"
cp "$tmp/PhantomMac.dmg" build/PhantomMac.dmg
shasum -a 256 build/PhantomMac.dmg
