# pics.py out: takes the two weather pictures out of the page and keeps their blocks here.   pics.py in: puts back whichever has a real webp
import re, sys
from pathlib import Path
from PIL import Image
H = Path(__file__).parent; D = Path('design/wild/page'); p = D / 'index.html'; t = p.read_text(encoding='utf-8')
keep = {n: H / f'block_{n}.html' for n in ('cat_cloud', 'gold_front')}
NOTE = '<p class="made">None of the weather is in the game yet.</p>'
if sys.argv[1] == 'out':
    for n, f in keep.items():
        m = re.search(rf'  <div class="whole"><img src="img/{n}\.webp".*?</p></div>\n', t, re.S)
        if m: f.write_text(m[0], encoding='utf-8'); t = t.replace(m[0], f'  <!--{n}-->\n'); (D / f'img/{n}.webp').unlink()
    a = 'a golden one comes running to you by itself.</p>\n'; assert t.count(a) == 1
    if NOTE not in t: t = t.replace(a, a + f'    {NOTE}\n')
else:
    for n, f in keep.items():
        if f'<!--{n}-->' in t and (D / f'img/{n}.webp').exists(): t = t.replace(f'  <!--{n}-->\n', f.read_text(encoding='utf-8'))
    if '<!--gold_front-->' not in t: t = t.replace(f'    {NOTE}\n', '')
p.write_text(t, encoding='utf-8', newline='\n'); i = t.index('<!-- 4a -->'); print(re.sub(r'<svg.*?</svg>', '', t[i:t.index('<!-- 4b -->')], flags=re.S))
