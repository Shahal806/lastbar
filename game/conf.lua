function love.conf(t)
  t.identity = "lastbar"
  t.version = "11.5"
  t.window.title = "Last Bar"
  t.window.width = 0 -- 0 means the size of the screen
  t.window.height = 0
  t.window.fullscreen = true
  t.window.fullscreentype = "desktop"
  t.modules.physics = false
  t.modules.video = false
  t.modules.touch = false
end
