
## Local Scripts

Be sure to source profile values from `~/.config/dotfiles/profile.sh` if relevant to the script being edited.

## realpath

On Macs without `/bin/realpath` (before macOS 13), `setup.sh` also links coreutils' `realpath` from its `gnubin` into `~/.local/bin`. Only that one tool is linked: all of `gnubin` on the PATH would shadow BSD tools like `sed` and `ls`.
