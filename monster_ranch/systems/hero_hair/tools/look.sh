#!/bin/sh
# Pictures and weight of hairstyles at the same time: sh systems/hero_hair/tools/look.sh <id> [<id> ...] [--poses]
cd "$(dirname "$0")/../../.."
out=$(mktemp -d)
ids=$(for a in "$@"; do case $a in --*) ;; *) echo "$a" ;; esac; done)
python systems/hero_hair/tools/style.py "$@" > "$out/pictures" 2>&1 &
for i in $ids; do lune run systems/hero_hair/tools/weigh "hair/$i" > "$out/w_$i" 2>&1 & done
wait
grep "jpg\|rror\|Line\|attempt\|bad arg" "$out/pictures"
cat "$out"/w_* | grep -v "faults\|all good"
rm -r "$out"
