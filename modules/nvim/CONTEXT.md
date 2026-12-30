# Neovim config

My Neovim configuration (symlinked to `~/.config/nvim`): a lazy.nvim setup.

There are a few key design principles, and plugins that create functionality using those principles.

## Principle - A fully functioning IDE

This is being maintained to keep us indenpendent of Intellij or VS Code, and to have complete control over the display and rendering of our tooling.

Lean toward complete tooling solutions that are consistent and robust across numerous techologies, frameworks, runtimes. If things will be incomplete or inconsistent between use cases then offer to track the issue in a TODO.

When making change use a headless version of nvim to test functionality. if making LSP changes look at other languages to confirm consistent key mapping that expses nehaviour and actions.

## Principle - Keep it VERY FAST

Honours the principle of speed (see the root `AGENTS.md`). Key repeat is set very fast (15ms), and holding a key must never leave nvim behind: if keystrokes queue up and keep landing after release, that is a bug. Treat anything that runs per keystroke or per cursor move as suspect: autocommands on `CursorMoved`, `TextChanged` or `InsertCharPre`, per-edit plugin work, and anything that spawns a process or waits on one.

- **Measuring:** drive a real nvim in a pty with `x` sent every 15ms and compare when the last key is processed (use `vim.on_key` to timestamp) with when the last one was sent. Bare `nvim -u NONE` has 0ms of lag, and so should this config. Bisect by removing plugin files from a copy of the config, or by setting options with `-c`.
- **Past culprit, the 20ms/15ms problem:** with `clipboard=unnamedplus`, nvim spawns `pbcopy` for every register write, and each spawn takes about 20ms. Holding `x` repeats every 15ms, so keys queued faster than they ran and kept landing for over a second after release. `lua/config/clipboard.lua` fixed that.

