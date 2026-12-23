#!/bin/sh
# Several sets at once: sh systems/hero_hair/tools/all.sh a <set> ...      a, p, m as in try.sh; prints the pictures.
what=$1; shift
for s in "$@"; do
	h=$(grep -l "set = \"$s\"" systems/hero_hair/src/shared/Wear/hair/*.luau | head -1 | sed 's/.*\///; s/\.luau//')
	sh systems/hero_hair/tools/try.sh "$s" "$h" "$what" >"$TEMP/hh_t_$s.log" 2>&1 &
done
wait
for s in "$@"; do grep -v "islands\|^$\|drawn in" "$TEMP/hh_t_$s.log" | cut -c1-420 | tail -n 9; done
