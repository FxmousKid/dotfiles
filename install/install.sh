#!/bin/sh
# Link these dotfiles and install the tools they need. See install/README.md.
set -eu

DOTFILES="$(cd "$(dirname "$0")/.." && pwd)"
INSTALL_DIR="$DOTFILES/install"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
TS="$(date +%Y%m%d-%H%M%S)"
DRY=0
ASSUME_YES=0
FORCE_GUI=0
PRESET=''
WITH=''
WITHOUT=''

. "$INSTALL_DIR/lib/ui.sh"
. "$INSTALL_DIR/lib/probe.sh"
. "$INSTALL_DIR/lib/bootstrap.sh"
# shellcheck disable=SC1090
. "${INSTALL_TOOLS_MANIFEST:-$INSTALL_DIR/manifests/tools.sh}"
. "$INSTALL_DIR/lib/tools.sh"

# key|tier|kind|os|tools|label. Tiers: core (zsh-nvim), cli, all (everything), - (custom only).
REGISTRY="
zsh|core|cli|all|git curl zsh zap|zsh config, zap plugins, default shell
atuin|core|cli|all|atuin|shell history
nvim|core|cli|all|git curl cc make unzip rg fd fzf tree-sitter nvim|Neovim $NVIM_MIN (bob) + config
fastfetch|cli|cli|all|fastfetch|system fetch
zellij|cli|cli|all|zellij|terminal multiplexer
tmux|cli|cli|all|tmux|terminal multiplexer
yazi|cli|cli|all|yazi|file manager
lazygit|cli|cli|all|lazygit|git TUI
extras|cli|cli|all|eza delta glow tree gh ag cscope zip|eza delta glow tree gh ag cscope
dev|cli|cli|all|cc cargo clang clangd unzip zip java node|cargo clang clangd java node
lvim|all|cli|all|cc make unzip zip cargo node java lvim|LunarVim (legacy, Neovim 0.10.4)
alacritty|all|gui|all|alacritty|terminal emulator
karabiner|all|gui|darwin||keyboard rules (Karabiner-Elements)
hyprland|all|gui|linux||Wayland compositor config
xmodmap|-|gui|linux||X11 key remap
bash|-|cli|all||bash fallback configs
"

PRESETS="zsh-nvim|zsh + Neovim, ready to edit (a couple of minutes)
cli|zsh-nvim + terminal tools (zellij tmux yazi lazygit atuin …)
everything|cli + GUI (alacritty, karabiner/hyprland) + LunarVim
custom|choose components"

usage() {
  say "Usage: ./install/install.sh [--preset NAME] [--with K,..] [--without K,..] [--gui] [-y] [-n] [-h]"
  say "  -p, --preset NAME   zsh-nvim | cli | everything | custom (default with -y: zsh-nvim)"
  say "  --with K,..         add components or single tools"
  say "  --without K,..      drop components or single tools"
  say "  --gui               offer GUI components even when headless"
  say "  -y                  no menus, no confirmation"
  say "  -n                  dry run: print the plan, change nothing"
  say "  -h                  this help"
  say ""
  say "components:"
  rows | while IFS='|' read -r key tier kind _os _tools label; do
    printf '  %-10s %-5s %-4s %s\n' "$key" "$tier" "$kind" "$label"
  done
}

rows() { printf '%s\n' "$REGISTRY" | grep -v '^$'; }
field() { rows | awk -F'|' -v k="$1" -v f="$2" '$1 == k { print $f }'; }
is_component() { [ -n "$(field "$1" 1)" ]; }

# Components for this OS; GUI ones only with a display (or --gui).
visible() {
  rows | while IFS='|' read -r key _tier kind os _rest; do
    [ "$os" = all ] || [ "$os" = "$OSKEY" ] || continue
    [ "$kind" = gui ] && [ "$HEADLESS" = 1 ] && [ "$FORCE_GUI" = 0 ] && continue
    printf '%s\n' "$key"
  done
}

