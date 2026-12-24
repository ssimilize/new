"""Three against three by self-play: python teams.py <seed> <games> [small|great] [out.npz]
Both sides look one beat ahead (a solved matrix game) and judge what comes out with a value function that was learned
from their own earlier games. Then the results of random teams are taken apart: what does each member, each pair add?"""
import os, sys, time
from ring_rules import *
import numpy as np
from numba import njit

F = 8 + 24 + 9 + 1 + 24  # what the judge looks at


def pre():
    """value (expected star) of the plain clash when both may only take bodies from these sets"""
    G = np.zeros((16, 16))
    X = np.zeros(4); Y = np.zeros(4)
    for a in range(1, 16):
        for b in range(1, 16):
            i = [k for k in range(4) if a >> k & 1]; j = [k for k in range(4) if b >> k & 1]
            G[a, b] = matrix_game(W[np.ix_(i, j)].astype(float), len(i), len(j), 400, X, Y)
    return G


@njit(cache=True)
def features(s, pw, tr, cfg, G, f):
    f[:] = 0
    out = np.zeros(4, np.int64)
    sets = np.zeros(2, np.int64)
    for q in range(2):
        o = q * S
        g = 1.0 if q == 0 else -1.0
        act = s[o + ACT]
        if act >= 0:
            n = bodies(s, o, act, tr[q, act], cfg, out)
        else:
            n = bodies(s, o, 0, 0, cfg, out)
        for i in range(n):
            sets[q] |= 1 << out[i]
        if act >= 0 and s[o + STUCK] != 1 and left(s, o) > 1 and cfg[PLAIN_SWAP] != 1 and s[o + HOPS] < cfg[MAXHOP]:
            sets[q] |= 1
        trap = s[S - o + TRAP]
        if trap:
            z = sets[q]
            for b in range(4):
                if W[trap - 1, b] > 0:
                    z &= ~(1 << b)
            if z:
                sets[q] = z
        for m in range(s[o + N_]):
            st = s[o + STAR + m]
            if st >= 3:
                if m == act:
                    f[4] += g
                continue
            f[1] += g
            k = 2 if m == act else 5
            if st == 1:
                f[k] += g
            elif st == 2:
                f[k + 1] += g
            p = pw[q, m]
            if p and not s[o + PU + m]:
                if s[o + CH + m] >= need(tr[q, m], cfg):
                    f[8 + p - 1] += g
                else:
                    f[20 + p - 1] += g
            tt = tr[q, m]
            if tt and (not s[o + TU + m] or tt == CLAY or (tt == FOIL and cfg[12 + FOIL] == 1)):
                f[32 + tt - 1] += g
        if s[o + SEE]:
            f[41] += g
    f[0] = G[sets[0], sets[1]]
    for q in range(2):  # a ready power is worth more when the next beat looks good: in the ring, or able to hop in
        o = q * S
        for m in range(s[o + N_]):
            p = pw[q, m]
            if p and s[o + STAR + m] < 3 and not s[o + PU + m] and s[o + CH + m] >= need(tr[q, m], cfg):
                here = m == s[o + ACT]
                if here or s[o + ACT] < 0 or (s[o + STUCK] != 1 and s[o + HOPS] < cfg[MAXHOP]):
                    f[(42 if here else 54) + p - 1] += f[0]


@njit(cache=True)
def judge(s, pw, tr, cfg, G, w, f):
    e = over(s)
    if e >= 0:
        return e
    features(s, pw, tr, cfg, G, f)
    z = 0.0
    for i in range(F):
        z += w[i] * f[i]
    return 1 / (1 + np.exp(-z))


