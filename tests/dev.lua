-- Recorder for test sessions on a real device. Not part of the released zip.
-- Copy it into gamedata/ and play: results go to log.txt, pictures to the save folder.
io.stdout:setvbuf("line")
local draw = require("draw")
local sound = require("sound")
local frame, playSound = draw.frame, sound.play
local last, shots, litNow, heard = "", 0, 0, {}
local t = { n = 0, lit = 0, ms = 0, litMs = 0, worst = 0, slow = 0, from = love.timer.getTime() }

local function say(...) print("LASTBAR " .. string.format(...)) end

local w, h = love.graphics.getDimensions()
say("screen %dx%d, renderer %s, jit %s", w, h, table.concat({ love.graphics.getRendererInfo() }, " / "), tostring(jit.status()))

function sound.play(name, volume)
  playSound(name, volume)
  if not heard[name] then
    heard[name] = true
    say("sound %s, playing sources %d, volume %.2f", name, love.audio.getActiveSourceCount(), love.audio.getVolume())
  end
end

local function report(v)
  local seconds = love.timer.getTime() - t.from
  if t.n < 30 then return end
  say("speed %.1f fps, draw %.1f ms, with light %.1f ms, worst %.1f ms, frames over 25 ms: %d of %d",
    t.n / seconds, t.ms / t.n, t.lit > 0 and t.litMs / t.lit or 0, t.worst, t.slow, t.n)
  t = { n = 0, lit = 0, ms = 0, litMs = 0, worst = 0, slow = 0, from = love.timer.getTime() }
end

function draw.frame(v, dt)
  local a = love.timer.getTime()
  frame(v, dt)
  local ms = (love.timer.getTime() - a) * 1000
  local lit = v.mode == "play" and v.run.lit
  t.n, t.ms, t.worst = t.n + 1, t.ms + ms, math.max(t.worst, ms)
  if dt > .025 then t.slow = t.slow + 1 end
  if lit then t.lit, t.litMs = t.lit + 1, t.litMs + ms end

  local now = ("%s %s"):format(v.mode, v.room and "lesson " .. v.room or "level " .. (v.level or 0))
  if now ~= last then
    last = now
    report(v)
    if v.mode == "over" then
      say("%s: %s %s, battery %.0f, light %.1f s, wall hits %d, steps %d", now, v.run.over, v.run.how or "", v.run.charge, v.litFor, v.hits, #v.run.trail - 1)
    else
      say("%s", now)
    end
  end

  -- One picture per maze, once the light has been on for a moment.
  litNow = (lit and not v.room and not v.line) and litNow + dt or 0
  if litNow > .3 and shots < 8 and v.run ~= v.pictured then
    v.pictured, shots = v.run, shots + 1
    love.graphics.captureScreenshot("shot" .. shots .. ".png")
    say("picture shot%d.png", shots)
  end
end
