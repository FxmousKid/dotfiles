#!/bin/sh
# shellcheck disable=SC2034
# Tool table sourced by install.sh; format in install/README.md.
# bin | packages | gh_repo | gh_libc | eget_filters | eget_file | cargo | custom_fn

NVIM_DEFAULT='v0.12.7'
NVIM_MIN='0.12'
# tool:tag tried when the latest release binary needs a newer glibc (tree-sitter 0.26+: 2.39).
EGET_FALLBACK_TAGS='tree-sitter:v0.25.10'
JAVA_SDKMAN_VERSION='21.0.12-tem'
SDKMAN_INSTALL_URL='https://get.sdkman.io?ci=true&rcupdate=false'

TOOLS="
git|git||||||
curl|curl||||||
zsh|zsh||||||
cc|apt:build-essential dnf:gcc pacman:gcc zypper:gcc apk:build-base||||||
make|make brew:-||||||
unzip|unzip||||||
zip|zip||||||
cargo|cargo brew:rust pacman:rust zypper:rust||||||
rg|ripgrep|BurntSushi/ripgrep|musl|||ripgrep|
fd|fd apt:fd-find dnf:fd-find|sharkdp/fd|musl|||fd-find|
fzf|fzf|junegunn/fzf|static||||
tree-sitter|- brew:tree-sitter-cli pacman:tree-sitter-cli apk:tree-sitter-cli|tree-sitter/tree-sitter|gnu|--asset ^cli --asset ^web||tree-sitter-cli|
bob|- brew:bob|MordechaiHadad/bob|gnu|@bob||bob-nvim|
nvim|||||||install_neovim
zap|||||||install_zap
atuin|atuin|atuinsh/atuin|musl|--asset ^update --asset ^server||atuin|
fastfetch|fastfetch|fastfetch-cli/fastfetch|gnu|--asset ^polyfilled --asset ^.zip|*/usr/bin/fastfetch||
zellij|zellij apt:- dnf:-|zellij-org/zellij|musl|--asset ^no-web||zellij|
tmux|tmux||||||
yazi|yazi apt:- dnf:-|sxyazi/yazi|musl|||yazi-fm yazi-cli|
lazygit|lazygit dnf:-|jesseduffield/lazygit|static||||
eza|eza dnf:-|eza-community/eza|gnu|--asset ^no_libgit --asset ^.zip||eza|
delta|git-delta apk:delta|dandavison/delta|gnu|||git-delta|
glow|glow apt:- apk:-|charmbracelet/glow|static||||
tree|tree||||||
gh|gh pacman:github-cli apk:github-cli|cli/cli|static|--asset ^.pkg|||
ag|the_silver_searcher apt:silversearcher-ag||||||
cscope|cscope apk:-||||||
clang|clang brew:llvm||||||
clangd|clangd brew:llvm dnf:clang-tools-extra pacman:clang apk:clang-extra-tools zypper:clang-tools||||||
java|||||||install_java
node|- apk:nodejs,npm||||||install_node
lvim|||||||install_lvim
alacritty|alacritty brew:--cask,alacritty||||||
"
