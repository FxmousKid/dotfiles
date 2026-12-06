#!/bin/sh
# shellcheck disable=SC2034
# eget, bob and PATH helpers sourced by install.sh (via lib/tools.sh) and install-lvim.sh.
# Requires lib/ui.sh and $DRY.

LOCAL_BIN="$HOME/.local/bin"
# Fresh logins lack ~/.local/bin on PATH; this run must see what it installs.
PATH="$LOCAL_BIN:$PATH"; export PATH

# nvm only sets up interactive shells; expose its newest Node so npm is usable.
add_nvm_node_to_path() {
  node_bin="$(find "$HOME/.nvm/versions/node" -mindepth 2 -maxdepth 2 -type d -name bin 2>/dev/null \
    | sort | tail -n 1)"
  if [ -n "$node_bin" ]; then PATH="$node_bin:$PATH"; export PATH; fi
}

EGET="$LOCAL_BIN/eget"
# eget "installs" a .deb/.rpm/.AppImage by copying the package file; --asset is case-sensitive.
EGET_FILTER='--asset ^.deb --asset ^.rpm --asset ^.AppImage --asset ^.appimage --asset ^.snap --asset ^.sbom --asset ^.json'

ensure_eget() {
  have eget && { EGET=eget; return 0; }
  [ -x "$EGET" ] && return 0
  if [ "$DRY" -eq 1 ]; then say "  ${DIM}(would bootstrap eget -> $EGET)${RST}"; return 0; fi
  say "  ${DIM}bootstrapping eget...${RST}"
  mkdir -p "$LOCAL_BIN"
  tmp="$(mktemp -d)"
  if ( cd "$tmp" && curl --connect-timeout 15 --max-time 120 -fsSL https://zyedidia.github.io/eget.sh | sh ) >/dev/null 2>&1 \
     && [ -f "$tmp/eget" ]; then
    mv "$tmp/eget" "$EGET"; chmod +x "$EGET"; rm -rf "$tmp"; return 0
  fi
  rm -rf "$tmp"
  say "  ${RED}failed to bootstrap eget${RST}"; return 1
}

# A download can hang after reaching 100%: bound each attempt where `timeout` exists, retry once.
run_eget() {
  for attempt in 1 2; do
    if have timeout; then
      timeout 120 "$EGET" "$@" && return 0
    else
      "$EGET" "$@" && return 0
    fi
    [ "$attempt" -eq 2 ] && return 1
    say "  ${YLW}(eget attempt timed out or failed; retrying once)${RST}"
  done
}

# bob names aarch64 archives "arm", which eget can't tell apart from x86_64.
bob_asset_filter() {
  case "$(uname -s)/$(uname -m)" in
    Linux/aarch64|Linux/arm64)   printf '%s' '--asset bob-linux-arm.zip' ;;
    Linux/x86_64|Linux/amd64)    printf '%s' '--asset bob-linux-x86_64.zip' ;;
    Darwin/arm64|Darwin/aarch64) printf '%s' '--asset bob-macos-arm.zip' ;;
    Darwin/x86_64|Darwin/amd64)  printf '%s' '--asset bob-macos-x86_64.zip' ;;
  esac
}

# Values of bob config keys matching $1, one per line. The repo config stores a literal $HOME.
bob_config_values() {
  cfg="${BOB_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/bob/config.json}"
  [ -f "$cfg" ] || return 0
  grep -o "\"$1\"[^,}]*" "$cfg" 2>/dev/null \
    | sed -e 's/.*:[[:space:]]*"\([^"]*\)".*/\1/' -e "s|^\\\$HOME|$HOME|" -e 's|/$||'
}

# $1: config key, $2: bob's default for it.
bob_location() {
  value="$(bob_config_values "$1" | head -n 1)"
  printf '%s' "${value:-$2}"
}

# bob prints an error but exits 0 when a configured directory is missing.
ensure_bob_dirs() {
  # A value whose last component has a dot is a file; create its parent.
  dirs="$(bob_config_values '[a-z_]*_location' | sed 's|/[^/]*\.[^/]*$||' | sort -u)"
  [ -n "$dirs" ] || return 0
  made=0
  while IFS= read -r dir; do
    [ -n "$dir" ] && [ ! -d "$dir" ] || continue
    made=1
    if [ "$DRY" -eq 1 ]; then
      say "  ${DIM}(would create bob dir $dir)${RST}"
    else
      mkdir -p "$dir"
      say "  ${DIM}[dirs]   created bob dir $dir${RST}"
    fi
  done <<EOF
$dirs
EOF
  [ "$made" -eq 1 ] || say "  ${DIM}[dirs]   bob's custom dirs already exist${RST}"
}