@njit(cache=True)
def games(PW, TR, big, cfg, G, w, tap, eps, seed, it, rec, stats, use, pused, wt):
    """plays len(PW) games; returns results. rec: features and results for learning; wt: second judge for side 1"""
    np.random.seed(seed)
    n = len(PW)
    res = np.zeros(n)
    A = np.zeros((900, 6), np.int64); B = np.zeros((900, 6), np.int64)
    t = np.zeros(SIZE, np.int64); p = np.zeros(4); f = np.zeros(F)
    k = 0
    for g in range(n):
        pw, tr = PW[g], TR[g]
        s = np.zeros(SIZE, np.int64)
        for o in (0, S):
            s[o + N_] = 3; s[o + ACT] = -1; s[o + LAST] = 4; s[o + LIM] = big; s[o + MASK] = 15
        k0 = k
        beats = 0
        while over(s) < 0:
            na = actions(s, 0, pw[0], tr[0], cfg, A); nb = actions(s, S, pw[1], tr[1], cfg, B)
            M = np.zeros((na, nb))
            for i in range(na):
                for j in range(nb):
                    taps(step(s, A[i], B[j], pw, tr, cfg, 0, t), tap, cfg, p)
                    for c in range(4):
                        if p[c] > 0:
                            if c:
                                step(s, A[i], B[j], pw, tr, cfg, c, t)
                            M[i, j] += p[c] * judge(t, pw, tr, cfg, G, w, f)
            X = np.zeros(na); Y = np.zeros(nb)
            matrix_game(M, na, nb, it, X, Y)
            i = min(na - 1, np.searchsorted(np.cumsum(X), np.random.random()))
            j = min(nb - 1, np.searchsorted(np.cumsum(Y), np.random.random()))
            if np.random.random() < eps:
                i = np.random.randint(na)
            if np.random.random() < eps:
                j = np.random.randint(nb)
            if k < len(rec):
                features(s, pw, tr, cfg, G, f)
                rec[k, :F] = f
                k += 1
            c = step(s, A[i], B[j], pw, tr, cfg, 0, t)
            swap = s[ACT] >= 0 and A[i, 0] != s[ACT]
            stats[0] += 1; stats[1] += c > 0; stats[2] += swap; stats[3] += A[i, 5]
            use[A[i, 1]] += 1
            if A[i, 5]:
                pused[pw[0, A[i, 0]]] += 1
            taps(c, tap, cfg, p)
            z = np.random.random(); c = 0
            while c < 3 and z > p[c]:
                z -= p[c]; c += 1
            if c:
                step(s, A[i], B[j], pw, tr, cfg, c, t)
            s[:] = t
            beats += 1
        res[g] = over(s)
        rec[k0:k, F] = res[g]
        stats[4] = max(stats[4], beats)
        stats[5] += beats * beats
    return res, k


def fit(X, y, l2=2.0, it=12, w=None):
    """logistic regression (Newton)"""
    w = np.zeros(X.shape[1]) if w is None else w.copy()
    for _ in range(it):
        H = l2 * np.eye(len(w)); g = -l2 * w
        for i in range(0, len(X), 5000):  # in small bites, the PC is shared
            x = X[i:i + 5000].astype(float)
            q = 1 / (1 + np.exp(-x @ w))
            H += (x * (q * (1 - q))[:, None]).T @ x; g += x.T @ (y[i:i + 5000] - q)
        w += np.linalg.solve(H, g)
    return w, np.linalg.inv(H)


def teams(n, rng, plain=0.0, powers=range(1, 13), traits=range(1, 10)):
    """random teams, three different powers; with chance `plain` a member has no power (or no trait)"""
    P = np.array(list(powers)); 
    PW = np.stack([P[np.argsort(rng.random((n, len(P))), 1)[:, :3]] for _ in range(2)], 1)
    TR = rng.choice(list(traits), (n, 2, 3))
    PW[rng.random(PW.shape) < plain] = 0; TR[rng.random(TR.shape) < plain] = 0
    return PW.astype(np.int64), TR.astype(np.int64)


def learn(big, cfg, seed=0, rounds=5, n=3500, tap=0.5):
    G = pre(); rng = np.random.default_rng(seed)
    w = np.zeros(F); w[[0, 1, 2, 3, 5, 6]] = [0.4, 1.2, -0.4, -0.8, -0.4, -0.8]; w[8:20] = .25; w[20:32] = .15; w[32:41] = .1
    for r in range(rounds):
        PW, TR = teams(n, rng, 0.1)
        rec = np.zeros((n * 18, F + 1), np.float32)
        _, k = games(PW, TR, big, cfg, G, w, tap, 0.08, seed * 100 + r, 60, rec, np.zeros(6), np.zeros(4), np.zeros(13), w)
        w, _ = fit(rec[:k, :F], rec[:k, F], 5.0, 8)
    return G, w


