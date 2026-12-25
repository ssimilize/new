#!/bin/sh
# The whole way of a set, from the sheet to the hero in the game:   sh systems/hero_wear/atelier/wear.sh surge [views of hero_wings/tools/see.sh]
set_=$1; shift
python systems/hero_wear/tools/fit.py "$set_" 2>&1 | grep -i "error\|Traceback" -A 5
python systems/hero_wear/atelier/sew.py "$set_" game 2>&1 | grep -i "error\|painted\|File" -A 1 | cut -c1-230
python systems/hero_wear/atelier/pack.py "$set_" && sh systems/hero_wings/tools/see.sh "$set_" "${@:-sheet}"
