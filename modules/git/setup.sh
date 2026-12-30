#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

. ../../scripts/functions.sh

# Pass a profile name to switch to it before the guard reads it
load_profile "$1"
profile_guard

SOURCE="$(pwd -P)"
DESTINATION="$HOME"

info "Configuring git..."

for fn in .git*; do
    symlink "$SOURCE/$fn" "$DESTINATION/$fn"
done

# ssh config: one per SSH_AGENT value, for keys in 1Password or in a key file with its passphrase in the Keychain
SSH_CONFIG="$SOURCE/ssh-config-$SSH_AGENT"
if [ ! -f "$SSH_CONFIG" ]; then
    error "No $SSH_CONFIG for SSH_AGENT '$SSH_AGENT' in profile '$PROFILE'. Expected 1password or keychain."
    exit 1
fi
make_dir "$HOME/.ssh"
ensure_mode 700 "$HOME/.ssh"
[ -f "$SSH_KEY" ] && ensure_mode 600 "$SSH_KEY"
symlink "$SSH_CONFIG" "$HOME/.ssh/config"

IDENTITY="$SOURCE/.$GIT_IDENTITY-gitconfig"
if [ ! -f "$IDENTITY" ]; then
    error "No $IDENTITY for profile '$PROFILE'."
    exit 1
fi

PUBKEY="$SSH_KEY.pub"
if [ ! -f "$PUBKEY" ]; then
    if [ "$SSH_AGENT" != 1password ]; then
        substep_error "No $PUBKEY, so commits cannot be signed. Create a key with ssh-keygen -t ed25519 -f $SSH_KEY, then run ssh-add --apple-use-keychain $SSH_KEY."
    elif dry_run; then
        would "write $PUBKEY from 1Password"
    else
        # A new Mac has no key files, so take the public key from the agent, if there is no doubt which one
        AGENT_KEYS="$(SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock" ssh-add -L 2>/dev/null | grep '^ssh-')"
        if [ "$(grep -c . <<< "$AGENT_KEYS")" -eq 1 ]; then
            write_file "$PUBKEY" "$AGENT_KEYS"
        else
            substep_error "No $PUBKEY, and 1Password's SSH agent doesn't offer exactly one key, so commits cannot be signed. Do the 1Password step in MANUAL_STEPS.md, then run task git."
        fi
    fi
fi

# ~/.gitconfig-local is generated rather than linked, as it combines the profile's identity file with its signing key.
# The whole file is rewritten from here, so don't add anything to it by hand: put it in the profile's identity file instead.
LOCAL_CONFIG="[include]
	path = $IDENTITY
[user]
	signingkey = $PUBKEY"
# git signing ignores ~/.ssh/config, so 1Password needs setting here as well as in ssh-config-1password
if [ "$SSH_AGENT" = 1password ]; then
    LOCAL_CONFIG+="
[gpg \"ssh\"]
	program = /Applications/1Password.app/Contents/MacOS/op-ssh-sign"
fi
write_file "$HOME/.gitconfig-local" "$LOCAL_CONFIG"

# Local verification of SSH signatures (git log --show-signature): trust our own key for our own email.
# The email is read from the identity file, as ~/.gitconfig-local may not include it yet in a dry run.
if [ -f "$PUBKEY" ]; then
    write_file "$HOME/.ssh/allowed_signers" "$(git config --file "$IDENTITY" user.email) $(cat "$PUBKEY")"
fi

success "Finished configuring git."
