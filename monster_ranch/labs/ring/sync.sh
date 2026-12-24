#!/bin/sh
# sh labs/ring/sync.sh     brings a film that already waits in the queue up to date (RING_TREE, see film.py)
cp -r labs/ring/systems labs/ring/scenes labs/ring/scene.luau labs/ring/patch.json "$RING_TREE/labs/ring/"
