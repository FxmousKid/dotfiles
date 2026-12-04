#!/bin/zsh -f
# zlat.zsh "<command>" [label] : keystroke -> last output byte latency through a pty
zmodload zsh/zpty zsh/datetime zsh/system zsh/mathfunc
zpty -b L "stty cols 160 rows 48; export TERM=xterm-256color; $1"
fd=$REPLY
drain() { local c; LAST=0 FIRST=0 NCH=0; local t0=$EPOCHREALTIME; while (( EPOCHREALTIME - t0 < ${2:-3} )) && sysread -i $fd -s 65536 -t $1 c; do LAST=$EPOCHREALTIME; (( FIRST )) || FIRST=$LAST; (( NCH++ )); done }
drain 1.5 6
local -a t f ch; local text='echo the quick brown fox jumps over the lazy dog ' c
for r in 1 2 3; do
  for (( c=1; c<=$#text; c++ )); do
    ts=$EPOCHREALTIME; zpty -w -n L "${text[c]}"; drain 0.08 2
    (( LAST > 0 )) && { t+=( $(( (LAST-ts)*1000 )) ); f+=( $(( (FIRST-ts)*1000 )) ); ch+=( $NCH ); }
  done
  zpty -w -n L $'\x15'; drain 0.2
done
t=( ${(on)t} ); f=( ${(on)f} ); ch=( ${(on)ch} )
printf '%-30s first byte med %5.2f p90 %5.2f | last byte med %5.2f p90 %5.2f | writes/key med %d max %d\n' "${2:-$1}" $f[$(( ($#f+1)/2 ))] $f[$(( int(ceil($#f*0.9)) ))] $t[$(( ($#t+1)/2 ))] $t[$(( int(ceil($#t*0.9)) ))] $ch[$(( ($#ch+1)/2 ))] $ch[-1]
zpty -d L
