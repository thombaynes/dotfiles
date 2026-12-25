-- Rex config, migrated from ~/.tmux.conf and Ghostty's config.ghostty.

-- tmux prefix ctrl+space. ctrl+space>space sends the prefix itself to the program in the pane
rex.bind("ctrl+space>space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>r", "client.config.reload")

-- Tabs (tmux windows)
rex.bind("ctrl+space>c", "client.tab.new")

-- Splits
rex.bind("ctrl+space>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })

-- Break the pane out into its own tab
rex.bind("ctrl+space>b", "pane.move_to_new_tab")

-- Resize panes with shift+arrows
rex.bind("shift+left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("shift+right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("shift+down", "pane.resize", { amount = 5, direction = "down" })
rex.bind("shift+up", "pane.resize", { amount = 5, direction = "up" })
