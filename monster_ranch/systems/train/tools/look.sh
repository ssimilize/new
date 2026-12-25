# Pictures of the things of the train within seconds, drawn by the glance of the land: sh systems/train/tools/look.sh train boards
mkdir -p build/labs/train
sed 's#build/labs/glance.json#build/labs/train/look.json#' systems/land/tools/glance/glance.py > build/labs/train/glance.py
lune run systems/train/tools/look -- build/labs/train/look.json "$@" && python build/labs/train/glance.py x --keep --size 800x450 --out build/labs/train/look.jpg | tail -1
