-----------------------------------------------
-- Dotfiles profile
-----------------------------------------------

-- Reads this machine's dotfiles profile (profiles/ in the dotfiles repo, linked to ~/.config/dotfiles/profile.sh).
-- Profiles are plain KEY=value shell assignments, so values come back as strings, without quotes or comments.
-- Variables in a value (like $HOME) are not expanded.
local profile = {}

local file = io.open(os.getenv("HOME") .. "/.config/dotfiles/profile.sh")
if file then
  for line in file:lines() do
    local key, value = line:match('^([%w_]+)="?([^%s"]*)')
    if key then
      profile[key] = value
    end
  end
  file:close()
else
  hs.alert.show("No dotfiles profile found. Run task profile in the dotfiles repo")
end

return profile
