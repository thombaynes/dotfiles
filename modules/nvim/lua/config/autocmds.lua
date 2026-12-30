-- Autocommands.
local autocmd = vim.api.nvim_create_autocmd
local group = vim.api.nvim_create_augroup("config", { clear = true })

autocmd("VimResized", {
  group = group,
  desc = "Equalise splits when the terminal is resized",
  command = "wincmd =",
})

autocmd({ "FocusGained", "BufEnter" }, {
  group = group,
  desc = "Reload files changed outside nvim (needs focus-events on in tmux)",
  command = "silent! checktime",
})

autocmd("TextYankPost", {
  group = group,
  desc = "Briefly highlight yanked text",
  -- hl_op replaces on_yank from nvim 0.13
  callback = function() (vim.hl.hl_op or vim.hl.on_yank)() end,
})

autocmd("FileType", {
  group = group,
  pattern = "gitcommit",
  desc = "Spell check commit messages (textwidth 72 is already the nvim default)",
  callback = function() vim.opt_local.spell = true end,
})

autocmd("BufReadPost", {
  group = group,
  desc = "Return to the last edit position",
  callback = function(args)
    local line = vim.api.nvim_buf_get_mark(args.buf, '"')[1]
    if line > 1 and line <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, { line, 0 })
    end
  end,
})

autocmd("BufWritePre", {
  group = group,
  pattern = "*",
  desc = "Strip trailing whitespace on save (not in Markdown, where two trailing spaces are a line break)",
  callback = function()
    if vim.bo.filetype == "markdown" then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

-- TEMPORARY: nvim 0.13.0 has been segfaulting while showing a long Lua message (stack ends in nvim_echo, wait_return).
-- Log every Lua nvim_echo (vim.notify goes through it too) with its caller, so after a crash the tail of the log
-- names the plugin. The log is ~/.local/state/nvim/logs/echo.log. Remove once the culprit is known.
do
  local path = vim.fn.stdpath("log") .. "/echo.log"
  local echo = vim.api.nvim_echo
  vim.api.nvim_echo = function(chunks, history, opts)
    pcall(function()
      local text = {}
      for _, chunk in ipairs(chunks) do
        text[#text + 1] = chunk[1]
      end
      -- Callers above this wrapper (level 1 is this function, 2 is pcall, 3 is the wrapper), skipping C frames.
      local callers = {}
      for level = 4, 8 do
        local info = debug.getinfo(level, "Sl")
        if not info then break end
        if info.currentline > 0 then callers[#callers + 1] = info.short_src:gsub("^.*/", "") .. ":" .. info.currentline end
      end
      local f = io.open(path, "a")
      if f then
        -- Write and close straight away so the line is on disk before any crash.
        f:write(("%s [%s] %s\n"):format(os.date("%F %T"), table.concat(callers, " < "), table.concat(text):gsub("\n", "\\n")))
        f:close()
      end
    end)
    return echo(chunks, history, opts)
  end
end
