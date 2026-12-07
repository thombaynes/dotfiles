# Neovim config

My Neovim configuration (symlinked to `~/.config/nvim`): a lazy.nvim setup.

There are a few key design principles, and plugins that create functionality using those principles.

## Principle - A fully functioning IDE

This is being maintained to keep us indenpendent of Intellij or VS Code, and to have complete control over the display and rendering of our tooling.

Lean toward complete tooling solutions that are consistent and robust across numerous techologies, frameworks, runtimes. If things will be incomplete or inconsistent between use cases then offer to track the issue in a TODO.

When making change use a headless version of nvim to test functionality. if making LSP changes look at other languages to confirm consistent key mapping that expses nehaviour and actions.

## Principle - Keep it VERY FAST

Speed is a priority. Key repeat is set very fast (15ms), and holding a key must never leave nvim behind: if keystrokes queue up and keep landing after release, that is a bug. Treat anything that runs per keystroke or per cursor move as suspect: autocommands on `CursorMoved`, `TextChanged` or `InsertCharPre`, per-edit plugin work, and anything that spawns a process or waits on one.

- **Measuring:** drive a real nvim in a pty with `x` sent every 15ms and compare when the last key is processed (use `vim.on_key` to timestamp) with when the last one was sent. Bare `nvim -u NONE` has 0ms of lag, and so should this config. Bisect by removing plugin files from a copy of the config, or by setting options with `-c`.
- **Past culprit, the 20ms/15ms problem:** with `clipboard=unnamedplus`, nvim spawns `pbcopy` for every register write, and each spawn takes about 20ms. Holding `x` repeats every 15ms, so keys queued faster than they ran and kept landing for over a second after release. `lua/config/clipboard.lua` fixed that.

**GIVE BRIEF BUT NOT COMPLETE DESCRIPTIONS BELOW. NO KEYMAPS: they live in `shortcuts/neovim.md`.**
```
nvim/
├── CONTEXT.md           This file.
├── setup.sh             Symlinks this folder to `~/.config/nvim`.
├── init.lua             Entry point. Loads config/options, clipboard, keymaps and autocmds, then lazy.nvim.
├── lazy-lock.json       lazy.nvim's pinned plugin versions. Written by `:Lazy`; commit it, don't edit it.
└── lua/
    ├── config/          Editor behaviour that isn't plugin-specific.
    │   ├── options.lua    Sets mapleader first, then vim options.
    │   ├── clipboard.lua  Shares the system clipboard through a debounced pbcopy provider. See "Keep it VERY FAST" above.
    │   ├── keymaps.lua    Global key mappings, each with a desc for which-key.
    │   ├── autocmds.lua   Autocommands: resize splits, spell check commits, restore cursor, trim trailing whitespace, highlight yanks, reload files changed outside nvim.
    │   ├── helm.lua       Detects Helm filetypes (see LSP + treesitter below) and renders a Helm chart with `helm template` into a scratch split. Finds the chart by walking up to `Chart.yaml`. In a layered tree (`charts/`, `images/images.yaml`, `values/<env>/<region>/{region,<chart>}.yaml`, as in platform-foundations) it passes images + region + chart values, inferring env/region from a values buffer or prompting from a chart file; otherwise passes a `values-*.yaml` from beside the chart (prompts if several). Needs `helm`.
    │   ├── mermaid.lua    Renders a mermaid block (or a whole `.mmd` file) to a PNG with `mmdc` and opens it in Preview. Needs mermaid-cli, plus a one-off headless Chrome install (see the file header).
    │   ├── images.lua     Opens image files (png, jpg, gif, webp, pdf...) in Preview instead of loading them as text.
    │   └── lazy.lua       Bootstraps lazy.nvim and imports every spec in lua/plugins/.
    └── plugins/         One lazy.nvim spec per file; a plugin's own keys live beside it.
        ├── beacon.lua     Flashes the cursor line after a jump.
        ├── blink.lua      blink.cmp completion. Off by default. Enable with <leader>c.
        ├── conform.lua    Formatting for JS/TS/JSON/CSS (prettier), XML (xmllint), JSON (jq) and Ruby (LSP).
        ├── dropbar.lua    Breadcrumbs in the winbar (symbols only, from LSP with a treesitter fallback).
        ├── fugitive.lua   Git stuff via vim-fugitive, loaded on its commands.
        ├── fzf.lua        fzf-lua for file, text, buffer, recent-file and symbol lookups. See "fzf-lua" below.
        ├── gitsigns.lua   A bunch of useful git stuff in the window.
        ├── lualine.lua    Statusline. Shows the relative path, with folders cut to one letter past 40 columns.
        ├── lsp.lua        nvim-lspconfig with mason and blink's capabilities. See the LSP + treesitter section below.
        ├── neo-tree.lua   File tree with Files / Buffers / Git sources, each tinted differently. Follows the current file and watches the disk. Some customization for speed.
        ├── neotest.lua    neotest with neotest-rspec and neotest-vitest.
        ├── markdown-preview.lua  markdown-preview.nvim: live browser preview that renders mermaid. Needs node for its build step.
        ├── render-markdown.lua   render-markdown.nvim: in-buffer rendering. On by default (`<leader>rm` toggles); mermaid stays as code.
        ├── review.lua     review.nvim: PR-style line comments, copied to the clipboard for Claude Code.
        ├── tmux-navigator.lua  Moves between nvim splits and tmux panes. Pairs with the `is_vim` bindings in `modules/tmux/.tmux.conf`.
        ├── cyberdream.lua Colourscheme for nvim (cyberdream: neutral dark with neon accents).
        ├── treesitter.lua Parsers and treesitter highlighting. See the LSP + treesitter section below. Needs `tree-sitter-cli` (Brewfile) to compile parsers.
        └── which-key.lua  Popup of available keys after a prefix, plus a buffer-local keymap list.
```

