#!/bin/sh
# All views of one set at once: beside its sheet, in motion, mixed with another front and back.
#   sh systems/hero_hair/tools/try.sh <set> <hair id> [parts: abcm]
export PATH="$HOME/.rokit/bin:$PATH"
# Only my own pieces unless ALL=1: tails and wings of other lanes take their time.
[ -z "$ALL" ] && export HH_OWN=1
s=$1; h=$2; what=${3:-ap}
v() { lune run systems/hero/tools/view "$@" >"$TEMP/hh_$3.log" 2>&1 || tail -5 "$TEMP/hh_$3.log"; }
case $what in *a*) python systems/hero_hair/tools/beside.py "$s" & ;; esac
case $what in *p*) v "$s" poses "hh_${s}_poses" & ;; esac
case $what in *m*) v "$s+hair/spark:front+hair/$h:back" head hh_${s}_mixa & v "$s+hair/$h:front+hair/spark:back" head hh_${s}_mixb & ;; esac
wait
case $what in *p*) python tools/look.py "build/shots/hh_${s}_poses.png" --wide 1500 ;; esac
case $what in *m*) python tools/look.py "build/shots/hh_${s}_mixa.png" "build/shots/hh_${s}_mixb.png" --cols 1 --crop 0,0,1,0.5 --wide 1400 ;; esac
