-- Editor options.

-- Must be set before lazy.nvim loads any plugin, and before any plugin defines its leader maps
vim.g.mapleader = " "

local opt = vim.opt

-- Search: ignore case unless the pattern has a capital. hlsearch and incsearch are already on in nvim.
opt.ignorecase = true
opt.smartcase = true

-- Briefly jump to the matching bracket when one is typed (tenths of a second)
opt.showmatch = true
opt.matchtime = 2

-- Indentation: two spaces per level, never literal tabs. smarttab, autoindent and wrap are already on in nvim.
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true

-- Wrap long lines at word boundaries instead of mid-word
opt.linebreak = true

-- Reload files changed outside nvim; FocusGained (see autocmds.lua) triggers the check. lualine shows the mode.
opt.autoread = true
opt.showmode = false

-- Files: no swap files or write-time backups, since everything is in git anyway. 'backup' is already off in nvim.
opt.swapfile = false
opt.writebackup = false

-- Display: show tabs and trailing whitespace, hybrid line numbers, a fold column (treesitter folds, see
-- plugins/treesitter.lua), context around the cursor
opt.list = true
opt.listchars = { tab = "• ", trail = "•", extends = "»", precedes = "«" }
opt.number = true
opt.relativenumber = true
opt.foldcolumn = "1"
opt.scrolloff = 7
opt.cmdheight = 2

-- Cursor: highlight the current line, and blink in every mode (nvim's default guicursor doesn't blink,
-- and a program's cursor request overrides Ghostty's cursor-style-blink)
opt.cursorline = true
opt.guicursor = table.concat({
  "n-v-c-sm:block-blinkwait700-blinkon400-blinkoff250",
  "i-ci-ve:ver25-blinkwait700-blinkon400-blinkoff250",
  "r-cr-o:hor20-blinkwait700-blinkon400-blinkoff250",
}, ",")

-- Behaviour: quicker mapped-key timeout, h/l and the arrows wrap lines, shell-style command completion
opt.timeoutlen = 500
opt.whichwrap:append("<,>,h,l")
opt.wildmode = { "longest:full", "full" }

-- Yank and paste through the system clipboard: set up in clipboard.lua (debounced, to keep key repeat fast)

-- The colourscheme is set by plugins/cyberdream.lua, because it has to be installed first
