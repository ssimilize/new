# A scene of preview/ played by the real client and drawn without the browser. Through the line, it takes its turn there:
#   python tools/line.py train + view ! sh systems/train/tools/dry.sh story        -> build/labs/train/story.jpg
export SCENE="$1"
lune run scripts/runtime/worker -- systems/train/tools/dry.spec.luau
[ $? -eq 75 ] && exit 75
python systems/train/tools/draw.py "$@"
