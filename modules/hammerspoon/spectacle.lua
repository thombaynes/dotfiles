-- Original Work Copyright (c) 2016 Miro Mannino
-- Modified Work Copyright (c) 2017 Rosco kalis
--   Modifications:
-- - Made original functionality work with Hyper Mode
-- - Added next/previous monitor functionality
-- - Added Fullscreen toggle functionality
-- Modified Work Copyright (c) 2025 Thom Baynes
--   Modifications:
-- - TODO

-- Permission is hereby granted, free of charge, to any person obtaining a copy of this
-- software and associated documentation files (the "Software"), to deal in the Software
-- without restriction, including without limitation the rights to use, copy, modify, merge,
-- publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons
-- to whom the Software is furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in all copies
-- or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED,
-- INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR
-- PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE
-- FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
-- OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
-- DEALINGS IN THE SOFTWARE.

hs.window.animationDuration = 0.0

-----------------------------------------------
-- Functionality
-----------------------------------------------

local profile = require "profile"

local sizes = {2, 3, 3/2}
local fullScreenSizes = {1, 4/3, 2}

-- Points on the right of the built-in screen that Hyper + F leaves empty (a broken strip of pixels on one laptop).
-- From the profile's SCREEN_GAP_RIGHT; 0 uses the whole width.
local SCREEN_GAP_RIGHT = tonumber(profile.SCREEN_GAP_RIGHT) or 0

-- Terminals snap their size to whole character cells, so a window set to a step can land a few points off it
local STEP_TOLERANCE = 20

local GRID = {w = 24, h = 24}
hs.grid.setGrid(GRID.w .. 'x' .. GRID.h)
hs.grid.MARGINX = 0
hs.grid.MARGINY = 0

local pressed = {
  up = false,
  down = false,
  left = false,
  right = false
}

