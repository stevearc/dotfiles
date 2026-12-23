log = hs.logger.new("stevearc")
log.setLogLevel(5)

function dump(v)
  local ret = hs.inspect.inspect(v)
  log.d(ret)
  return ret
end

sa = hs.alert.show

hs.window.animationDuration = 0

-- Hot reload config
function reloadConfig(files)
  doReload = false
  for _, file in pairs(files) do
    if file:sub(-4) == ".lua" then
      doReload = true
    end
  end
  if doReload then
    hs.reload()
  end
end
myWatcher = hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", reloadConfig):start()
hs.alert.show("Config loaded")

--Predicate that checks if a window belongs to a screen
function isInScreen(screen, win) return win:screen() == screen end

-- Thumbnails require snapshotting every window on each keypress, which is the
-- main source of lag. Windows that can't be snapshotted render as a big X.
hs.window.switcher.ui.showThumbnails = false
hs.window.switcher.ui.showSelectedThumbnail = false

-- include minimized/hidden windows, current Space & screen only
local function newSwitcherFilter(screenId)
  return hs.window.filter
    .new({})
    :setCurrentSpace(true)
    :setScreens(screenId)
    -- Skip untitled windows (invisible helper/utility windows from Electron apps, etc.)
    :setDefaultFilter({ allowRoles = "AXStandardWindow", allowTitles = 1 })
end

local switchers = setmetatable({}, {
  __index = function(t, key)
    local switcher = hs.window.switcher.new(newSwitcherFilter(key))
    rawset(t, key, switcher)
    return switcher
  end,
})

local function currentSwitcher()
  local win = hs.window.focusedWindow()
  local screen = win and win:screen() or hs.screen.mainScreen()
  return switchers[screen:id()]
end

-- Build switchers up front so the first keypress doesn't pay the windowfilter startup cost
for _, screen in ipairs(hs.screen.allScreens()) do
  local _ = switchers[screen:id()]
end

hs.hotkey.bind("cmd", "`", function() currentSwitcher():next() end)

hs.hotkey.bind("cmd-shift", "`", function() currentSwitcher():previous() end)

function focusScreen(screen)
  --Get windows within screen, ordered from front to back.
  --If no windows exist, bring focus to desktop. Otherwise, set focus on
  --front-most application window.
  local windows = hs.fnutils.filter(hs.window.orderedWindows(), hs.fnutils.partial(isInScreen, screen))

  local windowToFocus = #windows > 0 and windows[1] or hs.window.desktop()
  windowToFocus:focus()

  -- Move mouse to center of screen
  local pt = hs.geometry.rectMidPoint(screen:fullFrame())
  hs.mouse.absolutePosition(pt)
end

-- for i=1,3 do
--   hs.hotkey.bind({'cmd', 'shift'},string.format("%d", i),function()
--     -- TODO this doesn't seem to work for space 2, also moving to space 4
--     -- conflicts with screenshot region
--     -- cmd+shift+2 conflicts with stop screenflow
--     hs.spaces.moveWindowToSpace(hs.window.focusedWindow(), i)
--   end)
-- end

-- Log the windows the switcher would show, to help track down bogus entries
hs.hotkey.bind({ "cmd", "shift" }, "d", function()
  local win = hs.window.focusedWindow()
  local screen = win and win:screen() or hs.screen.mainScreen()
  for _, w in ipairs(newSwitcherFilter(screen:id()):getWindows()) do
    log.i(
      string.format(
        "%s | %q | role=%s subrole=%s standard=%s visible=%s minimized=%s size=%s",
        w:application() and w:application():name(),
        w:title(),
        w:role(),
        w:subrole(),
        w:isStandard(),
        w:isVisible(),
        w:isMinimized(),
        w:size()
      )
    )
  end
  hs.toggleConsole()
end)

hs.hotkey.bind({ "cmd", "shift" }, "c", function() hs.toggleConsole() end)

hs.hotkey.bind({ "cmd" }, "h", function()
  local win = hs.window.focusedWindow()
  local screen = win:screen()
  focusScreen(screen:previous())
end)

hs.hotkey.bind({ "cmd" }, "l", function()
  local win = hs.window.focusedWindow()
  local screen = win:screen()
  focusScreen(screen:next())
end)

-- hs.hotkey.bind({'cmd', 'ctrl'}, 'h', function()
--   local win = hs.window.focusedWindow()
--   local screen = win:screen()
--   win:move(win:frame():toUnitRect(screen:frame()), screen:previous(), true, 0)
-- end)
--
-- hs.hotkey.bind({'cmd', 'ctrl'}, 'l', function()
--   local win = hs.window.focusedWindow()
--   local screen = win:screen()
--   win:move(win:frame():toUnitRect(screen:frame()), screen:next(), true, 0)
-- end)

-- hs.hotkey.bind({"cmd"}, "Left", function()
--   local win = hs.window.focusedWindow()
--   local f = win:frame()
--   local screen = win:screen()
--   local max = screen:frame()
--
--   f.x = max.x
--   f.y = max.y
--   f.w = max.w / 2
--   f.h = max.h
--   win:setFrame(f)
-- end)
--
-- hs.hotkey.bind({"cmd"}, "Right", function()
--   local win = hs.window.focusedWindow()
--   local f = win:frame()
--   local screen = win:screen()
--   local max = screen:frame()
--
--   f.x = max.x + (max.w / 2)
--   f.y = max.y
--   f.w = max.w / 2
--   f.h = max.h
--   win:setFrame(f)
-- end)

hs.hotkey.bind({ "cmd" }, "m", function()
  local win = hs.window.focusedWindow()
  win:maximize()
end)
