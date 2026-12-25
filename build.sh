#!/bin/bash
# Makes three of the downloads in dist: the PortMaster zip, last-bar.love for any computer
# with LÖVE, and the browser extension. windows/build.sh makes the Windows one.
set -e
cd "$(dirname "$0")"
here=$PWD
box=$(mktemp -d)
mkdir "$box/pack"
cp "port/lastbar/Last Bar.sh" "$box/pack/"
cp -r port/lastbar/lastbar "$box/pack/lastbar"
cp LICENSE "$box/pack/lastbar/licenses/LICENSE.lastbar.txt"
cp -r game "$box/pack/lastbar/gamedata"
cp port/lastbar/port.json port/lastbar/gameinfo.xml "$box/pack/lastbar/"
cp port/lastbar/screenshot.png port/lastbar/cover.png "$box/pack/lastbar/"
cp port/lastbar/README.md "$box/pack/lastbar/lastbar.md"
mkdir -p dist
cd "$box/pack"
zip -qr "$box/lastbar.zip" "Last Bar.sh" lastbar
cp "$box/lastbar.zip" "$here/dist/lastbar.zip"

cd "$here/game"
zip -qr -X "$box/last-bar.love" .
cp "$box/last-bar.love" "$here/dist/last-bar.love"

mkdir "$box/extension"
cp -r "$here"/extension/* "$here"/web/* "$box/extension/"
cp "$here/LICENSE" "$box/extension/LICENSE.txt"
cd "$box/extension"
zip -qr -X "$box/last-bar-extension.zip" .
cp "$box/last-bar-extension.zip" "$here/dist/last-bar-extension.zip"
