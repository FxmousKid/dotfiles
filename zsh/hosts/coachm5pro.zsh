#custom stuff
alias trsh="alias prev=\"cd \$PWD\" && cd \"\$HOME/.local/share/Trash/files\""
alias claude-api='ANTHROPIC_API_KEY=$(cat ~/.claude/.anthropic-personal-key) claude'

# bob (nvim manager): zshenv adds $RELEASES/nvim/nvim-bin once `bob use` has run
# with the repo config; until then, the older install under ~/.local/share.
[[ -d "$RELEASES/nvim/nvim-bin" ]] || export PATH="$HOME/.local/share/bob/nvim-bin:$PATH"

# coast
export PATH="$HOME/.coast/bin:$PATH"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# android
export PATH="$PATH:$HOME/Library/Android/sdk/platform-tools"
