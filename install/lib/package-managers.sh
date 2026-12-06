#!/bin/sh
# Package-manager adapters sourced by install-tools.sh. Failures only warn: the verify pass flags them.

install_brew_package() {
  say "  ${GRN}[brew]${RST}   $1 ($2)"
  [ "$DRY" -eq 1 ] && return 0
  brew install "$2" \
    || say "  ${YLW}($1 brew install failed — verify below will flag it)${RST}"
}

ensure_dnf_copr() {
  dnf copr --help >/dev/null 2>&1 && return 0
  if [ "$DRY" -eq 1 ]; then
    say "  ${DIM}(would install DNF COPR support if missing)${RST}"
    return 0
  fi
  say "  ${GRN}[dnf]${RST}    COPR command support ${DIM}(sudo)${RST}"
  # DNF4 ships COPR in dnf-plugins-core, DNF5 in dnf5-plugins.
  sudo dnf install -y dnf-plugins-core >/dev/null 2>&1 \
    || sudo dnf install -y dnf5-plugins >/dev/null 2>&1 \
    || return 1
  dnf copr --help >/dev/null 2>&1
}

# $1: key, $2: package, $3: optional COPR repo.
install_dnf_package() {
  if [ -n "$3" ]; then
    if ! ensure_dnf_copr; then
      say "  ${YLW}($1 needs COPR $3, but DNF COPR support is unavailable — verify below will flag it)${RST}"
      return 0
    fi
    say "  ${GRN}[copr]${RST}   enable $3 ${DIM}(sudo)${RST}"
    [ "$DRY" -eq 1 ] || sudo dnf copr enable -y "$3" \
      || say "  ${YLW}($1 COPR enable failed — verify below will flag it)${RST}"
  fi
  say "  ${GRN}[dnf]${RST}    $1 ($2) ${DIM}(sudo)${RST}"
  [ "$DRY" -eq 1 ] || sudo dnf install -y "$2" \
    || say "  ${YLW}($1 dnf install failed — verify below will flag it)${RST}"
}

install_apt_package() {
  say "  ${GRN}[apt]${RST}    $1 ($2) ${DIM}(sudo)${RST}"
  [ "$DRY" -eq 1 ] && return 0
  sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a \
    apt-get -o Dpkg::Use-Pty=0 install -y "$2" \
    || say "  ${YLW}($1 apt install failed — verify below will flag it)${RST}"
}

# $1: key, $2: GitHub repo, $3: extra --asset filters, $4: optional file inside the archive.
install_eget_package() {
  key=$1 repo=$2 filters=$3 file=$4
  ensure_eget || { say "  ${YLW}[skip]   $key (no eget)${RST}"; return 0; }
  say "  ${GRN}[eget]${RST}   $key ($repo -> $LOCAL_BIN)"
  [ "$DRY" -eq 1 ] && return 0
  # shellcheck disable=SC2086  # flag lists
  set -- $EGET_FILTER $filters
  [ -z "$file" ] || set -- "$@" --file "$file"
  run_eget "$@" "$repo" --to "$LOCAL_BIN" \
    || say "  ${YLW}($key eget failed — verify below will flag it)${RST}"
}
