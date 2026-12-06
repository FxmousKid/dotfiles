#!/bin/sh
# shellcheck disable=SC2034
# Tool planning and installers sourced by install.sh. Needs lib/ui.sh, lib/probe.sh (probe run),
# lib/bootstrap.sh, the manifest, $INSTALL_DIR and $DRY.

PATH="$HOME/.cargo/bin:$PATH"; export PATH
LOG="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/install.log"
SKIPPED=''   # "key|reason" lines decided while installing
PM_FRESH=0
if [ -z "${BOB_CONFIG:-}" ] && [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/bob/config.json" ]; then
  BOB_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/bob/config.json"; export BOB_CONFIG
fi

# Runs "$@" with output to $LOG; on failure shows its tail.
logged() {
  mkdir -p "$(dirname "$LOG")"
  printf '\n$ %s\n' "$*" >> "$LOG"
  "$@" </dev/null >> "$LOG" 2>&1 && return 0
  tail -n 6 "$LOG" | sed 's/^/      /'
  return 1
}
as_root() { if [ -n "$SUDO" ]; then sudo "$@"; else "$@"; fi; }
step() { printf "  ${GRN}%-10s${RST}%s\n" "[$1]" "$2"; }
warn() { say "  ${YLW}[warn]${RST}   $1"; }
skip() { SKIPPED="$SKIPPED$1|$2
"; say "  ${YLW}[skip]${RST}   $1 — $2"; }
skip_reason() { printf '%s' "$SKIPPED" | awk -F'|' -v k="$1" '$1 == k { print $2; exit }'; }
was_skipped() { [ -n "$(skip_reason "$1")" ]; }

# --- manifest ------------------------------------------------------------------
load_tool() {
  T_PKGS=''; T_REPO=''; T_LIBC=''; T_FILTERS=''; T_FILE=''; T_CRATE=''; T_CUSTOM=''
  while IFS='|' read -r tk p r l f e c cu; do
    [ "$tk" = "$1" ] || continue
    T_PKGS=$p; T_REPO=$r; T_LIBC=$l; T_FILTERS=$f; T_FILE=$e; T_CRATE=$c; T_CUSTOM=$cu
    return 0
  done <<EOF
$TOOLS
EOF
  return 1
}
is_tool() { load_tool "$1"; }

# Packages for $PM: a bare token is the default name, "pm:a,b" overrides, "pm:-" means none.
pkg_of() {
  def=''; over=''
  for tok in $T_PKGS; do
    case "$tok" in
      "$PM":*) over=${tok#*:} ;;
      *:*) ;;
      *) def=$tok ;;
    esac
  done
  p=${over:-$def}
  [ "$p" = - ] || printf '%s' "$p" | tr ',' ' '
}

# --- presence ------------------------------------------------------------------
bob_nvim_dir() { bob_location installation_location "${XDG_DATA_HOME:-$HOME/.local/share}/bob/nvim-bin"; }
nvim_version() { "$1" --version 2>/dev/null | sed -n '1s/^NVIM v\{0,1\}//p'; }
# $1 version (epochs and suffixes allowed), $2 minimum major.minor.
ver_ge() {
  printf '%s %s\n' "$1" "$2" | awk '{ sub(/^[0-9]+:/, "", $1); split($1, a, /[.-]/); split($2, b, ".")
    if (a[1] + 0 != b[1] + 0) exit !(a[1] + 0 > b[1] + 0); exit !(a[2] + 0 >= b[2] + 0) }'
}
nvim_ok() { v=$(nvim_version "$1"); [ -n "$v" ] && ver_ge "$v" "$NVIM_MIN"; }

