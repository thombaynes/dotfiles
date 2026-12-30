## Git Setup
`.gitconfig`, `.gitignore_global`, and `.githelpers` all live here, and are symlinked into `~`.

Commits and tags are signed with SSH (the profile's `$SSH_KEY.pub`, verified through `~/.ssh/allowed_signers`). The profile's `SSH_AGENT` picks where the private key lives, for both ssh and signing. `ssh-config-<value>` is symlinked to `~/.ssh/config`:

- `1password`: 1Password's SSH agent, which must be running. Signs with its `op-ssh-sign`.
- `keychain`: the key file, with its passphrase from the macOS Keychain.

The one-time setup for either is in the root `README.md`.

With 1Password, `setup.sh` writes a missing `$SSH_KEY.pub` from the agent when it offers exactly one key.

`setup.sh` keeps `~/.ssh` at mode 700, and the private key file, if there is one, at 600.

Machine-specific identity (name, email) lives in `.personal-gitconfig` and `.auros-gitconfig`. The profile's `GIT_IDENTITY` picks one, so profiles can share an identity.

`setup.sh [<profile>]` generates `~/.gitconfig-local`, which `.gitconfig` includes: an include of the profile's identity file plus `user.signingkey` and, for 1Password, the signing program. The profile comes from `profiles/`; passing a name switches it.
