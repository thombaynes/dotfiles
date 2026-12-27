Revisit TypeScript linting config (eslint LSP in modules/nvim/lua/plugins/lsp.lua, maybe biome or fix-on-save) once I know more about TypeScript

Revisit your worktree-cleanup script, and see if it still makes sense in your workflow. are you using worktrees?

nvim 0.13 deprecates vim.hl.on_yank (the yank-highlight autocmd in modules/nvim/lua/config/autocmds.lua warns on the first yank of a session). Run :checkhealth vim.deprecated for the replacement and switch to it.

Learn how nvim buffers work (buffers vs windows vs tabs, hidden buffers, :ls flags like %a # h, the alternate buffer and <C-^>, the jumplist, and "special" buffers that aren't files, like gitsigns:// or neo-tree) before changing any buffer-related config. Example to work through: on 2026-12-15 a window ended up showing gitsigns' staged copy of a file (gitsigns:///Users/tbaynes/tdot/.git//:0:modules/nvim/lua/plugins/gitsigns.lua) while the real file sat hidden as buffer 6. Neo-tree then tried to reveal that name as a path, filling :messages with ENOENT errors and asking "File not in cwd. Change cwd to gitsigns:/...?" (answer n). The likely cause is <leader>hd's split diff outliving the real file's window, but it's not confirmed. A possible fix, parked until this is understood: make <leader>e (Neotree toggle reveal) reveal only real files.

