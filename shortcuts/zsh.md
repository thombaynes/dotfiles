# zsh

Emacs-style bindings, set up to feel like fish (see `modules/zsh/CONTEXT.md`). Caps Lock is remapped to Ctrl (see `modules/key-mappings/`). Abbreviations come from `modules/zsh/abbreviations.list`.

## Cursor & Editing

| Key                 | Action                | Key                      | Action                                                                                                                                                          |
| ------------------- | --------------------- | ------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Ctrl-A` / `Ctrl-E` | Start / end of line   | `Alt-Left` / `Alt-Right` | Back / forward one word                                                                                                                                         |
| `Ctrl-W`            | Delete word backward  | `Alt-D`                  | Delete word forward                                                                                                                                             |
| `Ctrl-U`            | Delete the whole line | `Ctrl-K`                 | Delete to end of line                                                                                                                                           |
| `Ctrl-Y`            | Paste deleted text    | `Ctrl-_`                 | Undo                                                                                                                                                            |
| `Ctrl-C`            | Cancel line           | `Ctrl-D`                 | Exit (empty line) / delete char                                                                                                                                 |
| `Ctrl-L`            | Clear the screen      | `Ctrl-Z`                 | Empty line: resume the suspended job (`fg`). Typed text: stash the line for the next prompt. (Inside a program like nvim it suspends it; list jobs with `jobs`) |

## History & Completion

| Key                        | Action                                                          | Key                   | Action                          |
| -------------------------- | --------------------------------------------------------------- | --------------------- | ------------------------------- |
| `Up` / `Down`              | Search history for what's typed, anywhere in the line           | `Ctrl-R`              | Search history                  |
| `Right` / `Ctrl-F` / `End` | Accept autosuggestion                                           | `Alt-Right` / `Alt-F` | Accept one word of suggestion   |
| `Alt-.`                    | Insert last argument of the previous command (repeat for older) | `Tab`                 | Complete / open completion menu |
| `Shift-Tab`                | Previous entry in the completion menu                           |                       |                                 |

## Shortcuts

| Key               | Action                         | Key          | Action                         |
| ----------------- | ------------------------------ | ------------ | ------------------------------ |
| `Space` / `Enter` | Expand an abbreviation         | `Ctrl-Space` | Plain space, without expanding |
| `Alt-E`           | Edit command line in `$EDITOR` | `Alt-S`      | Prepend `sudo`                 |
| `Alt-H`           | Man page for current command   |              |                                |

## Scripts

| Key                       | Action                                                                                                                                                                                                                                                                                             | Key             | Action                                                                                                                                                                                                                                                                              |
| ------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `kyverno-policy-reporter` | Port-forward Kyverno Policy Reporter UI to `localhost:9090` and open it in the browser (abbr `kpr`; args go to kubectl, e.g. `--context`)                                                                                                                                                          | `week`          | Print the current week number                                                                                                                                                                                                                                                       |
| `worktree-cleanup`        | List git worktrees merged into the default branch across `$HOME_REPO`, `repos/` and `legacy-repos/`; `-r` removes them and their branches, `-rf` also discards uncommitted/untracked changes, `-t` also selects worktrees whose last commit is over 2 weeks old (abbr `wtc`)                       | `pubkey`        | Copy the profile's `$SSH_KEY.pub` to the clipboard                                                                                                                                                                                                                                  |
| `emptytrash`              | Empty the Trash and the download quarantine history                                                                                                                                                                                                                                                | `bedrock-login` | Set `AWS_BEARER_TOKEN_BEDROCK` in the current shell to a short-term Bedrock token signed by the `ergo-bedrock` role (override with `$BEDROCK_ROLE_ARN`; optional region arg, default `$AWS_REGION` or us-west-2); the zsh function evals the `export` line the `bin/` script prints |
| `ergo`                    | Bedrock CLI in `$HOME_REPO/bedrock/cli`. `ergo`/`ergo login` set `AWS_BEARER_TOKEN_BEDROCK` in this shell; `ergo claude` starts the LiteLLM proxy if needed then runs Claude Code; `ergo opencode` runs opencode; `ergo help` summarises the commands. The zsh function evals only the login forms | `code`          | Open Visual Studio Code, on the current directory when given no arguments                                                                                                                                                                                                           |
| `ytaudio`                 | Download just the audio of a YouTube (or other yt-dlp) URL in its original format (usually .opus, no re-encoding) in the current directory; extra args go to yt-dlp (e.g. `--yes-playlist`)                                                                                                        |                 |                                                                                                                                                                                                                                                                                     |

## Abbreviations

| Key     | Action                                                 | Key      | Action                             |
| ------- | ------------------------------------------------------ | -------- | ---------------------------------- |
| `b`     | `bundle`                                               | `bs`     | `brew services`                    |
| `bd`    | `brew doctor`                                          | `be`     | `bundle exec`                      |
| `bi`    | `bundle install`                                       | `dcu`    | `docker-compose up -d`             |
| `dcd`   | `docker-compose down`                                  | `el`     | `ergo login`                       |
| `eo`    | `ergo opencode`                                        | `ga`     | `git add`                          |
| `gaa`   | `git add --all`                                        | `gb`     | `git branch`                       |
| `gbl`   | `git branch --list`                                    | `gbd`    | `git branch -d`                    |
| `gc`    | `git commit -m`                                        | `gca`    | `git commit --amend`               |
| `gcan`  | `git commit --amend --no-edit`                         | `gco`    | `git checkout`                     |
| `gcob`  | `git checkout -b`                                      | `gd`     | `git diff`                         |
| `gf`    | `git fetch`                                            | `gfo`    | `git fetch origin`                 |
| `ghi`   | `git hist`                                             | `gl`     | `git log`                          |
| `gm`    | `git merge FETCH_HEAD --ff-only`                       | `gpl`    | `git pull`                         |
| `gps`   | `git push`                                             | `gpsf`   | `git push --force-with-lease`      |
| `grb`   | `git rebase`                                           | `grba`   | `git rebase --abort`               |
| `grbc`  | `git rebase --continue`                                | `grbi`   | `git rebase -i origin/HEAD`        |
| `grbm`  | `function __abbr_grbm`                                 | `grbom`  | `git rebase origin/HEAD`           |
| `grsh`  | `git reset --hard origin/$(git branch --show-current)` | `grss`   | `git reset --soft HEAD^`           |
| `gs`    | `git status`                                           | `gsh`    | `git stash`                        |
| `gshp`  | `git stash pop`                                        | `gsw`    | `git switch`                       |
| `gswc`  | `git switch -c`                                        | `gt`     | `git tag -a`                       |
| `gtd`   | `git tag -d`                                           | `gtn`    | `git tag -n`                       |
| `k`     | `kubectl`                                              | `ka`     | `kubectl apply -f`                 |
| `kc`    | `kubectl create -f`                                    | `kds`    | `kubectl describe`                 |
| `kdl`   | `kubectl delete`                                       | `ke`     | `kubectl edit`                     |
| `kge`   | `kubectl get all -o wide`                              | `kgn`    | `kubectl get nodes -o wide`        |
| `kgp`   | `kubectl get pods -o wide`                             | `kgr`    | `kubectl get replicasets -o wide`  |
| `kpr`   | `kyverno-policy-reporter`                              | `krs`    | `kubectl rollout status`           |
| `krh`   | `kubectl rollout history`                              | `ll`     | `ls -lhA`                          |
| `mci`   | `mvn clean install`                                    | `mcp`    | `mvn clean pre-integration-test`   |
| `n`     | `nx`                                                   | `na`     | `nx affected`                      |
| `nat`   | `nx affected -t`                                       | `nb`     | `nx build`                         |
| `ne`    | `nx e2e`                                               | `nf`     | `nx format:write`                  |
| `nfc`   | `nx format:check`                                      | `ngen`   | `nx generate`                      |
| `ngr`   | `nx graph`                                             | `nln`    | `nx lint`                          |
| `nmg`   | `nx migrate`                                           | `nr`     | `nx run`                           |
| `nrm`   | `nx run-many`                                          | `nrmt`   | `nx run-many -t`                   |
| `nrst`  | `nx reset`                                             | `ns`     | `nx serve`                         |
| `nsp`   | `nx show projects`                                     | `nt`     | `nx test`                          |
| `p`     | `pnpm`                                                 | `pa`     | `pnpm add`                         |
| `pad`   | `pnpm add -D`                                          | `pau`    | `pnpm run audit:deps`              |
| `pb`    | `pnpm build`                                           | `pci`    | `pnpm install --frozen-lockfile`   |
| `pdc`   | `pnpm run depcheck`                                    | `pdx`    | `pnpm dlx`                         |
| `pe`    | `pnpm exec`                                            | `pf`     | `pnpm format`                      |
| `pi`    | `pnpm install`                                         | `pl`     | `pnpm lint`                        |
| `pls`   | `pnpm ls`                                              | `pout`   | `pnpm outdated`                    |
| `prm`   | `pnpm remove`                                          | `prn`    | `pnpm run`                         |
| `pst`   | `pnpm start`                                           | `pstd`   | `pnpm start:dev`                   |
| `pstdb` | `pnpm start:debug`                                     | `pstp`   | `pnpm start:prod`                  |
| `pt`    | `pnpm test`                                            | `ptc`    | `pnpm test:cov`                    |
| `ptd`   | `pnpm test:debug`                                      | `pte`    | `pnpm test:e2e`                    |
| `ptu`   | `pnpm test:unit`                                       | `ptw`    | `pnpm test:watch`                  |
| `pu`    | `pnpm update`                                          | `rc`     | `bundle exec rails console`        |
| `rdb`   | `rails db:`                                            | `rdbm`   | `rails db:migrate`                 |
| `rdbp`  | `rails db:prepare`                                     | `rdbr`   | `rails db:reset`                   |
| `rmod`  | `rspec $(git ls-files --modified spec)`                | `rps`    | `rails parallel:spec`              |
| `rs`    | `rails server`                                         | `rsp`    | `bundle exec rspec`                |
| `sr`    | `bundle exec spring rails`                             | `srs`    | `bundle exec spring rails s`       |
| `src`   | `bundle exec spring rails c`                           | `tfa`    | `tofu apply`                       |
| `tfa0`  | `tofu apply --refresh=false`                           | `tfp`    | `tofu plan`                        |
| `tfp0`  | `tofu plan --refresh=false`                            | `tfr`    | `tofu refresh`                     |
| `tfs`   | `tofu state`                                           | `tfsl`   | `tofu state list`                  |
| `tfsm`  | `tofu state mv`                                        | `t`      | `task`                             |
| `ts`    | `task status`                                          | `tsdoff` | `tailscale set --accept-dns=false` |
| `tsdon` | `tailscale set --accept-dns=true`                      | `tss`    | `tailscale status`                 |
| `wtc`   | `worktree-cleanup`                                     |          |                                    |

