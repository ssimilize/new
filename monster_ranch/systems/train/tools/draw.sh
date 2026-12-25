#!/bin/sh
# All three lands side by side with the way in them: build/labs/train_all.png
for l in toon plush jelly; do python systems/train/tools/map.py $l build/labs/train_$l.png --draw; done
python -c "
from PIL import Image
o=Image.new('RGB',(2700,900))
for i,l in enumerate(('toon','plush','jelly')): o.paste(Image.open(f'build/labs/train_{l}.png').resize((900,900)),(900*i,0))
o.save('build/labs/train_all.png')"
