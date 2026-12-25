#!/bin/bash
# Rule check. Usage: tests/run.sh path/to/love
set -e
here=$(cd "$(dirname "$0")" && pwd)
box=$(mktemp -d)
cp "$here"/../game/{maze,rules,lessons,levels}.lua "$here"/{rules_check,tapes}.lua "$box"
cat > "$box/conf.lua" <<'L'
function love.conf(t) t.identity = "lastbar_test" t.modules.window = false t.modules.graphics = false t.modules.audio = false end
L
echo 'function love.load() love.event.quit(require("rules_check")(require("tapes")) and 0 or 1) end' > "$box/main.lua"
"$1" "$box"
