return {
  -- Pairs with the is_vim bindings in tmux/.tmux.conf
  "christoomey/vim-tmux-navigator",
  -- Moving from a zoomed tmux pane zooms the one you land on, like select-pane -Z in .tmux.conf
  init = function()
    vim.g.tmux_navigator_preserve_zoom = 1
  end,
  cmd = { "TmuxNavigateLeft", "TmuxNavigateDown", "TmuxNavigateUp", "TmuxNavigateRight" },
  keys = {
    { "<C-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Window / pane left" },
    { "<C-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Window / pane down" },
    { "<C-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Window / pane up" },
    { "<C-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Window / pane right" },
  },
}
