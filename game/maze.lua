-- Makes mazes. A grid is a table from 0 to W*H-1: 1 is wall, 0 is floor.
local M = { W = 19, H = 13 }
local W, H = M.W, M.H
M.DIRS = { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } }
local DIRS = M.DIRS

function M.at(x, y) return y * W + x end
local at = M.at

-- Steps from x,y to every tile, or -1 where it can't be reached.
function M.distances(g, x, y, blocked)
  local d, q = {}, { x, y }
  for i = 0, W * H - 1 do d[i] = -1 end
  d[at(x, y)] = 0
  local i = 1
  while q[i] do
    local a, b = q[i], q[i + 1]
    i = i + 2
    for k = 1, 4 do
      local u, v = a + DIRS[k][1], b + DIRS[k][2]
      local n = at(u, v)
      if g[n] == 0 and d[n] < 0 and n ~= blocked then
        d[n] = d[at(a, b)] + 1
        q[#q + 1] = u
        q[#q + 1] = v
      end
    end
  end
  return d
end
local distances = M.distances

local function inside(x, y) return x > 0 and y > 0 and x < W - 1 and y < H - 1 end

local function carve(rng, loops)
  local g = {}
  for i = 0, W * H - 1 do g[i] = 1 end
  local function pick(t) return t[math.floor(rng() * #t) + 1] end
  local stack = { { 1, 1 } }
  g[at(1, 1)] = 0
  while #stack > 0 do
    local x, y = stack[#stack][1], stack[#stack][2]
    local open = {}
    for _, d in ipairs(DIRS) do
      local u, v = x + 2 * d[1], y + 2 * d[2]
      if inside(u, v) and g[at(u, v)] == 1 then open[#open + 1] = d end
    end
    if #open == 0 then
      stack[#stack] = nil
    else
      local d = pick(open)
      g[at(x + d[1], y + d[2])] = 0
      g[at(x + 2 * d[1], y + 2 * d[2])] = 0
      stack[#stack + 1] = { x + 2 * d[1], y + 2 * d[2] }
    end
  end
  -- Open most dead ends, so there is a way round the creature.
  for y = 1, H - 1, 2 do
    for x = 1, W - 1, 2 do
      local shut = {}
      for _, d in ipairs(DIRS) do
        if g[at(x + d[1], y + d[2])] == 1 then shut[#shut + 1] = d end
      end
      if #shut == 3 and rng() < loops then
        local open = {}
        for _, d in ipairs(shut) do
          if inside(x + 2 * d[1], y + 2 * d[2]) then open[#open + 1] = d end
        end
        if #open > 0 then
          local d = pick(open)
          g[at(x + d[1], y + d[2])] = 0
        end
      end
    end
  end
  return g
end

-- Walls hit by a walker with perfect memory who never uses the light.
local function gropeCost(g, p, goal)
  local known, x, y, hits, n = {}, p.x, p.y, 0, 0
  for i = 0, W * H - 1 do
    local a, b = i % W, math.floor(i / W)
    local solid = a == 0 or b == 0 or a == W - 1 or b == H - 1 or (a % 2 == 0 and b % 2 == 0)
    known[i] = solid and 1 or 0
  end
  local d -- only changes when a new wall is found
  while n < 400 and (x ~= goal.x or y ~= goal.y) do
    d = d or distances(known, goal.x, goal.y)
    local best, bv
    for _, k in ipairs(DIRS) do
      local v = d[at(x + k[1], y + k[2])]
      if v and v >= 0 and (not best or v < bv) then best, bv = k, v end
    end
    local t = at(x + best[1], y + best[2])
    if g[t] == 1 then
      known[t] = 1
      d = nil
      hits = hits + 1
    else
      x, y = x + best[1], y + best[2]
    end
    n = n + 1
  end
  return hits
end

-- One way through that a single tile could block would let the creature seal the maze.
-- Such a tile is always on the shortest way, so only that way is checked.
local function hasChoke(g, p, goal, d)
  local finish, x, y = at(goal.x, goal.y), goal.x, goal.y
  for left = d[finish] - 1, 1, -1 do
    for _, k in ipairs(DIRS) do
      if d[at(x + k[1], y + k[2])] == left then
        x, y = x + k[1], y + k[2]
        break
      end
    end
    if distances(g, p.x, p.y, at(x, y))[finish] < 0 then return true end
  end
  return false
end

-- t holds near, far, blind and loops (see levels.lua).
-- Returns grid, player start, charger and creature start.
function M.make(rng, t)
  while true do
    local g = carve(rng, t.loops)
    local p, goal = { x = 1, y = H - 2 }, { x = W - 2, y = 1 }
    local d = distances(g, p.x, p.y)
    local long = d[at(goal.x, goal.y)]
    if long >= t.near and long <= t.far and gropeCost(g, p, goal) >= t.blind and not hasChoke(g, p, goal, d) then
      local e, spots = distances(g, goal.x, goal.y), {}
      for y = 1, H - 1, 2 do
        for x = 1, W - 1, 2 do
          if d[at(x, y)] >= 14 and e[at(x, y)] >= 8 then spots[#spots + 1] = { x = x, y = y } end
        end
      end
      if #spots > 0 then return g, p, goal, spots[math.floor(rng() * #spots) + 1] end
    end
  end
end

return M
