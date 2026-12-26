# Oh My Pi

`omp`, a terminal coding agent forked from pi. Installed by `modules/packages`, `personal` profile only. `setup.sh` only creates `~/.omp/agent/`, where omp keeps its config; nothing is linked into it yet.

## Models: Bedrock through ergo's LiteLLM proxy

omp's built-in `litellm` provider talks to the same local proxy as `ergo claude`. Not yet tested end to end: check that tool calls and streaming work with Ergo.

Needs the one-time AWS setup in `MANUAL_STEPS.md` ("AWS for Bedrock").

```bash
aws login                                          # when the session has expired
"$HOME_REPO/bedrock/claude/start-proxy.sh"         # terminal 1, leave running

# terminal 2. The subshell keeps the key out of your shell
(source "$HOME_REPO/bedrock/.env"
 LITELLM_BASE_URL=http://127.0.0.1:4000/v1 LITELLM_API_KEY=$LITELLM_MASTER_KEY omp --model litellm/ergo)
```

- **Key:** the first proxy run generates `LITELLM_MASTER_KEY` in `bedrock/.env` (git-ignored). Never copy it into this repo.
- **Other Bedrock models:** add them to the proxy and the IAM allow-list (steps in `$HOME_REPO/bedrock/MODELS.md`), then restart the proxy. omp discovers them as `litellm/<alias>`.
- **Why not omp's native `amazon-bedrock` provider:** it works with the `ergo login` token, but that expires after 1 hour. The proxy refreshes its own credentials while `aws login` lasts.

## When making changes

Persistent provider config goes in `~/.omp/agent/models.yml`: keep the file here and symlink it from `setup.sh`. Its `apiKey` can be a `!command` that reads the key from `bedrock/.env`, so no secret is committed.
