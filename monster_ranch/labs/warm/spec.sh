# bash labs/warm/spec.sh <spec>: one spec, readable
timeout ${T:-230} lune run scripts/runtime/worker -- "$1" 2>&1 | sed 's/\\n/\n   /g; s/C:\\\\Users[^ ]*monster_ranch\\\\//g' | grep -v "scripts.runtime.worker\|function it\|function describe" | cut -c1-900 | tail -${N:-200}
