-- Wrap the deleted lines of the inline diffs (<leader>hD, <leader>hu) as the added ones wrap. They are virtual lines, which
-- gitsigns always cuts off at the window edge, with no option for it. This wraps an internal gitsigns function, so an
-- update could undo it: the lines would then be cut off again.
local function wrap_deleted_lines()
  local ok, preview = pcall(require, "gitsigns.deleted_preview")
  local place = ok and preview.place_inline_preview_lines
  if not place then
    return
  end
  preview.place_inline_preview_lines = function(bufnr, ns, ...)
    local id = place(bufnr, ns, ...)
    local mark = vim.api.nvim_buf_get_extmark_by_id(bufnr, ns, id, { details = true })
    local details = mark[3]
    if not details or not details.virt_lines then
      return id
    end
    for _, line in ipairs(details.virt_lines) do
      -- Gitsigns pads lines with spaces to colour the whole row, which would wrap into blank rows. An empty last chunk
      -- colours to the edge instead.
      local last = line[#line]
      if last then
        last[1] = last[1]:gsub("%s+$", "")
        line[#line + 1] = { "", last[2] }
      end
    end
    return vim.api.nvim_buf_set_extmark(bufnr, ns, mark[1], mark[2], {
      id = id,
      virt_lines = details.virt_lines,
      virt_lines_above = details.virt_lines_above,
      virt_lines_leftcol = details.virt_lines_leftcol,
      virt_lines_overflow = "auto", -- follow 'wrap'
    })
  end
end

return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  config = function(_, opts)
    require("gitsigns").setup(opts)
    wrap_deleted_lines()
  end,
  opts = {
    -- Show the git state of each line in the sign column: added, changed, removed.
    signcolumn = true,
    -- Also tint the line numbers, so the markers stay visible next to `relativenumber`.
    numhl = true,
    -- Show who last changed the current line (author, age, summary) as virtual text.
    current_line_blame = true,
    current_line_blame_opts = { delay = 300 },
    on_attach = function(bufnr)
      local gs = require("gitsigns")
      local function map(lhs, rhs, desc)
        vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
      end

      map("]c", function() gs.nav_hunk("next") end, "Next git hunk")
      map("[c", function() gs.nav_hunk("prev") end, "Previous git hunk")
      map("<leader>hp", gs.preview_hunk, "Preview hunk")
      map("<leader>hb", gs.toggle_current_line_blame, "Toggle line blame")
      map("<leader>hB", function() gs.blame_line({ full = true }) end, "Full blame for line")
      map("<leader>hd", gs.diffthis, "Diff against index")
      -- Unified diff in this window: deleted lines shown inline above the changes, for the whole file. Repeat to close.
      map("<leader>hD", function() gs.diffthis(nil, { unified = true }) end, "Toggle inline diff (whole file)")
      map("<leader>hs", gs.stage_hunk, "Stage hunk")
      map("<leader>hr", gs.reset_hunk, "Reset hunk")
      map("<leader>hu", gs.preview_hunk_inline, "Preview hunk inline")
    end,
  },
}
