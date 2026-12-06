#!/bin/sh
# Install the CLI tools listed in manifests/tools.sh. See install/README.md.
set -eu

OS="$(uname)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DRY=0
ASSUME_YES=0

. "$SCRIPT_DIR/lib/ui.sh"
. "$SCRIPT_DIR/lib/bootstrap.sh"
. "$SCRIPT_DIR/lib/package-managers.sh"
# shellcheck disable=SC1090
. "${INSTALL_TOOLS_MANIFEST:-$SCRIPT_DIR/manifests/tools.sh}"

add_nvm_node_to_path

usage() {
  say "Usage: ./install/install-tools.sh [-y] [-n] [-h]"
  say "  -y   install the default selection of missing tools (glow is opt-in)"
  say "  -n   dry run (print the method per tool, install nothing)"
  say "  -h   this help"
}

# Where bob puts its nvim proxy; it is on no PATH until a host file adds it.
bob_nvim_dir() {
  bob_location installation_location "${XDG_DATA_HOME:-$HOME/.local/share}/bob/nvim-bin"
}

is_installed() {
  case "$1" in
    zap) [ -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ] ;;
    nvm) [ -s "$HOME/.nvm/nvm.sh" ] ;;
    java) [ -x "${SDKMAN_DIR:-$HOME/.sdkman}/candidates/java/$JAVA_SDKMAN_VERSION/bin/java" ] ;;
    node) have node || ls "$HOME/.nvm/versions/node"/*/bin/node >/dev/null 2>&1 ;;
    # The eget archive also ships an executable bash completion named fastfetch.
    fastfetch) have fastfetch && fastfetch --version 2>/dev/null | grep -q '^fastfetch ' ;;
    # install-lvim.sh writes the marker only after plugins, Mason and startup verify.
    lvim) have lvim && [ -f "${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/lvim-install.ok" ] ;;
    # Execute rather than test -x: a wrong-arch binary exists but doesn't run.
    nvim) nvim --version >/dev/null 2>&1 || "$(bob_nvim_dir)/nvim" --version >/dev/null 2>&1 ;;
    *) have "$1" ;;
  esac
}

# --- custom installers (named in the manifest's custom_fn column) -------------
install_zap() {
  if ! have zsh; then
    say "  ${YLW}zap needs zsh — install it with your system package manager first${RST}"
    return 1
  fi
  curl -fsSL https://raw.githubusercontent.com/zap-zsh/zap/master/install.zsh \
    | zsh -s -- --branch release-v1 --keep
}

install_neovim() {
  if ! have bob; then
    say "  ${YLW}bob not installed yet — rerun after bob, or use brew/eget${RST}"; return 1
  fi
  ensure_bob_dirs
  bob install "$NVIM_DEFAULT" && bob use "$NVIM_DEFAULT" || return 1
  dir="$(bob_nvim_dir)"
  "$dir/nvim" --version >/dev/null 2>&1 \
    || { say "  ${YLW}bob ran but $dir/nvim doesn't execute (wrong arch? check \`bob list\`)${RST}"; return 1; }
  mkdir -p "$LOCAL_BIN"
  ln -sf "$dir/nvim" "$LOCAL_BIN/nvim"
}

install_sdkman() {
  SDKMAN_DIR="${SDKMAN_DIR:-$HOME/.sdkman}"; export SDKMAN_DIR
  if [ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]; then
    say "  ${DIM}[ok]     SDKMAN already installed at $SDKMAN_DIR${RST}"
    return 0
  fi
  say "  ${GRN}[sdkman]${RST} install version manager (CI mode; no profile edits)"
  tmp_sdkman=$(mktemp)
  if ! curl --connect-timeout 20 --max-time 180 -fsSL "$SDKMAN_INSTALL_URL" -o "$tmp_sdkman" \
    || ! bash "$tmp_sdkman"; then
    rm -f "$tmp_sdkman"
    return 1
  fi
  rm -f "$tmp_sdkman"
  [ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]
}

install_java() {
  install_sdkman || return 1
  say "  ${GRN}[sdkman]${RST} java $JAVA_SDKMAN_VERSION (install + default)"
  bash -c '
    . "$SDKMAN_DIR/bin/sdkman-init.sh"
    sdk install java "$1" || exit 1
    sdk default java "$1"
  ' _ "$JAVA_SDKMAN_VERSION" || return 1

  JAVA_HOME="$SDKMAN_DIR/candidates/java/current"
  [ -x "$JAVA_HOME/bin/java" ] || return 1
  PATH="$JAVA_HOME/bin:$PATH"
  export JAVA_HOME PATH
  # Linking through `current` lets `sdk default java ...` retarget these.
  mkdir -p "$LOCAL_BIN"
  for java_command in java javac jar javadoc javap; do
    [ ! -x "$JAVA_HOME/bin/$java_command" ] \
      || ln -sf "$JAVA_HOME/bin/$java_command" "$LOCAL_BIN/$java_command"
  done
  "$JAVA_HOME/bin/java" -version >/dev/null 2>&1
}

install_nvm() {
  # zshrc sources nvm itself; stdout only carries a misleading "Profile not found" notice.
  curl --connect-timeout 15 --max-time 120 -fsSL \
    https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh \
    | PROFILE=/dev/null bash >/dev/null
  [ -s "$HOME/.nvm/nvm.sh" ] || return 1
  say "  ${DIM}nvm installed; shell startup remains managed by zsh/zshrc${RST}"
}

install_node() {
  if ! [ -s "$HOME/.nvm/nvm.sh" ]; then
    say "  ${YLW}nvm not installed yet — rerun after nvm${RST}"; return 1
  fi
  bash -c 'export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh"; nvm install --lts'
  add_nvm_node_to_path
}

install_lvim() { "$SCRIPT_DIR/install-lvim.sh"; }

# --- manifest lookup -----------------------------------------------------------
load_fields() {
  brewf=; dnfp=; copr=; aptp=; ghrepo=; custom=; egetfilters=; egetfile=
  while IFS='|' read -r k b d c a g f ef efile; do
    [ "$k" = "$1" ] || continue
    brewf=$b; dnfp=$d; copr=$c; aptp=$a; ghrepo=$g; custom=$f
    egetfilters=$ef; egetfile=$efile
    [ "$egetfilters" = '@bob' ] && egetfilters="$(bob_asset_filter)"
    return 0
  done <<EOF
$TOOLS
EOF
}

# The first method available on this machine; a failed install does not fall through.
method_of() {
  is_installed "$1" && { printf 'present'; return; }
  load_fields "$1"
  if   [ -n "$custom" ];                   then printf 'custom'
  elif have brew && [ -n "$brewf" ];       then printf 'brew'
  elif have dnf  && [ -n "$dnfp" ];        then printf 'dnf'
  elif have apt-get && [ -n "$aptp" ];     then printf 'apt'
  elif [ -n "$ghrepo" ];                   then printf 'eget'
  else printf 'none'; fi
}

ensure_tool() {
  key="$1"
  method="$(method_of "$key")"
  load_fields "$key"
  case "$method" in
    present) say "  ${DIM}[ok]     $key already installed${RST}" ;;
    custom)
      say "  ${GRN}[custom]${RST} $key ($custom)"
      [ "$DRY" -eq 1 ] || "$custom" || say "  ${YLW}($key custom installer reported a problem)${RST}" ;;
    brew) install_brew_package "$key" "$brewf" ;;
    dnf)  install_dnf_package "$key" "$dnfp" "$copr" ;;
    apt)  install_apt_package "$key" "$aptp" ;;
    eget) install_eget_package "$key" "$ghrepo" "$egetfilters" "$egetfile" ;;
    *)    say "  ${YLW}[skip]${RST}   $key — no install method for this machine" ;;
  esac
}

# --- selection: default-on is every missing tool not in DEFAULT_OFF -------------
KEYS=""; ENABLED=" "
while IFS='|' read -r k _rest; do
  [ -z "$k" ] && continue
  KEYS="$KEYS $k"
  is_installed "$k" && continue
  case "$DEFAULT_OFF" in *" $k "*) ;; *) ENABLED="$ENABLED$k " ;; esac
done <<EOF
$TOOLS
EOF

render() {
  clear_screen
  say "${BOLD}== install tools ==${RST}   ${DIM}os: $OS   (✓ = already installed)${RST}"
  say "${DIM}number = toggle    a = all    n = none    c = continue    q = quit${RST}"
  say ""
  i=0
  for k in $KEYS; do
    i=$((i + 1))
    if is_installed "$k"; then mark="${DIM}[✓]${RST}"
    elif is_enabled "$k";  then mark="${GRN}[x]${RST}"
    else                        mark="${DIM}[ ]${RST}"; fi
    printf "  %2d) %b %-10s ${DIM}%s${RST}\n" "$i" "$mark" "$k" "$(method_of "$k")"
  done
  say ""
}

confirm() {
  say ""
  say "${BOLD}== will install ==${RST}"
  any=0
  for k in $KEYS; do
    is_enabled "$k" && ! is_installed "$k" && { say "  ${GRN}+${RST} $k ${DIM}($(method_of "$k"))${RST}"; any=1; }
  done
  [ "$any" -eq 0 ] && { say "${YLW}nothing to install — all selected tools are present.${RST}"; exit 0; }
  proceed "aborted — nothing installed."
}

while getopts "ynh" opt; do
  case "$opt" in
    y) ASSUME_YES=1 ;;
    n) DRY=1 ;;
    h) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done

[ "$DRY" -eq 1 ] && say "${YLW}(dry run — nothing will be installed)${RST}"

if [ "$ASSUME_YES" -eq 0 ]; then
  if interactive; then
    menu "aborted — nothing installed."
    confirm
  else
    say "${YLW}no TTY: installing the default selection of missing tools (pass -y to silence).${RST}"
  fi
fi

ATTEMPTED=""
for k in $KEYS; do
  is_enabled "$k" || continue
  is_installed "$k" || ATTEMPTED="$ATTEMPTED $k"
  ensure_tool "$k"
done

# Installers can exit 0 without installing anything, so judge each attempted tool by presence.
if [ "$DRY" -eq 0 ] && [ -n "$ATTEMPTED" ]; then
  say ""
  say "${BOLD}== verify ==${RST}"
  FAILED=0
  for k in $ATTEMPTED; do
    if is_installed "$k"; then
      say "  ${DIM}[ok]     $k${RST}"
    else
      say "  ${RED}[FAILED]${RST} $k — still not installed; rerun this script to retry"
      FAILED=$((FAILED + 1))
    fi
  done
  if [ "$FAILED" -gt 0 ]; then
    say ""
    say "${YLW}$FAILED tool(s) failed to install — see [FAILED] above.${RST}"
    exit 1
  fi
  say "${GRN}all attempted tools verified.${RST}"
fi

say ""
say "${GRN}done.${RST} (binaries in $LOCAL_BIN are already on your PATH via ~/.zshenv)"
