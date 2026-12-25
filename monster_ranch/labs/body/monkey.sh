# sh labs/body/monkey.sh 3:8      the third to the eighth child press everything for a minute each (systems/mount/tests/monkey)
export PATH="$HOME/.rokit/bin:$PATH" MONKEY="${1:-3:8}"
lune run scripts/test -- systems/mount/tests/monkey --jobs 1 --limit 900
