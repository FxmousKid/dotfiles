#!/bin/sh
# Symlink these dotfiles into place. See install/README.md.
set -eu

DOTFILES="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
TS="$(date +%Y%m%d-%H%M%S)"
DRY=0
ASSUME_YES=0

. "$DOTFILES/install/lib/ui.sh"

case "$(uname)" in
  Darwin) OSKEY=darwin ;;
  Linux)  OSKEY=linux ;;
  *)      OSKEY=other ;;
esac

# key|default(on/off)|platform(all/darwin/linux)|label; links are in do_links().
REGISTRY="
zsh|on|all|shell config (.zshenv .zshrc .zprofile p10k)
alacritty|on|all|terminal emulator
zellij|on|all|terminal multiplexer
nvim|on|all|Neovim (main editor)
lvim|on|all|LunarVim (legacy, runs on Neovim 0.10.4)
bob|on|all|nvim version manager
atuin|on|all|shell history
fastfetch|on|all|system fetch
yazi|on|all|file manager
lazygit|on|all|git TUI
tmux|on|all|tmux
bash|off|all|bash fallback configs
karabiner|on|darwin|keyboard rules (Karabiner-Elements)
xmodmap|off|linux|X11 key remap
hyprland|off|linux|Wayland compositor
"

usage() {
  say "Usage: ./install/install.sh [-y] [-n] [-h]"
  say "  -y   non-interactive: link this OS's default components"
  say "  -n   dry run (print actions, make no changes)"
  say "  -h   this help"
}

KEYS=""
ENABLED=" "
while IFS='|' read -r key def plat _label; do
  [ -z "$key" ] && continue
  [ "$plat" = all ] || [ "$plat" = "$OSKEY" ] || continue
  KEYS="$KEYS $key"
  [ "$def" = on ] && ENABLED="$ENABLED$key "
done <<EOF
$REGISTRY
EOF

label_of() {
  while IFS='|' read -r key _def _plat label; do
    [ "$key" = "$1" ] && { printf '%s' "$label"; return 0; }
  done <<EOF
$REGISTRY
EOF
}

# Symlink $2 -> $1, moving anything real already there to $2.bak.<time>.
link() {
  src="$1"; dest="$2"
  if [ ! -e "$src" ]; then
    say "  ${YLW}[miss]${RST}   $src ${DIM}(no source; skipped)${RST}"; return 0
  fi
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    say "  ${DIM}[ok]     $dest${RST}"; return 0
  fi
  if [ "$DRY" -eq 1 ]; then
    if   [ -L "$dest" ]; then say "  ${GRN}[relink]${RST} $dest ${DIM}(dry)${RST}"
    elif [ -e "$dest" ]; then say "  ${YLW}[backup+link]${RST} $dest ${DIM}(dry)${RST}"
    else                      say "  ${GRN}[link]${RST}   $dest ${DIM}(dry)${RST}"; fi
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ]; then
    ln -sfn "$src" "$dest"; say "  ${GRN}[relink]${RST} $dest -> $src"
  elif [ -e "$dest" ]; then
    mv "$dest" "$dest.bak.$TS"; ln -sfn "$src" "$dest"
    say "  ${YLW}[backup]${RST} $dest -> $dest.bak.$TS"
    say "  ${GRN}[link]${RST}   $dest -> $src"
  else
    ln -sfn "$src" "$dest"; say "  ${GRN}[link]${RST}   $dest -> $src"
  fi
}

