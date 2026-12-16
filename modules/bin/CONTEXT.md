
## Local Scripts

Be sure to source profile values from `~/.config/dotfiles/profile.sh` if relevant to the script being edited.

## realpath

On Macs without `/bin/realpath` (before macOS 13), `setup.sh` also links coreutils' `realpath` from its `gnubin` into `~/.local/bin`. Only that one tool is linked: all of `gnubin` on the PATH would shadow BSD tools like `sed` and `ls`.

## Command inventory

`~/.local/bin` is shared with other installers, not owned by this module. `task status-bin` lists each command and its producer: `modules/bin`, `modules/ergo`, npm or uv. Unknown entries (and entries that aren't symlinks) are reported as changes, so `task status` flags them for review. `task bin` never removes an unknown entry; removing one stays a manual decision.
