-- Rex config, migrated from ~/.tmux.conf and Ghostty's config.ghostty.
-- "Rex default" notes are the app's own keys for the same action (from Rex's Mac Actions docs). They still work
-- alongside these bindings. Rex binds nothing to ctrl+space, so the prefix replaces no default.

-- tmux prefix ctrl+space. ctrl+space>space sends the prefix itself to the program in the pane
-- Rex default: none for sending ctrl+space
rex.bind("ctrl+space>space", "pane.send_key", { key = "ctrl+space" })
-- Rex default: none
rex.bind("ctrl+space>r", "client.config.reload")

-- Tabs (tmux windows)
-- Rex default: cmd+t
rex.bind("ctrl+space>c", "client.tab.new")

-- Splits
-- Rex default: cmd+d or shift+cmd+right
rex.bind("ctrl+space>\\", "pane.split", { direction = "right" })
-- Rex default: shift+cmd+d or shift+cmd+down
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })

-- Break the pane out into its own tab
-- Rex default: none
rex.bind("ctrl+space>b", "pane.move_to_new_tab")

-- Resize panes with shift+arrows
-- Rex default: none. In copy mode, Rex uses shift+arrows to move the selection (pane.copy_mode.move)
rex.bind("shift+left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("shift+right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("shift+down", "pane.resize", { amount = 5, direction = "down" })
rex.bind("shift+up", "pane.resize", { amount = 5, direction = "up" })