do_links() {
  case "$1" in
    zsh)
      link "$DOTFILES/zsh/zshenv"   "$HOME/.zshenv"
      # Nested shells (zellij panes) read $ZDOTDIR/.zshenv, not ~/.zshenv.
      link "$DOTFILES/zsh/zshenv"   "$CONFIG/zsh/.zshenv"
      link "$DOTFILES/zsh/zshrc"    "$CONFIG/zsh/.zshrc"
      link "$DOTFILES/zsh/zprofile" "$CONFIG/zsh/.zprofile"
      link "$DOTFILES/zsh/p10k.zsh" "$CONFIG/zsh/.p10k.zsh"
      link "$DOTFILES/zsh/hosts"    "$CONFIG/zsh/hosts" ;;
    alacritty) link "$DOTFILES/alacritty" "$CONFIG/alacritty" ;;
    zellij)    link "$DOTFILES/zellij"    "$CONFIG/zellij" ;;
    lvim)      link "$DOTFILES/lvim"      "$CONFIG/lvim" ;;
    nvim)      link "$DOTFILES/nvim"      "$CONFIG/nvim" ;;
    bob)       link "$DOTFILES/bob"       "$CONFIG/bob" ;;
    atuin)     link "$DOTFILES/atuin"     "$CONFIG/atuin" ;;
    fastfetch) link "$DOTFILES/fastfetch" "$CONFIG/fastfetch" ;;
    yazi)      link "$DOTFILES/yazi"      "$CONFIG/yazi" ;;
    lazygit)   link "$DOTFILES/lazygit"   "$CONFIG/lazygit" ;;
    tmux)      link "$DOTFILES/tmux/tmux.conf" "$HOME/.tmux.conf" ;;
    bash)
      link "$DOTFILES/bash/bashrc"       "$HOME/.bashrc"
      link "$DOTFILES/bash/bash_profile" "$HOME/.bash_profile"
      link "$DOTFILES/bash/bash_logout"  "$HOME/.bash_logout" ;;
    karabiner)
      link "$DOTFILES/karabiner/alacritty.json" \
           "$CONFIG/karabiner/assets/complex_modifications/alacritty.json" ;;
    xmodmap)   link "$DOTFILES/Xmodmap/Xmodmap" "$HOME/.Xmodmap" ;;
    hyprland)  link "$DOTFILES/hyprland"        "$CONFIG/hypr" ;;
  esac
}

# Pre-grant vendored plugin permissions in Zellij's own format: zjstatus's
# 1-row pane can't show the approval prompt. $1 label, $2 wasm, $3 grants, $4 file.
seed_zellij_plugin_perms() {
  label="$1" wasm="$2" grants="$3" perm="$4"
  [ -e "$wasm" ] || return 0
  entry_count=0
  if [ -f "$perm" ]; then
    entry_count="$(grep -Fxc "\"$wasm\" {" "$perm" 2>/dev/null || true)"
  fi
  if [ "$entry_count" -eq 1 ]; then
    current_grants="$(awk -v wanted="\"$wasm\" {" '
      $0 == wanted { inside = 1; next }
      inside && $0 == "}" { exit }
      inside { print }
    ' "$perm")"
    if [ "$current_grants" = "$grants" ]; then
      say "  ${DIM}[ok]     $label permissions already granted${RST}"; return 0
    fi
    say "  ${YLW}[warn]${RST}   $label has a custom permission entry; leaving it unchanged"
    return 0
  fi
  if [ "$entry_count" -gt 1 ]; then
    say "  ${YLW}[warn]${RST}   $label has duplicate permission entries; leaving them unchanged"
    return 0
  fi
  if [ "$DRY" -eq 1 ]; then
    say "  ${GRN}[grant]${RST}  $label permissions ${DIM}(dry)${RST}"; return 0
  fi
  mkdir -p "$(dirname "$perm")"
  printf '"%s" {\n%s\n}\n' "$wasm" "$grants" >> "$perm"
  say "  ${GRN}[grant]${RST}  $label permissions -> $perm"
}

seed_zellij_perms() {
  case "$OSKEY" in
    darwin) perm="$HOME/Library/Caches/org.Zellij-Contributors.Zellij/permissions.kdl" ;;
    *)      perm="${XDG_CACHE_HOME:-$HOME/.cache}/zellij/permissions.kdl" ;;
  esac
  seed_zellij_plugin_perms \
    "zjstatus" \
    "$CONFIG/zellij/plugins/zjstatus.wasm" \
    "    RunCommands
    ReadApplicationState
    ChangeApplicationState" \
    "$perm"
  seed_zellij_plugin_perms \
    "MultiView" \
    "$CONFIG/zellij/plugins/multiview.wasm" \
    "    ReadApplicationState
    ReadPaneContents
    ChangeApplicationState" \
    "$perm"
}

