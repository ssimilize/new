"""The heart on the ladder: python hearts.py [table|habits|powers|rules] [mode, 9 is the rule of RING.md]. Solved exactly, no dice.
Both players have the same hands (PLAYER of wild.py). The reader answers the body he sees (the one with the heart if it wins as well);
the planner knows the habit and plays for win x (1 + hearts), trust as in NUMBERS.md 15.4. At an old hill, which changes its habit with
every body, he plans in every second beat only and nobody hops; elsewhere in four beats of five. The wild one's own powers are left out.
mode: 0 fixed heart, 1 the last hit counts double, 2 after a heart it moves one body up (from the biggest to the kitten),
3 only clean hits, no ties, 4 after a heart it moves to the neighbour and back, 5 it moves up after every hit in it or not,
6 one heart at most from each of its bodies, 7 only the hit that pops a body counts, 8 as 7 but no ties,
9 as 7, but its last body (a kitten) has none: a heart flies with each Big, one for a horse, two for a house, three for a hill
"""
from wild import *
from math import erf

POW = ["none", "bolt", "updraft", "copy", "comet", "bubble", "float", "black hole", "slam", "lasso", "cloud", "bloom", "echo",
       "plush", "jelly", "clay"]


@njit(cache=True)
def dist(h, big, last, mine, aux, eff, pw, D):
    """chances of the wild one's next body; aux: direction of the stairs, beat of the song, or: hit just now. Returns the direction"""
    D[:] = 0
    if last < 0:
        D[big] = 1; return aux
    lo, hi = 0, big
    if eff > 0:
        if pw == 1:
            D[min(last, big)] = 1; return aux
        if pw == 9:
            D[0] = 1; return aux
        if pw == 2:
            hi = min(big, 1)
        if pw == 7:
            hi = min(big, last)
        if pw == 13:
            lo = min(last, big)
    y = -1
    if h == 0:
        d = 1 if aux else -1
        y = last + d
        if y > big or y < 0:
            aux = 1 - aux; y = last - d
    elif h == 1:
        y = big if last == 0 else 0
    elif h == 2:
        y = min(mine, big)
    elif h == 3:
        y = big if aux else last - 1
    elif h == 4:
        y = 0 if aux else last + 1
    elif h == 6:
        y = (big, 0, max(1, big - 1))[aux]
    elif h == 7:
        y = (1, min(2, big), 0, 0)[mine]
    elif h == 5:
        for d in (-1, 1):
            z = last + d
            if z < 0 or z > big:
                z = last - d
            if lo <= z <= hi and z != last:
                D[z] += .5
        if D.sum() > 0:
            D /= D.sum(); return aux
    if lo <= y <= hi and y != last:
        D[y] = 1; return aux
    n = 0
    for z in range(lo, hi + 1):
        n += z != last
    if n == 0:
        D[min(max(last, lo), hi)] = 1
    else:
        for z in range(lo, hi + 1):
            if z != last:
                D[z] = 1 / n
    return aux