**GIVE BRIEF BUT NOT COMPLETE DESCRIPTIONS BELOW. NO KEYMAPS: they live in `shortcuts/neovim.md`.**
```
nvim/
├── CONTEXT.md           This file.
├── setup.sh             Symlinks this folder to `~/.config/nvim` and installs the headless Chrome mermaid-cli needs.
├── init.lua             Entry point. Loads config/options, clipboard, keymaps and autocmds, then lazy.nvim.
├── lazy-lock.json       lazy.nvim's pinned plugin versions. Written by `:Lazy`; commit it, don't edit it.
├── autoload/
│   └── databases.vim    Drives dadbod-ui's tree for config/databases.lua. Vimscript because its objects lose their methods in Lua.
└── lua/
    ├── config/          Editor behaviour that isn't plugin-specific.
    │   ├── options.lua    Sets mapleader first, then vim options.
    │   ├── clipboard.lua  Shares the system clipboard through a debounced pbcopy provider. See "Keep it VERY FAST" above.
    │   ├── keymaps.lua    Global key mappings, each with a desc for which-key.
    │   ├── autocmds.lua   Autocommands: resize splits, spell check commits, restore cursor, trim trailing whitespace, highlight yanks, reload files changed outside nvim. Also logs Lua messages and holds them while nvim is suspended (works around an nvim crash on resume).
    │   ├── databases.lua  Finds the databases of the current git repo for dadbod: Rails `config/database.yml` (run through a small Ruby script with Rails stubbed, falling back to macOS's Ruby), `.env*` files (NestJS and other Node; parent folders' files are merged in, as in Nx), and the local Postgres server. A spec file prefers the test database. Development and test only: never add production. All async. Also adds Homebrew's or MacPorts' versioned `psql` to nvim's PATH.
    │   ├── helm.lua       Detects Helm filetypes (see LSP + treesitter below) and renders a Helm chart with `helm template` into a scratch split. Finds the chart by walking up to `Chart.yaml`. In a layered tree (`charts/`, `images/images.yaml`, `values/<env>/<region>/{region,<chart>}.yaml`, as in platform-foundations) it passes images + region + chart values, inferring env/region from a values buffer or prompting from a chart file; otherwise passes a `values-*.yaml` from beside the chart (prompts if several). Needs `helm`.
    │   ├── mermaid.lua    Renders a mermaid block (or a whole `.mmd` file) to a PNG with `mmdc` and opens it in Preview. Needs mermaid-cli and its headless Chrome (run `task nvim` after a mermaid-cli upgrade).
    │   ├── openapi.lua    In a yaml/json OpenAPI spec (`openapi:` or `swagger:` near the top), `<leader>ro` builds Redoc HTML with `redocly build-docs` and opens it in the browser. Renders the saved file. Needs redocly-cli.
    │   ├── images.lua     Opens image files (png, jpg, gif, webp, pdf...) in Preview instead of loading them as text.
    │   └── lazy.lua       Bootstraps lazy.nvim and imports every spec in lua/plugins/.
    └── plugins/         One lazy.nvim spec per file; a plugin's own keys live beside it.
        ├── beacon.lua     Flashes the cursor line after a jump. Honours the principle of viewer clarity.
        ├── blink.lua      blink.cmp completion. Off by default. Enable with <leader>c.
        ├── claudecode.lua claudecode.nvim: lets Claude Code in another tmux pane connect with `/ide`, to see the current file and selection and show its edits as diffs. Never opens Claude inside nvim.
        ├── conform.lua    Formatting for JS/TS/JSON/CSS (prettier), XML (xmllint), JSON (jq) and Ruby (LSP).
        ├── dadbod.lua     vim-dadbod with dadbod-ui: table browser and SQL runner in its own tab, on what config/databases.lua finds. Uses each database's CLI (`psql`, `sqlite3`, `redis-cli`, `mysql`, `mongosh`).
        ├── dropbar.lua    Breadcrumbs in the winbar (symbols only, from LSP with a treesitter fallback).
        ├── fugitive.lua   Git stuff via vim-fugitive, loaded on its commands.
        ├── fzf.lua        fzf-lua for file, text, buffer, recent-file and symbol lookups. Shares the shell fzf's `FZF_DEFAULT_COMMAND` via the environment (set in `modules/zsh/.zprofile`).
        ├── gitsigns.lua   A bunch of useful git stuff in the window.
        ├── lualine.lua    Statusline. Shows the relative path, shortening folders to fit the available width, and the database a SQL buffer runs against.
        ├── lsp.lua        nvim-lspconfig with mason and blink's capabilities. See the LSP + treesitter section below.
        ├── neo-tree.lua   File tree with Files / Buffers / Git sources, the latter two tinted. Follows the current file and watches the disk. Some customization for speed.
        ├── neotest.lua    neotest with neotest-rspec and neotest-vitest.
        ├── markdown-preview.lua  markdown-preview.nvim: live browser preview that renders mermaid. Needs node for its build step.
        ├── render-markdown.lua   render-markdown.nvim: in-buffer rendering. On by default (`<leader>rm` toggles); mermaid stays as code.
        ├── review.lua     review.nvim: PR-style line comments, copied to the clipboard for Claude Code.
        ├── tmux-navigator.lua  Moves between nvim splits and tmux panes. Pairs with the `is_vim` bindings in `modules/tmux/.tmux.conf`.
        ├── cyberdream.lua Colourscheme for nvim (cyberdream: neutral dark with neon accents).
        ├── treesitter.lua Parsers, treesitter highlighting and folds. See the LSP + treesitter section below. Needs `tree-sitter-cli` (Brewfile) to compile parsers.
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

Parsers are installed by `lua/plugins/treesitter.lua`. A FileType autocmd there starts treesitter highlighting, indent and folds for the filetypes below (nvim starts it for markdown itself). Files open unfolded, except Ruby and JS/TS spec files, which open as an outline: everything folded, with each `describe`/`context` opened one level so its `it` lines show. Folds are set on first open only, not when a file reloads from disk. If a file has no colour, run `:TSInstall! <lang>`.

| Language / template | Specifics |
| --- | --- |
| Ruby | `ruby` parser. |
| JavaScript / TypeScript | `javascript`, `typescript` and `tsx` parsers, for `.js`, `.ts`, `.jsx` and `.tsx`. |
| JSON | `json` parser. |
| YAML | `yaml` parser for `.yaml` files (Helm templates use `helm`; see below). |
| TOML | `toml` parser. |
| Helm templates | `helm` parser (it needs `gotmpl` as well). nvim has no Helm detection, so `lua/config/helm.lua` sets the filetype `helm` for `.yaml`, `.yml`, `.tpl` and `.txt` files under `templates/` of a folder with a `Chart.yaml`, and `yaml.helm-values` (mapped to the `yaml` parser) for `values*.yaml` next to `Chart.yaml`. |
| Go templates (`.tpl`) | `gotmpl` parser, for a `.tpl` outside a chart (nvim would call it smarty). |
| Terraform / HCL | `terraform` and `hcl` parsers. `terraform-vars` is mapped to `terraform`. |
| Markdown | `markdown` and `markdown_inline` parsers (needed by render-markdown). |

## Colourscheme customisations

`lua/plugins/cyberdream.lua` overrides a few highlight groups. Any replacement theme must define these too (the groups are just unstyled without them):

- `Comment`: lighter grey `#aab4c8`, italic, for contrast on the cursor line and selections.
- `DiagnosticFloat` and `DiagnosticFloatBorder`: the lighter background and blue border of the `<leader>d` float, applied by `lsp.lua`. Without them that float has no border colour and blends into the buffer.
- `TabLineFill`, `TabLine` and `TabLineSel`: a darker bar, grey inactive tabs and a blue active tab.
- The statusline bar under each split is set in `lua/plugins/lualine.lua`, not as highlight groups: it copies the cyberdream lualine theme, with a lighter bar (`#3c4048`) and a solid coloured mode block for the active window and a dim bar (`#1e2124`) for inactive ones. This honours the principle of viewer clarity (see the root `AGENTS.md`): the selected window stands out. Contrast is noted in the file. A replacement theme needs a lualine theme of its own, or that file needs pointing at a different one.

neo-tree's tints are derived from `Normal` on every `ColorScheme` event, so they follow any theme.

Keyboard shortcuts are documented in `shortcuts/neovim.md` at the repo root, generated from `shortcuts/src/neovim.txt`: edit that, then run `task shortcuts`.
