-- Prettier only runs where the project has a prettier config. conform searches upwards from the file,
-- so a config in a service's own folder is picked up in a monorepo.
local prettier_filetypes = {
  "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc", "css",
}

local formatters_by_ft = {}
for _, ft in ipairs(prettier_filetypes) do
  formatters_by_ft[ft] = { "prettier" }
end

-- jq (Brewfile) formats JSON where there's no prettier config, by hand only: see format_on_save below
formatters_by_ft.json = { "prettier", "jq", stop_after_first = true }

-- xmllint ships with macOS
formatters_by_ft.xml = { "xmllint" }

return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = "ConformInfo",
  -- By hand, fall back to the LSP where there is no formatter: ruby_lsp runs standardrb (same as its format on save, see lsp.lua)
  keys = { { "<leader>f", function() require("conform").format({ lsp_format = "fallback" }) end, desc = "Format file" } },
  opts = {
    formatters_by_ft = formatters_by_ft,
    formatters = { prettier = { require_cwd = true } },
    format_on_save = function(bufnr)
      -- Without prettier, JSON would fall through to jq. Skip it so saving someone else's JSON doesn't reformat it.
      if vim.bo[bufnr].filetype == "json" and not require("conform").get_formatter_info("prettier", bufnr).available then
        return
      end
      return { timeout_ms = 2000, lsp_format = "never" }
    end,
  },
}