function nextStep(dim, offs, cb)
  if hs.window.focusedWindow() then
    local axis = dim == 'w' and 'x' or 'y'
    local oppDim = dim == 'w' and 'h' or 'w'
    local oppAxis = dim == 'w' and 'y' or 'x'
    local win = hs.window.frontmostWindow()
    local id = win:id()
    local screen = win:screen()

    cell = hs.grid.get(win, screen)

    local nextSize = sizes[1]
    for i=1,#sizes do
      if cell[dim] == GRID[dim] / sizes[i] and
        (cell[axis] + (offs and cell[dim] or 0)) == (offs and GRID[dim] or 0)
        then
          nextSize = sizes[(i % #sizes) + 1]
        break
      end
    end

    cb(cell, nextSize)
    if cell[oppAxis] ~= 0 and cell[oppAxis] + cell[oppDim] ~= GRID[oppDim] then
      cell[oppDim] = GRID[oppDim]
      cell[oppAxis] = 0
    end

    hs.grid.set(win, cell, screen)
  end
end

local function isBuiltIn(screen)
  local name = screen:name() or ""
  return name:find("Built%-in") ~= nil or name == "Color LCD"
end

-- The screen's frame below the menu bar and beside the Dock, less the profile's gap on the built-in screen
local function usableFrame(screen)
  local area = screen:frame()
  if SCREEN_GAP_RIGHT > 0 and isBuiltIn(screen) then
    area.w = area.w - SCREEN_GAP_RIGHT
  end
  return area
end

-- Hyper + F: full (the usable frame), then 3/4, then 1/2, each centred in the usable frame
function nextFullScreenStep()
  local win = hs.window.focusedWindow()
  if not win then return end
  local area = usableFrame(win:screen())

  local function stepFrame(size)
    local w, h = area.w / size, area.h / size
    return hs.geometry.rect(area.x + (area.w - w) / 2, area.y + (area.h - h) / 2, w, h)
  end

  local current = win:frame()
  local nextSize = fullScreenSizes[1]
  for i, size in ipairs(fullScreenSizes) do
    local step = stepFrame(size)
    if math.abs(current.x - step.x) <= STEP_TOLERANCE and math.abs(current.y - step.y) <= STEP_TOLERANCE and
       math.abs(current.w - step.w) <= STEP_TOLERANCE and math.abs(current.h - step.h) <= STEP_TOLERANCE then
      nextSize = fullScreenSizes[(i % #fullScreenSizes) + 1]
      break
    end
  end

  win:setFrame(stepFrame(nextSize))
end

function fullDimension(dim)
  if hs.window.focusedWindow() then
    local win = hs.window.frontmostWindow()
    local id = win:id()
    local screen = win:screen()
    cell = hs.grid.get(win, screen)

    if (dim == 'x') then
      cell = '0,0 ' .. GRID.w .. 'x' .. GRID.h
    else
      cell[dim] = GRID[dim]
      cell[dim == 'w' and 'x' or 'y'] = 0
    end

    hs.grid.set(win, cell, screen)
  end
end

function prevMonitor()
  local win = hs.window.focusedWindow()
  local previousScreen = win:screen():previous()
  win:moveToScreen(previousScreen)
end

function nextMonitor()
  local win = hs.window.focusedWindow()
  local nextScreen = win:screen():next()
  win:moveToScreen(nextScreen)
end

-----------------------------------------------
-- Shortcut bindings
-----------------------------------------------

hyper:bind({}, "s", function()
  pressed.down = true
  if pressed.up then
    fullDimension('h')
  else
    nextStep('h', true, function(cell, nextSize)
      cell.y = GRID.h - GRID.h / nextSize
      cell.h = GRID.h / nextSize
    end)
  end
  hyper.triggered = true
end, function()
  pressed.down = false
end)

hyper:bind({}, "d", function()
  pressed.right = true
  if pressed.left then
    fullDimension('w')
  else
    nextStep('w', true, function(cell, nextSize)
      cell.x = GRID.w - GRID.w / nextSize
      cell.w = GRID.w / nextSize
    end)
  end
  hyper.triggered = true
end, function()
  pressed.right = false
end)

hyper:bind({}, "a", function()
  pressed.left = true
  if pressed.right then
    fullDimension('w')
  else
    nextStep('w', false, function(cell, nextSize)
      cell.x = 0
      cell.w = GRID.w / nextSize
    end)
  end
  hyper.triggered = true
end, function()
  pressed.left = false
end)

hyper:bind({}, "w", function()
  pressed.up = true
  if pressed.down then
      fullDimension('h')
  else
    nextStep('h', false, function(cell, nextSize)
      cell.y = 0
      cell.h = GRID.h / nextSize
    end)
  end
  hyper.triggered = true
end, function ()
  pressed.up = false
end)

hyper:bind({}, "f", function()
  nextFullScreenStep()
  hyper.triggered = true
end)

-- Hyper + P: screenshot the right half of the built-in screen (where the broken strip is) and open it in
-- Preview, to read what the strip hides. Needs Screen Recording permission for Hammerspoon: without it the
-- shot shows only the wallpaper: no windows and no menu bar icons.
hyper:bind({}, "p", function()
  hyper.triggered = true
  -- true asks macOS to show its permission prompt (or add Hammerspoon to the list) when it is missing
  if not hs.screenRecordingState(true) then
    hs.alert.show("Hyper + P needs Screen Recording for Hammerspoon. Turn it on, then quit and reopen Hammerspoon")
    return
  end
  local screen = hs.fnutils.find(hs.screen.allScreens(), isBuiltIn) or hs.screen.mainScreen()
  local full = screen:fullFrame()
  local half = full.w / 2
  local region = string.format("%d,%d,%d,%d", full.x + half, full.y, half, full.h)
  -- A new name each time, so Preview never shows an older shot it already has open
  local path = hs.fs.temporaryDirectory() .. "right-side-" .. os.date("%Y%m%d-%H%M%S") .. ".png"
  hs.task.new("/usr/sbin/screencapture", function(exitCode)
    if exitCode == 0 then
      hs.task.new("/usr/bin/open", nil, {"-a", "Preview", path}):start()
    else
      hs.alert.show("Screenshot failed")
    end
  end, {"-x", "-R", region, path}):start()
end)

hyper:bind({"cmd"}, "a", function()
  nextMonitor()
  hyper.triggered = true
end)

hyper:bind({"cmd"}, "d", function()
  prevMonitor()
  hyper.triggered = true
end)

hyper:bind({}, "i", function()
  local win = hs.window.frontmostWindow()
  local id = win:id()
  local screen = win:screen()
  cell = hs.grid.get(win, screen)
  hs.alert.show(cell)
  hyper.triggered = true
end)

hyper:bind({}, "return", function()
  local win = hs.window.frontmostWindow()
  win:setFullscreen(not win:isFullscreen())
  hyper.triggered = true
end)