## LSP + treesitter

### LSP

Language servers come from `lua/plugins/lsp.lua`, installed by mason (`ensure_installed`) and enabled explicitly with `vim.lsp.enable`. Every server gets blink.cmp's capabilities. Supported languages:

| Language | Specifics |
| --- | --- |
| Ruby | `ruby_lsp` with standardrb for formatting and linting (formats on save). Picks the project's ruby-lsp over mason's; the detail is in the comments in `lsp.lua`. |
| JavaScript / TypeScript (including JSX and TSX) | `ts_ls`, plus `eslint` where the project has an eslint config. Prettier formats on save via conform, not the LSP. |
| Lua | `lua_ls`, set up for LuaJIT with the `vim` global and the nvim runtime as its library. Telemetry is off. |
| Helm | `helm_ls` (needs the chart's `Chart.yaml`): completion for `.Values`, hover and go to definition across templates and `values.yaml`. |

### Treesitter parsers

Parsers are installed by `lua/plugins/treesitter.lua`. A FileType autocmd there starts treesitter highlighting and indent for the filetypes below (nvim starts it for markdown itself). If a file has no colour, run `:TSInstall! <lang>`.

| Language / template | Specifics |
| --- | --- |
| Ruby | `ruby` parser. |
| JavaScript / TypeScript | `javascript`, `typescript` and `tsx` parsers, for `.js`, `.ts`, `.jsx` and `.tsx`. |
| JSON | `json` parser. |
| YAML | `yaml` parser for every `.yaml` file. |
| TOML | `toml` parser. |
| Helm templates | `helm` parser (it needs `gotmpl` as well). nvim has no Helm detection, so `lua/config/helm.lua` sets the filetype `helm` for `.yaml`, `.yml`, `.tpl` and `.txt` files under `templates/` of a folder with a `Chart.yaml`, and `yaml.helm-values` (mapped to the `yaml` parser) for `values*.yaml` next to `Chart.yaml`. |
| Go templates (`.tpl`) | `gotmpl` parser, for a `.tpl` outside a chart (nvim would call it smarty). |
| Terraform / HCL | `terraform` and `hcl` parsers (needed by neotest). `terraform-vars` is mapped to `terraform`. |
| Markdown | `markdown` and `markdown_inline` parsers (needed by render-markdown). |

## Colourscheme customisations

`lua/plugins/cyberdream.lua` overrides a few highlight groups. Any replacement theme must define these too (the groups are just unstyled without them):

- `Comment`: lighter grey `#aab4c8`, italic, for contrast on the cursor line and selections.
- `DiagnosticFloat` and `DiagnosticFloatBorder`: the lighter background and blue border of the `<leader>d` float, applied by `lsp.lua`. Without them that float has no border colour and blends into the buffer.
- `TabLineFill`, `TabLine` and `TabLineSel`: a darker bar, grey inactive tabs and a blue active tab.
- The statusline bar under each split is set in `lua/plugins/lualine.lua`, not as highlight groups: it copies the cyberdream lualine theme, with a lighter bar (`#3c4048`) and a solid coloured mode block for the active window and a dim bar (`#1e2124`) for inactive ones. Contrast is noted in the file. A replacement theme needs a lualine theme of its own, or that file needs pointing at a different one.

neo-tree's tints are derived from `Normal` on every `ColorScheme` event, so they follow any theme.

## fzf-lua

fzf-lua (`lua/plugins/fzf.lua`) is a Lua front end that drives the `fzf` binary (Brewfile) inside nvim. It is loaded lazily, on `:FzfLua` or its keys.

- **File listing:** `files.cmd = vim.env.FZF_DEFAULT_COMMAND`. The shell's `fzf` runs with that, so the two stay in sync; change it in `modules/zsh/.zprofile` only.
- **Why an env var:** nvim runs commands through `sh`, which can't see shell aliases or functions, so only an exported variable reaches it. nvim has to be started from a shell that has it (zsh does).
- **Fallback:** if the variable is unset, `files.cmd` is nil and fzf-lua picks its own tool: `fd`, then `rg`, then `find`.
- **Text search:** uses `rg`. The preview opens below the list rather than beside it, because side by side the results are squeezed and the matching text is cut off.
- **Symbol search:** the workspace symbol lookup asks the LSP server (ruby-lsp for Ruby) for symbols matching what you type, so it uses neither `rg` nor `fd`. With no LSP client attached it reports "LSP: no client attached".
- **`:checkhealth fzf-lua`** looks for `fd`, `fdfind` or `find`, never `rg`. Without `fd` it falls back to BSD `find` and reports `find: illegal option -- --` because `find --version` isn't valid there. That is cosmetic, and `fd` is in the Brewfile to silence it.

Keyboard shortcuts are documented in `shortcuts/neovim.md` at the repo root.
