#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p build
flags=(-module-cache-path "$PWD/build/modules" -whole-module-optimization)
# Some Command Line Tools updates leave duplicate SwiftBridging definitions.
inc="$(xcode-select -p)/usr/include/swift"
if grep -qs 'module SwiftBridging ' "$inc/bridging.modulemap" && grep -qs 'module SwiftBridging ' "$inc/module.modulemap"; then
    touch build/empty
    printf "{ 'version': 0, 'roots': [{ 'type': 'file', 'name': '%s/bridging.modulemap', 'external-contents': '%s/build/empty' }] }\n" "$inc" "$PWD" > build/overlay.yaml
    flags+=(-vfsoverlay "$PWD/build/overlay.yaml")
fi
swiftc "${flags[@]}" "$@"
