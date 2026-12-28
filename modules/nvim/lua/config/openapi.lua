-- OpenAPI
-- `<leader>ro` in a yaml or json file that starts with `openapi:` / `swagger:` builds Redoc docs
-- with `redocly build-docs` into a single HTML page and opens it in the browser.
-- It renders the saved file, so relative `$ref`s resolve from the file's own folder.
-- Needs redocly-cli (see modules/packages).
local renderer = require("config.render")
local group = vim.api.nvim_create_augroup("config_openapi", { clear = true })

-- True when one of the first lines has a top-level `openapi` or `swagger` key (yaml or json).
local function is_openapi(buf)
  for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, 30, false)) do
    if line:match("^[\"']?openapi[\"']?%s*:") or line:match("^[\"']?swagger[\"']?%s*:")
      or line:match("^%s*\"openapi\"%s*:") or line:match("^%s*\"swagger\"%s*:") then
      return true
    end
  end
  return false
end

local function render(buf)
  if not renderer.has("redocly") then return end
  if vim.bo[buf].modified then
    vim.notify("Save the file first: redocly renders the file on disk", vim.log.levels.WARN)
    return
  end
  local src = vim.api.nvim_buf_get_name(buf)
  local out = vim.fn.tempname() .. ".html"
  vim.notify("Rendering OpenAPI docs...")
  renderer.open({ "redocly", "build-docs", src, "-o", out }, out)
end

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "yaml", "json" },
  desc = "OpenAPI render keymap",
  callback = function(args)
    if not is_openapi(args.buf) then return end
    vim.keymap.set("n", "<leader>ro", function() render(args.buf) end,
      { buffer = args.buf, desc = "OpenAPI docs render (browser)" })
  end,
})
