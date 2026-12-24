"""Size fight counted in hits (stars), no lights as health. Must change size every beat (or not).
Each side has a biggest size it can afford. Vectorised regret matching, value iteration over star counts."""
import sys, time
import numpy as np

N = ["k", "h", "H", "M"]


def wins(kind):
    W = np.zeros((4, 4))
    for i in range(4):
        for j in range(4):
            if i == j:
                continue
            if kind == "bigger":
                w = (i > j) if min(i, j) > 0 else ((i == 0 and j >= 2) or (i == 1 and j == 0))
                W[i, j] = 1 if w else -1
            elif kind == "circle":
                d = (i - j) % 4
                W[i, j] = {1: 1, 2: 0, 3: -1}[d]
            elif kind == "quick":  # bigger, but the hill is too slow for the horse
                w = (i > j) if min(i, j) > 0 else ((i == 0 and j >= 2) or (i == 1 and j == 0))
                W[i, j] = 1 if w else -1
                if {i, j} == {1, 3}:
                    W[i, j] = 0
    return W


def solve(kind, m1, m2, n1, n2, change=True, tie=0.0, it=400, sweeps=25):
    W = wins(kind)
    # V[i][j][la][lb] = prob side 1 wins with i stars on side 1 (hits taken), j on side 2
    V = np.full((n1 + 1, n2 + 1, 5, 5), 0.5)
    V[n1, :, :, :] = 0
    V[:, n2, :, :] = 1
    P = {}
    la, lb = np.meshgrid(range(5), range(5), indexing="ij")
    la, lb = la.ravel(), lb.ravel()
    A = np.zeros((25, 4), bool)
    B = np.zeros((25, 4), bool)
    for s in range(4):
        A[:, s] = (s <= m1) & ((la != s) | (not change))
        B[:, s] = (s <= m2) & ((lb != s) | (not change))
    A[~A.any(1), 0] = True
    B[~B.any(1), 0] = True
    for i in range(n1 - 1, -1, -1):
        for j in range(n2 - 1, -1, -1):
            v = np.full(25, 0.5)
            for sw in range(sweeps):
                Q = np.zeros((25, 4, 4))
                vm = v.reshape(5, 5)
                for x in range(4):
                    for y in range(4):
                        w = W[x, y]
                        li, lj = (x, y)
                        if w > 0:
                            q = V[i, j + 1, li, lj]
                        elif w < 0:
                            q = V[i + 1, j, li, lj]
                        else:
                            q = vm[li, lj]
                            if tie > 0 and x == y:
                                q = (1 - tie) * q + tie * 0.5 * (V[i, j + 1, li, lj] + V[i + 1, j, li, lj])
                        Q[:, x, y] = q
                R1 = np.zeros((25, 4)); R2 = np.zeros((25, 4)); X = np.zeros((25, 4)); Y = np.zeros((25, 4))
                for t in range(it):
                    p1 = np.where(A, np.maximum(R1, 0), 0); s1 = p1.sum(1, keepdims=True)
                    p1 = np.where(s1 > 0, p1 / np.maximum(s1, 1e-12), A / A.sum(1, keepdims=True))
                    p2 = np.where(B, np.maximum(R2, 0), 0); s2 = p2.sum(1, keepdims=True)
                    p2 = np.where(s2 > 0, p2 / np.maximum(s2, 1e-12), B / B.sum(1, keepdims=True))
                    u1 = np.einsum("sij,sj->si", Q, p2); u2 = -np.einsum("sij,si->sj", Q, p1)
                    g = (u1 * p1).sum(1, keepdims=True)
                    R1 = np.maximum(R1 + np.where(A, u1 - g, 0), 0); R2 = np.maximum(R2 + np.where(B, u2 + g, 0), 0)
                    X += (t + 1) * p1; Y += (t + 1) * p2
                X /= X.sum(1, keepdims=True); Y /= Y.sum(1, keepdims=True)
                nv = np.einsum("si,sij,sj->s", X, Q, Y)
                if np.abs(nv - v).max() < 1e-4:
                    v = nv
                    break
                v = nv
            V[i, j] = v.reshape(5, 5)
            for s in range(25):
                P[(i, j, la[s], lb[s])] = (X[s], Y[s])
    return V, P, W


