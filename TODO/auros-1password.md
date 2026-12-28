Move the auros profile to 1Password, as the personal profile already is (SSH key, commit signing, `read_secret`):
- DECIDE FIRST - Which 1Password account goes on the work laptop (work or personal), and whether Auros allows it. Check whether Auros already installs 1Password: if so, leave the app out of the Brewfile for auros, as with Chrome and Slack.
- PACKAGES - In modules/packages/Brewfile, extend the `1password` and `1password-cli` conditions to auros. Run `task packages`.
- APP - Do the 1Password step in MANUAL_STEPS.md, importing that laptop's own `~/.ssh/id_ed25519`. The agent only reads the Private, Personal or Employee vault by default; any other vault needs `~/.config/1Password/ssh/agent.toml`.
- SWITCH - Set `SSH_AGENT=1password` in profiles/auros.sh, then run `task git`. It links ssh-config-1password and changes commit signing.
- CHECK - `ssh -T git@github.com`, a signed commit (`git log --show-signature -1`), `op vault list`, and `task status-git` in sync. Then delete `~/.ssh/id_ed25519`, but keep the `.pub`: signing needs it.
- DOCS - Drop "personal profile only" for 1Password in AGENTS.md, MANUAL_STEPS.md and modules/packages/CONTEXT.md, and move auros to the 1Password path in README.md steps 1 and 6.
