-----------------------------------------------
-- App launching
-----------------------------------------------

-- Hyper + key opens an app from the dotfiles profile, or brings it to the front when it is already running.
-- A profile value of NONE means no app on that laptop. Then, or when the value is missing or unknown,
-- the key only writes a line to the Hammerspoon console.
local profile = require "profile"
local log = hs.logger.new("apps", "info")

-- Profile values to bundle IDs, linked from profiles/apps.json by setup.sh. A new app in a profile needs an entry there
local bundleIDs = hs.json.read(hs.configdir .. "/apps.json")
if not bundleIDs then
  hs.alert.show("No apps.json found. Run task hammerspoon in the dotfiles repo")
  bundleIDs = {}
end

local function bindApp(key, setting)
  local value = profile[setting]
  local bundleID = bundleIDs[value]
  local logProblem

  if value == "NONE" then
    logProblem = function() log.i("Hyper + " .. key .. ": " .. setting .. " is NONE in this profile, so there is no app to open") end
  elseif value == nil or value == "" then
    logProblem = function() log.w("Hyper + " .. key .. ": " .. setting .. " is not set in the profile") end
  elseif not bundleID then
    logProblem = function() log.w("Hyper + " .. key .. ": no bundle ID in profiles/apps.json for " .. setting .. "=" .. value) end
  end

  if logProblem then
    logProblem()
  end

  -- Bound even without an app, so the key is still swallowed by Hyper mode instead of being typed
  hyper:bind({}, key, function()
    hyper.triggered = true
    if logProblem then
      logProblem()
      return
    end
    -- Focus a running copy first. With two installs of one app (like Slack in /Applications and ~/Applications),
    -- launching by bundle ID lets macOS pick one, and it can start the copy that isn't running
    local app = hs.application.get(bundleID)
    if app then
      app:activate()
    else
      hs.application.launchOrFocusByBundleID(bundleID)
    end
  end)
end

bindApp("z", "TERMINAL")
bindApp("c", "CHAT_APP")
bindApp("b", "DEFAULT_BROWSER")
