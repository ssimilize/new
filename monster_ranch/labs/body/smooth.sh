# sh labs/body/smooth.sh [lines]: how much whoever rides is thrown about (build/body/smooth.json); python labs/body/smooth.py compares
export PATH="$HOME/.rokit/bin:$PATH"
printf '%s' "$*" > build/body/smooth_only.txt
rm -f build/body/smooth_[0-3].json
for n in 0 1 2 3; do
	sed "s/^local SHARD = 0/local SHARD = $n/" labs/body/smooth.spec.luau > systems/mount/tests/smooth_$n.spec.luau
done
lune run scripts/test -- systems/mount/tests/smooth_0 systems/mount/tests/smooth_1 systems/mount/tests/smooth_2 systems/mount/tests/smooth_3 --jobs 4 --limit 600
code=$?
rm -f systems/mount/tests/smooth_[0-3].spec.luau
python labs/body/smooth.py join
exit $code