RESP = {"bigger": {0: [1, 0], 1: [2, 3, 1], 2: [3, 0, 2], 3: [0, 3]}, "circle": {0: [1, 0, 2], 1: [2, 1, 3], 2: [3, 2, 0], 3: [0, 3, 1]},
        "quick": {0: [1, 0], 1: [2, 3, 1], 2: [3, 0, 2], 3: [0, 1, 3]}}


def sim(V, P, W, kind, m1, m2, n1, n2, change, s1, s2, rng, n=1500, tie=0.0, maxb=40):
    use1 = np.zeros(4); use2 = np.zeros(4); L = []; win = 0; lose = 0
    for _ in range(n):
        i = j = 0; la = lb = 4; b = 0
        while i < n1 and j < n2 and b < maxb:
            X, Y = P[(i, j, la, lb)]
            o1 = [s for s in range(4) if s <= m1 and (s != la or not change)] or [0]
            o2 = [s for s in range(4) if s <= m2 and (s != lb or not change)] or [0]
            y = choose(s2, Y, o2, lb, la, None, kind, W, rng)
            x = choose(s1, X, o1, la, lb, y, kind, W, rng)
            use1[x] += 1; use2[y] += 1
            w = W[x, y]
            if w > 0: j += 1
            elif w < 0: i += 1
            elif x == y and rng.random() < tie:
                if rng.random() < 0.5: j += 1
                else: i += 1
            la, lb = x, y; b += 1
        L.append(b); win += j >= n2; lose += i >= n1
    L = np.array(L)
    return win / n, lose / n, np.median(L), np.percentile(L, 90), use1 / use1.sum(), use2 / use2.sum()


def choose(kind, p, o, last, other, seen, rule, W, rng):
    if kind == "best": return rng.choice(4, p=p / p.sum())
    if kind == "random": return o[rng.integers(len(o))]
    if kind == "biggest": return max(o)
    if kind.startswith("read"):  # reads the shadow with the given chance, otherwise random
        c = float(kind[4:]) / 100
        if rng.random() < c and seen is not None:
            return max(o, key=lambda s: (W[s, seen], rng.random()))
        return o[rng.integers(len(o))]
    if kind == "react":
        if other == 4: return o[rng.integers(len(o))]
        return max(o, key=lambda s: (W[s, other], rng.random()))
    return o[0]


def line(kind, m1, m2, n1, n2, change, tie):
    t = time.time()
    V, P, W = solve(kind, m1, m2, n1, n2, change, tie)
    rng = np.random.default_rng(3)
    out = f"{kind:7s} chg{int(change)} {N[m1]}v{N[m2]} {n1}:{n2} value {V[0,0,4,4]:.0%}"
    r = sim(V, P, W, kind, m1, m2, n1, n2, change, "best", "best", rng, tie=tie)
    out += f" | beats {r[2]:.0f}/{r[3]:.0f} use1 " + " ".join(f"{u:.0%}" for u in r[4]) + " use2 " + " ".join(f"{u:.0%}" for u in r[5])
    for s1, s2 in (("best", "random"), ("best", "biggest"), ("random", "random"), ("react", "random"), ("read50", "random"), ("read90", "random"), ("read90", "best")):
        q = sim(V, P, W, kind, m1, m2, n1, n2, change, s1, s2, rng, n=600, tie=tie)
        out += f" | {s1}-{s2} {q[0]:.0%}/{q[1]:.0%} {q[2]:.0f}b"
    print(out, flush=True)


if __name__ == "__main__":
    for kind in (sys.argv[1:] or ["bigger", "circle", "quick"]):
        for change in (True, False):
            for m1, m2 in ((3, 3), (2, 2)):
                line(kind, m1, m2, 3, 3, change, 0.0)
