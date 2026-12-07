return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  -- The mode is shown in the statusline, so hide the duplicate in the command line (see config/options.lua)
  opts = function()
    -- The theme paints every statusline section in the buffer's own background (#16181a), so the bar at the bottom of
    -- a split blends into the pane. Active window: a lighter bar with the mode as a solid coloured block. Inactive
    -- windows: a dim bar with no block, so the focused pane is obvious.
    -- Contrast (WCAG): active bar vs buffer 1.7, active vs inactive bar 1.6, the mode block vs the buffer 6.8-13.6,
    -- and text on either bar 5.0 or higher.
    local bar, dark, soft = "#3c4048", "#16181a", "#aab4c8"
    local theme = vim.deepcopy(require("lualine.themes.cyberdream"))
    for _, sections in pairs(theme) do
      for key, colours in pairs(sections) do
        if key == "a" then
          colours.bg, colours.fg, colours.gui = colours.fg, dark, "bold"
        else
          colours.bg = bar
          if key == "y" or key == "z" then colours.fg = soft end
        end
      end
    end
    local inactive = { fg = soft, bg = "#1e2124" }
    theme.inactive = { a = inactive, b = inactive, c = inactive }

    return {
      options = { theme = theme },
      sections = {
        -- No branch or diff (gitsigns covers the changes), and nothing in lualine_x (encoding, fileformat, filetype)
        lualine_b = { "diagnostics" },
        lualine_x = {},
        -- Relative path; once longer than 40 columns the folders shrink to their first letter (app/models/user/x.rb -> a/m/u/x.rb)
        lualine_c = {
          {
            "filename",
            path = 1,
            fmt = function(name)
              if #name > 40 then
                return vim.fn.pathshorten(name)
              end
              return name
            end,
          },
        },
      },
    }
  end,
}
