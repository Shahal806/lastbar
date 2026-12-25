-- Opens the game at whatever screen size it finds and saves one picture.
require("game_main")
local update, n = love.update, 0
function love.update()
  update(1 / 60)
  n = n + 1
  if n == 20 then love.gamepadpressed(nil, "a") end
  if n == 60 then
    local w, h = love.graphics.getDimensions()
    love.graphics.captureScreenshot(function(d)
      local f = io.open(os.getenv("SHOTS") .. "/size_" .. w .. "x" .. h .. ".png", "wb")
      f:write(d:encode("png"):getString())
      f:close()
    end)
  end
  if n > 64 then
    print(love.graphics.getDimensions())
    love.event.quit()
  end
end
