#!/bin/sh
# shellcheck disable=SC2034
# Platform capability probe: sets OSKEY ARCH LIBC GLIBC_VER DISTRO PM SUDO HEADLESS CC_BIN GH_OK.

probe() {
  case "$(uname -s)" in
    Darwin) OSKEY=darwin ;;
    Linux)  OSKEY=linux ;;
    *)      OSKEY=other ;;
  esac
  ARCH=$(uname -m)
  [ "$ARCH" = arm64 ] && ARCH=aarch64

  LIBC=''; GLIBC_VER=''
  if [ "$OSKEY" = linux ]; then
    if ls /lib/ld-musl-* >/dev/null 2>&1 || ldd --version 2>&1 | grep -qi musl; then LIBC=musl
    else LIBC=glibc; GLIBC_VER=$(ldd --version 2>/dev/null | awk 'NR == 1 { print $NF }'); fi
  fi

  DISTRO=$OSKEY
  if [ -r /etc/os-release ]; then
    DISTRO=$(. /etc/os-release && printf '%s' "${PRETTY_NAME:-$ID}")
  elif [ "$OSKEY" = darwin ]; then
    DISTRO="macOS $(sw_vers -productVersion 2>/dev/null)"
  fi

  PM=''
  for p in brew apt-get dnf pacman zypper apk; do
    have "$p" && { PM=${p%-get}; break; }
  done

  if [ "$(id -u)" = 0 ]; then SUDO=''
  elif have sudo && { interactive || sudo -n true 2>/dev/null; }; then SUDO=sudo
  else SUDO=none; fi

  HEADLESS=0
  if [ -n "${SSH_CONNECTION:-}${SSH_TTY:-}" ]; then HEADLESS=1
  elif [ "$OSKEY" = linux ] && [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then HEADLESS=1; fi

  CC_BIN=''
  for c in cc gcc clang; do have "$c" && { CC_BIN=$c; break; }; done

  # eget has builds for these; most release binaries exist only for them too.
  GH_OK=0
  case "$OSKEY/$ARCH" in darwin/*|linux/x86_64|linux/aarch64) GH_OK=1 ;; esac
}

probe_summary() {
  if [ "$HEADLESS" = 1 ]; then disp="${YLW}headless${RST}"; else disp="${GRN}graphical${RST}"; fi
  case "$SUDO" in
    '')   priv="${GRN}root${RST}" ;;
    sudo) priv="${GRN}sudo${RST}" ;;
    *)    priv="${RED}no sudo${RST}" ;;
  esac
  say "${BOLD}platform${RST}  $DISTRO · $OSKEY/$ARCH${LIBC:+ · $LIBC}${GLIBC_VER:+ $GLIBC_VER}"
  say "          pkg ${PM:-${RED}none${RST}} · $priv · display $disp · cc ${CC_BIN:-${YLW}none${RST}} · cargo $(have cargo && echo yes || echo no) · github binaries $( [ "$GH_OK" = 1 ] && echo yes || echo "${YLW}no ($ARCH)${RST}")"
}
