-- Every sound is generated here when the game starts.
local S = {}
local RATE = 22050
local bank, hum = {}, nil

local function make(length, wave)
  local n = math.floor(RATE * length)
  local data = love.sound.newSoundData(n, RATE, 16, 1)
  for i = 0, n - 1 do
    data:setSample(i, math.max(-1, math.min(1, wave(i / RATE, i / n))))
  end
  return love.audio.newSource(data, "static")
end

-- A tone that slides from one pitch to another and dies away.
local function tone(from, to, length, volume, square)
  local phase = 0
  return make(length, function(_, k)
    phase = phase + from * (to / from) ^ k / RATE
    local v = math.sin(phase * 2 * math.pi)
    if square then v = v > 0 and .6 or -.6 end
    return v * volume * (1 - k) ^ 2
  end)
end

-- Filtered noise: a high "bright" is a hiss, a low one is a thud.
local function hiss(length, bright, volume)
  local last = 0
  return make(length, function(_, k)
    last = last + (love.math.random() * 2 - 1 - last) * bright
    return last * volume * (1 - k) ^ 2
  end)
end

function S.load()
  if not (love.audio and love.sound) then return end
  bank.step = { hiss(.06, .25, .5) }
  bank.knock = { tone(120, 45, .16, .7), hiss(.1, .12, .9) }
  bank.creep = { hiss(.12, .5, .16) }
  bank.beat = { tone(62, 38, .13, 1) }
  bank.beat2 = { tone(55, 34, .13, .7) }
  bank.flat = { tone(300, 40, .9, .5) }
  bank.caught = { tone(700, 60, .6, .4, true), hiss(.3, .8, .6) }
  bank.won = {}
  for i, f in ipairs({ 392, 523, 659, 784 }) do bank.won[i] = tone(f, f, .22, .3, true) end
  hum = make(1, function(t) return (math.sin(t * 200 * math.pi) + .5 * math.sin(t * 400 * math.pi)) * .06 end)
  hum:setLooping(true)
end

function S.play(name, volume)
  for _, src in ipairs(bank[name] or {}) do
    src:stop()
    src:setVolume(volume or 1)
    src:play()
  end
end

-- The win jingle is four notes, one after another.
local queue = 0
function S.jingle() queue = 1 end

local wait, second, loud = 0, nil, 0
function S.beat(volume) S.play("beat", volume); second, loud = .15, volume end

function S.update(dt, humming)
  if not hum then return end
  if humming ~= hum:isPlaying() then
    if humming then hum:play() else hum:stop() end
  end
  if second then
    second = second - dt
    if second <= 0 then second = nil; S.play("beat2", loud) end
  end
  if queue > 0 then
    wait = wait - dt
    if wait <= 0 then
      bank.won[queue]:play()
      wait, queue = .09, queue < 4 and queue + 1 or 0
    end
  end
end

return S
