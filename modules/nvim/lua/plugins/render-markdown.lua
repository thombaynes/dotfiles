return {
  -- Renders markdown in the buffer (headings, code blocks, tables, checkboxes). On by default; `<leader>rm` toggles it off and on.
  -- Needs the markdown and markdown_inline treesitter parsers (see treesitter.lua). Mermaid blocks stay as code;
  -- `<leader>rb` (markdown-preview.lua) draws them in the browser.
  "MeanderingProgrammer/render-markdown.nvim",
  ft = "markdown",
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
  opts = {
    enabled = true,
    -- Terminals can't change font size, so headings are made bigger with a background band above and below
    -- (`border`, drawn on virtual lines so the file isn't changed) and side padding.
    heading = { border = true, border_virtual = true, left_pad = 1, right_pad = 1 },
    -- 'thick' draws a full band above and below code blocks (the default 'hide' conceals those lines).
    code = { border = "thick" },
  },
  keys = {
    { "<leader>rm", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Markdown preview (in buffer)" },
  },
}
