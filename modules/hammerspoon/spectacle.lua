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

-- Moves the focused window to one side, stepping through the sizes on repeat presses.
-- dim is the dimension that changes ('w' or 'h'); far is true for the right and bottom sides
local function nextStep(dim, far)
  local win = hs.window.focusedWindow()
  if not win then return end
  local axis = dim == 'w' and 'x' or 'y'
  local oppDim = dim == 'w' and 'h' or 'w'
  local oppAxis = dim == 'w' and 'y' or 'x'
  local cell = hs.grid.get(win)

  local nextSize = sizes[1]
  for i, size in ipairs(sizes) do
    local offset = far and GRID[dim] - cell[dim] or 0
    if cell[dim] == GRID[dim] / size and cell[axis] == offset then
      nextSize = sizes[(i % #sizes) + 1]
      break
    end
  end

  cell[dim] = GRID[dim] / nextSize
  cell[axis] = far and GRID[dim] - cell[dim] or 0
  if cell[oppAxis] ~= 0 and cell[oppAxis] + cell[oppDim] ~= GRID[oppDim] then
    cell[oppDim] = GRID[oppDim]
    cell[oppAxis] = 0
  end

  hs.grid.set(win, cell)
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
local function nextFullScreenStep()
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

local function fullDimension(dim)
  local win = hs.window.focusedWindow()
  if not win then return end
  local cell = hs.grid.get(win)
  cell[dim] = GRID[dim]
  cell[dim == 'w' and 'x' or 'y'] = 0
  hs.grid.set(win, cell)
end

-----------------------------------------------
-- Shortcut bindings
-----------------------------------------------

local held = {}

-- Hyper + key moves the window to one side. While the opposite side's key is held, it fills that dimension instead
local function bindSide(key, opposite, dim, far)
  hyper:bind({}, key, function()
    held[key] = true
    if held[opposite] then
      fullDimension(dim)
    else
      nextStep(dim, far)
    end
    hyper.triggered = true
  end, function()
    held[key] = false
  end)
end

bindSide("w", "s", "h", false)
bindSide("s", "w", "h", true)
bindSide("a", "d", "w", false)
bindSide("d", "a", "w", true)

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
  local win = hs.window.focusedWindow()
  win:moveToScreen(win:screen():next())
  hyper.triggered = true
end)

hyper:bind({"cmd"}, "d", function()
  local win = hs.window.focusedWindow()
  win:moveToScreen(win:screen():previous())
  hyper.triggered = true
end)

hyper:bind({}, "i", function()
  hs.alert.show(hs.grid.get(hs.window.frontmostWindow()))
  hyper.triggered = true
end)

hyper:bind({}, "return", function()
  local win = hs.window.frontmostWindow()
  win:setFullscreen(not win:isFullscreen())
  hyper.triggered = true
end)

