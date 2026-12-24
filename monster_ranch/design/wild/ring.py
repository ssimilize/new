"""Solve the size fight ("ring") as a zero-sum stochastic game.

State: (a, b) = lights ("Big") of both sides, optionally the last sizes (must change).
Sizes k, h, H, M cost 0, 1, 3, 8. One monster in front on each side.
Vectorised regret matching over all states at once, value iteration outside.
"""
import sys
import numpy as np

COST = np.array([0, 1, 3, 8])
NAMES = ["kitten", "horse", "house", "hill"]


def rules(kind, spill, tie):
    """D[i][j] = lights that move from the column player to the row player when row shows i, column shows j."""
    D = np.zeros((4, 4))
    for i in range(4):
        for j in range(4):
            if i == j:
                continue
            if kind == "bigger":  # bigger wins, but the kitten tickles house and hill
                win = (i > j) if min(i, j) > 0 else ((i == 0 and j >= 2) or (i == 1 and j == 0))
            elif kind == "circle":  # next bigger wins, kitten beats hill, two apart miss
                d = (i - j) % 4
                win = d == 1
                if d == 2:
                    continue
            if win:
                D[i, j] = spill[j]
            else:
                D[i, j] = -spill[i]
    return D


def solve(total, D, change, cap=99, it=1500, sweeps=60, recollect=0.0, tie=0.0, wild_extra=0):
    """V[a, last_a, last_b]: probability that row wins, total = a + b fixed. recollect: share of a spill the loser grabs back."""
    n = total + 1
    lasts = range(5) if change else [4]
    V = np.zeros((n, 5, 5))
    for a in range(n):
        V[a] = a / total
    pol = {}
    # list of states
    st = [(a, la, lb) for a in range(1, total) for la in lasts for lb in lasts]
    st = np.array(st)
    a = st[:, 0]
    b = total - a
    m1 = np.zeros((len(st), 4), bool)
    m2 = np.zeros((len(st), 4), bool)
    for s in range(4):
        m1[:, s] = (COST[s] <= np.minimum(a, cap)) & (st[:, 1] != s)
        m2[:, s] = (COST[s] <= np.minimum(b, cap)) & (st[:, 2] != s)
    # with one light and 'must change' somebody may only have the kitten left: always allowed to repeat then
    for m, l in ((m1, st[:, 1]), (m2, st[:, 2])):
        dead = ~m.any(axis=1)
        m[dead, 0] = True
    x = m1 / m1.sum(1, keepdims=True)
    y = m2 / m2.sum(1, keepdims=True)
    R1 = np.zeros_like(x)
    R2 = np.zeros_like(y)
    for sw in range(sweeps):
        # payoff tensor
        Q = np.zeros((len(st), 4, 4))
        for i in range(4):
            for j in range(4):
                d = D[i, j]
                li = i if change else 4
                lj = j if change else 4
                if i == j:
                    if tie > 0:
                        up = np.clip(a + tie, 0, total)
                        dn = np.clip(a - tie, 0, total)
                        q = 0.5 * val(V, up, li, lj, total) + 0.5 * val(V, dn, li, lj, total)
                    else:
                        q = val(V, a, li, lj, total)
                else:
                    if recollect > 0 and abs(d) >= 1:
                        dd = d - np.sign(d) * 1
                        q = (1 - recollect) * val(V, np.clip(a + d, 0, total), li, lj, total) + recollect * val(V, np.clip(a + dd, 0, total), li, lj, total)
                    else:
                        q = val(V, np.clip(a + d, 0, total), li, lj, total)
                Q[:, i, j] = q
        R1[:] = 0
        R2[:] = 0
        X = np.zeros_like(x)
        Y = np.zeros_like(y)
        steps = it if sw == sweeps - 1 else 250
        for t in range(steps):
            p1 = np.where(m1, np.maximum(R1, 0), 0)
            s1 = p1.sum(1, keepdims=True)
            p1 = np.where(s1 > 0, p1 / np.maximum(s1, 1e-12), m1 / m1.sum(1, keepdims=True))
            p2 = np.where(m2, np.maximum(R2, 0), 0)
            s2 = p2.sum(1, keepdims=True)
            p2 = np.where(s2 > 0, p2 / np.maximum(s2, 1e-12), m2 / m2.sum(1, keepdims=True))
            u1 = np.einsum("sij,sj->si", Q, p2)
            u2 = -np.einsum("sij,si->sj", Q, p1)
            v = (u1 * p1).sum(1, keepdims=True)
            R1 = np.maximum(R1 + np.where(m1, u1 - v, 0), 0)
            R2 = np.maximum(R2 + np.where(m2, u2 + v, 0), 0)
            w = t + 1
            X += w * p1
            Y += w * p2
        x = X / X.sum(1, keepdims=True)
        y = Y / Y.sum(1, keepdims=True)
        v = np.einsum("si,sij,sj->s", x, Q, y)
        newV = V.copy()
        if change:
            newV[st[:, 0], st[:, 1], st[:, 2]] = v
        else:
            newV[st[:, 0], :, :] = v[:, None, None]
        newV[0] = 0
        newV[total] = 1
        diff = np.abs(newV - V).max()
        V = newV
        if diff < 1e-5 and sw > 5:
            break
    P = {}
    for k, s in enumerate(st):
        P[tuple(s)] = (x[k], y[k])
    return V, P


