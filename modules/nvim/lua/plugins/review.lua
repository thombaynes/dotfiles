return {
  -- Line comments on a diff (or any file), exported as markdown to the clipboard to paste into Claude Code.
  -- :Review opens the uncommitted changes in codediff; :Review branch diffs the branch against its merge base
  -- with master; :Review note comments on any file. Comments persist per repo in stdpath("data")/review/.
  -- Inside the diff view it sets single keys (i add, e edit, d delete, C export, q close+archive, ? help).
  "georgeguimaraes/review.nvim",
  version = "*",
  dependencies = { "esmuellert/codediff.nvim", "MunifTanjim/nui.nvim" },
  -- VeryLazy rather than cmd so notes from earlier sessions show when a file opens.
  event = "VeryLazy",
  keys = {
    { "<leader>vv", "<cmd>Review<cr>", desc = "Review uncommitted changes" },
    { "<leader>vb", "<cmd>Review branch<cr>", desc = "Review branch" },
    { "<leader>vc", "<cmd>Review commits<cr>", desc = "Review commits" },
    -- `:` not `<cmd>` so visual mode passes the range ('<,'>).
    { "<leader>vn", ":Review note<cr>", mode = { "n", "x" }, desc = "Review note on line/selection" },
    { "<leader>ve", "<cmd>Review edit<cr>", desc = "Review edit comment" },
    { "<leader>vd", "<cmd>Review delete<cr>", desc = "Review delete comment" },
    { "<leader>vl", "<cmd>Review list<cr>", desc = "Review list comments" },
    { "<leader>vx", "<cmd>Review export<cr>", desc = "Review export to clipboard" },
    { "<leader>vC", "<cmd>Review clear<cr>", desc = "Review clear all comments (archived)" },
  },
  opts = {},
}
