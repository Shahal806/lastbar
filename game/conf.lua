function love.conf(t)
  t.identity = "lastbar"
  t.version = "11.5"
  t.window.title = "Last Bar"
  t.window.icon = "icon.png"
  if love._os == "Windows" or love._os == "OS X" then
    t.window.width = 960
    t.window.height = 720
    t.window.minwidth = 320
    t.window.minheight = 240
    t.window.resizable = true
  else
    t.window.width = 0 -- 0 means the size of the screen
    t.window.height = 0
    t.window.fullscreen = true
  end
  t.window.fullscreentype = "desktop"
  t.modules.physics = false
  t.modules.video = false
  t.modules.touch = false
end
