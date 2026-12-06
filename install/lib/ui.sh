#!/bin/sh
# shellcheck disable=SC2034
# Output, key reading and menus for the install scripts.

if [ -t 1 ]; then
  GRN='\033[0;32m'; YLW='\033[0;33m'; RED='\033[0;31m'; CYN='\033[0;36m'
  DIM='\033[0;90m'; BOLD='\033[1m'; RST='\033[0m'
else
  GRN=''; YLW=''; RED=''; CYN=''; DIM=''; BOLD=''; RST=''
fi
say() { printf '%b\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
interactive() { { [ -t 0 ] && [ -t 1 ]; } || [ "${INSTALL_INTERACTIVE:-0}" = 1 ]; }
clear_screen() { if [ -t 1 ]; then printf '\033[2J\033[H'; fi; }

# Space-delimited key sets: $ENABLED holds the selection.
is_enabled() { case "$ENABLED" in *" $1 "*) return 0 ;; *) return 1 ;; esac; }
sel_add() { is_enabled "$1" || ENABLED="$ENABLED$1 "; }
sel_del() { ENABLED=$(printf '%s' "$ENABLED" | sed "s/ $1 / /"); }
toggle() { if is_enabled "$1"; then sel_del "$1"; else sel_add "$1"; fi; }

STTY_SAVED=''
raw_on() { STTY_SAVED=$(stty -g); stty -icanon -echo min 1 time 0; printf '\033[?25l'; }
raw_off() {
  [ -n "$STTY_SAVED" ] || return 0
  stty "$STTY_SAVED"; STTY_SAVED=''; printf '\033[?25h'
}

# Sets $KEY: up, down, enter, space, or the character typed.
readkey() {
  KEY=$(dd bs=1 count=1 2>/dev/null)
  case "$KEY" in
    "$(printf '\033')")
      KEY=$(dd bs=1 count=2 2>/dev/null)
      case "$KEY" in '[A'|OA) KEY=up ;; '[B'|OB) KEY=down ;; *) KEY=esc ;; esac ;;
    ''|"$(printf '\r')") KEY=enter ;;
    ' ') KEY=space ;;
  esac
}

# $1 title, $2 rows "key|description", $3 starting row. Sets $PICK to the chosen key.
choose() {
  n=$(printf '%s\n' "$2" | grep -c .)
  cur=${3:-1}
  raw_on
  while :; do
    clear_screen
    say "$1"
    say "${DIM}↑/↓ or j/k move · 1-$n pick · enter select · q quit${RST}\n"
    i=0
    while IFS='|' read -r key desc; do
      i=$((i + 1))
      if [ "$i" = "$cur" ]; then
        printf "  ${CYN}${BOLD}> %d) %-11s${RST} %s\n" "$i" "$key" "$desc"
      else
        printf "    %d) %-11s ${DIM}%s${RST}\n" "$i" "$key" "$desc"
      fi
    done <<EOF
$2
EOF
    readkey
    case "$KEY" in
      up|k)   cur=$((cur > 1 ? cur - 1 : n)) ;;
      down|j) cur=$((cur < n ? cur + 1 : 1)) ;;
      enter)  break ;;
      q|Q)    raw_off; say "aborted — nothing changed."; exit 0 ;;
      [1-9])  [ "$KEY" -le "$n" ] && { cur=$KEY; break; } ;;
    esac
  done
  raw_off
  PICK=$(printf '%s\n' "$2" | sed -n "${cur}p" | cut -d'|' -f1)
}

# $1 title, $2 rows "key|description"; toggles keys in $ENABLED.
toggle_list() {
  n=$(printf '%s\n' "$2" | grep -c .)
  cur=1
  raw_on
  while :; do
    clear_screen
    say "$1"
    say "${DIM}↑/↓ move · space or 1-9 toggle · a all · n none · enter continue · q quit${RST}\n"
    i=0
    while IFS='|' read -r key desc; do
      i=$((i + 1))
      if is_enabled "$key"; then mark="${GRN}[x]${RST}"; else mark="${DIM}[ ]${RST}"; fi
      if [ "$i" = "$cur" ]; then ptr="${CYN}>${RST}"; else ptr=' '; fi
      printf "  %b %2d) %b %-11s ${DIM}%s${RST}\n" "$ptr" "$i" "$mark" "$key" "$desc"
    done <<EOF
$2
EOF
    readkey
    case "$KEY" in
      up|k)   cur=$((cur > 1 ? cur - 1 : n)) ;;
      down|j) cur=$((cur < n ? cur + 1 : 1)) ;;
      space)  toggle "$(printf '%s\n' "$2" | sed -n "${cur}p" | cut -d'|' -f1)" ;;
      [1-9])  [ "$KEY" -le "$n" ] && { cur=$KEY; toggle "$(printf '%s\n' "$2" | sed -n "${cur}p" | cut -d'|' -f1)"; } ;;
      a|A)    for key in $(printf '%s\n' "$2" | cut -d'|' -f1); do sel_add "$key"; done ;;
      n|N)    ENABLED=' ' ;;
      enter)  break ;;
      q|Q)    raw_off; say "aborted — nothing changed."; exit 0 ;;
    esac
  done
  raw_off
}

# $1: message on refusal.
proceed() {
  printf '\nproceed? [y/N] '
  read -r ans || ans=""
  case "$ans" in y|Y|yes|YES) return 0 ;; *) say "$1"; exit 0 ;; esac
}
