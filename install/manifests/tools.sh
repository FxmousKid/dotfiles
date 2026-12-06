#!/bin/sh
# shellcheck disable=SC2034
# Tool manifest sourced by install-tools.sh; one row per tool (format: install/README.md).
# Fields: bin | brew | dnf | copr | apt | gh_repo | custom_fn | eget_filters | eget_file
# Leave apt empty when the package installs a different command name (fd-find -> fdfind).

NVIM_DEFAULT='v0.12.7'
DEFAULT_OFF=' glow '
JAVA_SDKMAN_VERSION='21.0.12-tem'
SDKMAN_INSTALL_URL='https://get.sdkman.io?ci=true&rcupdate=false'

TOOLS="
zsh|zsh|zsh||zsh||||
make|make|make||make||||
unzip|unzip|unzip||unzip||||
zip|zip|zip||zip||||
cargo|rust|cargo||cargo||||
clang|llvm|clang||clang||||
clangd|llvm|clang-tools-extra||clangd||||
java||||||install_java||
tmux|tmux|tmux||tmux||||
cscope|cscope|cscope||cscope||||
zellij|zellij|zellij|varlad/zellij||zellij-org/zellij||--asset ^no-web|
yazi|yazi|yazi|lihaohong/yazi||sxyazi/yazi||--asset ^musl|
atuin|atuin|atuin|||atuinsh/atuin||--asset ^musl --asset ^update --asset ^server|
lazygit|lazygit|lazygit|atim/lazygit||jesseduffield/lazygit|||
fastfetch|fastfetch|fastfetch|||fastfetch-cli/fastfetch||--asset ^polyfilled --asset ^.zip|*/usr/bin/fastfetch
eza|eza|eza|||eza-community/eza||--asset ^no_libgit --asset ^.zip|
delta|git-delta|git-delta|||dandavison/delta|||
rg|ripgrep|ripgrep||ripgrep|BurntSushi/ripgrep|||
fd|fd|fd-find|||sharkdp/fd||--asset ^musl|
fzf|fzf|fzf||fzf|junegunn/fzf|||
glow|glow|glow|||charmbracelet/glow|||
tree|tree|tree||tree||||
gh|gh|gh||gh|cli/cli|||
ag|the_silver_searcher|the_silver_searcher||silversearcher-ag||||
bob|||||MordechaiHadad/bob||@bob|
nvim|neovim|neovim||||install_neovim||
nvm||||||install_nvm||
node||||||install_node||
zap||||||install_zap||
lvim||||||install_lvim||
"
