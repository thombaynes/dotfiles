## Git Setup
`.gitconfig`, `.gitignore_global`, and `.githelpers` all live here, and are symlinked into `~`.

Commits and tags are signed with SSH (the profile's `$SSH_KEY.pub`, verified through `~/.ssh/allowed_signers`). `ssh-config` is symlinked to `~/.ssh/config`: it loads the passphrase-protected key from the macOS Keychain, so pushes and signing work after a restart. Putting the passphrase in the Keychain is a manual step in `INSTALL.md`. Machine-specific identity (name, email) lives in `.personal-gitconfig` and `.auros-gitconfig`. The profile's `GIT_IDENTITY` picks one, so profiles can share an identity.

`setup.sh [<profile>]` generates `~/.gitconfig-local`, which `.gitconfig` includes: an include of the profile's identity file plus `user.signingkey`. The profile comes from `profiles/`; passing a name switches it.
