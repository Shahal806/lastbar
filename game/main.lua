-- Last Bar. A dark maze where the battery is the only light.
local maze = require("maze")
local rules = require("rules")
local lessons = require("lessons")
local levels = require("levels")
local input = require("input")
local draw = require("draw")
local sound = require("sound")
local save = require("save")

local v = { mode = "title", clock = 0, litFor = 0, hits = 0, ouch = 0, pulse = 0, shake = 0, best = 0, next = 1, open = 1 }
local beat, endAt, wasLight, armed = 0, 0, false, true
local WHY = { light = "IT REACHED YOU IN YOUR LIGHT", noise = "IT HEARD YOU HIT A WALL", walked = "YOU WALKED INTO IT" }

local function reset(run)
  v.run, v.mode = run, "play"
  v.litFor, v.hits, v.ouch, beat = 0, 0, 0, 0
  armed = false
  input.used()
  draw.dark()
end

local function newMaze()
  local t = levels.get(v.next)
  v.room, v.free, v.level, v.line = nil, nil, v.next, "LEVEL " .. v.next
  local g, p, goal, m = maze.make(love.math.random, t)
  reset(rules.start(g, p, goal, m, false, t))
  v.began = v.clock
end

local function lesson(i)
  v.room, v.free, v.line = i, lessons[i].free, lessons[i].say
  local g, p, goal, m = lessons.make(i)
  reset(rules.start(g, p, goal, m, v.free))
end

local function graduate()
  save.seen = true
  save.write()
  newMaze()
end

local function finish()
  local s = v.run
  v.mode, endAt = "over", v.clock
  if s.over == "won" then
    local left = math.max(1, math.floor(s.charge + .5))
    v.line = ("%d%% LEFT"):format(left)
    if v.room then
      v.line = v.room < #lessons and "GOOD. NEXT LESSON" or "NOW A REAL MAZE. SCORE: BATTERY LEFT"
    else
      if left > save.best[v.level] then
        save.best[v.level] = left
        v.line = v.line .. ". NEW BEST"
      end
      if v.level == levels.count then v.line = v.line .. ". THE LAST LEVEL!" end
      v.next = math.min(levels.count, v.level + 1)
      save.open = math.max(save.open, v.next)
      v.open = save.open
      save.write()
    end
    sound.jingle()
  elseif s.over == "flat" then
    v.line = ("LIGHT ON %.1fS, WALL HITS: %d"):format(v.litFor, v.hits)
  else
    v.line = WHY[s.how]
  end
  v.best = save.best[v.level or 1]
  input.used()
end

-- Left and right pick any level reached so far.
local function choose()
  v.next = math.max(1, math.min(v.open, v.next + input.choose()))
end

local function play(dt, light)
  local s = v.run
  if not v.room and v.line and v.clock - v.began > 2 then v.line = nil end
  local idle = not s.move or s.move.k + dt / rules.step >= 1
  rules.tick(s, dt, input.dirs(), light and armed and not s.free)
  if s.lit then v.litFor = v.litFor + dt end
  if idle then input.used() end
  local far = maze.distances(s.g, s.p.x, s.p.y)[maze.at(s.m.x, s.m.y)]
  beat = beat - dt
  if far >= 0 and far <= 12 and beat <= 0 then
    beat, v.pulse = .32 + far * .07, .12
    sound.beat(1 - far / 14)
  end
  for i, e in ipairs(s.events) do
    if e ~= "won" then sound.play(e) end
    if e == "knock" and not s.lit and not s.free then v.hits, v.ouch = v.hits + 1, .8 end
    if e == "knock" then v.shake = .12 elseif e == "caught" then v.shake = .3 end
    s.events[i] = nil
  end
  if s.over then finish() end
end

function love.load()
  love.mouse.setVisible(false)
  draw.load()
  sound.load()
  save.load()
  v.next, v.open = save.open, save.open
  v.run = rules.start(maze.make(love.math.random, levels.get(1)))
end

function love.update(dt)
  dt = math.min(dt, .05)
  v.clock = v.clock + dt
  v.pulse, v.shake, v.ouch = v.pulse - dt, v.shake - dt, v.ouch - dt
  local light = input.light()
  local pressed = light and not wasLight
  local start, help = input.menu()
  if not light then armed = true end

  if help and v.mode ~= "play" then
    lesson(1)
  elseif v.mode == "title" then
    choose()
    if pressed or start then
      if save.seen then newMaze() else lesson(1) end
    end
  elseif v.mode == "pause" then
    if pressed or start then
      v.mode, armed = "play", false
      input.dropStart()
      input.used()
    end
  elseif v.mode == "over" and v.room then
    if start then
      graduate()
    elseif v.clock - endAt > (v.run.over == "won" and 1.1 or 2.2) then
      if v.run.over ~= "won" then
        lesson(v.room)
        armed = true
      elseif v.room < #lessons then
        lesson(v.room + 1)
        armed = true
      else
        graduate()
        armed = true
      end
    end
  elseif v.mode == "over" then
    choose()
    if (pressed or start) and v.clock - endAt > .6 then newMaze() end
  elseif start and v.room then
    graduate()
  elseif start then
    v.mode = "pause"
  else
    play(dt, light)
  end
  wasLight = light
  sound.update(dt, v.mode == "play" and v.run.lit)
  draw.frame(v, dt)
end

function love.draw() draw.show(v.shake > 0) end

function love.keypressed(k, _, again)
  if again then return end
  if k == "f11" then return love.window.setFullscreen(not love.window.getFullscreen()) end
  input.key(k, true)
end
function love.keyreleased(k) input.key(k, false) end
function love.gamepadpressed(_, b) input.button(b, true) end
function love.gamepadreleased(_, b) input.button(b, false) end
function love.gamepadaxis(_, axis, value) input.axis(axis, value) end
function love.joystickremoved() input.clear() end
function love.focus(on)
  if on then return end
  input.clear()
  if v.mode == "play" and not v.room then v.mode = "pause" end
end

-- Test sessions only: tests/dev.lua is not in the released zip.
if love.filesystem.getInfo("dev.lua") then
  local load = love.load
  function love.load()
    load()
    require("dev")
  end
end
