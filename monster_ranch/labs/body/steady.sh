# sh labs/body/steady.sh: which places on a house and on a hill hold still while she runs (build/body/steady.json, for labs/body/seat.py)
export PATH="$HOME/.rokit/bin:$PATH"
cp labs/body/steady.spec.luau systems/mount/tests/steady_one.spec.luau
lune run scripts/test -- systems/mount/tests/steady_one --jobs 1 --limit 600
code=$?
rm -f systems/mount/tests/steady_one.spec.luau
exit $code
