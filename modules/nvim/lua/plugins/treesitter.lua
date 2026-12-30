-- Spec file folding: an outline of the spec, with only the `it` descriptions showing.
--
-- Requirements:
-- - Everything folded: `it` bodies, and setup (beforeEach/beforeAll/let/helpers) inside a describe.
-- - Each describe/context opened one level, so its direct children show as one folded line each (the `it` text).
-- - Nested describes are opened too, at any depth.
-- - zR / zo still work as normal afterwards, and a reload from disk leaves the folds alone. zS brings the outline back.
--
-- By hand this is `zM`, then `zo` on each describe line. That's what this does: foldlevel 0 closes everything, then
-- each describe line gets foldopen until its own fold is open (which also opens any closed folds around it).

-- describe/context calls: `describe "..." do` / `RSpec.describe` / `context` in Ruby; `describe(...)`,
-- `describe.only(...)` / `.skip(...)` and `describe.each(...)(...)` in JS/TS
local describe_queries = {
  ruby = [[
    (call method: (identifier) @name (#any-of? @name "describe" "context")) @describe
  ]],
  javascript = [[
    (call_expression function: (identifier) @name (#eq? @name "describe")) @describe
    (call_expression function: (member_expression object: (identifier) @name) (#eq? @name "describe")) @describe
    (call_expression
      function: (call_expression function: (member_expression object: (identifier) @name))
      (#eq? @name "describe")) @describe
  ]],
}
describe_queries.typescript = describe_queries.javascript
describe_queries.tsx = describe_queries.javascript

local spec_patterns = { "_spec%.rb$", "%.spec%.[jt]sx?$", "%.test%.[jt]sx?$" }

local function is_spec(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  return vim.iter(spec_patterns):any(function(p) return name:match(p) end)
end

-- Close every fold, then open each describe/context block one level (see the requirements above)
local function fold_spec_outline(buf, lang)
  if not describe_queries[lang] or vim.api.nvim_win_get_buf(0) ~= buf then
    return
  end
  local ok, parser = pcall(vim.treesitter.get_parser, buf, lang)
  if not ok or not parser then
    return
  end
  vim.wo[0][0].foldlevel = 0
  local query = vim.treesitter.query.parse(lang, describe_queries[lang])
  local root = parser:parse()[1]:root()
  for id, node in query:iter_captures(root, buf) do
    local start_row, _, end_row = node:range()
    if query.captures[id] == "describe" and end_row > start_row then
      local line = start_row + 1
      -- foldclosed() is the start of the outermost closed fold holding the line; -1 once nothing around it is closed
      while vim.fn.foldclosed(line) ~= -1 do
        vim.cmd(line .. "foldopen")
      end
    end
  end
end

return {
  -- Needs the tree-sitter-cli brew package (see packages/Brewfile) to compile parsers
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install({ "ruby", "javascript", "typescript", "tsx", "json", "markdown", "markdown_inline", "terraform", "hcl", "yaml", "toml", "helm", "gotmpl" })
    vim.treesitter.language.register("terraform", "terraform-vars")
    -- Helm values files get the compound filetype yaml.helm-values
    vim.treesitter.language.register("yaml", "yaml.helm-values")

    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "ruby", "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "terraform", "terraform-vars", "hcl", "yaml", "toml", "helm", "gotmpl", "yaml.helm-values" },
      desc = "Highlight, indent and fold with treesitter",
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        local ok, err = pcall(vim.treesitter.start)
        if not ok then
          vim.notify(("treesitter: failed to start for %s: %s"):format(lang, err), vim.log.levels.WARN)
        elseif not vim.treesitter.query.get(lang, "highlights") then
          -- start() succeeds without a query and just highlights nothing; fix with :TSInstall! <lang>
          vim.notify(("treesitter: no highlights query for %s (try :TSInstall! %s)"):format(lang, lang), vim.log.levels.WARN)
        end
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        -- FileType also fires when a file reloads after changing on disk. Only set folds up on first open: a reload would
        -- reset them, and the syntax tree is still the old one then, so the outline query can fail and break the reload.
        if vim.b[args.buf].folds_set_up then
          return
        end
        vim.b[args.buf].folds_set_up = true
        -- Fold by syntax (describe/it blocks, functions, objects). Files open unfolded; spec files open as an outline
        -- (see fold_spec_outline). zM closes all, zR opens all. foldtext "" keeps the folded line's own highlighting.
        vim.wo[0][0].foldmethod = "expr"
        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        vim.wo[0][0].foldtext = ""
        vim.wo[0][0].foldlevel = 99
        if is_spec(args.buf) then
          fold_spec_outline(args.buf, lang)
          vim.keymap.set("n", "zS", function() fold_spec_outline(args.buf, lang) end, { buffer = args.buf, desc = "Fold to spec outline" })
        end
      end,
    })
  end,
}
