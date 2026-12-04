#!/bin/zsh -f
# runcase.zsh <name> <alacritty-config-file> "<extra -o options>" <command...>
S=${0:A:h}
name=$1 cfg=$2 opts=$3; shift 3
title="LATTEST-$name"
out=$S/res-$name.txt; rm -f $out
typeset -a oargs; for o in ${(z)opts}; do oargs+=(-o ${(Q)o}); done
# runner window (probe) first, then the test window so it ends up frontmost
open -n -a Alacritty --args --config-file $S/clean.toml -T LATRUNNER-$name -e $S/latprobe $title ${SAMPLES:-60} $out 150 ${MODE:-type}
sleep 1.2
open -n -a Alacritty --args --config-file $cfg -T $title -o window.dynamic_title=false -o 'window.startup_mode="Maximized"' $oargs -e "$@"
for i in {1..120}; do grep -q '^RESULT\|^ERROR' $out 2>/dev/null && break; sleep 0.5; done
pkill -f "LATTEST-" 2>/dev/null; pkill -f "LATRUNNER-" 2>/dev/null
printf '%-34s %s\n' "$name" "$(grep -E '^RESULT|^ERROR' $out 2>/dev/null || echo 'no result')"
