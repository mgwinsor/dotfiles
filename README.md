# Configuration Files

## Summary

My dotfiles -- managed by GNU Stow.

## Installation

My NeoVim config and the tmux TPM are added as submodules. To clone this repo
with submodules, use the following command:

```bash
git clone --recurse-submodules git@github.com:mgwinsor/dotifles.git
```

## Usage

Run the `stow` command from the `dotfiles` directory. For example, to create
symlink for NeoVim:

```bash
stow nvim
```

For Tmux, run `prefix` + `I` to install packages once TPM is installed.

### Rex

`stow rex` installs the Lua config. If you already have a local
`~/.config/rex/init.lua`, back it up and merge any settings you want to keep
before stowing. Apply changes with `rex config reload`.

The prefix is `Ctrl+Space`, or `Ctrl+Option+Space` if macOS intercepts it to
switch input sources. Use `v` / `-` to split right / down, `c` to open a tab,
`h/j/k/l` to focus panes, `m` to zoom, `x` to close, and `r` to reload. New
shells inherit the focused terminal's working directory. Use `n` / `p` to
cycle tabs, `,` to rename the current tab, or `1`–`9` to select a tab by
position within the current session.
A number with no matching tab does nothing. Press either prefix twice to
send `Ctrl+Space` to the pane.

Use the prefix then `0` to open a searchable picker for the current session's
tabs. It shows each tab's number, pane count, and the focused pane's foreground
program and working directory when available. The current tab is marked.

`H/J/K/L` resize by 2% of the split. For repeated resizing, use
`Ctrl+Space` then `Shift+r`, resize with `h/j/k/l`, and press `Escape` to exit.
`[` enters Rex's vi-style copy mode (`v` to select, `Ctrl+v` for a rectangle,
`y` to yank); `]` pastes from the clipboard. `s` opens Rex's session picker.
Use `$` (`Shift+4` on a US keyboard) after the prefix to rename the current session.

Press the prefix, then `w`, to open a worktree in a new tab in the current Rex
session. When the focused terminal's repository has multiple worktrees, pick
one by branch, commit, or path. This also works from a pane whose Codex
process is still in the original checkout. The command palette action is
**Open Git Worktree in New Tab**.

### Herdr and OpenCode

On a fresh machine, stow the shared configs and install the Herdr plugin used
by the `Ctrl+h/j/k/l` bindings. The Neovim side is already in the Neovim config.

```bash
stow herdr opencode
herdr plugin install aimdevlee/herdr-nvim-nav
```

To use the shared OpenCode V2 terminal preferences, copy the template before
launching OpenCode or installing the Herdr integration. If `cli.json` already
exists, merge the preferences into it to preserve any local plugin entries.

```bash
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
mkdir -p "$config_dir"
if [ ! -e "$config_dir/cli.json" ] && [ ! -L "$config_dir/cli.json" ]; then
  cp opencode/.config/opencode/cli.example.json "$config_dir/cli.json"
fi
```

For OpenCode integration with Herdr, run `herdr integration install opencode`.
Herdr manages its plugin entry in the local `cli.json`.
