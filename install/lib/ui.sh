#!/bin/sh
# shellcheck disable=SC2034
# Output and toggle-menu helpers sourced by the install scripts.

if [ -t 1 ]; then
  GRN='\033[0;32m'; YLW='\033[0;33m'; RED='\033[0;31m'; DIM='\033[0;90m'; BOLD='\033[1m'; RST='\033[0m'
else
  GRN=''; YLW=''; RED=''; DIM=''; BOLD=''; RST=''
fi
say() { printf '%b\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
interactive() { [ -t 0 ] || [ "${INSTALL_INTERACTIVE:-0}" = 1 ]; }

# Selection is a space-delimited list of keys in $ENABLED.
is_enabled() { case "$ENABLED" in *" $1 "*) return 0 ;; *) return 1 ;; esac; }
toggle() {
  if is_enabled "$1"; then ENABLED=$(printf '%s' "$ENABLED" | sed "s/ $1 / /")
  else ENABLED="$ENABLED$1 "; fi
}

# Toggle menu over $KEYS; the caller defines render(). $1: message on quit.
menu() {
  while :; do
    render
    printf 'choice> '
    if ! read -r choice; then echo; break; fi
    case "$choice" in
      ''|c|C) break ;;
      q|Q)    say "$1"; exit 0 ;;
      a|A)    ENABLED=" "; for k in $KEYS; do ENABLED="$ENABLED$k "; done ;;
      n|N)    ENABLED=" " ;;
      *[!0-9]*) ;;
      *)
        j=0
        for k in $KEYS; do
          j=$((j + 1))
          [ "$j" = "$choice" ] && { toggle "$k"; break; }
        done ;;
    esac
  done
}

# Clear the visible screen without dropping scrollback (what `clear -x` does).
clear_screen() { if [ -t 1 ]; then printf '\033[2J\033[H'; fi; }

# $1: message on refusal.
proceed() {
  say ""
  printf 'proceed? [y/N] '
  read -r ans || ans=""
  case "$ans" in y|Y|yes|YES) return 0 ;; *) say "$1"; exit 0 ;; esac
}
