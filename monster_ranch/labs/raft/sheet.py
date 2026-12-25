"""One picture of each: python labs/raft/sheet.py out.jpg names,...   (after the dump of look.py)"""
import sys, json
sys.path.insert(0, 'labs/hollow')
import view
from view import Scene, paste
import numpy as np
view.AA = 2
D = json.load(open('build/raft.json'))
pics = []
for n in sys.argv[2].split(','):
    n = 'jelly/raft_' + n
    s = Scene(D); s.put(n)
    p = np.concatenate([x[0].reshape(-1, 3) for x in s.parts + s.late]); lo, hi = p.min(0), p.max(0)
    mid, size = (lo + hi) / 2, np.linalg.norm(hi - lo)
    eye = mid + np.array([0.42, 0.34, 1.0]) * size * 1.3
    pics.append(s.shot(eye, mid, 40, [((mid + np.array([-1, 1.4, 1.2]) * size), (1.5, 1.4, 1.25), size * 5)], (0.62, 0.62, 0.72), 380, 340, (0.62, 0.85, 0.9)))
    print(n, sum(len(q['p']) // 9 for q in D[n]))
paste(pics, 4, sys.argv[1])