# Symlink $2 -> $1, moving anything real already there to $2.bak.<time>.
link() {
  src="$1"; dest="$2"
  if [ ! -e "$src" ]; then say "  ${YLW}[miss]${RST}   $src ${DIM}(no source)${RST}"; return 0; fi
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then say "  ${DIM}[ok]     $dest${RST}"; return 0; fi
  if [ "$DRY" -eq 1 ]; then
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then say "  ${YLW}[backup+link]${RST} $dest"
    else say "  ${GRN}[link]${RST}   $dest"; fi
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mv "$dest" "$dest.bak.$TS"
    say "  ${YLW}[backup]${RST} $dest -> $dest.bak.$TS"
  fi
  ln -sfn "$src" "$dest"
  say "  ${GRN}[link]${RST}   $dest -> $src"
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
    nvim)
      link "$DOTFILES/nvim" "$CONFIG/nvim"
      link "$DOTFILES/bob"  "$CONFIG/bob" ;;
    alacritty|zellij|lvim|atuin|fastfetch|yazi|lazygit) link "$DOTFILES/$1" "$CONFIG/$1" ;;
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
  [ -f "$perm" ] && entry_count="$(grep -Fxc "\"$wasm\" {" "$perm" 2>/dev/null || true)"
  if [ "$entry_count" -eq 1 ]; then
    current_grants="$(awk -v wanted="\"$wasm\" {" '
      $0 == wanted { inside = 1; next }
      inside && $0 == "}" { exit }
      inside { print }
    ' "$perm")"
    if [ "$current_grants" = "$grants" ]; then
      say "  ${DIM}[ok]     $label permissions already granted${RST}"
    else
      warn "$label has a custom permission entry; leaving it unchanged"
    fi
    return 0
  fi
  [ "$entry_count" -gt 1 ] && { warn "$label has duplicate permission entries; leaving them unchanged"; return 0; }
  step grant "$label permissions -> $perm"
  [ "$DRY" -eq 1 ] && return 0
  mkdir -p "$(dirname "$perm")"
  printf '"%s" {\n%s\n}\n' "$wasm" "$grants" >> "$perm"
}

seed_zellij_perms() {
  case "$OSKEY" in
    darwin) perm="$HOME/Library/Caches/org.Zellij-Contributors.Zellij/permissions.kdl" ;;
    *)      perm="${XDG_CACHE_HOME:-$HOME/.cache}/zellij/permissions.kdl" ;;
  esac
  seed_zellij_plugin_perms zjstatus "$CONFIG/zellij/plugins/zjstatus.wasm" "    RunCommands
    ReadApplicationState
    ChangeApplicationState" "$perm"
  seed_zellij_plugin_perms MultiView "$CONFIG/zellij/plugins/multiview.wasm" "    ReadApplicationState
    ReadPaneContents
    ChangeApplicationState" "$perm"
}

# Never fails: on any snag it prints the manual command instead.
ensure_default_shell() {
  user=$(id -un)
  current=${SHELL:-}
  have getent && current=$(getent passwd "$user" | cut -d: -f7)
  case "$current" in */zsh) say "  ${DIM}[ok]     default shell is zsh${RST}"; return 0 ;; esac
  have zsh || { warn "zsh is not installed; default shell unchanged"; return 0; }
  zshpath=$(command -v zsh)
  # shellcheck disable=SC2013  # paths have no spaces
  for p in $(grep -x '/.*/zsh' /etc/shells 2>/dev/null); do
    [ -x "$p" ] && { zshpath=$p; break; }
  done
  step chsh "$user -> $zshpath"
  [ "$DRY" -eq 1 ] && return 0
  if [ "$SUDO" = none ]; then
    warn "no sudo — run: chsh -s $zshpath"; return 0
  fi
  grep -qx "$zshpath" /etc/shells 2>/dev/null \
    || printf '%s\n' "$zshpath" | as_root tee -a /etc/shells >/dev/null \
    || { warn "couldn't add $zshpath to /etc/shells"; return 0; }
  # busybox (Alpine) has no chsh/usermod; shadow provides them.
  [ "$PM" = apk ] && ! have chsh && ! have usermod && { pm_install shadow || true; }
  if [ -t 0 ] && have chsh; then chsh -s "$zshpath" && return 0
  elif have chsh; then as_root chsh -s "$zshpath" "$user" >/dev/null 2>&1 && return 0
  elif have usermod; then as_root usermod -s "$zshpath" "$user" && return 0
  fi
  warn "default shell unchanged — run: chsh -s $zshpath"
}

