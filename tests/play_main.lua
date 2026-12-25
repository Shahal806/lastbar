-- Plays the real game through its buttons, inside LÖVE, and takes pictures.
local maze = require("maze")
local input, draw, save
local view
local realFrame
local log, shots = {}, 0
local out = os.getenv("SHOTS")
local function shot(name) love.graphics.captureScreenshot(function(d) local f = io.open(out .. "/" .. name .. ".png", "wb") f:write(d:encode("png"):getString()) f:close() end) coroutine.yield() coroutine.yield() end
local function wait(t) while t > 0 do t = t - 1 / 60 coroutine.yield() end end
local function press(b) love.gamepadpressed(nil, b) end
local function lift(b) love.gamepadreleased(nil, b) end
local function tap(b) press(b) coroutine.yield() coroutine.yield() lift(b) coroutine.yield() end
local function check(name, ok) log[#log + 1] = (ok and "ok    " or "FAIL  ") .. name print(log[#log]) if not ok then FAILED = true end end
local NAME = { [maze.DIRS[1]] = "dpup", [maze.DIRS[2]] = "dpright", [maze.DIRS[3]] = "dpdown", [maze.DIRS[4]] = "dpleft" }
local function walk()
  for _ = 1, 2000 do
    local s = view.run
    if view.mode ~= "play" then return end
    if not s.move then
      local g = {} for i = 0, maze.W * maze.H - 1 do g[i] = s.g[i] end
      if not s.alone then for _, k in ipairs({ { 0, 0 }, { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } }) do g[maze.at(s.m.x + k[1], s.m.y + k[2])] = 1 end end
      g[maze.at(s.p.x, s.p.y)] = 0
      local d, best, bv = maze.distances(g, s.goal.x, s.goal.y), nil, nil
      for _, k in ipairs(maze.DIRS) do local n = d[maze.at(s.p.x + k[1], s.p.y + k[2])] if n and n >= 0 and (not bv or n < bv) then best, bv = k, n end end
      if best then tap(NAME[best]) end
    end
    coroutine.yield()
  end
end
local function script()
  wait(.4) shot("title") check("title shows", view.mode == "title")
  tap("a") check("first start opens lesson 1", view.room == 1)
  for i = 1, 4 do
    wait(.5) shot("lesson" .. i)
    if i == 1 then for _ = 1, 12 do tap("dpup") wait(.05) end check("walls are free in lesson 1", view.run.charge == 100 and view.hits == 0) end
    if i == 1 then press("a") wait(.3) check("lesson 1 light is free", view.run.charge == 100) lift("a") end
    if i > 1 then press("a") wait(.4) shot("lesson" .. i .. "_lit") check("light on in lesson " .. i, view.run.lit and view.run.charge < 100) lift("a") wait(.1) end
    if i == 3 then local c = view.run.charge tap("dpup") wait(.1) shot("wall_hit") check("wall hit costs 10", math.abs(c - view.run.charge - 10) < .001) end
    walk() check("lesson " .. i .. " finished", view.run.over == "won")
    if i == 1 then wait(.3) shot("lesson_done") end
    wait(1.3)
  end
  check("lessons lead to a real maze", view.mode == "play" and not view.room and save.seen)
  press("rightshoulder") wait(.5) check("R1 is a light", view.run.lit) shot("maze_lit") lift("rightshoulder") wait(.5) shot("maze_dark")
  wait(.3) local c = view.run.charge tap("a") wait(.4) check("a quick tap costs a quarter second", math.abs(c - view.run.charge - view.run.t.drain * .26) < .3)
  local open, wall local s = view.run for _, k in ipairs(maze.DIRS) do if s.g[maze.at(s.p.x + k[1], s.p.y + k[2])] == 0 then open = k else wall = k end end
  c = s.charge press(NAME[open]) coroutine.yield() press(NAME[wall]) wait(.6) lift(NAME[wall]) lift(NAME[open]) check("two directions can't dodge a wall", math.abs(c - s.charge - s.t.knock) < .001)
  wait(.3) c = view.run.charge wait(1) check("dark costs nothing", view.run.charge == c)
  tap("start") wait(.2) check("start pauses", view.mode == "pause") shot("pause") local held = view.run.p.x press("dpright") wait(.4) lift("dpright") check("paused means still", view.run.p.x == held and view.mode == "pause")
  tap("start") check("start resumes", view.mode == "play")
  walk() check("maze ends (" .. tostring(view.run.over) .. ")", view.mode == "over") wait(.3) shot("result")
  local won = view.run.over == "won" check("best saved", not won or save.best[1] > 0)
  check("winning opens level 2", not won or (save.open == 2 and view.next == 2))
  tap("dpleft") wait(.1) check("left goes back to level 1", view.next == 1) tap("dpright") wait(.1) tap("dpright") wait(.1) check("right stops at the highest level reached", view.next == save.open)
  wait(.6) tap("a") wait(.1) check("A starts a new maze", view.mode == "play" and #view.run.trail == 1)
  press("b") for _ = 1, 900 do if view.mode ~= "play" then break end coroutine.yield() end
  check("holding the light loses (" .. tostring(view.run.over) .. ")", view.mode == "over" and view.run.over ~= "won") wait(1.2)
  check("held light doesn't skip the result", view.mode == "over") shot("lost") lift("b") wait(.1)
  tap("a") wait(.1)
  love.gamepadaxis(nil, "righty", -1) local y = view.run.p.y for _ = 1, 40 do coroutine.yield() end love.gamepadaxis(nil, "righty", 0)
  love.gamepadaxis(nil, "rightx", 1) for _ = 1, 40 do coroutine.yield() end love.gamepadaxis(nil, "rightx", 0) coroutine.yield()
  check("right stick walks", #view.run.trail > 1 or view.hits > 0)
  love.focus(false) check("losing focus pauses", view.mode == "pause") tap("a") wait(.1) check("A resumes", view.mode == "play" and not view.run.lit)
  tap("start") tap("x") wait(.1) check("X in pause replays lessons", view.room == 1) tap("start") wait(.1) check("start skips lessons", not view.room and view.mode == "play")
  tap("start") tap("x") wait(.1) save.seen = false press("back") press("start") wait(.1) lift("start") lift("back") wait(.1) check("select + start is not start", view.room == 1 and not save.seen)
  walk() wait(.2) tap("start") wait(.1) check("start skips from a lesson result", not view.room)
  tap("start") tap("x") wait(.1) walk() press("a") wait(1.6) check("light held into lesson 2 works", view.room == 2 and view.run.lit) lift("a") tap("start") wait(.1)
  if view.mode == "over" then wait(.7) tap("a") end
  local s2 = view.run local c2 = s2.charge press("a") lift("a") wait(.5) check("a tap inside one frame still lights", s2.charge < c2 or s2.over)
  tap("start") press("start") press("a") coroutine.yield() coroutine.yield() lift("a") coroutine.yield() lift("start") wait(.1) check("start isn't counted twice", view.mode ~= "pause")
  local h = view.hits for i = 1, 60 do love.gamepadaxis(nil, "leftx", .7) love.gamepadaxis(nil, "lefty", i % 2 == 0 and .71 or .69) coroutine.yield() end love.gamepadaxis(nil, "leftx", 0) love.gamepadaxis(nil, "lefty", 0)
  check("a shaky diagonal stick doesn't rattle walls (" .. view.hits - h .. " hits)", view.hits - h <= 2) coroutine.yield()
  if view.mode == "over" then wait(.7) tap("a") end tap("start") tap("x") wait(.1) tap("start") wait(.1)
  h = view.hits for i = 1, 60 do love.gamepadaxis(nil, "leftx", i % 2 == 0 and -.51 or -.49) coroutine.yield() end love.gamepadaxis(nil, "leftx", 0)
  check("a half-tilted stick doesn't rattle walls (" .. view.hits - h .. " hits)", view.hits - h == 1 and not view.room) wait(1.5)
  -- long soak with random buttons
  local names = { "dpup", "dpdown", "dpleft", "dpright", "a", "b", "leftshoulder", "start", "x", "y", "back" } local down = {}
  local ends, m0 = 0, collectgarbage("count")
  for i = 1, 36000 do
    local b = names[love.math.random(#names)]
    if love.math.random() < .15 then if down[b] then lift(b) down[b] = nil else press(b) down[b] = true end end
    local before = view.mode SKIP = i % 600 ~= 0 coroutine.yield()
    if view.mode == "over" and before ~= "over" then ends = ends + 1 end
  end
  collectgarbage() check(("10 minutes of random buttons, %d endings, memory %d to %d KB"):format(ends, m0, collectgarbage("count")), collectgarbage("count") < m0 + 4000)
  SKIP = false
end
require("game_main")
local load, update = love.load, love.update
local co, spent, frames, worst = nil, 0, 0, 0
function love.load()
  input, draw, save = require("input"), require("draw"), require("save")
  realFrame = draw.frame
  draw.frame = function(v, dt) view = v if SKIP then return end local t = love.timer.getTime() realFrame(v, dt) t = love.timer.getTime() - t spent, frames, worst = spent + t, frames + 1, math.max(worst, t) end
  load() co = coroutine.create(script)
end
function love.update()
  for _ = 1, SKIP and 200 or 1 do
    update(1 / 60)
    local ok, err = coroutine.resume(co)
    if not ok then print("FAIL  " .. tostring(err)) love.event.quit(1) return end
    if coroutine.status(co) == "dead" then print(("draw: %.2f ms average, %.2f ms worst, over %d frames"):format(spent / frames * 1000, worst * 1000, frames)) love.event.quit(FAILED and 1 or 0) return end
    if not SKIP then break end
  end
end
