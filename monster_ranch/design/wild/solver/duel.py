"""One monster against one, solved exactly: python duel.py [table|matrix|free|variants]  (see README)"""
import sys, time
import numpy as np
from numba import njit, types
from numba.typed import Dict
import ring_rules as R
from ring_rules import *

MAXA = 600


@njit(cache=True)
def imm(s, a, b, pw, tr, cfg, t):
    """stars this beat brings, seen from side 0"""
    v = 0.0
    p = np.zeros(4)
    for c in range(4):
        if c == 0:
            taps(step(s, a, b, pw, tr, cfg, c, t), 0.5, cfg, p)
        elif p[c] == 0:
            continue
        else:
            step(s, a, b, pw, tr, cfg, c, t)
        v += p[c] * ((t[S + STAR] - s[S + STAR]) - (t[STAR] - s[STAR]))
    return v


@njit(cache=True)
def plans(s, o, pw, tr, cfg, A, n, use_it):
    """what a simple human thinks of: the power as soon as it is ready, any body"""
    has = False
    for i in range(n):
        has = has or A[i, 5] == 1
    if pw[0 if o == 0 else 1, 0] == COMET and s[o + STAR] <= s[S - o + STAR]:
        use_it = False  # a comet is thrown by who is behind
    if not use_it:
        has = False
    keep = np.zeros(MAXA, np.int64)
    k = 0
    top = -1
    for i in range(n):
        if A[i, 5] == (1 if has else 0):
            top = max(top, A[i, 1])
    for i in range(n):
        if A[i, 5] != (1 if has else 0):
            continue
        if has and pw[0 if o == 0 else 1, 0] == SLAM and A[i, 1] != top:
            continue
        keep[k] = i
        k += 1
    return keep[:k]


@njit(cache=True)
def value(s, pw, tr, cfg, tap, mode, it, memo):
    """win chance of side 0. mode < 0: both play perfectly. 0 <= mode <= 1: two simple humans; in this share of the
    beats one of them (either, equally often) manages to read the other's new body, else both just press."""
    e = over(s)
    if e >= 0:
        return e
    key = pack(s)
    if key in memo:
        return memo[key]
    A = np.zeros((600, 6), np.int64); B = np.zeros((600, 6), np.int64)
    na = actions(s, 0, pw[0], tr[0], cfg, A)
    nb = actions(s, S, pw[1], tr[1], cfg, B)
    M = np.zeros((na, nb))
    p = np.zeros(4)
    t = np.zeros(SIZE, np.int64)
    for i in range(na):
        for j in range(nb):
            taps(step(s, A[i], B[j], pw, tr, cfg, 0, t), tap, cfg, p)
            v = 0.0
            for c in range(4):
                if p[c] > 0:
                    step(s, A[i], B[j], pw, tr, cfg, c, t)
                    v += p[c] * value(t.copy(), pw, tr, cfg, tap, mode, it, memo)
            M[i, j] = v
    if mode < 0:
        X = np.zeros(na); Y = np.zeros(nb)
        r = matrix_game(M, na, nb, it, X, Y)
    else:
        pa = plans(s, 0, pw, tr, cfg, A, na, True); pb = plans(s, S, pw, tr, cfg, B, nb, True)
        I = np.zeros((na, nb))
        for i in pa:
            for j in pb:
                I[i, j] = imm(s, A[i], B[j], pw, tr, cfg, t)
        # without a look: float and cloud still choose the best map against anything
        la = pa; lb = pb
        if (A[pa[0], 5] and (pw[0, 0] == FLOAT or pw[0, 0] == CLOUD)) or s[SEE]:
            q = np.array([I[i][pb].sum() for i in pa]); la = pa[q >= q.max() - 1e-9]
        if (B[pb[0], 5] and (pw[1, 0] == FLOAT or pw[1, 0] == CLOUD)) or s[S + SEE]:
            q = np.array([-I[:, j][pa].sum() for j in pb]); lb = pb[q >= q.max() - 1e-9]
        r0 = 0.0
        for i in la:
            for j in lb:
                r0 += M[i, j] / (len(la) * len(lb))
        r1 = 0.0
        for j in lb:
            q = I[:, j][pa]; best = pa[q >= q.max() - 1e-9]
            r1 += M[:, j][best].mean() / len(lb)
        r2 = 0.0
        for i in la:
            q = -I[i][pb]; best = pb[q >= q.max() - 1e-9]
            r2 += M[i][best].mean() / len(la)
        # a body that cannot change is seen by nearly everybody
        ob = B[:nb, 1:5].min() == B[:nb, 1:5].max(); oa = A[:na, 1:5].min() == A[:na, 1:5].max()
        if ob and not oa:
            c = 0.5 + 0.5 * mode
            r = c * r1 + (1 - c) * r0
        elif oa and not ob:
            c = 0.5 + 0.5 * mode
            r = c * r2 + (1 - c) * r0
        else:
            r = (1 - mode) * r0 + mode * 0.5 * (r1 + r2)
    memo[key] = r
    return r