# C: 0 habit, 1 stars a body, 2 my biggest, 3 lives, 4 old, 5 planner, 6 mode, 7 power, 8 favourite; R: chance to read each body, tap, hops, plans
# state s: 0 wmax 1 wst 2 last+1 3 aux 4 ml+1 5 free 6 stars 7 hearts 8 song 9 fav 10 hops left 11 charge 12 effect
@njit("i8(UniTuple(i8,13),i8[:],i8[:],f8[:],f4[:,:],i8[:])")
def solve(s, C, dim, R, M, cnt):
    k = 0
    for i in range(13):
        k = k * dim[i] + s[i]
    if M[k, 4] >= 0:
        return k
    wmax, wst, last, aux, ml, free, st, hc, song, fav, hops, ch, eff = s
    last -= 1; ml -= 1
    pw = C[7]; nb = C[2] + 1; fv = fav % 4
    D = np.zeros(4)
    aux2 = dist(song, wmax, last, ml if ml >= 0 else 1, aux, eff, pw, D)
    Q = np.full((4, 20, 5), -1.0)  # body it shows, my action (body or 4 = hop, +5 with the power, +10 without a tap: none), results
    for y in range(4):
        if D[y] == 0:
            continue
        for a in range(10):
            x = a % 5; use = a >= 5
            if use and (ch != 3 or pw == 0 or pw > 12):
                continue
            hop = x == 4
            if hop:
                if hops == 0 or use:
                    continue
                x = 0
            elif x >= nb or (x == ml and not free):
                continue
            if use and pw == 11 and x > 1:
                continue
            if use and pw == 6 and (ml < 0 or abs(x - ml) != 1):
                continue
            w = W[x, y]
            if use and pw == 8 and x > y:
                w = 1
            if use and pw == 6 and w == 0:
                w = 1
            if use and pw == 3 and ml >= 0 and W[ml, y] > 0:
                w = min(1, w + 1)
            tap = R[4]
            if pw == 15:
                tap = .2 + .8 * tap
            out = np.zeros(5)
            for win in range(2):
                p = tap if win else 1 - tap
                if w != 0:
                    p = 1.0 if (win == 1) == (w > 0) else 0.0
                if p == 0:
                    continue
                m, q, stars, h2, f2, song2 = wmax, wst, 0 if hop else st, hc, fav, song
                c2 = 0 if hop and pw <= 12 else ch
                e2 = 0
                if pw == 12:
                    e2 = eff
                if pw == 2 and eff == 2:
                    e2 = 1
                if pw <= 12 and pw > 0:
                    if use:
                        c2 = 4
                    elif c2 < 3:
                        c2 += 1
                fr = int(w == 0)
                got = 0
                if win:
                    q += 2 if use and pw == 4 else 1
                    if x == fv and (C[6] != 3 and C[6] != 8 or w > 0):
                        got = 1
                    if pw == 13 and ch == 0:
                        c2 = 1; e2 = 1
                elif not (use and pw == 5):
                    stars += 1
                    if pw == 14 and ch == 0:
                        c2 = 1; fr = 1
                if use:
                    if pw in (1, 7, 10) or (pw == 9 and y <= x):
                        e2 = 1
                    if pw == 2:
                        e2 = 2
                    if pw == 11 and stars % 3 > 0:
                        stars -= 1
                    if pw == 12:
                        e2 = 1 + x
                hit = win
                if pw == 12 and eff > 0 and not use and (y == eff - 1 or W[eff - 1, y] > 0):
                    q += 1; hit = 1; e2 = 0
                    if eff - 1 == fv:
                        got += 1
                pop = False
                while m >= 0 and q >= (C[1] if m > 0 else C[1] - 1):
                    q -= C[1] if m > 0 else C[1] - 1
                    m -= 1; pop = True
                if C[6] == 6:  # f2 = 4 + favourite: this body has given its heart
                    if fv != fav:
                        got = 0
                    if got:
                        f2 = fav + 4
                    if pop:
                        f2 = fv
                if C[6] >= 7 and not pop or C[6] == 9 and wmax == 0:
                    got = 0
                if C[6] >= 6:
                    got = min(got, 1)
                if got and C[6] == 1 and m < 0:
                    got += 1
                h2 = min(3, hc + got)
                if (C[6] == 2 and got) or (C[6] == 5 and hit):
                    f2 = (fav + 1) % nb
                if C[6] == 4 and got:
                    f2 = C[8] if fav != C[8] else (C[8] + 1 if C[8] + 1 < nb else C[8] - 1)
                lost = stars >= 3 * C[3] or (st // 3 != stars // 3 and C[3] == 1 and not hop)
                r = np.zeros(5)
                if m < 0 or lost:
                    v = 0.0 if lost else 1.0
                    r[0] = v * (1 + h2 * C[10]); r[1] = v; r[2] = h2; r[3] = h2 == C[9]; r[4] = 1
                else:
                    ml2 = x + 1
                    if not hop and stars // 3 != st // 3 and stars > st:
                        ml2 = 0; fr = 1
                    a2 = 0
                    if C[4] and pop:
                        songs = 9
                    else:
                        songs = 1
                    for z in range(songs):
                        sg = z if songs == 9 else song2
                        if sg == 0:
                            a2 = 0 if songs == 9 else aux2
                        elif sg == 6:
                            a2 = 0 if songs == 9 else (1 if last < 0 else (aux + 1) % 3)
                        elif sg == 3 or sg == 4:
                            a2 = hit
                        else:
                            a2 = 0
                        j = solve((m, q, y + 1, a2, ml2, fr, stars, h2, sg, f2, hops - hop, c2, e2), C, dim, R, M, cnt)
                        for i in range(5):
                            r[i] += M[j, i] / songs
                    r[4] += 1; r[0] -= .002  # all else equal, the shorter fight
                out += p * r
            Q[y, a] = out
    res = np.zeros(5)
    # what each player does
    prior = np.full(10, -1.0)
    ok = np.zeros(10, np.bool_)
    for a in range(10):
        t = 0.0
        for y in range(4):
            if D[y] > 0 and Q[y, a, 4] >= 0:
                t += D[y] * Q[y, a, 0]; ok[a] = True
        prior[a] = t if ok[a] else -1.0
    blind = np.argmax(prior)
    plan = R[6] if C[5] else 0.0
    for y in range(4):
        if D[y] == 0:
            continue
        see = R[y]
        if pw == 10 and eff:
            see = 1.0
        if plan > 0:
            b = np.argmax(Q[y, :10, 0])
            sb = 1.0 if b >= 5 and (pw == 6 or pw == 10) else see
            res += D[y] * plan * (sb * Q[y, b] + (1 - sb) * Q[y, blind])
        if plan < 1:
            best = -2; n = 0; pick = np.zeros(5, np.bool_)
            for x in range(nb):
                if Q[y, x, 4] >= 0:
                    n += 1
                    if W[x, y] > best:
                        best = W[x, y]
            for x in range(nb):
                pick[x] = Q[y, x, 4] >= 0 and W[x, y] == best
            if fav < 4 and pick[fav]:
                pick[:] = False; pick[fav] = True
            rd = np.zeros(5); rnd = np.zeros(5); c = 0
            for x in range(nb):
                if pick[x]:
                    rd += Q[y, x]; c += 1
                if Q[y, x, 4] >= 0:
                    rnd += Q[y, x] / n
            rd /= c
            if best < 1 and y >= 2 and hops > 0:
                rd = R[5] * Q[y, 4] + (1 - R[5]) * rd
            res += D[y] * (1 - plan) * (see * rd + (1 - see) * rnd)
    for i in range(5):
        M[k, i] = res[i]
    return k


def run(kind, name, h, fav, planner, mode=0, pw=0, hops=0, per=None, plans=None, charge=0):
    """trust, win, hearts, all its hearts, beats"""
    _, size, stars, show, twice, big, mine, old = kind
    P = PLAYER[name]; per = per or stars
    f = lambda T: .5 * (1 + erf((T - P[0] + (.2 if big == 1 else 0)) / P[1] / 2 ** .5))
    R = np.array([P[2] * (.5 * f(b - show) + .5 * f(b - show - .6) if twice else f(b - show)) for b in BEAT] + [P[4], P[5], plans or (.5 if old else .8)])
    fav = min(fav, big)  # whoever has fewer lights sees the heart on his biggest body
    C = np.array([h, per, big, mine, old, planner, mode, pw, fav, min(3, size + (mode != 9)), planner != 2], np.int64)
    dim = np.array([size + 1, per + 1, 5, 3, 5, 2, 3 * mine, 4, 9, 8 if mode == 6 else 4, hops + 1, 5 if pw else 1, 6 if pw else 1], np.int64)
    if mode not in (2, 4, 5):
        C[8] = fav
    M = np.full((int(np.prod(dim)), 5), -1, np.float32)
    k = solve((size, 0, 0, 0, 0, 0, 0, 0, h, fav, hops, charge if 0 < pw < 13 else 0, 0), C, dim, R, M, np.zeros(1, np.int64))
    return M[k].astype(float)


NB = ["kitten", "horse", "house", "hill"]
BIG = [KINDS[i] for i in (2, 4, 6, 3, 5, 7, 8, 9, 10)]

if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "table"
    mode = int(sys.argv[2]) if len(sys.argv) > 2 else 9
    H = lambda k: 0 if k[7] else 2
    if what == "table":  # mean over the nine habits
        for name in ("middling", "good"):
            print(name, " reader: hearts, all of them, win, beats | planner: the same | planner who does not care for hearts")
            for k in BIG:
                for fav in range(k[5] + 1):
                    a, b, c = (np.mean([run(k, name, h, fav, q, mode, hops=H(k)) for h in range(9)], 0) for q in (0, 1, 2))
                    print(f"{k[0]:22s} {NB[fav]:7s} {a[2]:4.1f} {a[3]:4.0%} {a[1]:5.0%} {a[4]:5.1f} | {b[2]:4.1f} {b[3]:4.0%} {b[1]:5.0%} {b[4]:5.1f} | {c[2]:4.1f} {c[3]:4.0%} {c[1]:5.0%} {c[4]:5.1f}", flush=True)
    if what == "rules":  # mean over habits and favourites, lowest and highest favourite in brackets
        for m in ([mode] if len(sys.argv) > 2 else range(10)):
            for name in ("middling", "good"):
                print(f"mode {m} {name:9s}", end="")
                for k in (KINDS[2], KINDS[5], KINDS[7], KINDS[8], KINDS[9], KINDS[10]):
                    v = np.array([[[run(k, name, h, f, q, m, hops=H(k)) for f in range(k[5] + 1)] for h in range(9)] for q in (0, 1)]).mean(1)
                    print(f" | {k[0][-16:]} " + " ".join(f"{v[q, :, 2].mean():.1f} ({v[q, :, 2].min():.1f}-{v[q, :, 2].max():.1f})" for q in (0, 1)), end="")
                print(flush=True)
    if what == "habits":  # reader / planner hearts for each habit and favourite
        for k in BIG:
            print(k[0], "reader/planner hearts, good hands")
            for h in range(9):
                print(f"  {HABIT[h]:13s}" + "  ".join(f"{NB[f]} {run(k, 'good', h, f, 0, mode, hops=H(k))[2]:.1f}/{run(k, 'good', h, f, 1, mode, hops=H(k))[2]:.1f}" for f in range(k[5] + 1)), flush=True)
    if what == "powers":
        for k in (KINDS[5], KINDS[7]):
            print(k[0], "planner, good hands, no hops: hearts by favourite, win, beats")
            for p, c in [(p, c) for p in range(len(POW)) for c in ((0, 2) if 0 < p < 13 else (0,))]:  # c 2: ready after one beat
                v = np.array([[run(k, "good", h, f, 1, mode, pw=p, charge=c) for f in range(k[5] + 1)] for h in range(9)]).mean(0)
                print(f"  {POW[p]:11s}{'early' if c else '     '} " + " ".join(f"{NB[f]} {v[f, 2]:.2f}" for f in range(k[5] + 1)) + f" | mean {v[:, 2].mean():.2f}, all {v[:, 3].mean():.0%}, win {v[:, 1].mean():.0%}, beats {v[:, 4].mean():.1f}", flush=True)
