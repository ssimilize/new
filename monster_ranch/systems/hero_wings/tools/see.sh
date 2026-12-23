#!/bin/sh
# see.sh <look> [views ...]: draws the views side by side in time and makes one small JPG of each (tools/look.py prints the paths).
export PATH="$HOME/.rokit/bin:$PATH"
look=$1; shift
tag=$(echo "$look$INK" | tr -c 'a-z0-9\n' '_')
for v in "${@:-sheet}"; do
  (
    lune run systems/hero_wings/tools/back "$look" "$v" "hw_${tag}_$v" $SECONDS_OF 2>&1 | tail -4
    p="build/shots/hw_${tag}_$v.png"
    set_=$(echo "$look" | sed 's/[+-].*//')
    if [ "$v" = sheet ] && [ -f "art/hero/sets/${SHEET:-$set_}.jpg" ]; then
      python systems/hero_wings/tools/beside.py "${SHEET:-$set_}" "$p" "hw_${tag}_beside" >/dev/null
      p="build/shots/hw_${tag}_beside.png"
    fi
    python tools/look.py "$p" --wide "${WIDE:-1500}" --out "${tag}_$v"
  ) &
done
wait
