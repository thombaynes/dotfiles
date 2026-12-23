return {
  -- Connects Claude Code to nvim, like its VS Code extension. Claude runs in its own tmux pane: type /ide there to
  -- connect. It then sees the current file and selection, and shows its edits as diffs (:w accepts, :q rejects).
  "coder/claudecode.nvim",
  -- Loaded at startup, as /ide only finds an nvim that is already listening
  event = "VeryLazy",
  opts = {
    terminal = { provider = "none" }, -- Never open Claude inside nvim
  },
}
