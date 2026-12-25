#!/bin/bash
# Makes dist/lastbar.zip, laid out the way PortMaster installs a port.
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
