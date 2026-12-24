"""The best mixed answer of the plain ring for every pair of last bodies, as a table a champion can read: python answers.py
Writes answers.json: [cup][my last body][its last body] = chances of kitten, horse, house, hill ("-": may take any body)."""
from duel import *
import json, os

if __name__ == "__main__":
    out = {}
    for cup, big in (("small", 2), ("great", 3)):
        memo = Dict.empty(types.int64, types.float64)
        z = np.zeros((2, 1), np.int64)
        out[cup] = {}
        for la in range(5):
            out[cup][BODY[la] if la < 4 else "-"] = row_ = {}
            for lb in range(5):
                if (la < 4 and la > big) or (lb < 4 and lb > big):
                    continue
                s = start(1, 1, big, big); s[LAST] = la; s[S + LAST] = lb
                A = np.zeros((600, 6), np.int64); B = A.copy(); t = np.zeros(SIZE, np.int64); p = np.zeros(4)
                na = actions(s, 0, z[0], z[0], CFG0, A); nb = actions(s, S, z[1], z[1], CFG0, B)
                M = np.zeros((na, nb))
                for i in range(na):
                    for j in range(nb):
                        taps(step(s, A[i], B[j], z, z, CFG0, 0, t), .5, CFG0, p)
                        for c in range(4):
                            if p[c] > 0:
                                step(s, A[i], B[j], z, z, CFG0, c, t)
                                M[i, j] += p[c] * value(t.copy(), z, z, CFG0, .5, -1.0, 250, memo)
                X = np.zeros(na); Y = np.zeros(nb)
                matrix_game(M, na, nb, 2000, X, Y)
                q = [0.0] * 4
                for i in range(na):
                    q[A[i, 1]] = round(float(X[i]), 2)
                row_[BODY[lb] if lb < 4 else "-"] = q
    here = os.path.dirname(os.path.abspath(__file__))
    json.dump(out, open(os.path.join(here, "answers.json"), "w"), indent=1)
    for cup in out:
        for a in out[cup]:
            print(cup, f"{a:7s}", "  ".join(f"{b}: " + "/".join(f"{100*x:.0f}" for x in q) for b, q in out[cup][a].items()))
