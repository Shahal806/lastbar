-- Levels reached, best scores and whether the lessons were seen, in one small text file.
local levels = require("levels")
local S = { best = {}, open = 1, seen = false }
local FILE = "progress.txt"
for i = 1, levels.count do S.best[i] = 0 end

function S.load()
  local text = love.filesystem.getInfo(FILE) and love.filesystem.read(FILE)
  if not text then return end
  S.open = math.max(1, math.min(levels.count, tonumber(text:match("open=(%d+)")) or 1))
  S.seen = text:match("seen=1") ~= nil
  local i = 0
  for n in (text:match("scores=([%d,]+)") or ""):gmatch("%d+") do
    i = i + 1
    if i <= levels.count then S.best[i] = math.min(100, tonumber(n)) end
  end
end

function S.write()
  love.filesystem.write(FILE, ("open=%d\nscores=%s\nseen=%d\n"):format(S.open, table.concat(S.best, ","), S.seen and 1 or 0))
end

return S