# --- arguments -----------------------------------------------------------------
while [ $# -gt 0 ]; do
  case "$1" in
    -p|--preset) PRESET=${2:?--preset needs a name}; shift ;;
    --preset=*)  PRESET=${1#*=} ;;
    --with)      WITH="$WITH ${2:?--with needs a list}"; shift ;;
    --with=*)    WITH="$WITH ${1#*=}" ;;
    --without)   WITHOUT="$WITHOUT ${2:?--without needs a list}"; shift ;;
    --without=*) WITHOUT="$WITHOUT ${1#*=}" ;;
    --gui)       FORCE_GUI=1 ;;
    --yes)       ASSUME_YES=1 ;;
    --dry-run)   DRY=1 ;;
    --help)      usage; exit 0 ;;
    -[ynh]*)
      flags=${1#-}
      while [ -n "$flags" ]; do
        case "$flags" in
          y*) ASSUME_YES=1 ;;
          n*) DRY=1 ;;
          h*) usage; exit 0 ;;
          *)  usage; exit 1 ;;
        esac
        flags=${flags#?}
      done ;;
    *) say "${RED}unknown argument: $1${RST}"; usage; exit 1 ;;
  esac
  shift
done
WITH=$(printf '%s' "$WITH" | tr ',' ' ')
WITHOUT=$(printf '%s' "$WITHOUT" | tr ',' ' ')
for k in $WITH $WITHOUT; do
  is_component "$k" || is_tool "$k" || { say "${RED}unknown component or tool: $k${RST}"; exit 1; }
done

trap raw_off EXIT
trap 'exit 130' INT TERM
probe
VISIBLE=$(visible)

# --- selection -----------------------------------------------------------------
if [ -z "$PRESET" ]; then
  if [ "$ASSUME_YES" -eq 0 ] && interactive; then
    choose "${BOLD}dotfiles${RST}  ${DIM}$DISTRO · $ARCH${RST}  — pick a preset" "$PRESETS" 1
    PRESET=$PICK
  else
    PRESET=zsh-nvim
  fi
fi
case "$PRESET" in
  zsh-nvim)   tiers=' core ' ;;
  cli)        tiers=' core cli ' ;;
  everything) tiers=' core cli all ' ;;
  custom)     tiers=' core ' ;;
  *) say "${RED}unknown preset: $PRESET${RST}"; usage; exit 1 ;;
esac

# shellcheck disable=SC2034  # read by lib/ui.sh
ENABLED=' '
for k in $VISIBLE; do
  case "$tiers" in *" $(field "$k" 2) "*) sel_add "$k" ;; esac
done
if [ "$PRESET" = custom ] && [ "$ASSUME_YES" -eq 0 ] && interactive; then
  toggle_list "${BOLD}custom${RST} — components" \
    "$(for k in $VISIBLE; do printf '%s|%s\n' "$k" "$(field "$k" 6)"; done)"
fi

EXTRA_TOOLS=' '
DROP_TOOLS=' '
for k in $WITH; do
  if is_component "$k"; then sel_add "$k"; else EXTRA_TOOLS="$EXTRA_TOOLS$k "; fi
done
for k in $WITHOUT; do
  if is_component "$k"; then sel_del "$k"; else DROP_TOOLS="$DROP_TOOLS$k "; fi
done
COMPONENTS=$(rows | cut -d'|' -f1 | while read -r k; do if is_enabled "$k"; then printf '%s ' "$k"; fi; done)
[ -n "$COMPONENTS" ] || { say "${YLW}nothing selected.${RST}"; exit 0; }

wanted=' '
for k in $COMPONENTS; do wanted="$wanted$(field "$k" 5) "; done
wanted="$wanted$EXTRA_TOOLS"
SELECTED_TOOLS=$(printf '%s\n' "$TOOLS" | cut -d'|' -f1 | while read -r t; do
  [ -n "$t" ] || continue
  case "$wanted" in (*" $t "*) ;; (*) continue ;; esac
  case "$DROP_TOOLS" in (*" $t "*) continue ;; esac
  printf '%s ' "$t"
done)

