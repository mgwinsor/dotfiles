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
