#!/bin/bash
# Plays the game by itself. Usage: tests/play.sh path/to/love folder-for-pictures
here=$(cd "$(dirname "$0")" && pwd)
box=$(mktemp -d)
cp "$here"/../game/*.lua "$box"
mv "$box/main.lua" "$box/game_main.lua"
cp "$here/play_main.lua" "$box/main.lua"
mkdir -p "$2"
SHOTS=$(cd "$2" && pwd) XDG_DATA_HOME="$box/data" "$1" "$box"
