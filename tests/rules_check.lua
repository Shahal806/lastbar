-- Replays games recorded in the browser version and compares every result.
local maze, rules, levels = require("maze"), require("rules"), require("levels")
local plain = { near = 26, far = 42, blind = 8, loops = .6 }
local bit = require("bit")
local function imul(a, b)
  local lo, hi = bit.band(a, 0xffff), bit.rshift(a, 16)
  local bu = b % 4294967296
  return bit.tobit((lo * bu + (hi * bu % 65536) * 65536) % 4294967296)
end
local function rng(a)
  return function()
    a = bit.tobit(a + 0x6D2B79F5)
    local t = imul(bit.bxor(a, bit.rshift(a, 15)), bit.bor(1, a))
    t = bit.bxor(bit.tobit(t + imul(bit.bxor(t, bit.rshift(t, 7)), bit.bor(61, t))), t)
    return (bit.bxor(t, bit.rshift(t, 14)) % 4294967296) / 4294967296
  end
end
return function(tapes)
  local bad = 0
  for _, t in ipairs(tapes) do
    local level = t.level and levels.get(t.level)
    local g, p, goal, m = maze.make(rng(t.seed), level or plain)
    local s = rules.start(g, p, goal, m, false, level)
    local cells = {}
    for i = 0, maze.W * maze.H - 1 do cells[#cells + 1] = s.g[i] end
    for i = 1, #t.tape, 2 do
      local c = t.tape[i]
      local dirs = {}
      if c >= 2 then dirs[1] = maze.DIRS[math.floor(c / 2)] end
      for _ = 1, t.tape[i + 1] do rules.tick(s, 1 / 60, dirs, c % 2 == 1) end
    end
    local same = table.concat(cells) == t.maze and (s.over or "") == t.over and (s.how or "") == t.how and s.charge == t.charge
      and s.p.x == t.px and s.p.y == t.py and s.m.x == t.mx and s.m.y == t.my and #s.trail == t.steps
    if not same then
      bad = bad + 1
      if bad < 4 then print("differs", t.kind, t.seed, s.over, t.over, s.charge, t.charge, table.concat(cells) == t.maze) end
    end
  end
  print(("replays: %d, different: %d"):format(#tapes, bad))
  return bad == 0
end
