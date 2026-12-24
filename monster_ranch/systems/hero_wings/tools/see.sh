#!/bin/sh
# see.sh <look> [views ...]: draws the views one after the other and makes one small JPG of each (tools/look.py prints the paths).
# Each view waits until the PC has memory for it (room.py; 24 Dec 2026: a full memory stopped the whole PC).
# A picture that could not be drawn is never shown as an old one: the file goes first, and the fault is printed.
export PATH="$HOME/.rokit/bin:$PATH"
look=$1; shift
tag=$(echo "$look$INK" | tr -c 'a-z0-9\n' '_')
for v in "${@:-sheet}"; do
  (
    p="build/shots/hw_${tag}_$v.png"
    rm -f "$p"
    python systems/hero_wings/tools/room.py
    said=$(lune run systems/hero_wings/tools/back "$look" "$v" "hw_${tag}_$v" $SECONDS_OF 2>&1)
    if [ ! -f "$p" ]; then
      echo "FAILED $look $v"; echo "$said" | head -${LINES_OF:-14}
      exit
    fi
    echo "$said" | grep FAILED
    echo "$said" | tail -2
    set_=$(echo "$look" | sed 's/[+-].*//')
    if [ "$v" = sheet ] && [ -f "art/hero/sets/${SHEET:-$set_}.jpg" ]; then
      rm -f "build/shots/hw_${tag}_beside.png"
      python systems/hero_wings/tools/beside.py "${SHEET:-$set_}" "$p" "hw_${tag}_beside" >/dev/null
      p="build/shots/hw_${tag}_beside.png"
    fi
    if [ "$v" = wear ] && [ -f "build/tailor/${SHEET:-$set_}/cells.json" ]; then
      python systems/hero_wear/tools/beside.py "${SHEET:-$set_}" "$p"
      p="build/tailor/${SHEET:-$set_}/worn_hw_${tag}_$v.png"
    fi
    python tools/look.py "$p" --wide "${WIDE:-1500}" --out "${tag}_$v"
  )
done
