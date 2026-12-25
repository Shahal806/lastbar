-- What happens in one run. No drawing, sound or buttons in here.
local maze = require("maze")
local at, distances, DIRS = maze.at, maze.distances, maze.DIRS

-- These are used in the lessons. Real mazes use levels.lua.
local R = {
  drain = 10,   -- battery per second of light
  knock = 10,   -- battery per unseen wall hit
  noise = 4,    -- steps the creature takes after hearing one
  burn = .25,   -- shortest time the light stays on
  wake = .22,   -- seconds per step when it has heard you
  hunt = .35,   -- seconds per step while the light is on
  range = 44,   -- how far the light reaches
  step = .15,   -- seconds per player step
}

-- free: a room where nothing costs battery. t: a level's numbers.
function R.start(g, p, goal, m, free, t)
  return {
    g = g, p = { x = p.x, y = p.y }, goal = goal,
    m = { x = m and m.x or 0, y = m and m.y or 0, px = m and m.x or 0, py = m and m.y or 0 },
    alone = not m, free = free, t = t or R, charge = 100, lit = false,
    hunt = 0, heard = 0, burn = 0, wake = 0, stride = 9,
    move = nil, knock = nil, over = nil, how = nil,
    trail = { { p.x, p.y } }, events = {},
  }
end

local function stalk(s)
  local d, m, best, bv = distances(s.g, s.p.x, s.p.y), s.m, nil, nil
  for _, k in ipairs(DIRS) do
    local v = d[at(m.x + k[1], m.y + k[2])]
    if v and v >= 0 and (not best or v < bv) then best, bv = k, v end
  end
  m.px, m.py, s.stride = m.x, m.y, 0
  if best and d[at(m.x, m.y)] > 0 then
    m.x, m.y = m.x + best[1], m.y + best[2]
    s.events[#s.events + 1] = "creep"
    return true
  end
  return false
end

-- dirs: directions held, newest first. light: is the light button held.
function R.tick(s, dt, dirs, light)
  if s.over then return end
  local p, m, moved = s.p, s.m, nil
  if light and not s.lit then s.burn = R.burn end
  light = light or s.burn > 0
  s.lit = light
  s.burn = s.burn - dt
  s.stride = s.stride + dt
  if light then
    s.charge = s.charge - s.t.drain * dt
    s.hunt = s.hunt + dt
    if s.hunt >= s.t.hunt then
      s.hunt = s.hunt - s.t.hunt
      if stalk(s) then moved = "light" end
    end
  end
  if not moved and s.heard > 0 then
    s.wake = s.wake + dt
    if s.wake >= R.wake then
      s.wake = 0
      s.heard = s.heard - 1
      if stalk(s) then moved = "noise" end
    end
  end
  if s.move then
    s.move.k = s.move.k + dt / R.step
    if s.move.k >= 1 then s.move = nil end
  end
  local home = not s.move and p.x == s.goal.x and p.y == s.goal.y
  if not s.move and not home then
    local want = dirs[1] -- only the newest direction counts
    if want and s.g[at(p.x + want[1], p.y + want[2])] == 0 then
      s.move = { x = p.x, y = p.y, k = 0 }
      p.x, p.y, s.knock = p.x + want[1], p.y + want[2], nil
      s.trail[#s.trail + 1] = { p.x, p.y }
      s.events[#s.events + 1] = "step"
    elseif want then
      if s.knock ~= want then
        s.knock = want
        s.events[#s.events + 1] = "knock"
        if not light and not s.free then
          s.charge = s.charge - s.t.knock
          s.heard, s.wake = s.t.noise, 0
        end
      end
    else
      s.knock = nil
    end
  end
  local swapped = moved and s.move and s.move.x == m.x and s.move.y == m.y and p.x == m.px and p.y == m.py
  if (p.x == m.x and p.y == m.y) or swapped then
    s.over, s.how = "caught", moved or "walked"
  elseif home then
    s.over = "won"
  elseif s.charge <= 0 then
    s.charge, s.over = 0, "flat"
  end
  if s.over then s.events[#s.events + 1] = s.over end
end

return R