# Never fails: on any snag it prints the manual command instead.
ensure_default_shell() {
  case "${SHELL:-}" in
    */zsh) say "  ${DIM}[ok]     default shell is already zsh ($SHELL)${RST}"; return 0 ;;
  esac
  if ! have zsh; then
    say "  ${YLW}[skip]${RST}   zsh not on PATH — run install-tools.sh, then re-run"
    return 0
  fi
  zshpath="$(command -v zsh)"
  if [ "$DRY" -eq 1 ]; then
    say "  ${GRN}[chsh]${RST}   would set default shell to $zshpath ${DIM}(dry)${RST}"
    return 0
  fi
  if ! grep -qx "$zshpath" /etc/shells 2>/dev/null; then
    if printf '%s\n' "$zshpath" | sudo tee -a /etc/shells >/dev/null; then
      say "  ${GRN}[shells]${RST} added $zshpath to /etc/shells"
    else
      say "  ${YLW}[warn]${RST}   couldn't add $zshpath to /etc/shells — run manually:"
      # say() expands backslashes once, so \\\\n prints a literal \n.
      say "  ${YLW}       ${RST}  printf '%s\\\\n' \"$zshpath\" | sudo tee -a /etc/shells && chsh -s \"$zshpath\""
      return 0
    fi
  fi
  if ! [ -t 0 ]; then
    say "  ${YLW}[skip]${RST}   no TTY for chsh — run manually: chsh -s \"$zshpath\""
    return 0
  fi
  if chsh -s "$zshpath"; then
    say "  ${GRN}[chsh]${RST}   default shell set to $zshpath — log out/in or run: exec zsh -l"
  else
    say "  ${YLW}[warn]${RST}   chsh failed — run manually: chsh -s \"$zshpath\""
  fi
}

render() {
  clear_screen
  say "${BOLD}== choose what to symlink ==${RST}   ${DIM}os: $OSKEY${RST}"
  say "${DIM}number = toggle    a = all    n = none    c = continue    q = quit${RST}"
  say ""
  i=0
  for k in $KEYS; do
    i=$((i + 1))
    if is_enabled "$k"; then mark="${GRN}[x]${RST}"; else mark="${DIM}[ ]${RST}"; fi
    printf "  %2d) %b %-10s ${DIM}%s${RST}\n" "$i" "$mark" "$k" "$(label_of "$k")"
  done
  say ""
}

confirm() {
  say ""
  say "${BOLD}== will symlink ==${RST}"
  any=0
  for k in $KEYS; do is_enabled "$k" && { say "  ${GRN}+${RST} $k"; any=1; }; done
  [ "$any" -eq 0 ] && { say "${YLW}nothing selected — aborting.${RST}"; exit 0; }
  proceed "aborted — nothing changed."
}

while getopts "ynh" opt; do
  case "$opt" in
    y) ASSUME_YES=1 ;;
    n) DRY=1 ;;
    h) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done

say "${DIM}dotfiles: $DOTFILES${RST}"

if ! have zsh; then
  say "${YLW}${BOLD}warning: zsh not found on PATH.${RST}"
  say "${YLW}linking will proceed; install-tools.sh can install zsh afterward.${RST}"
fi

[ "$DRY" -eq 1 ] && say "${YLW}(dry run — no changes will be made)${RST}"

if [ "$ASSUME_YES" -eq 0 ]; then
  if interactive; then
    menu "aborted — nothing changed."
    confirm
  else
    say "${YLW}no TTY: linking default selection (pass -y to silence, or run in a terminal to choose).${RST}"
  fi
fi

for k in $KEYS; do
  is_enabled "$k" || continue
  say ""
  say "${BOLD}== $k ==${RST}"
  do_links "$k"
  [ "$k" = zellij ] && seed_zellij_perms
  [ "$k" = zsh ] && ensure_default_shell
done

say ""
say "${DIM}not linked: ssh/config (live one diverges), gitconfig (no git/ in repo).${RST}"
say "${GRN}symlinks done.${RST} open a new terminal (or run: exec zsh -l) to pick them up."

TOOLS_SCRIPT="$DOTFILES/install/install-tools.sh"
if [ -x "$TOOLS_SCRIPT" ] && [ "$ASSUME_YES" -eq 0 ] && interactive; then
  printf '\ninstall/upgrade missing tools now? [y/N] '
  read -r ans || ans=""
  case "$ans" in
    y|Y|yes|YES)
      if [ "$DRY" -eq 1 ]; then
        "$TOOLS_SCRIPT" -n
      else
        "$TOOLS_SCRIPT"
        is_enabled zsh && ensure_default_shell
      fi ;;
    *)           say "${DIM}skipped — run ./install/install-tools.sh whenever you want.${RST}" ;;
  esac
fi
