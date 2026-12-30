Log a bug with Neovim: 0.13.0 segfaults on resume if a long message arrived while it was suspended with Ctrl-Z.

- SEARCH - Look for an existing issue first: https://github.com/neovim/neovim/issues (two quick searches on 2026-12-30, `compose_line crash` and `msg_set_pos segfault`, found none). Try a nightly build too, as it may already be fixed.
- POST - File the report below. Attach the crash report `~/Library/Logs/DiagnosticReports/nvim-2026-12-30-100911.ips`, which is from the `--clean` repro. Read it first, as it includes machine details.
- CLEAN UP - Once a fixed version is installed, remove the message holding from `modules/nvim/lua/config/autocmds.lua` (keep the logging, see `nvim-metrics.md`) and its mention in `modules/nvim/CONTEXT.md`.

## Draft report

**Title:** Segfault in compose_line on resume (`fg`) when a multi-line message was emitted while suspended

### Problem

If `nvim_echo` emits a message that needs the hit-enter prompt while nvim is suspended with Ctrl-Z, the `nvim --embed` server segfaults when the TUI is resumed with `fg`. Any unsaved changes are lost.

The server keeps running while the TUI is suspended, so file watchers and other scheduled callbacks can still emit messages. The built-in autoread watcher (`runtime/lua/nvim/autoread.lua`) can trigger it, by echoing a multi-line error when `:checktime` fails.

### Steps to reproduce

1. Run this in a shell with job control:

   ```sh
   nvim --clean +'lua vim.defer_fn(function() vim.api.nvim_echo({{("line\n"):rep(14)}}, true, {}) end, 5000)'
   ```

2. Press Ctrl-Z within 5 seconds.
3. Wait until the 5 seconds have passed, then run `fg`.

nvim crashes with `EXC_BAD_ACCESS (SIGSEGV)`, `KERN_INVALID_ADDRESS at 0x0000000000000000`:

```
compose_line + 668
compose_area + 116
ui_comp_msg_set_pos + 192
ui_call_msg_set_pos + 60
ui_ext_msg_set_pos + 124
msg_scroll_flush + 140
ui_flush + 228
wait_key_or_event + 16
state_wait_key + 72
wait_return + 676
msg_end + 68
msg_multihl + 492
nvim_echo + 912
nlua_api_nvim_echo + 660
(luajit)
nlua_schedule_event + 160
state_handle_k_event + 128
nv_event + 64
normal_execute + 4996
state_enter + 392
main + 12004
```

With a similar 14-line message and a minimal config, the crash did not happen without suspending. Holding the message until `UIEnter` also avoided it. `nvim_list_uis()` is empty when the message is emitted.

### Expected behavior

The message and hit-enter prompt show on resume, without a crash.

### Environment

- Nvim: v0.13.0, Release, LuaJIT 2.1.1795877850 (Homebrew)
- Vim (not nvim) behaves the same?: not tested
- OS: macOS 15.8.4, arm64
- Terminal: tmux 3.8a (the repro), also seen in daily use under Ghostty
- `$TERM`: fill in from `echo $TERM`
