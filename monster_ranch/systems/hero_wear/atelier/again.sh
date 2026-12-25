#!/bin/sh
# measures, models, photographs and lays beside the sheet:   sh systems/hero_wear/atelier/again.sh surge sheet,photo
python systems/hero_wear/tools/fit.py "$1" 2>&1 | grep -i "error\|Traceback" -A 5
python systems/hero_wear/atelier/sew.py "$@" 2>&1 | tail -${TAIL:-9}
case "$2" in *game*) kind=game ;; *) kind=model ;; esac
python systems/hero_wear/tools/beside.py "$1" $kind $LOOK && python tools/look.py "build/tailor/$1/beside.png" --wide 1700
case "$2" in *photo*) python tools/look.py "build/tailor/$1/photo.png" --wide 1700 ;; esac
