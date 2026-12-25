#!/bin/bash
# Makes dist/last-bar-windows.zip from love-11.5-win64.zip (https://love2d.org/).
# Usage: windows/build.sh path/to/love-11.5-win64.zip
# Needs node, and "npm install resedit" done once in this folder.
set -e
love=$(realpath "$1")
cd "$(dirname "$0")"
box=$(mktemp -d)
unzip -q "$love" -d "$box"
engine=$box/love-11.5-win64
out="$box/Last Bar"
mkdir "$out"
(cd ../game && zip -qr -X "$box/game.love" .)
node name.mjs "$engine/love.exe" icon.ico "$box/named.exe"
cat "$box/named.exe" "$box/game.love" > "$out/Last Bar.exe"
cp "$engine"/*.dll "$out/"
cp "$engine/license.txt" "$out/LICENSE LOVE.txt"
cp ../LICENSE "$out/LICENSE.txt"
cp README.txt "$out/"
(cd "$box" && zip -qr -X windows.zip "Last Bar")
cp "$box/windows.zip" ../dist/last-bar-windows.zip
