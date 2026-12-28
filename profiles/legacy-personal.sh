# Legacy personal laptop (the 2015 MacBook Pro) profile.
# Plain assignments only: sourced by bash (scripts/functions.sh, bin/) and zsh (zsh/.zprofile).

PROFILE=legacy-personal                # Name of profiles
HOME_REPO="$HOME/home_repo"             # Location of home_repo
DOT_REPO="$HOME/dotfiles"              # Location of this dotfiles repo
TERMINAL=alacritty                      # Faster than Ghostty on older laptops (no Metal renderer)
DEFAULT_BROWSER=chrome                  # macOS default browser (set by modules/duti), opened by Hyper + B
CHAT_APP=NONE                           # No Slack at home. Hyper + C only logs to the Hammerspoon console
SCREEN_GAP_RIGHT=0                     # Points on the right of the built-in screen that Hyper + F leaves empty (0 for none)
LOCAL_CLUSTER=false                    # No cluster on old laptop. Not enough memory
PACKAGE_MANAGER=macports               # Package manager of choice
SSH_KEY="$HOME/.ssh/id_ed25519"        # Location of public SSH key
SSH_AGENT=keychain                     # Where the SSH private key lives: 1password (its SSH agent) or keychain (the key file at SSH_KEY)
GIT_IDENTITY=personal                  # Git name and email: modules/git/.<value>-gitconfig
SKIP_MODULES="ghostty rex oh-my-pi" # List of space-separated modules to skip
