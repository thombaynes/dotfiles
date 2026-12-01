return {
  -- Colourscheme. Loaded at startup and ahead of other plugins so everything else picks up its highlight groups.
  "scottmckendry/cyberdream.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    variant = "default",
    transparent = false,
    -- The theme's grey comments (#7b8496) are 2.8:1 on the cursor line and selection. This is 8.5:1 on the background, 5.0:1 there.
    -- Italic is set here because overriding Comment replaces the theme's own italic_comments
    highlights = { Comment = { fg = "#aab4c8", italic = true } },
  },
  config = function(_, opts)
    require("cyberdream").setup(opts)
    vim.cmd.colorscheme("cyberdream")
  end,
}