# --- plan ----------------------------------------------------------------------
# Fresh apt lists make the plan exact; only when sudo won't prompt before the confirmation.
if [ "$PM" = apt ] && [ "$DRY" -eq 0 ] && { [ -z "$SUDO" ] || sudo -n true 2>/dev/null; }; then
  pm_refresh || true
fi
CARGO_PLANNED=0
# shellcheck disable=SC2034  # read by lib/tools.sh
case " $SELECTED_TOOLS" in *" cargo "*) plan_tool cargo; [ "$METHOD" = none ] || CARGO_PLANNED=1 ;; esac

clear_screen
probe_summary
say "${BOLD}preset${RST}    $PRESET: ${CYN}$COMPONENTS${RST}"
hidden=$(rows | while IFS='|' read -r key _t kind os _r; do
  if [ "$kind" = gui ] && { [ "$os" = all ] || [ "$os" = "$OSKEY" ]; } \
    && ! printf '%s\n' "$VISIBLE" | grep -qx "$key"; then printf '%s ' "$key"; fi
done)
[ -n "$hidden" ] && say "${DIM}hidden    ${hidden}(headless; --gui to offer them)${RST}"
say "${BOLD}tools${RST}"
for m in present pm github cargo custom; do
  list=''
  for t in $SELECTED_TOOLS; do
    plan_tool "$t"
    [ "$METHOD" = "$m" ] || continue
    if [ "$m" = custom ] && [ "$t" = nvim ]; then
      if glibc_bins; then t='nvim(bob)'; else t="nvim($PM if >= $NVIM_MIN)"; fi
    fi
    list="$list$t "
  done
  [ -n "$list" ] || continue
  case "$m" in
    present) say "  ${DIM}present   $list${RST}" ;;
    pm)      say "  ${GRN}$(printf '%-9s' "$PM")${RST} $list" ;;
    *)       say "  ${GRN}$(printf '%-9s' "$m")${RST} $list" ;;
  esac
done
for t in $SELECTED_TOOLS; do
  plan_tool "$t"
  [ "$METHOD" = none ] && say "  ${YLW}skip${RST}      $t: $WHY"
done
case " $COMPONENTS" in *" zsh "*) say "${BOLD}then${RST}      default shell -> zsh" ;; esac
[ "$DRY" -eq 1 ] && say "${YLW}(dry run — nothing will change)${RST}"

if [ "$ASSUME_YES" -eq 0 ] && [ "$DRY" -eq 0 ] && interactive; then
  proceed "aborted — nothing changed."
  [ "$SUDO" = sudo ] && sudo -v
fi

# --- run -----------------------------------------------------------------------
START=$(date +%s)
say "\n${BOLD}== links ==${RST}"
for k in $COMPONENTS; do
  do_links "$k"
  [ "$k" = zellij ] && seed_zellij_perms
done

say "\n${BOLD}== tools ==${RST}  ${DIM}(log: $LOG)${RST}"
# shellcheck disable=SC2086
install_tools $SELECTED_TOOLS

case " $COMPONENTS" in *" zsh "*) say "\n${BOLD}== shell ==${RST}"; ensure_default_shell ;; esac

[ "$DRY" -eq 1 ] && exit 0
say "\n${BOLD}== result ==${RST}  ${DIM}$(( $(date +%s) - START ))s${RST}"
FAILED=''
for t in $SELECTED_TOOLS; do
  is_installed "$t" && continue
  why=$(skip_reason "$t")
  if [ -n "$why" ]; then say "  ${YLW}skipped${RST}  $t: $why"
  else FAILED="$FAILED $t"; fi
done
if [ -n "$FAILED" ]; then
  say "  ${RED}failed${RST}  $FAILED — see $LOG; rerun to retry"
  exit 1
fi
say "  ${GRN}done.${RST} open a new terminal or run: exec zsh -l"
