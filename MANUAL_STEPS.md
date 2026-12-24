# Manual steps

The things the modules can't do: logins, macOS permissions and first runs. `task status` doesn't see any of them, so it can say everything is in sync while one of these is still to do. They come after `bootstrap.sh` has run `task all`. The steps before it, SSH keys and the App Store sign-in, are in the [README](README.md).

## Run once, then restart

- **macOS settings.** `task all` runs `task macos`, which writes the `modules/macos` settings. Some only take effect after you log out or restart, so restart after the first `task all`. `macos` has no dry run, so every later `task all` or `task macos` writes them all again: restart after those too. The restart also starts new terminals in the zsh the zsh module made the login shell.

## Straight after `task all`

- **GitHub CLI.** `gh auth login`. To check: `gh auth status`.
- **Claude Code.** Run `claude` once and log in.
- **Node and Ruby.** No module installs the global versions pinned in `modules/zsh/runtime-versions/` (`nodenv_version`, `rbenv_version`). Install them before opening nvim:
  ```
  nodenv install "$(cat ~/.nodenv/version)"
  rbenv install "$(cat ~/.rbenv/version)"
  ```
  To check: `nodenv version` and `rbenv version` print the version, with no "not installed". The asdf runtimes (Go, Terraform, OpenTofu, Terragrunt) are installed by `modules/asdf`.

## Apps that need permissions

- **Hammerspoon.** Open it once and allow it in System Settings → Privacy & Security → Accessibility, then turn on "Launch Hammerspoon at login" in its preferences. Without the permission the hyper key (tap Left Ctrl for Escape, hold it for Hyper) and the window shortcuts do nothing. Changing the permission sometimes needs a Hammerspoon restart (or Hyper + R) before it applies. To check: hold Left Ctrl and press L, which locks the screen.

## First runs

- **tmux plugins.** `modules/tmux/setup.sh` only clones tpm. Start tmux and press `prefix + I` to install the plugins (resurrect, continuum and the agent sidebar), then reload the config with `prefix + R` (capital R; lowercase `r` restarts Rails). Until you do, sessions are not saved or restored. To check: `ls ~/.tmux/plugins/` lists them, and `~/.local/share/tmux/resurrect/` gets a save within 15 minutes (or straight away with `prefix + Ctrl-s`).
- **Neovim.** Open `nvim` and wait: lazy.nvim installs the plugins, Mason installs the language servers (`ts_ls`, `ruby_lsp`, `eslint`, `lua_ls`, `helm_ls`), and treesitter compiles its parsers. markdown-preview builds with npm, so install Node first (see above). If it was missing, run `:Lazy build markdown-preview.nvim` once it is installed. Restart nvim when it's done, then run `:checkhealth` to check.
- **Mermaid rendering in nvim** (`<leader>rp`). mermaid-cli doesn't ship the headless Chrome it renders with. Install it after installing mermaid-cli, and again after each upgrade:
  ```
  # Homebrew
  "$(brew --prefix mermaid-cli)/libexec/lib/node_modules/@mermaid-js/mermaid-cli/node_modules/.bin/puppeteer" browsers install chrome-headless-shell
  # MacPorts
  ~/.local/lib/node_modules/@mermaid-js/mermaid-cli/node_modules/.bin/puppeteer browsers install chrome-headless-shell
  ```
  To check: `ls ~/.cache/puppeteer` shows `chrome-headless-shell`.
- **OpenCode.** Only `cli.json` comes from this repo. Set up the providers in `~/.config/opencode/opencode.json` yourself.
