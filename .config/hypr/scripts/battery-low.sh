#!/usr/bin/env bash
exec 9>"$XDG_RUNTIME_DIR/battery-low.lock"
flock -n 9 || exit
cd /sys/class/power_supply/BAT* || exit
last=101

check() {
  read -r level <capacity
  read -r state <status
  level=${TEST:-$level}
  step=0
  for t in 20 15 10 5; do
    ((level <= t)) && step=$t
  done
}

while true; do
  check

  if [[ $state == @(Charging|Full) ]]; then
    last=101
  elif ((step && step < last)); then
    shown=$step
    mapfile -t wal <~/.cache/wal/colors
    msg="<span size='280%' foreground='${wal[1]:-#ff8f8f}'>󰂃</span>"$'\n'
    msg+="<span size='220%' weight='bold'>$level%</span>"$'\n'
    msg+="<span size='90%' alpha='55%'>Plug in your charger</span>"

    rofi -dmenu -theme ~/.config/rofi/battery.rasi -mesg "$msg" \
      -pid "$XDG_RUNTIME_DIR/rofi-battery.pid" -no-click-to-exit \
      -kb-accept-entry '' \
      -me-select-entry '' -me-accept-entry MousePrimary <<<"Okay" 9>&- &
    pid=$!
    sleep 1 9>&-

    while kill -0 $pid 2>/dev/null; do
      check
      { [[ $state == @(Charging|Full) ]] || ((step && step < shown)); } && kill $pid
      sleep 2 9>&-
    done

    wait $pid
    code=$?
    ((code == 0 || code == 1 || code == 143)) && last=$shown
  fi

  sleep 60 9>&-
done
