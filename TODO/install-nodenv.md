# Install nodenv without Homebrew

Use nodenv's official git checkout, then add `node-build` as a plugin for
`nodenv install`. This dotfiles repo already loads nodenv from zsh, so **don't
run `nodenv init` and don't edit `~/.zshrc` or `~/.zprofile`**.

The commands below install the tools and Node; they don't edit the repo.

## 1. Install Apple's command-line tools

These provide `git`, a compiler and headers needed if Node has to be built from
source. Skip this if `xcode-select -p` already prints a path.

```sh
xcode-select --install
```

Accept the installer, then continue.

## 2. Install nodenv from GitHub

This machine already has `~/.nodenv`, containing the repo's global-version
symlink (`~/.nodenv/version`). A plain `git clone ... ~/.nodenv` would therefore
fail. Preserve that symlink, make room for the checkout, and restore it:

```sh
version_target=$(readlink "$HOME/.nodenv/version")
rm "$HOME/.nodenv/version"
rmdir "$HOME/.nodenv"
git clone https://github.com/nodenv/nodenv.git "$HOME/.nodenv"
ln -s "$version_target" "$HOME/.nodenv/version"
```

Before running this, check that `~/.nodenv` contains **only** that `version`
symlink (`ls -la ~/.nodenv`). If it has other files, or is already a git
checkout, stop and inspect rather than deleting anything. For an existing
checkout, update it with `git -C ~/.nodenv pull` instead.

## 3. Install node-build

This plugin supplies `nodenv install`, which downloads and installs Node
versions:

```sh
git clone https://github.com/nodenv/node-build.git "$HOME/.nodenv/plugins/node-build"
```

## 4. Make nodenv available in this shell

New login shells get nodenv through this repo's zsh config. For the shell you
are installing from right now:

```sh
export PATH="$HOME/.nodenv/bin:$PATH"
nodenv --version
```

## 5. Install the repo's global Node version

`~/.nodenv/version` points at
`modules/zsh/runtime-versions/nodenv_version` in this repo, currently pinning
`22.23.4`. Install it and generate the shims:

```sh
nodenv install "$(cat "$HOME/.nodenv/version")"
nodenv rehash
```

If `nodenv install` says the version definition is missing, update the plugin
and retry:

```sh
git -C "$HOME/.nodenv/plugins/node-build" pull
nodenv install "$(cat "$HOME/.nodenv/version")"
nodenv rehash
```

## 6. Open a fresh shell and verify

```sh
exec zsh -l

command -v nodenv
command -v node
nodenv version
node --version
npm --version
```

`nodenv version` should report `22.23.4` (possibly with the path that set it).
The Node and npm paths should be under `~/.nodenv/versions/22.23.4/`, and
`node --version` should print `v22.23.4`.

## Everyday use

```sh
nodenv install --list          # versions available to install
nodenv install 22              # latest Node 22 known to node-build
nodenv global 22.23.4          # writes through the symlink back into the repo
cd /path/to/project
nodenv local 22.23.4           # project-specific .node-version
```

To update nodenv and node-build later:

```sh
git -C "$HOME/.nodenv" pull
git -C "$HOME/.nodenv/plugins/node-build" pull
nodenv rehash
```

## If something goes wrong

- `nodenv: command not found`: start a new login shell, or run step 4's `export`.
- `nodenv install` is missing: check that `~/.nodenv/plugins/node-build` exists.
- The wrong Node is selected: run `nodenv version`; a `.node-version` in the
  current directory or a parent takes precedence over the global version.
- A source build fails: check the
  [node-build build environment guide](https://github.com/nodenv/node-build/wiki#suggested-build-environment)
  and its
  [build-failure discussions](https://github.com/nodenv/node-build/discussions/categories/build-failures).

Sources: [nodenv basic git checkout](https://github.com/nodenv/nodenv#basic-git-checkout)
and [node-build plugin installation](https://github.com/nodenv/node-build#clone-as-nodenv-plugin-using-git).
