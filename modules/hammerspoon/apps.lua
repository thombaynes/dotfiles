-----------------------------------------------
-- App launching
-----------------------------------------------

-- Hyper + key opens an app, or brings it to the front when it is already running.
-- The terminal and browser come from the dotfiles profile (TERMINAL and DEFAULT_BROWSER).
local profile = require "profile"

-- Profile values to bundle IDs. A new terminal or browser in a profile needs an entry here
-- (and a browser also needs one in modules/duti/setup.sh)
local bundleIDs = {
  ghostty = "com.mitchellh.ghostty",
  alacritty = "org.alacritty",
  iterm2 = "com.googlecode.iterm2",
  chrome = "com.google.Chrome",
  safari = "com.apple.Safari",
  firefox = "org.mozilla.firefox",
}

local function bindApp(key, bundleID, description)
  if not bundleID then
    hs.alert.show("Hyper + " .. key .. ": no app for " .. description)
    return
  end
  hyper:bind({}, key, function()
    -- Focus a running copy first. With two installs of one app (like Slack in /Applications and ~/Applications),
    -- launching by bundle ID lets macOS pick one, and it can start the copy that isn't running
    local app = hs.application.get(bundleID)
    if app then
      app:activate()
    else
      hs.application.launchOrFocusByBundleID(bundleID)
    end
    hyper.triggered = true
  end)
end

bindApp("z", bundleIDs[profile.TERMINAL], "TERMINAL=" .. tostring(profile.TERMINAL))
bindApp("c", "com.tinyspeck.slackmacgap", "Slack")
bindApp("b", bundleIDs[profile.DEFAULT_BROWSER], "DEFAULT_BROWSER=" .. tostring(profile.DEFAULT_BROWSER))
