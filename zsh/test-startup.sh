#!/usr/bin/env zsh
# Starts interactive zsh through a pty and fails if startup prints an error,
# such as "no such file or directory" for a tool that isn't installed.
# Cases: a fresh machine with nothing installed, partial nvm installs, and
# this machine as it is. Read-only apart from throwaway homes in $TMPDIR.
#   zsh/test-startup.sh           all cases
#   zsh/test-startup.sh --fresh   skip "this machine"
emulate -L zsh
setopt no_unset

ROOT=${0:A:h:h}
export TERM=${TERM:-xterm-256color}
fails=0 homes=()

# Interactive zsh in a pty, so job control and the prompt start as in a terminal.
# stdin from /dev/null: macOS script fails when stdin is a socket (CI, agents).
pty_zsh() {  # command for zsh -c
  case $OSTYPE in
    darwin*|*bsd*) script -q /dev/null zsh -i -c "$1" </dev/null ;;
    *)             script -qc "zsh -i -c ${(q)1}" /dev/null </dev/null ;;   # util-linux, busybox
  esac
}

# Error lines from zsh ("file:12: ...", "zsh: ...") or a plugin ("ERROR", "WARNING").
errors_in() {
  print -r -- "$1" | sed $'s/\e\\[[0-9;?]*[A-Za-z]//g; s/\r//g' \
    | grep -E '^[^ ]+:[0-9]+: |^zsh: |ERROR|WARNING' || true
}

# A home with only the links install.sh makes for zsh.
new_home() {
  local h
  h=$(mktemp -d "${TMPDIR:-/tmp}/zsh-startup.XXXXXX")
  homes+=("$h")
  mkdir -p "$h/.config/zsh"
  ln -s "$ROOT/zsh/zshenv"   "$h/.zshenv"
  ln -s "$ROOT/zsh/zshenv"   "$h/.config/zsh/.zshenv"
  ln -s "$ROOT/zsh/zshrc"    "$h/.config/zsh/.zshrc"
  ln -s "$ROOT/zsh/zprofile" "$h/.config/zsh/.zprofile"
  ln -s "$ROOT/zsh/p10k.zsh" "$h/.config/zsh/.p10k.zsh"
  ln -s "$ROOT/zsh/hosts"    "$h/.config/zsh/hosts"
  REPLY=$h
}

check() {  # name, home ("" = this machine), expected first nvm path or ""
  local name=$1 home=$2 want=$3 out errs got
  if [[ -n $home ]]; then
    out=$(env -i HOME="$home" USER="${USER:-}" TERM="$TERM" PATH=/usr/bin:/bin:/usr/sbin:/sbin \
      zsh -c "$(typeset -f pty_zsh); pty_zsh 'print -r -- NVMBIN=\${path[(r)*/.nvm/*]}'" 2>&1) || true
  else
    out=$(pty_zsh 'print -r -- NVMBIN=${path[(r)*/.nvm/*]}' 2>&1) || true
  fi
  errs=$(errors_in "$out")
  got=$(print -r -- "$out" | sed -n 's/.*NVMBIN=//p' | tr -d '\r')   # macOS script echoes ^D first
  if [[ $out != *NVMBIN=* ]]; then
    print -r -- "FAIL  $name: the shell didn't run"; print -r -- "$out" | head -n 5 | sed 's/^/      /'; (( ++fails ))
  elif [[ -n $errs ]]; then
    print -r -- "FAIL  $name"; print -r -- "$errs" | sed 's/^/      /'; (( ++fails ))
  elif [[ -n $home && $got != "$want" ]]; then
    print -r -- "FAIL  $name: node on PATH is '${got}', expected '${want}'"; (( ++fails ))
  else
    print -r -- "ok    $name"
  fi
}

new_home; h=$REPLY
check "fresh machine, nothing installed" "$h" ""

new_home; h=$REPLY
mkdir -p "$h/.nvm"; print '# stub' > "$h/.nvm/nvm.sh"
check "nvm, no Node installed with it" "$h" ""

new_home; h=$REPLY
mkdir -p "$h/.nvm/versions/node/v20.18.0/bin" "$h/.nvm/versions/node/v22.11.0/bin"
print '# stub' > "$h/.nvm/nvm.sh"
check "nvm with Nodes, no default alias" "$h" "$h/.nvm/versions/node/v22.11.0/bin"

mkdir -p "$h/.nvm/alias"; print v20 > "$h/.nvm/alias/default"
check "nvm default alias v20" "$h" "$h/.nvm/versions/node/v20.18.0/bin"

print 'lts/*' > "$h/.nvm/alias/default"
check "nvm default alias lts/*" "$h" "$h/.nvm/versions/node/v22.11.0/bin"

[[ ${1:-} == --fresh ]] || check "this machine" "" ""

rm -rf -- "${homes[@]}"
(( fails == 0 )) && print "zsh startup: no errors" || { print "zsh startup: $fails failing case(s)" >&2; return 1; }
