# Neovim

Leader is `Space`. Plugins: lazy.nvim, fugitive, gitsigns, fzf, neo-tree, which-key, lualine, tmux-navigator, neotest, blink.cmp, conform, render-markdown, markdown-preview, review.nvim, dadbod, built-in LSP.

## Files & Navigation

| Key                | Action               | Key         | Action                                |
| ------------------ | -------------------- | ----------- | ------------------------------------- |
| `<leader>p`        | Find files (fzf-lua) | `<leader>o` | Find symbols / classes (fzf-lua, LSP) |
| `<leader>e`        | Toggle file tree     | `<leader>?` | Show buffer keymaps                   |
| `<leader>-`        | Maximise window      | `<leader>=` | Equalise windows                      |
| `<leader><leader>` | Toggle last buffer   |             |                                       |

## Render

| Key          | Action                                                                                                                                                        | Key          | Action                                                              |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------ | ------------------------------------------------------------------- |
| `<leader>rm` | Toggle in-buffer markdown rendering (on by default, render-markdown)                                                                                          | `<leader>rb` | Open / close live markdown preview in the browser (renders mermaid) |
| `<leader>rh` | Render the Helm chart template in a split (yaml; layered values/<env>/<region> trees infer or prompt env/region, else prompts for a values-*.yaml if several) |              |                                                                     |

## Tabs

| Key          | Action                            | Key         | Action                              |
| ------------ | --------------------------------- | ----------- | ----------------------------------- |
| `gt`         | Next tab                          | `gT`        | Previous tab                        |
| `{n}gt`      | Go to tab number n                | `:tabnew`   | New empty tab                       |
| `:tabe file` | Open file in a new tab            | `<C-w>T`    | Move current split into its own tab |
| `:tabclose`  | Close current tab                 | `:tabonly`  | Close all other tabs                |
| `:tabs`      | List tabs and the windows in them | `:tabm {n}` | Move tab to position n              |

## Editing

| Key       | Action                                          | Key          | Action             |
| --------- | ----------------------------------------------- | ------------ | ------------------ |
| `Y`       | Yank to end of line                             | `<leader>ss` | Toggle spell check |
| `*` / `#` | Visual mode: search for the selection (default) |              |                    |

## Folding (treesitter file types; files open unfolded, specs open as an outline of `it` lines)

| Key         | Action                                 | Key         | Action                          |
| ----------- | -------------------------------------- | ----------- | ------------------------------- |
| `za`        | Toggle fold under cursor               | `zc` / `zo` | Close / open fold under cursor  |
| `zC` / `zO` | Close / open fold and its nested folds | `zM` / `zR` | Close / open all folds          |
| `zm` / `zr` | Close / open one more level            | `zj` / `zk` | Next fold start / prev fold end |
| `[z` / `]z` | Start / end of current fold            |             |                                 |

## LSP

| Key         | Action                                  | Key         | Action                                             |
| ----------- | --------------------------------------- | ----------- | -------------------------------------------------- |
| `gd`        | Go to definition                        | `gD`        | Go to type definition                              |
| `K`         | Hover docs                              | `gK`        | Signature help (function parameters)               |
| `<C-s>`     | Insert mode: signature help (default)   | `grn`       | Rename                                             |
| `gra`       | Code action                             | `grr`       | References                                         |
| `gri`       | Implementation                          | `gO`        | Document symbols                                   |
| `[d` / `]d` | Prev / next diagnostic                  | `<leader>d` | Line diagnostics                                   |
| `<leader>q` | Buffer diagnostics to the location list | `<leader>i` | Toggle inlay hints (inline type / parameter names) |
| `<leader>I` | Add all missing imports (TypeScript)    | `<leader>O` | Organize imports (TypeScript)                      |

## Git (gitsigns)

| Key          | Action                                                                           | Key          | Action             |
| ------------ | -------------------------------------------------------------------------------- | ------------ | ------------------ |
| `]c` / `[c`  | Next / prev hunk                                                                 | `<leader>hp` | Preview hunk       |
| `<leader>hu` | Preview hunk inline                                                              | `<leader>hs` | Stage hunk         |
| `<leader>hr` | Reset hunk                                                                       | `<leader>hd` | Diff against index |
| `<leader>hD` | Toggle inline diff for the whole file (deleted lines above changes, this window) | `<leader>hb` | Toggle line blame  |
| `<leader>hB` | Full blame for line                                                              |              |                    |

## Code review (review.nvim) - comment, then paste into Claude

| Key          | Action                                       | Key          | Action                                         |
| ------------ | -------------------------------------------- | ------------ | ---------------------------------------------- |
| `<leader>vv` | Review uncommitted changes (diff tab)        | `<leader>vb` | Review branch against master                   |
| `<leader>vc` | Review picked commits                        | `<leader>vn` | Note on the line / selection (any file)        |
| `<leader>ve` | Edit the comment under the cursor            | `<leader>vd` | Delete the comment under the cursor            |
| `<leader>vl` | List all comments                            | `<leader>vx` | Copy all comments to the clipboard             |
| `i`          | Diff tab: add a comment (visual for a range) | `F`          | Diff tab: comment on the whole file            |
| `r`          | Diff tab: mark file reviewed, go to next     | `]n` / `[n`  | Diff tab: next / prev comment                  |
| `C`          | Diff tab: copy comments to the clipboard     | `q`          | Diff tab: copy, archive the comments and close |
| `?`          | Diff tab: all keys                           |              |                                                |

## Databases (dadbod) - development and test databases of the project you are in

| Key          | Action                                                              | Key          | Action                                                    |
| ------------ | ------------------------------------------------------------------- | ------------ | --------------------------------------------------------- |
| `<leader>Dd` | Open the project's database (test from a spec file) / back to code  | `<leader>Dp` | Pick from every database in the repo and the local server |
| `<leader>Dr` | Run the SQL paragraph under the cursor, or the selection (any file) | `<leader>Da` | Run all SQL in the file                                   |
| `<leader>Dw` | Save the query for this database                                    | `<leader>De` | Edit the values of a query's :name parameters             |
| `o`          | Database tree: open / close (table > List shows its rows)           | `R`          | Database tree: refresh                                    |
| `?`          | Database tree: all keys                                             |              |                                                           |

## Completion (blink.cmp) and formatting

| Key               | Action                               | Key         | Action                                                                              |
| ----------------- | ------------------------------------ | ----------- | ----------------------------------------------------------------------------------- |
| `<leader>c`       | Toggle autocomplete (off by default) | `<C-space>` | Open completion menu by hand                                                        |
| `<C-n>` / `<C-p>` | Select next / prev item              | `<C-y>`     | Accept item                                                                         |
| `<C-e>`           | Hide menu                            | `<leader>f` | Format file (prettier if the project has a config, jq for other JSON, else the LSP) |

## Testing (neotest)

| Key         | Action           | Key         | Action              |
| ----------- | ---------------- | ----------- | ------------------- |
| `<leader>t` | Run spec file    | `<leader>s` | Run nearest spec    |
| `<leader>l` | Run last spec    | `<leader>a` | Run all specs       |
| `<leader>R` | Show spec output | `<leader>S` | Toggle spec summary |

