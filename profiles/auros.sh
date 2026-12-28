# Auros work laptop (Apple silicon) Profile
# Plain assignments only: sourced by bash (scripts/functions.sh, bin/) and zsh (zsh/.zprofile).

PROFILE=auros                          # Profile name
HOME_REPO="$HOME/home_repo"            # Location of home_repo
DOT_REPO="$HOME/tdot"                  # Location of this dotfiles repo
TERMINAL=ghostty                       # Terminal of choice
DEFAULT_BROWSER=chrome                 # macOS default browser (set by modules/duti), opened by Hyper + B
CHAT_APP=slack                         # Messaging app, opened by Hyper + C (NONE for no app)
SCREEN_GAP_RIGHT=0                     # Points on the right of the built-in screen that Hyper + F leaves empty (0 for none)
LOCAL_CLUSTER=true                     # Indicates if the local cluster is active
PACKAGE_MANAGER=brew                   # Package manager of choice
SSH_KEY="$HOME/.ssh/id_ed25519"        # Location of public SSH key
SSH_AGENT=keychain                     # Where the SSH private key lives: 1password (its SSH agent) or keychain (the key file at SSH_KEY)
GIT_IDENTITY=auros                     # Git name and email: modules/git/.<value>-gitconfig
SKIP_MODULES="alacritty ergo rex oh-my-pi" # List of space-separated modules to skip
