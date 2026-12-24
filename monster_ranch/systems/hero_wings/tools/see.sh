#!/bin/sh
# see.sh <look> [views ...]: draws the views and makes one small JPG of each (tools/look.py prints the paths).
# All views of one call take one slot of the kind "view" (tools/slot.py: it waits until the PC has room) and dress her only once,
# so ask for everything you want to see in one call. "far" is another hero and takes a turn of its own.
# A picture that could not be drawn is never shown as an old one: the file goes first, and the fault is printed.
export PATH="$HOME/.rokit/bin:$PATH"
look=$1; shift
tag=$(echo "$look$INK" | tr -c 'a-z0-9\n' '_')
set_=$(echo "$look" | sed 's/[+-].*//')
draw() { # views with commas between them, name of the picture
  python tools/slot.py view lune run systems/hero_wings/tools/back "$look" "$1" "$2" $SECONDS_OF 2>&1
}
near=""; every="${*:-sheet}"
for v in $every; do
  rm -f "build/shots/hw_${tag}_$v.png"
  [ "$v" = far ] || near="$near,$v"
done
near=${near#,}
case "$near" in
  "") ;;
  *,*) said=$(draw "$near" "hw_${tag}") ;;
  *) said=$(draw "$near" "hw_${tag}_$near") ;;
esac
echo "$said" | grep "FAILED\|triangles"
for v in $every; do
  (
    p="build/shots/hw_${tag}_$v.png"
    [ "$v" = far ] && said=$(draw far "hw_${tag}_far")
    if [ ! -f "$p" ]; then
      echo "FAILED $look $v"; echo "$said" | head -${LINES_OF:-14}
      exit
    fi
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
