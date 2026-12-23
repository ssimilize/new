#!/bin/bash
# systems/toys/look.sh <world> [-h] <name,name,name> [<name,...> ...] : every group drawn at the same time (at most four), names without the
# world; -h: hats, on heads -> build/shots/toys_<world>_<n>/toys_<world>_<n>.png
cd "$(dirname "$0")/../.."; export PATH="$HOME/.rokit/bin:$PATH"
w=$1; shift; heads=false
if [ "$1" = "-h" ]; then heads=true; shift; fi
mkdir -p build/scenes
stylua systems/toys/src/shared
lune run scripts/kit -- $w/ 2>&1 | grep -E "of Toys|rror|WRONG|(food|toy|hat|shop)_" &
n=0
for ids in "$@"; do
  n=$((n+1)); f=build/scenes/toys_${w}_$n.luau
  echo "return function(s) require(game:GetService('ReplicatedStorage').Systems.Toys.Gallery)(s, '$w', '$ids', $heads) end" > $f
  python tools/shot.py $f --size 1200x620 --out build/shots/toys_${w}_$n 2>&1 | grep -iE "error|warn|png" &
done
wait
