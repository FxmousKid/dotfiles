#!/bin/sh
# Install LunarVim on its own bob-installed Neovim 0.10.4. See install/README.md.
set -eu

SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
LV_BRANCH='release-1.4/neovim-0.9'
# First release with linux-arm64 builds that still passes LunarVim 1.4's >= 0.9 check.
NVIM_VERSION='0.10.4'
DRY=0

. "$SCRIPT_DIR/lib/ui.sh"
. "$SCRIPT_DIR/lib/bootstrap.sh"

add_nvm_node_to_path
# Without this, bob on macOS reads ~/Library/Application Support instead of the linked config.
if [ -z "${BOB_CONFIG:-}" ] && [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/bob/config.json" ]; then
  BOB_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/bob/config.json"; export BOB_CONFIG
fi

usage() {
  say "Usage: ./install/install-lvim.sh [-n] [-h]"
  say "  -n   dry run (print the plan, install nothing)"
  say "  -h   this help"
}

die() {
  for line; do say "  ${RED}$line${RST}"; done
  exit 1
}

# Runs one of the helper Lua files headless; fails if it raises.
lvim_lua() {
  "$LVIM_BIN" --headless \
    -c "lua local ok, err = pcall(dofile, '$SCRIPT_DIR/$1'); if not ok then vim.api.nvim_err_writeln(err); vim.cmd('cquit 1') end" \
    -c 'quitall'
}

while getopts "nh" opt; do
  case "$opt" in
    n) DRY=1 ;;
    h) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done

[ "$DRY" -eq 1 ] && say "${YLW}(dry run — nothing will be installed)${RST}"

case "$(uname -s)" in
  Darwin) bob_default="$HOME/Library/Application Support/bob" ;;
  *)      bob_default="${XDG_DATA_HOME:-$HOME/.local/share}/bob" ;;
esac
NVIM_SERIES="v${NVIM_VERSION%.*}."
LVIM_NVIM_DIR="$(bob_location downloads_location "$bob_default")/v$NVIM_VERSION/bin"

# Installed but not `bob use`d: the main nvim stays on its own version.
if "$LVIM_NVIM_DIR/nvim" --version 2>/dev/null | head -n 1 | grep -qF "NVIM $NVIM_SERIES"; then
  say "  ${DIM}[ok]${RST}     Neovim $NVIM_VERSION already installed ($LVIM_NVIM_DIR)"
else
  if have bob; then
    say "  ${DIM}[ok]${RST}     bob already installed"
  elif have brew; then
    say "  ${GRN}[brew]${RST}   bob"
    [ "$DRY" -eq 1 ] || brew install bob
  else
    say "  ${GRN}[eget]${RST}   bob (MordechaiHadad/bob -> $LOCAL_BIN)"
    if [ "$DRY" -eq 0 ]; then
      ensure_eget || die "cannot install bob without eget"
      # shellcheck disable=SC2046,SC2086  # flag lists
      "$EGET" $EGET_FILTER $(bob_asset_filter) MordechaiHadad/bob --to "$LOCAL_BIN"
    fi
  fi
  ensure_bob_dirs
  say "  ${GRN}[bob]${RST}    neovim $NVIM_VERSION (install, not use)"
  [ "$DRY" -eq 1 ] || bob install "$NVIM_VERSION" || say "  ${YLW}(bob reported a problem — checked below)${RST}"
fi
say "  ${DIM}[path]${RST}   LunarVim runs with $LVIM_NVIM_DIR first on PATH"
PATH="$LVIM_NVIM_DIR:$PATH"; export PATH
# Run it: on arm64, bob can install an x86_64 build that exists but won't execute.
if [ "$DRY" -eq 0 ] && ! nvim --version 2>/dev/null | head -n 1 | grep -qF "NVIM $NVIM_SERIES"; then
  die "no runnable Neovim ${NVIM_SERIES}x at $LVIM_NVIM_DIR after bob install." \
      "Check \`bob list\` and the architecture of $LVIM_NVIM_DIR/nvim."
fi

say "  ${GRN}[lvim]${RST}   LunarVim installer (LV_BRANCH=$LV_BRANCH)"
if [ "$DRY" -eq 1 ]; then
  say "  ${DIM}(would run the LunarVim install.sh from that branch)${RST}"
  exit 0
fi
if ! have make || ! have cargo; then
  die "make and cargo are required by LunarVim and the configured native plugins." \
      "Install them with your package manager, or run install.sh --preset everything."
fi
# Download before running: `bash -c "$(curl ...)"` would succeed on a failed download.
lv_installer="$(curl -fsSL "https://raw.githubusercontent.com/LunarVim/LunarVim/$LV_BRANCH/utils/installer/install.sh")" \
  && [ -n "$lv_installer" ] \
  || die "failed to download the LunarVim installer (branch $LV_BRANCH) — check network, then rerun"
LV_BRANCH="$LV_BRANCH" bash -c "$lv_installer" -- --yes --no-install-dependencies \
  || say "  ${YLW}(LunarVim installer exited non-zero — checked below)${RST}"

have lvim || die "lvim still not installed — see the installer's output above; rerun to retry"
LVIM_BIN="$(command -v lvim)"
say "  ${GRN}[plugins]${RST} configured plugin graph and native modules"
lvim_lua lvim-plugin-smoke.lua || die "one or more configured plugins failed validation."
say "  ${GRN}[mason]${RST}  configured language servers"
lvim_lua lvim-mason.lua || die "one or more configured language servers failed to install."
"$LVIM_BIN" --headless -c 'quitall' >/dev/null 2>&1 \
  || die "lvim launcher exists but headless startup failed with the linked config." \
         "Run: $LVIM_BIN --headless -c quitall"
say "  ${GRN}[ok]${RST}     lvim, plugins, and configured language servers installed; headless startup passed."
LVIM_MARKER="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/lvim-install.ok"
mkdir -p "$(dirname "$LVIM_MARKER")"
: > "$LVIM_MARKER"