def design(PW, TR, pairs=True):
    """members (12 + 9), pairs of powers in a team, power + trait in a team, trait + trait: side 0 minus side 1"""
    n = len(PW)
    a = np.zeros((n, 2, 13), np.float32); b = np.zeros((n, 2, 10), np.float32)
    for m in range(3):
        for q in range(2):
            a[np.arange(n), q, PW[:, q, m]] += 1; b[np.arange(n), q, TR[:, q, m]] += 1
    a = a[:, :, 1:]; b = b[:, :, 1:]
    X = [a[:, 0] - a[:, 1], b[:, 0] - b[:, 1]]
    names = [(POWERS[i + 1],) for i in range(12)] + [(TRAITS[i + 1],) for i in range(9)]
    if pairs:
        i, j = np.triu_indices(12, 1)
        X.append(a[:, 0][:, i] * a[:, 0][:, j] - a[:, 1][:, i] * a[:, 1][:, j]); names += [(POWERS[x + 1], POWERS[y + 1]) for x, y in zip(i, j)]
        X.append((a[:, 0, :, None] * b[:, 0, None, :] - a[:, 1, :, None] * b[:, 1, None, :]).reshape(n, -1))
        names += [(POWERS[x + 1], TRAITS[y + 1]) for x in range(12) for y in range(9)]
        i, j = np.triu_indices(9, 1)
        X.append(b[:, 0][:, i] * b[:, 0][:, j] - b[:, 1][:, i] * b[:, 1][:, j]); names += [(TRAITS[x + 1], TRAITS[y + 1]) for x, y in zip(i, j)]
    return np.concatenate(X, 1), names


def members(PW, TR, y):
    """what a power, a trait adds to its team (points of win chance), against the same member without"""
    X, names = design(PW, TR, False)
    w, C = fit(X, y, 0.01)
    e = 25 * np.sqrt(np.diag(C)); v = 25 * w
    print("powers: " + ", ".join(f"{names[i][0]} {v[i]:+.1f}" for i in np.argsort(-v[:12])) + f"  (error {e[:12].mean():.1f})")
    print("traits: " + ", ".join(f"{names[12+i][0]} {v[12+i]:+.1f}" for i in np.argsort(-v[12:])) + f"  (error {e[12:].mean():.1f})", flush=True)


def run(big, cfg, seed, n, out=None):
    t0 = time.time()
    P, Q, Y = [], [], []
    st, us, pu = np.zeros(6), np.zeros(4), np.zeros(13)
    for part in range(3):  # three judges, learned apart from each other
        G, w = learn(big, cfg, seed * 10 + part)
        PW, TR = teams(n // 3, np.random.default_rng(1000 + seed * 10 + part), 0.15)
        y, _ = games(PW, TR, big, cfg, G, w, 0.5, 0.0, seed * 10 + part, 80, np.zeros((1, F + 1), np.float32), st, us, pu, w)
        P.append(PW); Q.append(TR); Y.append(y)
    PW, TR, y = np.concatenate(P), np.concatenate(Q), np.concatenate(Y); n = len(y)
    print(f"big {big} {' '.join(sys.argv[4:])} {os.environ.get('RING', '')}: {n} games, {time.time()-t0:.0f} s, beats {st[0]/n:.1f} (longest {st[4]:.0f}), ties {st[1]/st[0]:.0%}, "
          f"swaps a side {st[2]/n:.2f}, powers used a side {st[3]/n:.2f}, bodies " + " ".join(f"{u:.0%}" for u in us / us.sum()))
    print("used per monster that has it: " + " ".join(f"{POWERS[i]} {pu[i]/(PW[:, 0] == i).sum():.0%}" for i in range(1, 13)))
    print("judge: next beat {:.2f} monster {:.2f} stars {:.2f} {:.2f} last beat {:.2f} bench stars {:.2f} {:.2f}".format(*w[:7]))
    members(PW, TR, y)
    if out:
        np.savez(out, PW=PW, TR=TR, y=y)


if __name__ == "__main__":
    seed, n = int(sys.argv[1]), int(sys.argv[2])
    cfg = CFG0.copy()
    out = None
    for a in sys.argv[4:] + os.environ.get("RING", "").split():  # other variants than CFG0, for example RING="fluff=5 echo=3"
        if a.endswith(".npz"):
            out = a
        else:
            k, v = a.split("="); cfg[{"need": 0, "swap": 30, "free": 31, "hops": 29}.get(k, POWERS.index(k) if k in POWERS else 12 + TRAITS.index(k) if k in TRAITS else 0)] = int(v)
    for cup in sys.argv[3].split("+"):
        big = 2 if cup == "small" else 3
        run(big, cfg, seed, n, out and out.replace(".npz", f"_{cup}{seed}.npz"))
