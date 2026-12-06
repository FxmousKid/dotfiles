# hosts/coachm5pro.zsh

alias trsh="alias prev=\"cd \$PWD\" && cd \"\$HOME/.local/share/Trash/files\""
alias claude-api='ANTHROPIC_API_KEY=$(cat ~/.claude/.anthropic-personal-key) claude'

# Older bob install, until `bob use` has run with the repo config.
[[ -d "$RELEASES/nvim/nvim-bin" ]] || export PATH="$HOME/.local/share/bob/nvim-bin:$PATH"

export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$HOME/.coast/bin:$PATH:$HOME/Library/Android/sdk/platform-tools"
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
