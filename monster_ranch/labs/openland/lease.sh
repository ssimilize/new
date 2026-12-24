#!/bin/sh
# sh labs/openland/lease.sh take edit|play <studio id> [seconds to wait] | give      the lease of the Foundry bridge for this lab's own Studio
cd "C:/Users/sim/Documents/foundry" || exit 1
case "$1" in
take) py -m foundry bridge lease acquire --holder openland --session "openland lab" --studio "$3" --mode "$2" --studio-pid "$(cat "../monster ranch/.claude/worktrees/mania/monster_ranch/build/labs/openland_studio.pid")" --ttl 1200 --reason "measuring terrain in a Studio of its own" --wait "${4:-0}" ;;
give) py -m foundry bridge lease release --holder openland ;;
esac
