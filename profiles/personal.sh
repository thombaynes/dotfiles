# Personal laptop profile, for newer Macs. The 2015 MacBook Pro uses legacy-personal.sh.
# Plain assignments only: sourced by bash (scripts/functions.sh, bin/) and zsh (zsh/.zprofile).

PROFILE=personal                       # Name of profiles
HOME_REPO="$HOME/home_repo"            # Location of home_repo
DOT_REPO="$HOME/dotfiles"              # Location of this dotfiles repo
TERMINAL=ghostty                       # Terminal of choice
DEFAULT_BROWSER=safari                 # macOS default browser (set by modules/duti), opened by Hyper + B
CHAT_APP=NONE                          # No Slack at home. Hyper + C only logs to the Hammerspoon console
SCREEN_GAP_RIGHT=243                   # Points on the right of the built-in screen that Hyper + F leaves empty (broken pixels)
LOCAL_CLUSTER=false                    # No local Kubernetes cluster (true also installs its tools)
PACKAGE_MANAGER=brew                   # Package manager of choice
SSH_KEY="$HOME/.ssh/id_ed25519"        # Location of public SSH key
SSH_AGENT=1password                    # Where the SSH private key lives: 1password (its SSH agent) or keychain (the key file at SSH_KEY)
GIT_IDENTITY=personal                  # Git name and email: modules/git/.<value>-gitconfig
SKIP_MODULES="alacritty"              # List of space-separated modules to skip
