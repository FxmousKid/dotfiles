#!/bin/zsh -f
zmodload zsh/datetime
S=${0:A:h}
sleep 1
s=$EPOCHREALTIME; cat $S/big.txt; e=$EPOCHREALTIME
print -r -- "$(( e - s ))" > $S/tp-${TPNAME:-x}.txt
exit 0
