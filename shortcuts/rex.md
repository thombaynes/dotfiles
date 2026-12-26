# Rex

Prefix is `ctrl+space`, as in tmux. Written as `Prefix x` below. The prefix bindings (marked "mine") come from `modules/rex/init.lua`, and everything else is Rex's default. Both work. `shift+cmd+p` opens the command palette, which lists every action and its key.

## Tabs

| Key                        | Action                        | Key                                 | Action                      |
| -------------------------- | ----------------------------- | ----------------------------------- | --------------------------- |
| `Prefix c` / `cmd+t`       | New tab (Prefix c is mine)    | `alt+cmd+w`                         | Close tab                   |
| `ctrl+tab` / `shift+cmd+]` | Next tab                      | `ctrl+shift+tab` / `shift+cmd+[`    | Previous tab                |
| `cmd+1-9`                  | Go to tab                     | `ctrl+shift+up` / `ctrl+shift+down` | Move tab backward / forward |
| `Prefix b`                 | Move pane to a new tab (mine) | `shift+cmd+t`                       | Undo close                  |

## Panes

| Key                               | Action                            | Key                          | Action                               |
| --------------------------------- | --------------------------------- | ---------------------------- | ------------------------------------ |
| `Prefix \` / `cmd+d`              | Split right (Prefix \ is mine)    | `Prefix -` / `shift+cmd+d`   | Split down (Prefix - is mine)        |
| `shift+cmd+left` / `shift+cmd+up` | Split left / up                   | `cmd+enter`                  | Split where there is most room       |
| `alt+cmd+arrows`                  | Focus pane in that direction      | `cmd+]` / `cmd+[`            | Focus next / previous pane           |
| `alt+shift+cmd+arrows`            | Move pane in that direction       | `shift+left` / `shift+right` | Resize pane left / right by 5 (mine) |
| `shift+up` / `shift+down`         | Resize pane up / down by 5 (mine) | `shift+cmd+enter`            | Zoom pane                            |
| `alt+cmd+enter`                   | Float pane                        | `cmd+w`                      | Close pane                           |

## Sessions and windows

| Key           | Action                      | Key           | Action           |
| ------------- | --------------------------- | ------------- | ---------------- |
| `cmd+k`       | Change session (picker)     | `cmd+n`       | New session      |
| `alt+cmd+n`   | New session on another host | `cmd+r`       | Refresh sessions |
| `shift+cmd+n` | New window                  | `shift+cmd+w` | Close window     |
| `ctrl+cmd+f`  | Toggle full screen          |               |                  |

## Scrolling, search and copy

| Key                    | Action                         | Key                           | Action                  |
| ---------------------- | ------------------------------ | ----------------------------- | ----------------------- |
| `cmd+up` / `cmd+down`  | Jump to previous / next prompt | `cmd+pageup` / `cmd+pagedown` | Scroll a page up / down |
| `cmd+home` / `cmd+end` | Scroll to top / bottom         | `cmd+f`                       | Find                    |
| `cmd+g`                | Find next                      | `shift+cmd+c`                 | Enter copy mode         |
| `cmd+p`                | Go to anything                 | `ctrl+cmd+i`                  | Insert a path           |

## Misc

| Key               | Action                | Key            | Action                                            |
| ----------------- | --------------------- | -------------- | ------------------------------------------------- |
| `Prefix r`        | Reload config (mine)  | `Prefix space` | Send ctrl+space to the program in the pane (mine) |
| `shift+cmd+p`     | Command palette       | `cmd+,`        | Settings                                          |
| `cmd+=` / `cmd+-` | Bigger / smaller text | `cmd+0`        | Reset text size                                   |
| `cmd+/`           | Toggle sidebar        | `cmd+.`        | Toggle activity                                   |

