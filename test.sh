#!/bin/bash
set -eu
cd "$(dirname "$0")"
bash compiler.sh Sources/{Device,Mapping,Report}.swift Tests/main.swift -o build/check
build/check "$@"
