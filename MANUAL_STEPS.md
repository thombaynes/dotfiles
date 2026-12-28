# Manual steps

The things the modules can't do: logins, macOS permissions and first runs. `task status` doesn't see any of them, so it can say everything is in sync while one of these is still to do. They come after `bootstrap.sh` has run `task all`. The steps before it, such as the App Store sign-in, are in the [README](README.md).

## Run once, then restart

- **macOS settings.** `task all` runs `task macos`, which writes the `modules/macos` settings. Some only take effect after you log out or restart, so restart after the first `task all`. `macos` has no dry run, so every later `task all` or `task macos` writes them all again: restart after those too. The restart also starts new terminals in the zsh the zsh module made the login shell.

## Straight after `task all`

- **1Password** (personal profile). Holds the SSH key and script secrets, so do this one first.
  1. Open 1Password and sign in.
  2. In Settings → Developer, turn on "Use the SSH Agent" and "Integrate with 1Password CLI". In Settings → General, keep 1Password in the menu bar and start it at login: the agent only runs while 1Password does.
  3. If the SSH key isn't in the Private vault yet, import it: New Item → SSH Key → Add Private Key → Import a Key File.
  4. Run `task git`, which gets the public key from 1Password on a new Mac.

  To check: `ssh -T git@github.com` greets you by username, and `op vault list` shows your vaults. Choose Allow if macOS asks about accessing data from other apps.

  If `op` says "No accounts configured": in System Settings → Privacy & Security → Files & Folders, turn on "Data shared by 1Password" for the terminal (Rex may be listed as Rex Server), then reopen it.
- **GitHub CLI.** `gh auth login`. To check: `gh auth status`.
- **Claude Code.** Run `claude` once and log in.
- **AWS for Bedrock** (`ergo`, and `omp` through its proxy). Add the `ergo` profile to `~/.aws/config` (block in `$HOME_REPO/bedrock/README.md`), then `aws login`. To check: `aws sts get-caller-identity --profile ergo`.
- **Tailscale** (personal profile, needed by Rex). Open Tailscale, allow its VPN configuration and system extension when macOS asks, and log in. To check: `/Applications/Tailscale.app/Contents/MacOS/Tailscale status` shows this Mac as connected.

## Apps that need permissions

- **Hammerspoon.** Open it once and allow it in System Settings → Privacy & Security → Accessibility, then turn on "Launch Hammerspoon at login" in its preferences. Without the permission the hyper key (tap Left Ctrl for Escape, hold it for Hyper) and the window shortcuts do nothing. Changing the permission sometimes needs a Hammerspoon restart (or Hyper + R) before it applies. To check: hold Left Ctrl and press L, which locks the screen. Hyper + P (screenshot) also needs Screen & System Audio Recording, in the same settings pane, and a quit and reopen of Hammerspoon (Hyper + R is not enough); without it the shortcut shows an alert.

## First runs

- **tmux plugins.** `modules/tmux/setup.sh` only clones tpm. Start tmux and press `prefix + I` to install the plugins (resurrect, continuum and the agent sidebar), then reload the config with `prefix + r`. Until you do, sessions are not saved or restored. To check: `ls ~/.tmux/plugins/` lists them, and `~/.local/share/tmux/resurrect/` gets a save within 15 minutes (or straight away with `prefix + Ctrl-s`).
- **Neovim.** Open `nvim` and wait: lazy.nvim installs the plugins, Mason installs the language servers (`ts_ls`, `ruby_lsp`, `eslint`, `lua_ls`, `helm_ls`), and treesitter compiles its parsers. markdown-preview builds with npm, using the Node from `modules/runtimes`. If Node was missing, run `:Lazy build markdown-preview.nvim` once it is installed. Restart nvim when it's done, then run `:checkhealth` to check.
- **Mermaid rendering in nvim** (`<leader>rp`). mermaid-cli doesn't ship the headless Chrome it renders with. Install it after installing mermaid-cli, and again after each upgrade:
  ```
  # Homebrew
  "$(brew --prefix mermaid-cli)/libexec/lib/node_modules/@mermaid-js/mermaid-cli/node_modules/.bin/puppeteer" browsers install chrome-headless-shell
  # MacPorts
  ~/.local/lib/node_modules/@mermaid-js/mermaid-cli/node_modules/.bin/puppeteer browsers install chrome-headless-shell
  ```
  To check: `ls ~/.cache/puppeteer` shows `chrome-headless-shell`.
- **OpenCode.** Only `cli.json` comes from this repo. Set up the providers in `~/.config/opencode/opencode.json` yourself.
