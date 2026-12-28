-- Shared by mermaid.lua and openapi.lua: runs a command that renders a file, then opens the result.
local M = {}

-- True when `tool` is installed; says so when it isn't.
function M.has(tool)
  if vim.fn.executable(tool) == 1 then return true end
  vim.notify(tool .. " is not installed (see modules/packages)", vim.log.levels.ERROR)
  return false
end

-- Runs `cmd` in the background, then opens the file it wrote to `out`.
function M.open(cmd, out)
  vim.system(cmd, { text = true }, vim.schedule_wrap(function(result)
    if result.code ~= 0 then
      local err = result.stderr ~= "" and result.stderr or result.stdout
      vim.notify(cmd[1] .. " failed:\n" .. err, vim.log.levels.ERROR)
      return
    end
    vim.system({ "open", out })
  end))
end

return M
