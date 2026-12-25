"""Uncle Bob on the processor, in seconds: python labs/raft/look.py out.jpg   (after: lune run labs/hollow/dump Raft jelly/ build/raft.json)"""
import sys, json
sys.path.insert(0, 'labs/hollow')
import view
from view import Scene, turn, paste
import numpy as np
view.AA = 2
D = json.load(open('build/raft.json'))
def bob(s, eyes=None, hat=0.0, leaf=1.0):
    for n in ('body', 'arms', 'head'): s.put('jelly/raft_' + n)
    s.put('jelly/raft_eyes' + ('' if eyes else '_shut'), (0, 13, -49), turn(0, -49))
    s.put('jelly/raft_hat', (0, 30.8 + hat, -51.2 - hat), turn(0, 20 - hat * 5))
    s.put('jelly/raft_pole', (0, 18, 10)); s.put('jelly/raft_flag', (0.3, 29.2, 10), turn(-30))
    s.put('jelly/raft_leaf', (0, 3, 55), None, leaf)
def water(s):
    p = np.array([[-900, 0, -900], [900, 0, 900], [-900, 0, 900], [-900, 0, -900], [900, 0, -900], [900, 0, 900]], float).reshape(-1, 3, 3)
    n = np.zeros_like(p); n[..., 1] = 1; c = np.zeros_like(p); c[...] = (0.16, 0.72, 0.68)
    s.late.append((p, n, c ** 1.6, np.zeros(2), np.zeros(2, bool), np.full(2, 0.25)))
if __name__ == '__main__':
    for n, ps in D.items():
        if n[0] != '.': print(n, sum(len(p['p']) // 9 for p in ps))
    sun = [((-500, 900, 500), (1.6, 1.5, 1.3), 3000)]
    amb = (0.62, 0.64, 0.74)
    pics = []
    views = [((95, 62, 95), (0, 8, 0), 48, None, 0), ((0, 34, 36), (0, 22, -45), 62, None, 0), ((-120, 30, -10), (0, 8, -5), 46, None, 0), ((30, 40, -8), (0, 24, -46), 60, 1, 5)]
    for eye, to, fov, eyes, hat in views:
        s = Scene(D); bob(s, eyes, hat, 2.2 if eye[0] < 0 else 1.2); water(s)
        pics.append(s.shot(eye, to, fov, sun, amb, 760, 470, (0.62, 0.85, 0.95)))
    paste(pics, 2, sys.argv[1])
