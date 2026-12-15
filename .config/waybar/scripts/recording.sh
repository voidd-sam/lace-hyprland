#!/bin/sh
pid=$(pgrep -o -x wf-recorder) || { echo ""; exit 0; }
s=$(ps -o etimes= -p "$pid" | tr -d ' ')
[ -n "$s" ] && printf '● REC %02d:%02d\n' $((s / 60)) $((s % 60))