def val(V, a, la, lb, total):
    return V[a.astype(int), la, lb]


def play(P, D, total, start, change, rng, s1="best", s2="best", recollect=0.0, tie=0.0, cap=99, maxb=60, tell=None, log=None):
    a = start
    la = lb = 4
    beats = 0
    minv = a
    while 0 < a < total and beats < maxb:
        x, y = P[(a, la if change else 4, lb if change else 4)]
        i = pick(s1, x, a, la, lb, change, rng, cap)
        j = pick(s2, y, total - a, lb, la, change, rng, cap)
        if tell is not None and rng.random() < tell:  # side 1 reads the shadow
            opts = [s for s in range(4) if COST[s] <= min(a, cap) and not (change and s == la)]
            if opts:
                i = max(opts, key=lambda s: D[s, j])
        if log is not None:
            log[0][i] += 1
            log[1][j] += 1
        if i == j:
            d = tie * (1 if rng.random() < 0.5 else -1)
        else:
            d = D[i, j]
            if recollect and abs(d) >= 1 and rng.random() < recollect:
                d -= np.sign(d)
        a = int(np.clip(a + d, 0, total))
        minv = min(minv, a)
        la, lb = i, j
        beats += 1
    return a, beats, minv


def pick(kind, p, lights, last, other, change, rng, cap):
    opts = [s for s in range(4) if COST[s] <= min(lights, cap) and not (change and s == last)]
    if not opts:
        return 0
    if kind == "best":
        return rng.choice(4, p=p / p.sum())
    if kind == "random":
        return opts[rng.integers(len(opts))]
    if kind == "biggest":
        return max(opts)
    if kind == "smallest":
        return min(opts)
    if kind == "react":  # answers the size it sees now
        order = {0: [1, 0], 1: [2, 3, 1, 0], 2: [3, 0, 2, 1], 3: [0, 3, 2, 1], 4: opts}
        for s in order[other]:
            if s in opts:
                return s
        return opts[0]


def report(name, total, start, D, change, recollect, tie, cap=99, n=3000):
    V, P = solve(total, D, change, cap=cap, recollect=recollect, tie=tie)
    rng = np.random.default_rng(7)
    log = [np.zeros(4), np.zeros(4)]
    res = [play(P, D, total, start, change, rng, recollect=recollect, tie=tie, cap=cap, log=log) for _ in range(n)]
    beats = np.array([r[1] for r in res])
    use = (log[0] + log[1]) / (log[0] + log[1]).sum()
    unfinished = np.mean([0 < r[0] < total for r in res])
    third = max(1, total // 3)
    v3 = V[third, 4, 4] if not change else V[third, 4, 4]
    out = f"{name:44s} beats med {np.median(beats):4.0f} 90% {np.percentile(beats,90):4.0f} open {unfinished:4.0%} | use k {use[0]:.0%} h {use[1]:.0%} H {use[2]:.0%} M {use[3]:.0%} | behind 1:2 wins {v3:.0%}"
    for s in ("random", "biggest", "smallest", "react"):
        r = [play(P, D, total, start, change, rng, s1="best", s2=s, recollect=recollect, tie=tie, cap=cap)[0] for _ in range(1200)]
        w = np.mean([x >= total for x in r])
        l = np.mean([x <= 0 for x in r])
        out += f" | vs {s} {w:.0%}/{l:.0%}"
    print(out, flush=True)
    return V, P


if __name__ == "__main__":
    spills = {"1123": [1, 1, 2, 3], "1122": [1, 1, 2, 2], "1112": [1, 1, 1, 2], "1224": [1, 2, 2, 4], "1111": [1, 1, 1, 1]}
    which = sys.argv[1:] or ["bigger", "circle"]
    for kind in which:
        for sp in ("1123", "1122", "1112"):
            D = rules(kind, spills[sp], 0)
            for change in (False, True):
                for total in (8, 12, 16):
                    report(f"{kind} spill {sp} change={int(change)} total {total}", total, total // 2, D, change, 0.0, 0)
