#!/bin/sh
# One spec after the other, each until it has really run (75 = the PC says: again later): sh labs/warm/all.sh <spec> ...
for spec in "$@"; do
	while :; do
		timeout "${T:-400}" lune run scripts/runtime/worker -- "$spec" > build/warm_one.txt 2>&1
		grep -q "again later" build/warm_one.txt || break
		sleep 20
	done
	echo "== $spec"
	grep -v "^#ok" build/warm_one.txt | cut -c1-400 | tail -25
done
