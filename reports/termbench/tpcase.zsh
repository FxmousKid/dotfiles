#!/bin/zsh -f
# tpcase.zsh <name> <alacritty-config> "<-o opts>" <command...>   (command runs tp.zsh somehow)
S=${0:A:h}
name=$1 cfg=$2 opts=$3; shift 3
rm -f $S/tp-$name.txt
typeset -a oargs; for o in ${(z)opts}; do oargs+=(-o ${(Q)o}); done
TPNAME=$name open -n -a Alacritty --env TPNAME=$name --args --config-file $cfg -T LATTEST-tp-$name -o 'window.startup_mode="Maximized"' $oargs -e "$@"
for i in {1..240}; do [[ -s $S/tp-$name.txt ]] && break; sleep 0.5; done
pkill -f "LATTEST-" 2>/dev/null
printf '%-34s 20 MB output: %s s\n' "$name" "$(cat $S/tp-$name.txt 2>/dev/null || echo TIMEOUT)"
