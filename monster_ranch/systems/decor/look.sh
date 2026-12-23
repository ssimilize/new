#!/bin/bash
# systems/decor/look.sh <world> <id,id> [<id,id> ...] : every group drawn at the same time -> build/shots/few_<world>_<n>/...-strip.png
cd "$(dirname "$0")/../.."; export PATH="$HOME/.rokit/bin:$PATH"
w=$1; shift
mkdir -p build/scenes
stylua systems/decor/src/shared
lune run scripts/kit -- $w/decor 2>&1 | awk '/WRONG|of Decor|rror/' &
n=0
for ids in "$@"; do
  n=$((n+1)); f=build/scenes/few_${w}_$n.luau
  echo "return function(s) require(game:GetService('ReplicatedStorage').Systems.Decor.Gallery)(s, '$w', '$ids') end" > $f
  python tools/shot.py $f --strip 1 --size 1200x620 --out build/shots/few_${w}_$n 2>&1 | grep -iE "error|warn|png" &
done
wait
