"""Random beats, played by the solver of design/wild/solver, for tests/solver.spec.luau: python systems/ring/tests/solver_rows.py [beats]

Writes tests/solver_rows.txt, one beat a line: powers and traits | state | what each side may do | answers | who wins a tie | state after.
Run it again when RING.md changes a rule; the spec says which beat the game plays differently.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, os.path.join(ROOT, "design/wild/solver"))
import numpy as np  # noqa: E402
import ring_rules as R  # noqa: E402

BEATS = int(sys.argv[1]) if len(sys.argv) > 1 else 3000
S, CFG = R.S, R.CFG0
rng = np.random.default_rng(24)
hexa = "0123456789abcdefghijklmnopqrstuvwxyz"


def write(v):
    return "".join(hexa[int(x) + 1] for x in v)  # one more, because "nobody in the ring" is -1


def may(A, k):
    """{(monster, power): set of bodies} as text: m u bodies"""
    out = {}
    for i in range(k):
        out.setdefault((int(A[i, 0]), min(1, int(A[i, 5]))), set()).update(int(b) for b in A[i, 1:5])
    return ",".join(f"{m}{u}{''.join(map(str, sorted(b)))}" for (m, u), b in sorted(out.items()))


def flat(a):
    return a[1] == a[2] == a[3] == a[4]


lines = []
A, B = np.zeros((900, 6), np.int64), np.zeros((900, 6), np.int64)
while len(lines) < BEATS:
    n = [int(rng.integers(1, 4)) for _ in range(2)]
    pw = rng.integers(0, 13, (2, 3))
    tr = rng.integers(0, 10, (2, 3))
    s = R.start(n[0], n[1], int(rng.integers(1, 4)), int(rng.integers(1, 4)))
    while R.over(s) < 0 and len(lines) < BEATS:
        na = R.actions(s, 0, pw[0], tr[0], CFG, A)
        nb = R.actions(s, S, pw[1], tr[1], CFG, B)
        pick = []
        for X, k in ((A, na), (B, nb)):
            use = [i for i in range(k) if X[i, 5]]
            pick.append(X[rng.choice(use) if use and rng.random() < 0.6 else rng.integers(k)].copy())
        a, b = pick
        # what each turns out to be, after it has seen what it saw (as step() does it)
        m0, m1 = a[0], b[0]
        foil1 = tr[1, m1] == R.FOIL and (s[S + R.TU + m1] == 0 or CFG[12 + R.FOIL] == 1)
        foil0 = tr[0, m0] == R.FOIL and (s[R.TU + m0] == 0 or CFG[12 + R.FOIL] == 1)
        x, y = a[1], b[1]
        if flat(b) and not flat(a) and not (foil1 and a[5] and pw[0, m0] == R.CLOUD):
            x = a[1 + y]
        elif flat(a) and not flat(b) and not (foil0 and b[5] and pw[1, m1] == R.CLOUD):
            y = b[1 + x]
        a[1:5], b[1:5] = x, y
        # Two lassos at the same size: the solver has one rope and pulls one of them in, the game pulls both. Not compared.
        if a[5] and b[5] and x == y and pw[0, m0] == pw[1, m1] == R.LASSO and not foil0 and not foil1:
            break
        t, p = np.zeros(R.SIZE, np.int64), np.zeros(4)
        used = R.step(s, a, b, pw, tr, CFG, 0, t)
        R.taps(used, 0.5, CFG, p)
        coin = int(rng.choice(4, p=p / p.sum()))
        R.step(s, a, b, pw, tr, CFG, coin, t)
        lines.append(
            " ".join(
                [
                    "".join(hexa[v] for v in pw.flatten()) + "".join(str(v) for v in tr.flatten()),
                    write(s),
                    may(A, na),
                    may(B, nb),
                    f"{m0}{x}{a[5]}{m1}{y}{b[5]}",
                    str(coin if used else "-"),
                    write(t),
                ]
            )
        )
        s = t
with open(os.path.join(HERE, "solver_rows.txt"), "w", newline="\n") as f:
    f.write("\n".join(lines) + "\n")
print(len(lines), "beats")