is_installed() {
  case "$1" in
    zap)  [ -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ] ;;
    java) [ -x "${SDKMAN_DIR:-$HOME/.sdkman}/candidates/java/$JAVA_SDKMAN_VERSION/bin/java" ] ;;
    node) have node || ls "$HOME/.nvm/versions/node"/*/bin/node >/dev/null 2>&1 ;;
    # The eget archive also ships an executable bash completion named fastfetch.
    fastfetch) have fastfetch && fastfetch --version 2>/dev/null | grep -q '^fastfetch ' ;;
    # install-lvim.sh writes the marker only after plugins, Mason and startup verify.
    lvim) have lvim && [ -f "${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/lvim-install.ok" ] ;;
    # Executed, not tested with -x: a wrong-arch binary exists but doesn't run.
    nvim) nvim_ok nvim || nvim_ok "$(bob_nvim_dir)/nvim" ;;
    alacritty) have alacritty || [ -d /Applications/Alacritty.app ] ;;
    # Release binaries can exist and still not run (glibc too old, wrong arch).
    *) have "$1" && { [ ! -e "$LOCAL_BIN/$1" ] || "$LOCAL_BIN/$1" --version >/dev/null 2>&1; } ;;
  esac
}

# --- planning ------------------------------------------------------------------
pm_ok() { [ -n "$PM" ] && { [ "$PM" = brew ] || [ "$SUDO" != none ]; }; }
glibc_bins() { [ "$GH_OK" = 1 ] && [ "$LIBC" != musl ]; }
github_ok() {
  [ -n "$T_REPO" ] && [ "$GH_OK" = 1 ] || return 1
  [ "$LIBC" != musl ] || [ "$T_LIBC" != gnu ]
}
cargo_ok() { [ -n "$T_CRATE" ] && { have cargo || [ "${CARGO_PLANNED:-0}" = 1 ]; }; }

# Whether a custom installer can work here; sets WHY when not.
custom_ok() {
  case "$1" in
    nvim) glibc_bins || pm_ok || { WHY="no Neovim $NVIM_MIN build for $ARCH${LIBC:+/$LIBC} and no package manager"; return 1; } ;;
    java) glibc_bins || { WHY="SDKMAN's JDKs need glibc on x86_64/aarch64"; return 1; } ;;
    node) glibc_bins || { WHY="nvm's Node builds need glibc on x86_64/aarch64"; return 1; } ;;
    lvim) glibc_bins || { WHY="needs bob's Neovim 0.10.4: no build for $ARCH${LIBC:+/$LIBC}"; return 1; } ;;
  esac
}

# Sets METHOD (present custom pm github cargo none) and WHY for tool $1.
plan_tool() {
  WHY=''
  if is_installed "$1"; then METHOD=present; return; fi
  load_tool "$1"
  if [ -n "$T_CUSTOM" ] && custom_ok "$1"; then METHOD=custom; return; fi
  cwhy=$WHY
  # shellcheck disable=SC2046
  if [ -n "$(pkg_of)" ] && pm_ok && pm_has $(pkg_of); then METHOD=pm; return; fi
  if github_ok; then METHOD=github; return; fi
  if cargo_ok; then METHOD=cargo; return; fi
  METHOD=none
  [ -n "$cwhy" ] && { WHY=$cwhy; return; }
  if ! pm_ok; then WHY="no usable package manager"; else WHY="no $PM package"; fi
  if [ -n "$T_REPO" ]; then
    if [ "$GH_OK" = 1 ]; then WHY="$WHY, no $LIBC binary"; else WHY="$WHY, no $ARCH binary"; fi
  fi
  if [ -n "$T_CRATE" ]; then WHY="$WHY, needs cargo"; fi
}

# --- package managers ----------------------------------------------------------
pm_refresh() {
  [ "$PM_FRESH" = 1 ] && return 0
  PM_FRESH=1; PM_HAS=' '
  case "$PM" in
    apt)    logged as_root apt-get update ;;
    apk)    logged as_root apk update ;;
    pacman) logged as_root pacman -Syu --noconfirm ;;
  esac
}

pm_install() {
  pm_refresh
  case "$PM" in
    brew)   logged brew install "$@" ;;
    apt)    logged as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$@" ;;
    dnf)    logged as_root dnf install -y "$@" ;;
    pacman) logged as_root pacman -S --needed --noconfirm "$@" ;;
    zypper) logged as_root zypper -n install --no-recommends "$@" ;;
    apk)    logged as_root apk add "$@" ;;
  esac
}

# Package sets differ between releases, and apt fails a whole transaction on one unknown name.
PM_HAS=' '
pm_has() {
  [ "$PM" = apt ] || return 0
  for p; do
    case "$PM_HAS" in *" $p=1 "*) continue ;; *" $p=0 "*) return 1 ;; esac
    if apt-cache show "$p" >/dev/null 2>&1; then PM_HAS="$PM_HAS$p=1 "; else PM_HAS="$PM_HAS$p=0 "; return 1; fi
  done
}

# Debian installs fd as fdfind.
pm_alias() {
  [ "$1" = fd ] && ! have fd && have fdfind && mkdir -p "$LOCAL_BIN" && ln -sf "$(command -v fdfind)" "$LOCAL_BIN/fd"
  return 0
}

# Candidate version of package $1, empty when unknown.
pm_version() {
  case "$PM" in
    apt)    apt-cache policy "$1" 2>/dev/null | awk '/Candidate:/ && $2 != "(none)" {print $2}' ;;
    dnf)    dnf -q repoquery --latest-limit=1 --qf '%{version}\n' "$1" 2>/dev/null | head -n 1 ;;
    pacman) pacman -Si "$1" 2>/dev/null | awk '/^Version/ {print $3; exit}' ;;
    zypper) zypper -n info "$1" 2>/dev/null | awk '/^Version/ {print $3; exit}' ;;
    apk)    apk search -x "$1" 2>/dev/null | sed -n "1s/^$1-//p" ;;
  esac
}

# --- github / cargo ------------------------------------------------------------
# $1: optional release tag instead of the latest.
eget_install() {
  tag=${1:-}
  ensure_eget || return 1
  filters=$T_FILTERS
  [ "$filters" = '@bob' ] && filters=$(bob_asset_filter)
  # Static musl builds also run on any glibc.
  case "$OSKEY/$T_LIBC" in
    linux/musl) filters="$filters --asset musl" ;;
    linux/gnu)  filters="$filters --asset ^musl" ;;
  esac
  # shellcheck disable=SC2086  # flag lists
  set -- $EGET_FILTER $filters
  [ -z "$T_FILE" ] || set -- "$@" --file "$T_FILE"
  [ -z "$tag" ] || set -- "$@" --tag "$tag"
  mkdir -p "$LOCAL_BIN"
  logged run_eget "$@" "$T_REPO" --to "$LOCAL_BIN"
}

# shellcheck disable=SC2086  # crate lists
cargo_install() { logged cargo install --locked --root "$HOME/.local" $T_CRATE; }

# --- install -------------------------------------------------------------------
# Tries custom, package manager, GitHub binary, then cargo, until $1 is present.
# Sets RUN_WHY when the reason is the platform rather than a failed download.
install_one() {
  RUN_WHY=''
  is_installed "$1" && return 0
  load_tool "$1"
  if [ -n "$T_CUSTOM" ] && custom_ok "$1"; then
    step custom "$1"
    [ "$DRY" = 1 ] && return 0
    "$T_CUSTOM" || true
    is_installed "$1" && return 0
    was_skipped "$1" && return 1
    load_tool "$1"; RUN_WHY=''
  fi
  pkgs=$(pkg_of)
  # shellcheck disable=SC2086
  if [ -n "$pkgs" ] && pm_ok && pm_has $pkgs; then
    step "$PM" "$1 ($pkgs)"
    [ "$DRY" = 1 ] && return 0
    # shellcheck disable=SC2086
    pm_install $pkgs || true
    pm_alias "$1"
    is_installed "$1" && return 0
  fi
  if github_ok; then
    step github "$1 ($T_REPO)"
    [ "$DRY" = 1 ] && return 0
    eget_install || true
    is_installed "$1" && return 0
    if [ -e "$LOCAL_BIN/$1" ]; then
      "$LOCAL_BIN/$1" --version 2>&1 | grep -q GLIBC_ && RUN_WHY="release binary needs a newer glibc than $GLIBC_VER"
      rm -f "$LOCAL_BIN/$1"; hash -r
      # shellcheck disable=SC2086
      tag=$(printf '%s\n' $EGET_FALLBACK_TAGS | sed -n "s/^$1://p")
      if [ -n "$RUN_WHY" ] && [ -n "$tag" ]; then
        step github "$1 $tag (the latest release needs a newer glibc)"
        eget_install "$tag" || true
        is_installed "$1" && return 0
        rm -f "$LOCAL_BIN/$1"; hash -r
      fi
    fi
  fi
  if [ -n "$T_CRATE" ] && have cargo; then
    step cargo "$1 ($T_CRATE, building from source)"
    [ "$DRY" = 1 ] && return 0
    cargo_install || true
    is_installed "$1" && return 0
  fi
  [ -z "$RUN_WHY" ] || skip "$1" "$RUN_WHY${T_CRATE:+, needs cargo}"
  return 1
}

# Installs tools "$@": one package-manager transaction first, then each missing one in order.
install_tools() {
  batch=''
  for t; do
    plan_tool "$t"
    [ "$METHOD" = pm ] && batch="${batch:+$batch }$(pkg_of)"
  done
  if [ -n "$batch" ] && [ "$PM" != brew ]; then
    step "$PM" "$batch"
    # shellcheck disable=SC2086
    [ "$DRY" = 1 ] || pm_install $batch || warn "one transaction failed; installing one by one"
    pm_alias fd
  fi
  for t; do
    plan_tool "$t"
    case "$METHOD" in
      present) ;;
      none)    skip "$t" "$WHY" ;;
      pm)      [ "$DRY" = 1 ] && [ "$PM" != brew ] && continue
               install_one "$t" || was_skipped "$t" || say "  ${RED}[fail]${RST}   $t (see $LOG)" ;;
      *)       install_one "$t" || was_skipped "$t" || say "  ${RED}[fail]${RST}   $t (see $LOG)" ;;
    esac
  done
}

# --- custom installers (manifest custom_fn column) ------------------------------
install_zap() {
  have zsh || { warn "zap needs zsh"; return 1; }
  curl -fsSL https://raw.githubusercontent.com/zap-zsh/zap/master/install.zsh -o "$LOG.zap" \
    && logged zsh "$LOG.zap" --branch release-v1 --keep
  rm -f "$LOG.zap"
}

# Neovim's release tarball, for when bob itself can't run (it needs a newer glibc than Neovim).
nvim_tarball() {
  case "$OSKEY/$ARCH" in
    linux/x86_64)  a=linux-x86_64 ;;
    linux/aarch64) a=linux-arm64 ;;
    darwin/*)      a=macos-$( [ "$ARCH" = aarch64 ] && echo arm64 || echo x86_64 ) ;;
    *) return 1 ;;
  esac
  dir="$HOME/.local/opt/nvim-$NVIM_DEFAULT"
  step github "neovim $NVIM_DEFAULT release tarball -> $dir"
  rm -rf "$dir"; mkdir -p "$dir" "$LOCAL_BIN"
  curl --connect-timeout 15 --max-time 300 -fsSL \
    "https://github.com/neovim/neovim/releases/download/$NVIM_DEFAULT/nvim-$a.tar.gz" \
    | tar -xz -C "$dir" --strip-components=1 \
    && nvim_ok "$dir/bin/nvim" && ln -sf "$dir/bin/nvim" "$LOCAL_BIN/nvim"
}

# bob, else Neovim's tarball, where Neovim publishes builds; else the package manager's
# neovim if it is >= $NVIM_MIN.
install_neovim() {
  if glibc_bins; then
    install_one bob || true
    if is_installed bob; then
      ensure_bob_dirs >/dev/null
      logged bob install "$NVIM_DEFAULT" && logged bob use "$NVIM_DEFAULT"
      dir=$(bob_nvim_dir)
      if nvim_ok "$dir/nvim"; then
        mkdir -p "$LOCAL_BIN"; ln -sf "$dir/nvim" "$LOCAL_BIN/nvim"
        return 0
      fi
      warn "bob did not provide a working Neovim $NVIM_DEFAULT"
    fi
    nvim_tarball && return 0
  fi
  pm_ok || return 1
  pm_refresh
  v=$(pm_version neovim)
  if [ -n "$v" ] && ver_ge "$v" "$NVIM_MIN"; then
    step "$PM" "neovim $v"
    pm_install neovim
    return
  fi
  skip nvim "no Neovim $NVIM_MIN build for $ARCH${LIBC:+/$LIBC}; $PM has ${v:-none}"
  return 1
}

install_java() {
  SDKMAN_DIR="${SDKMAN_DIR:-$HOME/.sdkman}"; export SDKMAN_DIR
  if [ ! -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]; then
    curl --connect-timeout 20 --max-time 180 -fsSL "$SDKMAN_INSTALL_URL" -o "$LOG.sdkman" \
      && logged bash "$LOG.sdkman"
    rm -f "$LOG.sdkman"
    [ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ] || return 1
  fi
  # shellcheck disable=SC2016
  logged bash -c '. "$SDKMAN_DIR/bin/sdkman-init.sh" && sdk install java "$1" && sdk default java "$1"' \
    _ "$JAVA_SDKMAN_VERSION" || return 1
  JAVA_HOME="$SDKMAN_DIR/candidates/java/current"
  # Linked through `current`, so `sdk default java ...` retargets them.
  mkdir -p "$LOCAL_BIN"
  for c in java javac jar javadoc javap; do
    [ ! -x "$JAVA_HOME/bin/$c" ] || ln -sf "$JAVA_HOME/bin/$c" "$LOCAL_BIN/$c"
  done
}

# nvm with PROFILE=/dev/null: zshrc sources nvm itself.
install_node() {
  if [ ! -s "$HOME/.nvm/nvm.sh" ]; then
    curl --connect-timeout 15 --max-time 120 -fsSL \
      https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh -o "$LOG.nvm" \
      && logged env PROFILE=/dev/null bash "$LOG.nvm"
    rm -f "$LOG.nvm"
  fi
  # shellcheck disable=SC2016
  logged bash -c 'export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh" && nvm install --lts' || return 1
  add_nvm_node_to_path
}

install_lvim() { logged "$INSTALL_DIR/install-lvim.sh"; }