@njit(cache=True)
def play(s0, pw, tr, cfg, tap, it, memo, games, seed, out, use):
    """plays the perfect answers against each other and counts. out: beats, ties, beats with a real choice, chance that
    the likeliest body is taken (1 = everybody knows it), power used, win; use: bodies"""
    np.random.seed(seed)
    A = np.zeros((600, 6), np.int64); B = np.zeros((600, 6), np.int64)
    t = np.zeros(SIZE, np.int64); p = np.zeros(4)
    for _ in range(games):
        s = s0.copy()
        while over(s) < 0:
            na = actions(s, 0, pw[0], tr[0], cfg, A); nb = actions(s, S, pw[1], tr[1], cfg, B)
            M = np.zeros((na, nb))
            for i in range(na):
                for j in range(nb):
                    taps(step(s, A[i], B[j], pw, tr, cfg, 0, t), tap, cfg, p)
                    for c in range(4):
                        if p[c] > 0:
                            step(s, A[i], B[j], pw, tr, cfg, c, t)
                            M[i, j] += p[c] * value(t.copy(), pw, tr, cfg, tap, -1.0, it, memo)
            X = np.zeros(na); Y = np.zeros(nb)
            matrix_game(M, na, nb, it, X, Y)
            i = min(na - 1, np.searchsorted(np.cumsum(X), np.random.random()))
            j = min(nb - 1, np.searchsorted(np.cumsum(Y), np.random.random()))
            q = np.zeros(4)
            for k in range(na):
                q[A[k, 1]] += X[k]
            c = step(s, A[i], B[j], pw, tr, cfg, 0, t)
            out[0] += 1; out[1] += c > 0; out[2] += q.max() < 0.9; out[3] += q.max(); out[4] += A[i, 5]
            use[A[i, 1]] += 1
            taps(c, tap, cfg, p)
            z = np.random.random(); c = 0
            while c < 3 and z > p[c]:
                z -= p[c]; c += 1
            step(s, A[i], B[j], pw, tr, cfg, c, t)
            s[:] = t
        out[5] += over(s)
    out /= games


def duel(p1=0, t1=0, p2=0, t2=0, big1=3, big2=3, mode=-1.0, cfg=None, tap=0.5, it=250, st=None):
    cfg = CFG0 if cfg is None else cfg
    memo = Dict.empty(types.int64, types.float64)
    s = start(1, 1, big1, big2) if st is None else st
    return value(s, np.array([[p1], [p2]]), np.array([[t1], [t2]]), cfg, tap, float(mode), it, memo)


def variant(**k):
    c = CFG0.copy()
    for n, v in k.items():
        i = {"need": 0, "free": 31}.get(n)
        if i is None:
            i = POWERS.index(n) if n in POWERS else 12 + TRAITS.index(n)
        c[i] = v
    return c


# big in the ring: Big 3 = up to a house (body 2), Big 8 = up to a hill (body 3)
COLS = [("3v3", 2, -1), ("8v8", 3, -1), ("70% 3", 2, .7), ("70% 8", 3, .7), ("40% 3", 2, .4), ("40% 8", 3, .4)]


def row(p, t, cfg):
    return " ".join(f"{100*duel(p, t, 0, 0, b, b, m, cfg):6.1f}" for _, b, m in COLS)


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "table"
    t0 = time.time()
    if what == "table":
        print(" " * 14 + " ".join(f"{c[0]:>6s}" for c in COLS))
        for p in range(13):
            print(f"{POWERS[p]:14s}" + row(p, 0, CFG0), flush=True)
        for t in range(1, 10):
            print(f"{TRAITS[t]:14s}" + row(0, t, CFG0), flush=True)
    if what == "variants":
        for n, vs in (("copy", (0, 3, 4)), ("cloud", (0, 1)), ("lasso", (0, 1))):
            for v in vs:
                a = (POWERS.index(n), 0) if n in POWERS else (0, TRAITS.index(n))
                print(f"{n+' '+str(v):14s}" + row(*a, variant(**{n: v})), flush=True)
    if what == "matrix":  # power against power
        for big in (2, 3):
            Z = np.array([[duel(p, 0, q, 0, big, big) for q in range(1, 13)] for p in range(1, 13)])
            print(f"big {big}, row against column, percent\n" + " " * 9 + " ".join(f"{q[:5]:>5s}" for q in POWERS[1:]) + "  mean")
            for i in range(12):
                print(f"{POWERS[i+1]:9s}" + " ".join(f"{100*z:5.0f}" for z in Z[i]) + f"  {100*Z[i].mean():.1f}", flush=True)
    if what == "mixed":  # a trait on monsters that both have a power: p + trait against q, against p against q
        for big in (2, 3):
            base = {(p, q): duel(p, 0, q, 0, big, big) for p in range(1, 13) for q in range(1, 13)}
            for t in range(1, 10):
                g = [100 * (duel(p, t, q, 0, big, big) - base[p, q]) for p in range(1, 13) for q in (1, 5, 7, 10, 12)]
                g = np.array(g).reshape(12, 5)
                b = np.argsort(-g.mean(1))
                print(f"big {big} {TRAITS[t]:6s} {50+g.mean():.1f}  best with " + ", ".join(f"{POWERS[k+1]} {g[k].mean():+.0f}" for k in b[:3])
                      + "  worst with " + ", ".join(f"{POWERS[k+1]} {g[k].mean():+.0f}" for k in b[-2:]), flush=True)
    if what == "free":
        for name, f in (("must change, tie frees", 0), ("free choice", 1), ("must change always", 2)):
            c = variant(free=f)
            for big in (2, 3):
                memo = Dict.empty(types.int64, types.float64)
                o = np.zeros(6); u = np.zeros(4)
                z = np.zeros((2, 1), np.int64)
                s = start(1, 1, big, big)
                v = value(s, z, z, c, 0.5, -1.0, 250, memo)
                play(s, z, z, c, 0.5, 250, memo, 3000, 1, o, u)
                print(f"{name:24s} big {big}: beats {o[0]:.1f}, ties {o[1]/o[0]:.0%}, a real choice in {o[2]/o[0]:.0%} of beats, "
                      f"likeliest body {o[3]/o[0]:.0%}, bodies " + " ".join(f"{x:.0%}" for x in u / u.sum())
                      + f" | tap 60:40 is worth {duel(big1=big, big2=big, tap=.6, cfg=c):.0%}", flush=True)
    print(f"{time.time()-t0:.0f} s")
