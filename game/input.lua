-- Buttons, sticks and keyboard. Everything ends up as "held directions" and "light".
local I = { armed = true }
-- On a computer the screen names keys until a gamepad is used. Handhelds always name buttons.
local computer = love.system.getOS() == "Windows" or love.system.getOS() == "OS X"
I.keys = computer
local DIR = { up = { 0, -1 }, right = { 1, 0 }, down = { 0, 1 }, left = { -1, 0 } }
local KEYS = { up = "up", down = "down", left = "left", right = "right", w = "up", s = "down", a = "left", d = "right" }
local PAD = { dpup = "up", dpdown = "down", dpleft = "left", dpright = "right" }
local LIGHT = { a = true, b = true, leftshoulder = true, rightshoulder = true, space = true }
local held, lights, stick = {}, {}, {}
local tapped, start, help
local selectDown, startDown, flash

function I.clear()
  held, lights, stick, tapped = {}, {}, {}, nil
  selectDown, startDown, flash = nil, nil, nil
end

local function press(id, name)
  for _, h in ipairs(held) do
    if h.id == id then return end
  end
  table.insert(held, 1, { id = id, dir = DIR[name] })
  tapped = DIR[name]
end

local function lift(id)
  for i, h in ipairs(held) do
    if h.id == id then return table.remove(held, i) end
  end
end

function I.key(k, down)
  I.keys = computer
  if KEYS[k] then
    if down then press(k, KEYS[k]) else lift(k) end
  elseif k == "space" then
    lights.space = down or nil
    flash = down or flash
  elseif down and (k == "return" or k == "escape") then
    start = true
  elseif down and k == "h" then
    help = true
  end
end

function I.button(b, down)
  I.keys = false
  if PAD[b] then
    if down then press(b, PAD[b]) else lift(b) end
  elseif LIGHT[b] then
    lights["pad" .. b] = down or nil
    flash = down or flash
  elseif b == "back" then
    selectDown = down or nil
    startDown = nil
  elseif b == "start" then
    -- Counts when let go, so Select + Start (quit) never also means Start.
    if down then
      startDown = not selectDown
    else
      start, startDown = startDown or start, nil
    end
  elseif down and (b == "x" or b == "y") then
    help = true
  end
end

-- Either stick walks. They are swapped on some R36S units.
function I.axis(name, value)
  local side, axis = name:match("^(%a+)([xy])$")
  if side ~= "left" and side ~= "right" then return end
  local s = stick[side] or { x = 0, y = 0 }
  stick[side] = s
  s[axis] = value
  local want
  local ax, ay = math.abs(s.x), math.abs(s.y)
  if math.max(ax, ay) > (s.now and .35 or .5) then -- on at half tilt, off at a third
    -- Near a diagonal, stay with the current direction so it can't flicker.
    if s.now == "left" or s.now == "right" then ax = ax + .15 elseif s.now then ay = ay + .15 end
    if ax > ay then want = s.x > 0 and "right" or "left" else want = s.y > 0 and "down" or "up" end
  end
  if want ~= s.now then
    s.now = want
    lift("stick" .. side)
    if want then press("stick" .. side, want) end
  end
end

-- Read once a frame. Even the shortest tap counts.
function I.light()
  local on = next(lights) ~= nil or flash == true
  flash = nil
  return on
end

-- A quick tap still counts as one step.
function I.dirs()
  local t = {}
  for i, h in ipairs(held) do t[i] = h.dir end
  if #t == 0 and tapped then t[1] = tapped end
  return t
end

function I.used() tapped = nil end

-- Left or right, once per press. For choosing a level.
function I.choose()
  local x = tapped and tapped[1] or 0
  tapped = nil
  return x
end

-- Forget a Start press that hasn't been let go yet.
function I.dropStart() startDown = nil end

function I.menu()
  local a, b = start, help
  start, help = nil, nil
  return a, b
end

return I
