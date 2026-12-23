#!/bin/sh
# Author: John Grimes
# Tests, builds and installs camera-hd, then (re)starts its launch agent.
set -eu
cd "$(dirname "$0")"
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

swiftc -parse-as-library format.swift formatTest.swift -o "$build/test"
"$build/test"
swiftc -O format.swift main.swift -o "$build/camera-hd"

agent="$HOME/Library/LaunchAgents/local.camera-hd.plist"
launchctl bootout "gui/$(id -u)/local.camera-hd" 2>/dev/null || true
mkdir -p "$HOME/.local/bin"
cp "$build/camera-hd" "$HOME/.local/bin/camera-hd"
cp local.camera-hd.plist "$agent"
launchctl bootstrap "gui/$(id -u)" "$agent"
