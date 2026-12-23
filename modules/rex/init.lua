-- Rex config, migrated from tmux.

-- tmux (~/.tmux.conf), prefix ctrl+space
rex.bind("ctrl+space>space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>shift+r", "client.config.reload")
rex.bind("ctrl+space>c", "client.tab.new")
rex.bind("ctrl+space>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>b", "pane.move_to_new_tab")
rex.bind("shift+left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("shift+right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("shift+down", "pane.resize", { amount = 5, direction = "down" })
rex.bind("shift+up", "pane.resize", { amount = 5, direction = "up" })
