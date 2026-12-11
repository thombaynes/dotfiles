-----------------------------------------------
-- Clipboard history
-----------------------------------------------

-- ClipboardTool Spoon, vendored in Spoons/ from https://github.com/Hammerspoon/Spoons.
-- Keeps the last 100 text and image copies (in hs.settings, so they survive reloads)
-- and skips items that password managers mark as concealed.
hs.loadSpoon("ClipboardTool")
spoon.ClipboardTool.show_copied_alert = false
spoon.ClipboardTool:start()

hyper:bind({"cmd"}, "c", function()
  spoon.ClipboardTool:toggleClipboard()
  -- Also stops the Hyper release from sending Escape, which would close the chooser
  hyper.triggered = true
end)
