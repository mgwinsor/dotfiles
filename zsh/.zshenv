# Environment variables
export SDKMAN_DIR="$HOME/.sdkman"
export GOPATH="$HOME/go"
export BUN_INSTALL="$HOME/.bun"

export EDITOR='nvim'
[[ -n $SSH_CONNECTION ]] && export EDITOR='vim'

# Non-login shells skip .zprofile and may not inherit its PATH.
if [[ ! -o login ]]; then
  typeset -U path
  path=(
    "$BUN_INSTALL/bin"
    "$GOPATH/bin"
    "$HOME/.cargo/bin"
    "$HOME/.local/bin"
    "$HOME/.lmstudio/bin"
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
    "${path[@]}"
  )
fi

# Secrets
[[ -f "${ZDOTDIR:-$HOME}/.zsh_secrets" ]] && source "${ZDOTDIR:-$HOME}/.zsh_secrets"
