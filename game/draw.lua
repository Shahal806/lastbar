-- Paints the whole game on a 160x120 picture, then scales it to the screen.
local maze = require("maze")
local input = require("input")
local ffi = require("ffi")
local D = {}
local W, H, OX, OY = 160, 120, 4, 15
local NIGHT, DIM, STRAW, RED = 0, 1, 2, 3
local INK = { [0] = { 27, 18, 48 }, { 91, 70, 136 }, { 246, 223, 164 }, { 229, 72, 77 } }

local BAYER = { [0] = 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 }
for i = 0, 15 do BAYER[i] = (BAYER[i] + .5) / 16 end

local FONT = {
  A = "010101111101101", B = "110101110101110", C = "011100100100011", D = "110101101101110", E = "111100110100111",
  F = "111100110100100", G = "011100101101011", H = "101101111101101", I = "111010010010111", J = "001001001101010",
  K = "101101110101101", L = "100100100100111", M = "101111111101101", N = "110101101101101", O = "010101101101010",
  P = "110101110100100", Q = "010101101110011", R = "110101110101101", S = "011100010001110", T = "111010010010010",
  U = "101101101101111", V = "101101101101010", W = "101101111111101", X = "101101010101101", Y = "101101010010010",
  Z = "111001010100111", ["0"] = "010101101101010", ["1"] = "010110010010111", ["2"] = "110001010100111",
  ["3"] = "110001010001110", ["4"] = "101101111001001", ["5"] = "111100110001110", ["6"] = "011100111101111",
  ["7"] = "111001010010010", ["8"] = "111101111101111", ["9"] = "111101111001110", ["."] = "000000000000010",
  [","] = "000000000010100", [":"] = "000010000010000", ["-"] = "000000111000000", ["<"] = "001010100010001", [">"] = "100010001010100", ["+"] = "000010111010000",
  ["!"] = "010010010000010", ["%"] = "101001010100101", ["/"] = "001001010100100", [" "] = "000000000000000",
}
local HERO = { ".oooo.", "oooooo", "oeooeo", "oooooo", ".oooo.", ".o..o." }
local THING = { "r..rr..r", ".rrrrrr.", "rrerrerr", "rrrrrrrr", "rnrnrnrr", "rrrrrrrr", "r.rr.r.r" }
local PLUG = { ".o..o.", ".o..o.", "oooooo", "oooooo", ".oooo.", "..oo..", "..oo.." }

local buf = ffi.new("uint8_t[?]", W * H)
local glow = ffi.new("float[?]", W * H)
local image, texture, bytes
local RAYS, cosines, sines = 720, {}, {}
for a = 0, RAYS - 1 do cosines[a], sines[a] = math.cos(a * math.pi / 360), math.sin(a * math.pi / 360) end

function D.load()
  image = love.image.newImageData(W, H)
  bytes = ffi.cast("uint8_t *", image:getFFIPointer())
  texture = love.graphics.newImage(image)
  texture:setFilter("nearest", "nearest")
end

function D.dark() ffi.fill(glow, ffi.sizeof(glow)) end

local function put(x, y, c)
  x, y = math.floor(x), math.floor(y)
  if x >= 0 and y >= 0 and x < W and y < H then buf[y * W + x] = c end
end
local function rect(x, y, w, h, c)
  for j = 0, h - 1 do
    for i = 0, w - 1 do put(x + i, y + j, c) end
  end
end
local function sprite(rows, x, y, inks)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local c = inks[row:sub(i, i)]
      if c then put(x + i - 1, y + j - 1, c) end
    end
  end
end

