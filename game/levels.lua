-- Ten levels. Every number moves in a straight line from the first to the last.
local L = { count = 10 }

function L.get(n)
  local function mix(a, b) return a + (b - a) * (n - 1) / 9 end
  local function whole(a, b) return math.floor(mix(a, b) + .5) end
  return {
    drain = mix(8, 12.5),     -- battery per second of light
    knock = whole(6, 15),     -- battery per unseen wall hit
    noise = whole(2, 8),      -- steps the creature takes after hearing one
    hunt = mix(.5, .25),      -- seconds per creature step in the light
    range = whole(52, 36),    -- how far the light reaches
    near = whole(22, 34),     -- shortest and longest way to the charger
    far = whole(32, 54),
    blind = whole(6, 10),     -- walls a perfect blind walker would hit
    loops = .6,
  }
end

return L
