#!/bin/zsh -f
# Headless interactive-zsh latency bench. Drives the REAL config in a pty.
#   zbench.zsh [iters] [mode]      mode: current | legacy (atuin+async hints, like before)
# Metrics (ms):
#   first_prompt  spawn -> prompt drawn (output quiet 150ms; time of last byte)
#   cmd_lag       Enter on empty line -> next prompt drawn (precmd marker)
#   input_lag     one keystroke -> last redraw byte (median / p95 over typed text)
#   input_lag_long same, at the end of a long command line
zmodload zsh/zpty zsh/datetime zsh/system zsh/mathfunc
iters=${1:-5} mode=${2:-current}
dir=${BENCH_DIR:-$HOME/.dotfiles}
typeset -g fd buf

now() { print -r -- $EPOCHREALTIME }
# Read until no output for $1 s (or $2 s total). Prints time of last byte (or 0).
drain() {
  local quiet=$1 max=${2:-5} t0=$EPOCHREALTIME chunk; LAST=0
  while (( EPOCHREALTIME - t0 < max )); do
    if sysread -i $fd -s 65536 -t $quiet chunk; then
      buf+=$chunk; LAST=$EPOCHREALTIME
    else
      (( $? == 4 )) && break   # timeout = quiet
      break
    fi
  done
}
# Read until $1 appears in buf. Prints time it appeared.
waitfor() {
  local pat=$1 t0=$EPOCHREALTIME chunk
  while [[ $buf != *$pat* ]]; do
    (( EPOCHREALTIME - t0 > 10 )) && { print -u2 "timeout waiting for $pat"; HIT=0; return 1; }
    sysread -i $fd -s 65536 -t 1 chunk && buf+=$chunk
  done
  HIT=$EPOCHREALTIME
}
send() { zpty -w -n B "$1" }
ms() { printf '%.1f' $(( ($1) * 1000 )) }
stats() {  # median p95 of args
  local -a a=(${(on)@}); local n=$#a
  printf 'med %6.1f  p95 %6.1f  max %6.1f' $a[$(( (n+1)/2 ))] $a[$(( int(ceil(n*0.95)) ))] $a[-1]
}

typeset -a fp cl il ill rl
for (( i=1; i<=iters; i++ )); do
  buf=
  t0=$EPOCHREALTIME
  zpty -b B "cd ${(q)dir}; stty cols 160 rows 48 2>/dev/null; export TERM=xterm-256color; exec zsh ${ZFLAGS:--i}"
  fd=$REPLY
  drain 0.15 8; fp+=( $(ms "LAST - t0") )
  # Install a precmd marker + legacy mode, from inside the shell (leading space: not saved).
  setup=' _bm(){print -n "\e]9;BM$((++_bmn))\a"}; precmd_functions+=(_bm)'
  [[ $mode == legacy ]] && setup+='; ZSH_AUTOSUGGEST_STRATEGY=(atuin history); ZSH_AUTOSUGGEST_USE_ASYNC='
  buf=; send "$setup"$'\r'; waitfor $'BM1\a'; drain 0.2 3
  # command lag: 5 empty Enters
  for k in 2 3 4 5 6; do
    buf=; ts=$EPOCHREALTIME; send $'\r'; waitfor $'BM'$k$'\a'; te=$HIT; drain 0.1 2
    cl+=( $(ms "te - ts") )
  done
  # real command lag: " true" (leading space: kept out of zsh + atuin history)
  for k in 7 8 9; do
    buf=; ts=$EPOCHREALTIME; send $' true\r'; waitfor $'BM'$k$'\a'; te=$HIT; drain 0.1 2
    rl+=( $(ms "te - ts") )
  done
  # input lag: type a realistic command char by char
  text='git commit -m "fix things"'
  for (( c=1; c<=$#text; c++ )); do
    buf=; ts=$EPOCHREALTIME; send "${text[c]}"; drain 0.06 2; te=$LAST
    (( te > 0 )) && il+=( $(ms "te - ts") )
  done
  send $'\x15'; drain 0.1 2              # ^U clear line
  long='docker run --rm -it -v /var/run/docker.sock:/var/run/docker.sock -v "$HOME/.config/x:/y" some/image:latest bash -lc "echo hi && ls -la | grep foo"'
  send "$long"; drain 0.3 3
  for c in a b c d e f g h; do
    buf=; ts=$EPOCHREALTIME; send $c; drain 0.06 2; te=$LAST
    (( te > 0 )) && ill+=( $(ms "te - ts") )
  done
  send $'\x15'; drain 0.1 2
  zpty -d B
done
print "mode=$mode iters=$iters dir=$dir"
print "first_prompt   $(stats $fp)"
print "cmd_lag        $(stats $cl)"
print "true_cmd_lag   $(stats $rl)"
print "input_lag      $(stats $il)   (n=$#il)"
print "input_lag_long $(stats $ill)   (n=$#ill)"