function D.width(s, k) return (#s * 4 - 1) * (k or 1) end
local function text(s, x, y, c, k)
  k = k or 1
  for n = 1, #s do
    local g = FONT[s:sub(n, n)]
    for i = 0, 14 do
      if g:byte(i + 1) == 49 then rect(x + ((n - 1) * 4 + i % 3) * k, y + math.floor(i / 3) * k, k, k, c) end
    end
  end
end
local function centred(s, y, c, k) text(s, math.floor((W - D.width(s, k)) / 2), y, c, k) end

-- Light travels in straight lines and stops inside the first wall it meets.
local function castLight(g, cx, cy, range)
  D.dark()
  for a = 0, RAYS - 1 do
    local c, s, deep = cosines[a], sines[a], 0
    for n = 0, math.floor(range / .7) do
      local r = n * .7
      local x, y = math.floor(cx + c * r), math.floor(cy + s * r)
      local tx, ty = math.floor((x - OX) / 8), math.floor((y - OY) / 8)
      if tx < 0 or ty < 0 or tx >= maze.W or ty >= maze.H then break end
      local v, i = 1 - r / range, y * W + x
      if v > glow[i] then glow[i] = v end
      if g[ty * maze.W + tx] == 1 then
        deep = deep + 1
        if deep > 7 then break end
      end
    end
  end
end

-- Lesson 1 is fully lit: every open tile and the walls next to it.
local function lightAll(g)
  D.dark()
  for y = 0, maze.H - 1 do
    for x = 0, maze.W - 1 do
      local near = false
      for j = -1, 1 do
        for i = -1, 1 do
          if x + i >= 0 and x + i < maze.W and g[maze.at(x + i, y + j)] == 0 then near = true end
        end
      end
      if near then
        for j = 0, 7 do
          for i = 0, 7 do glow[(OY + y * 8 + j) * W + OX + x * 8 + i] = 1 end
        end
      end
    end
  end
end

local function paintMaze(g, shown)
  for y = OY, OY + maze.H * 8 - 1 do
    for x = OX, OX + maze.W * 8 - 1 do
      local u, v = x - OX, y - OY
      local light, dot = glow[y * W + x] * 2.1, BAYER[(y % 4) * 4 + x % 4]
      if g[math.floor(v / 8) * maze.W + math.floor(u / 8)] == 1 then
        local seam = v % 4 == 3 or (u + (v % 8 >= 4 and 4 or 0)) % 8 == 7
        if shown or (light > dot and not (seam and light > .5)) then buf[y * W + x] = DIM end
      elseif not shown and light > dot then
        buf[y * W + x] = STRAW
      end
    end
  end
end

local function battery(charge, alarm, blink)
  local low = charge <= 25
  local edge = alarm and RED or DIM
  rect(4, 2, 148, 10, edge)
  rect(152, 5, 3, 4, edge)
  rect(5, 3, 146, 8, NIGHT)
  for n = 0, 3 do
    local w = math.floor(math.max(0, math.min(1, charge / 25 - n)) * 34 + .5)
    if w > 0 and not (low and blink) then rect(6 + n * 36, 4, w, 6, low and RED or STRAW) end
  end
end

local function lamped(x, y) return glow[math.floor(y) * W + math.floor(x)] > .12 end

local function people(v, s, hx, hy)
  local shown = v.mode == "over"
  local gx, gy = OX + s.goal.x * 8, OY + s.goal.y * 8
  if v.free and not shown and v.clock % 1 > .55 then
    -- off half of the blink
  elseif shown or lamped(gx + 4, gy + 4) then
    sprite(PLUG, gx + 1, gy, { o = shown and STRAW or NIGHT })
  elseif v.clock % 1 < .55 then
    rect(gx + 3, gy + 3, 2, 2, STRAW)
  end
  if not s.alone then
    local k = math.min(1, s.stride / .18)
    local mx = math.floor(OX + (s.m.px + (s.m.x - s.m.px) * k) * 8)
    local my = math.floor(OY + (s.m.py + (s.m.y - s.m.py) * k) * 8)
    if shown or lamped(mx + 4, my + 4) then
      sprite(THING, mx, my, { r = RED, e = STRAW, n = NIGHT })
    elseif s.lit or s.heard > 0 or s.stride < .5 then
      rect(mx + 2, my + 2, 1, 2, RED)
      rect(mx + 5, my + 2, 1, 2, RED)
    end
  end
  if s.over ~= "caught" then
    local inks = { e = STRAW }
    if shown then
      inks = { o = STRAW, e = NIGHT }
    elseif glow[math.floor(hy) * W + math.floor(hx)] > .4 then
      inks = { o = NIGHT, e = STRAW }
    end
    sprite(HERO, hx - 3, hy - 3, inks)
  end
end

local function hints(v, s, hx, hy)
  local on = v.clock % 1 < .6
  if v.room then
    local skip = input.keys and "ENTER: SKIP" or "START: SKIP"
    text(skip, 153 - D.width(skip), 15, STRAW)
  end
  if v.room == 1 and #s.trail < 4 then
    rect(20, 86, 30, 10, STRAW)
    rect(30, 76, 10, 30, STRAW)
    if on then rect(43, 89, 4, 4, RED) end
  elseif v.room == 2 and v.litFor == 0 and on then
    local key = input.keys and "SPACE" or "A"
    local w = D.width(key)
    rect(hx - math.floor(w / 2) - 4, hy - 19, w + 8, 11, RED)
    text(key, hx - math.floor(w / 2), hy - 16, STRAW)
  end
  if v.ouch > 0 then
    text("-" .. s.t.knock, math.min(W - 13, hx + 4), math.max(16, hy - 12 - (.8 - v.ouch) * 6), RED)
  end
end

local BUTTONS = { { "D-PAD OR STICK", "WALK" }, { "HOLD A, B, L1, R1", "LIGHT" }, { "X OR Y", "HOW TO PLAY" },
  { "START", "GO ON" }, { "SELECT + START", "QUIT" } }
local KEYBOARD = { { "ARROWS OR WASD", "WALK" }, { "HOLD SPACE", "LIGHT" }, { "H", "HOW TO PLAY" },
  { "ENTER", "GO ON" }, { "F11", "FULL SCREEN" } }

local function pause()
  rect(14, 24, 132, 78, DIM)
  rect(15, 25, 130, 76, NIGHT)
  centred("PAUSED", 30, STRAW, 2)
  for i, row in ipairs(input.keys and KEYBOARD or BUTTONS) do
    local y = 38 + i * 10
    text(row[1], 21, y, STRAW)
    text(row[2], 139 - D.width(row[2]), y, STRAW)
  end
end

-- v is the view: mode, run, room, clock, litFor, ouch, pulse, shake, line, best,
-- next (the level A starts) and open (the highest one reached).
function D.frame(v, dt)
  ffi.fill(buf, W * H)
  local s = v.run
  local k, fx, fy = 1, s.p.x, s.p.y
  if s.move then k, fx, fy = s.move.k, s.move.x, s.move.y end
  local hx = OX + (fx + (s.p.x - fx) * k) * 8 + 4
  local hy = OY + (fy + (s.p.y - fy) * k) * 8 + 4
  if v.mode == "title" then
    castLight(s.g, 80 + 56 * math.sin(v.clock * .7), 76 + 26 * math.sin(v.clock * 1.1), 40)
  elseif v.mode == "play" and v.free then
    lightAll(s.g)
  elseif v.mode == "play" and s.lit then
    castLight(s.g, hx, hy, s.t.range * (.97 + .03 * math.sin(v.clock * 31)))
  elseif v.mode ~= "pause" then
    local fade = math.exp(-dt * 6)
    for i = 0, W * H - 1 do glow[i] = glow[i] * fade end
  end
  paintMaze(s.g, v.mode == "over")
  if v.mode == "title" then
    rect(10, 34, 140, 32, NIGHT)
    centred("LAST BAR", 40, STRAW, 4)
    rect(0, 91, W, 29, NIGHT)
    centred((v.next > 1 and "< " or "  ") .. "LEVEL " .. v.next .. (v.next < v.open and " >" or "  "), 94, STRAW)
    centred(input.keys and "PRESS SPACE TO START" or "PRESS A TO START", 103, STRAW)
    centred(input.keys and "H: HOW TO PLAY" or "X: HOW TO PLAY", 111, STRAW)
  else
    if v.mode == "over" then
      for _, t in ipairs(s.trail) do rect(OX + t[1] * 8 + 3, OY + t[2] * 8 + 3, 2, 2, STRAW) end
    end
    people(v, s, hx, hy)
    if v.mode == "play" then hints(v, s, hx, hy) end
    if v.mode == "over" then
      local word = ({ won = "CHARGED", flat = "FLAT", caught = "CAUGHT" })[s.over]
      text(word, 4, 2, s.over == "won" and STRAW or RED, 2)
      local a = v.room and "" or "BEST " .. v.best .. "%"
      local b = v.room and "" or (v.next > 1 and "< " or "") .. (input.keys and "SPACE" or "A") .. ": LEVEL " .. v.next .. (v.next < v.open and " >" or "")
      text(a, 155 - D.width(a), 1, STRAW)
      text(b, 155 - D.width(b), 8, STRAW)
    else
      battery(s.charge, v.pulse > 0, v.clock % .5 > .38)
    end
    if v.line then
      local line = input.keys and v.line:gsub("HOLD A ", "HOLD SPACE ") or v.line
      rect(0, 111, W, 9, v.mode == "over" and DIM or NIGHT)
      centred(line, 113, STRAW)
    end
    if v.mode == "pause" then pause() end
  end
  for i = 0, W * H - 1 do
    local c = INK[buf[i]]
    bytes[i * 4], bytes[i * 4 + 1], bytes[i * 4 + 2], bytes[i * 4 + 3] = c[1], c[2], c[3], 255
  end
  texture:replacePixels(image)
end

function D.show(shake)
  local sw, sh = love.graphics.getDimensions()
  local k = math.min(sw / W, sh / H)
  if k >= 1 then k = math.floor(k) end
  local x = math.floor((sw - W * k) / 2)
  if shake then x = x + (love.math.random() < .5 and -k or k) end
  love.graphics.clear(INK[0][1] / 255, INK[0][2] / 255, INK[0][3] / 255)
  love.graphics.draw(texture, x, math.floor((sh - H * k) / 2), 0, k, k)
end

return D
