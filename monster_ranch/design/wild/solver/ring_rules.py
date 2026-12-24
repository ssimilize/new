"""The rules of the ring, once, for every script in this folder (numba).

State: one int array. Per side S fields, then one global field (the comet's double beat).
An action is (which monster, body against kitten, horse, house, hill, use power). The four bodies are equal unless the
player has seen something of the other one before it had to choose (slow cloud, float, paint).
CFG picks a variant of each rule, so that a rule can be tuned without touching the code. CFG0 is what RING.md says.
"""
import hashlib, os, sys, tempfile

_h = hashlib.md5(b"".join(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), f), "rb").read() for f in ("ring_rules.py", "duel.py", "teams.py")))
os.environ["NUMBA_CACHE_DIR"] = os.path.join(tempfile.gettempdir(), "ring_solver", _h.hexdigest()[:12])  # new rules, new cache
sys.dont_write_bytecode = True
for _v in ("OPENBLAS_NUM_THREADS", "OMP_NUM_THREADS", "MKL_NUM_THREADS"):
    os.environ.setdefault(_v, "1")
import numpy as np
from numba import njit

BODY = ["kitten", "horse", "house", "hill"]
POWERS = ["-", "bolt", "updraft", "copy", "comet", "bubble", "float", "hole", "slam", "lasso", "cloud", "bloom", "echo"]
TRAITS = ["-", "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon"]
BOLT, UPDRAFT, COPY, COMET, BUBBLE, FLOAT, HOLE, SLAM, LASSO, CLOUD, BLOOM, ECHO = range(1, 13)
INK, JELLY, CLAY, PLUSH, FOIL, PAINT, FILM, FLUFF, MOON = range(1, 10)

# fields of one side
N_, ACT, LAST, LIM, MASK, SMALL, LOSE, BOOST, SEE, STUCK, STAR, PU, TU, CH, TRAP, HOPS, SPILL = 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 13, 16, 19, 22, 23, 24
S = 25
DBL = 2 * S
SIZE = DBL + 1

CFG0 = np.zeros(32, np.int64)
# powers (index = number of the power), traits (index = 12 + number of the trait). What the numbers mean, tried and rejected ones too:
# bolt 0 only after a hit, 1 always, 2 after a hit and I may stay. updraft 0 one beat, 1 two. copy 0 wins outright, 1 to 3 weaker forms,
# 4 one step better. comet 0 double for both, 1 next beat, 2 double for me. float 0 plain, 1 may stay, 2 and 3 only downwards, 4 wins ties.
# hole 0 to 2 its biggest body is gone, 3 cannot grow. lasso 0 after a hit, 1 always, 2 if it is not bigger. cloud 0 small or tall,
# 1 kitten or not, 2 the whole body, 3 and 4 as 0 and 1 and I may stay. bloom 0 kitten, 1 any body, 2 kitten or horse. echo 1 my hit counts
# twice, 2 hangs until it hits, 3 one beat and the same body too, 4 both. jelly 0 to 6 the first hit in some body bounces off, 7 may come
# back the same after the first hit, 8 after every hit. clay = percent of ties. plush 0 to 6 what is forbidden after its first hit (6: smaller),
# +10 every hit, +20 may hop. foil 0 once, 1 always. paint 0 small or tall, 2 kitten or not, +1 every hit. film 0 may always stay, 1 once,
# 2 first lost tap again, 3 may stay after a hit, 4 lost tap at two stars again. fluff 0 to 2 power ready 1 to 3 beats earlier, 3 power twice,
# 4 hops free and in any body, 5 any body, 6 free. moon 0 one star on the bench once, 1 every time.
for _i, _v in ((BOLT, 1), (COPY, 4), (FLOAT, 4), (BLOOM, 2), (CLOUD, 1), (LASSO, 2), (ECHO, 4), (UPDRAFT, 1), (HOLE, 3), (COMET, 2), (12 + JELLY, 7), (12 + CLAY, 20), (12 + PLUSH, 6),
               (12 + PAINT, 2), (12 + FILM, 4), (12 + FOIL, 1), (12 + FLUFF, 6)):
    CFG0[_i] = _v
NEED = 0  # CFG[0]: beats in the ring until the power is ready; 0 means 3
FREE = 31  # CFG[31]: 0 = must change, but not after a tie; 1 = nobody must change; 2 = must change always
MAXHOP = 29  # CFG[29]: how often a side may swap in a fight
CFG0[MAXHOP] = 2
PLAIN_SWAP = 30  # CFG[30]: 1 = no voluntary swap, 2 = the newcomer may come in any body

W = np.array([[0, -1, 1, 1], [1, 0, -1, -1], [-1, 1, 0, -1], [-1, 1, 1, 0]], np.int64)  # W[mine, yours]


def start(n1, n2, big1, big2):
    s = np.zeros(SIZE, np.int64)
    for o, n, big in ((0, n1, big1), (S, n2, big2)):
        s[o + N_] = n
        s[o + ACT] = 0 if n == 1 else -1
        s[o + LAST] = 4
        s[o + LIM] = big
        s[o + MASK] = 15
    return s


@njit(cache=True)
def need(tr, cfg):
    n = 3 if cfg[NEED] == 0 else cfg[NEED]
    if tr == FLUFF:
        n -= 1 + cfg[12 + FLUFF] if cfg[12 + FLUFF] < 3 else 0
    return n


@njit(cache=True)
def bodies(s, o, m, tr, cfg, out):
    """bodies monster m of side o may take in this beat; returns how many"""
    lim = min(3, s[o + LIM] + (1 if s[o + BOOST] > 0 else 0))
    if s[o + LOSE] > 0:
        lim = max(0, lim - 1)
    n = 0
    if s[o + ACT] < 0:  # a new one after one has gone to rest: any body
        for b in range(lim + 1):
            out[n] = b
            n += 1
        return n
    if m != s[o + ACT]:
        if cfg[PLAIN_SWAP] == 2 or (tr == FLUFF and cfg[12 + FLUFF] in (4, 5)):
            for b in range(lim + 1):
                out[n] = b
                n += 1
            return n
        out[0] = 0  # hops in as a kitten
        return 1
    last = s[o + LAST]
    may = (tr == FILM and (cfg[12 + FILM] == 0 or (cfg[12 + FILM] == 1 and s[o + TU + m] == 0))) or s[o + STUCK] == 2
    for b in range(lim + 1):
        if not (s[o + MASK] >> b) & 1:
            continue
        if s[o + SMALL] > 0 and b > 1:
            continue
        if b == last and not may and cfg[FREE] != 1:
            continue
        out[n] = b
        n += 1
    if n == 0:
        out[0] = last if last < 4 and (s[o + MASK] >> last) & 1 else 0
        n = 1
    return n


@njit(cache=True)
def maps(A, k, m, out, nb, kind, use):
    """answers to a shadow. kind 0: small or tall, 1: kitten or not, 2: the whole body"""
    if kind == 2:
        for q in range(nb ** 4):
            A[k, 0] = m; A[k, 5] = use
            z = q
            for r in range(4):
                A[k, 1 + r] = out[z % nb]
                z //= nb
            k += 1
        return k
    for i in range(nb):
        for j in range(nb):
            A[k, 0] = m; A[k, 1] = out[i]; A[k, 2] = out[i if kind == 0 else j]; A[k, 3] = out[j]; A[k, 4] = out[j]; A[k, 5] = use
            k += 1
    return k


@njit(cache=True)
def actions(s, o, pw, tr, cfg, A):
    """fills A[k] = (monster, r0, r1, r2, r3, use); returns k"""
    k = 0
    out = np.zeros(4, np.int64)
    act = s[o + ACT]
    other = S - o
    for m in range(s[o + N_]):
        if s[o + STAR + m] >= 3 and m != act:
            continue
        if act >= 0 and m != act and (cfg[PLAIN_SWAP] == 1 or (s[o + HOPS] >= cfg[MAXHOP] and not (tr[m] == FLUFF and cfg[12 + FLUFF] in (4, 6))) or s[o + STUCK] == 1 or s[o + STAR + act] >= 3):
            continue
        nb = bodies(s, o, m, tr[m], cfg, out)
        see = m == act and s[o + SEE] > 0 and s[other + SEE] == 0
        if see and nb > 1:
            k = maps(A, k, m, out, nb, 1 if cfg[12 + PAINT] in (2, 3) else 0, 0)
        else:
            for i in range(nb):
                A[k, 0] = m; A[k, 1] = out[i]; A[k, 2] = out[i]; A[k, 3] = out[i]; A[k, 4] = out[i]; A[k, 5] = 0
                k += 1
        p = pw[m]
        if p == 0 or s[o + PU + m] or s[o + CH + m] < need(tr[m], cfg):
            continue
        last = s[o + LAST] if m == act else 4  # who hops in or comes next may use its power at once
        if p == CLOUD:
            if cfg[CLOUD] >= 3 and last < 4 and s[o + STUCK] != 1 and s[o + STAR + act] < 3:
                got = False
                for i in range(nb):
                    got = got or out[i] == last
                if not got and (s[o + MASK] >> last) & 1 and not (s[o + SMALL] > 0 and last > 1):
                    out[nb] = last
                    nb += 1
            k = maps(A, k, m, out, nb, cfg[CLOUD] % 3, 1)
        elif p == FLOAT and last == 4:
            continue
        elif p == FLOAT:  # lands late, one step up or down from the body it has (variant 1: or stays)
            lim = min(3, s[o + LIM])
            c = 0
            for b in range(lim + 1):
                d = abs(b - last)
                if ((cfg[FLOAT] in (0, 1, 4) and d == 1) or (d == 0 and cfg[FLOAT] in (1, 3)) or (cfg[FLOAT] in (2, 3) and b < last)) and (s[o + MASK] >> b) & 1 and not (s[o + SMALL] > 0 and b > 1):
                    out[c] = b
                    c += 1
            if c == 0:
                continue
            for q in range(c ** 4):
                A[k, 0] = m
                z = q
                for r in range(4):
                    A[k, 1 + r] = out[z % c]
                    z //= c
                A[k, 5] = 1
                k += 1
        else:
            if p == BLOOM and s[o + STAR + m] == 0:
                continue
            if p == COPY and last == 4:
                continue
            for i in range(nb):
                if p == BLOOM and ((cfg[BLOOM] == 0 and out[i] != 0) or (cfg[BLOOM] == 2 and out[i] > 1)):
                    continue
                A[k, 0] = m; A[k, 1] = out[i]; A[k, 2] = out[i]; A[k, 3] = out[i]; A[k, 4] = out[i]; A[k, 5] = 1
                k += 1
                if p == LASSO:  # which one of the other's bench is pulled in: 1 + its number
                    k -= 1
                    got = False
                    for e in range(s[other + N_]):
                        if e != s[other + ACT] and s[other + STAR + e] < 3:
                            A[k, 0] = m; A[k, 1] = out[i]; A[k, 2] = out[i]; A[k, 3] = out[i]; A[k, 4] = out[i]; A[k, 5] = 2 + e
                            k += 1
                            got = True
                    if not got:
                        k += 1
    return k


@njit(cache=True)
def aimed(p):
    return p == BOLT or p == UPDRAFT or p == HOLE or p == SLAM or p == LASSO or p == CLOUD or p == ECHO


@njit(cache=True)
def step(s, a, b, pw, tr, cfg, coin, t):
    """one beat: s, action of side 0, action of side 1; coin = who wins the tap if the sizes are equal (0 or 1).
    Writes the new state to t. Returns 1 if the coin mattered."""
    t[:] = s
    m0, m1 = a[0], b[0]
    p0 = pw[0, m0] if a[5] else 0
    p1 = pw[1, m1] if b[5] else 0
    t0, t1 = tr[0, m0], tr[1, m1]
    if p0:
        t[PU + m0] = 1
        if t0 == FLUFF and cfg[12 + FLUFF] == 3 and s[TU + m0] == 0:  # it gathers itself again
            t[PU + m0] = 0; t[TU + m0] = 1; t[CH + m0] = -1
    if p1:
        t[S + PU + m1] = 1
        if t1 == FLUFF and cfg[12 + FLUFF] == 3 and s[S + TU + m1] == 0:
            t[S + PU + m1] = 0; t[S + TU + m1] = 1; t[S + CH + m1] = -1
    # foil: the first power that is aimed at it bounces off
    f0 = f1 = False
    if t1 == FOIL and (s[S + TU + m1] == 0 or cfg[12 + FOIL] == 1) and aimed(p0):
        t[S + TU + m1] = 1; f0 = True
    if t0 == FOIL and (s[TU + m0] == 0 or cfg[12 + FOIL] == 1) and aimed(p1):
        t[TU + m0] = 1; f1 = True
    # bodies: whoever has seen something answers what it saw; if both have, nobody has
    k0 = a[1] == a[2] and a[2] == a[3] and a[3] == a[4]
    k1 = b[1] == b[2] and b[2] == b[3] and b[3] == b[4]
    if k0 and k1:
        x, y = a[1], b[1]
    elif k1:
        y = b[1]
        x = a[1] if (f0 and p0 == CLOUD) else a[1 + y]
    elif k0:
        x = a[1]
        y = b[1] if (f1 and p1 == CLOUD) else b[1 + x]
    else:
        x, y = a[1], b[1]
    if f0:
        p0 = 0
    if f1:
        p1 = 0
    # a star left over from a comet falls on the newcomer
    for o, m in ((0, m0), (S, m1)):
        if s[o + SPILL] and s[o + ACT] < 0:
            t[o + STAR + m] = min(2, t[o + STAR + m] + 1)
            t[o + SPILL] = 0
    # clash
    w = W[x, y]
    if p0 == SLAM and x > y:
        w = 1
    if p1 == SLAM and y > x:
        w = -1
    l0 = s[LAST] if s[ACT] == m0 else 4  # a newcomer has no last body
    l1 = s[S + LAST] if s[S + ACT] == m1 else 4
    block = False
    both = False  # the copy hits as well: each of the two gets a star
    if p0 == COPY and p1 != COPY and l0 < 4 and w <= 0:  # the old body is still standing there too
        v = W[l0, y]
        if p1 == SLAM and y > l0:
            v = -1
        if cfg[COPY] == 0:
            w = max(w, v)
        elif cfg[COPY] == 1:
            w = max(w, min(v, 0))
        elif cfg[COPY] == 3:
            both = v > 0
        elif cfg[COPY] == 4:  # the copy wins a lost tap and turns a lost clash into a tap
            w = max(w, min(1, w + 1)) if v > 0 else w
        elif v > 0:
            block = True
    if p1 == COPY and p0 != COPY and l1 < 4 and w >= 0:
        v = W[x, l1]
        if p0 == SLAM and x > l1:
            v = 1
        if cfg[COPY] == 0:
            w = min(w, v)
        elif cfg[COPY] == 1:
            w = min(w, max(v, 0))
        elif cfg[COPY] == 3:
            both = v < 0
        elif cfg[COPY] == 4:
            w = max(-1, w - 1) if v < 0 else w
        elif v < 0:
            block = True
    used = 0
    if w == 0 and cfg[FLOAT] == 4 and (p0 == FLOAT) != (p1 == FLOAT):
        w = 1 if p0 == FLOAT else -1
    if w == 0:
        # clay: a close call is clay's. film: the first tap it loses is tapped again (coin 2, 3 = won the second one)
        c0, c1 = t0 == CLAY, t1 == CLAY
        f0 = t0 == FILM and s[TU + m0] == 0 and (cfg[12 + FILM] == 2 or (cfg[12 + FILM] == 4 and s[STAR + m0] == 2))
        f1 = t1 == FILM and s[S + TU + m1] == 0 and (cfg[12 + FILM] == 2 or (cfg[12 + FILM] == 4 and s[S + STAR + m1] == 2))
        used = 1
        if c0 != c1:
            used += 1 if c0 else 2
        if f0 != f1:
            used += 3 if f0 else 6
        w = 1 if coin == 0 or coin == 2 else -1
        if f0 and not f1 and coin != 0:
            t[TU + m0] = 1
        if f1 and not f0 and coin != 1:
            t[S + TU + m1] = 1
    # next beat starts clean
    for o in (0, S):
        t[o + MASK] = 15
        t[o + SEE] = 0
        t[o + STUCK] = 0
        for f in (SMALL, LOSE, BOOST):
            if t[o + f] > 0:
                t[o + f] -= 1
    t[DBL] = 0
    # bloom: the kitten sits in the flower, one star falls off
    if p0 == BLOOM and t[STAR + m0] > 0 and t[STAR + m0] < 3:
        t[STAR + m0] -= 1
    if p1 == BLOOM and t[S + STAR + m1] > 0 and t[S + STAR + m1] < 3:
        t[S + STAR + m1] -= 1
    # the hit
    rope = -1
    ow, ol = (0, S) if w > 0 else (S, 0)
    mw, ml = (m0, m1) if w > 0 else (m1, m0)
    pwin, plos = (p0, p1) if w > 0 else (p1, p0)
    tw, tl = (t0, t1) if w > 0 else (t1, t0)
    bl, bw = (y, x) if w > 0 else (x, y)
    n = 2 if s[DBL] else 1
    if pwin == ECHO and cfg[ECHO] == 1:
        n += 1
    ghost_l = s[ol + STAR + ml] >= 3
    ghost_w = s[ow + STAR + mw] >= 3
    if ((p0 == COMET or p1 == COMET) and cfg[COMET] == 0) or (pwin == COMET and cfg[COMET] == 2):
        n += 1
    if plos == BUBBLE or block:
        n = 0
    if n and tl == JELLY and s[ol + TU + ml] == 0:
        v = cfg[12 + JELLY]
        if (v == 0 and bl == 0) or (v == 1 and bl == 2) or (v == 2 and bl == bw) or (v == 3 and bl == 1) or v == 4 \
                or (v == 5 and bl >= 2) or (v == 6 and bl <= 1):
            n = 0
            t[ol + TU + ml] = 1
        elif v >= 7:
            t[ol + STUCK] = 2
            if v == 7:
                t[ol + TU + ml] = 1
    # an echo that hangs in the ring hits whoever steps into it with a body it beats
    same = 0 if cfg[ECHO] >= 3 else 1
    e0 = s[TRAP] > 0 and W[s[TRAP] - 1, y] >= same and p1 != BUBBLE
    e1 = s[S + TRAP] > 0 and W[s[S + TRAP] - 1, x] >= same and p0 != BUBBLE
    if e0 and t[S + STAR + m1] < 3:
        t[S + STAR + m1] += 1
    if e1 and t[STAR + m0] < 3:
        t[STAR + m0] += 1
    t[TRAP] = x + 1 if p0 == ECHO and cfg[ECHO] != 1 else (s[TRAP] if cfg[ECHO] in (2, 4) and not e0 else 0)
    t[S + TRAP] = y + 1 if p1 == ECHO and cfg[ECHO] != 1 else (s[S + TRAP] if cfg[ECHO] in (2, 4) and not e1 else 0)
    if both and n and t[ow + STAR + mw] < 3:
        t[ow + STAR + mw] += 1
    if n and not ghost_l:
        if pwin == COMET and t[ol + STAR + ml] + n > 3:
            t[ol + SPILL] = 1  # what is left over falls on the next one that hops in
        t[ol + STAR + ml] = min(3, t[ol + STAR + ml] + n)
    if n:
        if pwin == BOLT and cfg[BOLT] == 2:
            t[ol + MASK] = 1 << bl
            t[ol + STUCK] = 1
            t[ow + STUCK] = 2
        elif pwin == BOLT and cfg[BOLT] == 0:
            t[ol + MASK] = 1 << bl
            t[ol + STUCK] = 1
        elif pwin == LASSO and cfg[LASSO] == 0:
            t[ol + MASK] = 1
            rope = ol
        if tw == PAINT and (cfg[12 + PAINT] % 2 == 1 or s[ow + TU + mw] == 0):
            t[ow + SEE] = 1
            t[ow + TU + mw] = 1
        if tw == FILM and cfg[12 + FILM] == 3 and s[ow + TU + mw] == 0:
            t[ow + STUCK] = 2
            t[ow + TU + mw] = 1
        if tw == PLUSH and (s[ow + TU + mw] == 0 or 10 <= cfg[12 + PLUSH] < 20):
            v = cfg[12 + PLUSH] % 10
            t[ow + TU + mw] = 1
            if cfg[12 + PLUSH] < 20:
                t[ol + STUCK] = 1
            if v == 0:
                t[ol + MASK] &= 14  # no kitten
            elif v == 1:
                t[ol + MASK] &= 7  # no hill
            elif v == 2:
                t[ol + MASK] &= (1 << bl) | (1 << max(0, bl - 1)) | (1 << min(3, bl + 1))  # one step only
            elif v == 4:
                t[ol + MASK] &= 15 ^ (1 << bw)  # not the body that hit it
            elif v == 5:
                t[ol + MASK] &= (1 << (bl + 1)) - 1  # cannot grow
            elif v == 6:
                t[ol + MASK] &= 15 & ~((1 << bl) - 1)  # cannot shrink
    if x == y and cfg[FREE] == 0:  # same size: both bounce apart, everything is open again
        for o in (0, S):
            if t[o + STUCK] == 0:
                t[o + STUCK] = 2
    # powers that work whoever has won
    for q in range(2):
        p, o = (p0, 0) if q == 0 else (p1, S)
        r = S - o
        if p == BOLT and cfg[BOLT] == 1 and t[r + STAR + (m1 if q == 0 else m0)] < 3:
            t[r + MASK] = 1 << (y if q == 0 else x)
            t[r + STUCK] = 1
        elif p == LASSO and (cfg[LASSO] == 1 or (cfg[LASSO] == 2 and (x >= y if q == 0 else y >= x))):
            t[r + MASK] = 1
            rope = r
        elif p == UPDRAFT:
            t[r + SMALL] = 1 + (cfg[UPDRAFT] == 1)
        elif p == HOLE:
            v = cfg[HOLE]
            if v == 3:  # its loose lights are gone: it cannot grow
                t[r + MASK] &= (2 << (y if q == 0 else x)) - 1
                continue
            t[r + LOSE] = 1 + (v == 1)
            t[o + BOOST] = (1 + (v == 1)) * (v != 2)
        elif p == COMET and cfg[COMET] == 1:
            t[DBL] = 1
    # bodies are remembered, the ring counts beats
    for q in range(2):
        o, m, z, lz = (0, m0, x, l0) if q == 0 else (S, m1, y, l1)
        t[o + LAST] = z
        if tr[q, m] == FILM and z == lz and cfg[12 + FILM] == 1:
            t[o + TU + m] = 1
        t[o + HOPS] += s[o + ACT] >= 0 and s[o + ACT] != m and not (tr[q, m] == FLUFF and cfg[12 + FLUFF] in (4, 6))
        t[o + ACT] = m
        if t[o + CH + m] < 3:
            t[o + CH + m] += 1
        # moon: a star falls off while it sits on the bench
        if s[o + ACT] >= 0 and s[o + ACT] != m:
            e = s[o + ACT]
            if tr[q, e] == MOON and (s[o + TU + e] == 0 or cfg[12 + MOON] == 1) and 0 < t[o + STAR + e] < 3:
                t[o + STAR + e] -= 1
                t[o + TU + e] = 1
        # three stars: it rests; ink fights on for one beat
        if t[o + STAR + m] >= 3:
            was = s[o + STAR + m] >= 3
            if tr[q, m] == INK and not was:
                t[o + TU + m] = 1
            else:
                t[o + ACT] = -1
                t[o + LAST] = 4
                t[o + MASK] = 15
                t[o + SMALL] = 0
                t[o + LOSE] = 0
                t[o + STUCK] = 0
    if rope >= 0:  # the lasso: another one of its team stands there now, as a kitten
        e = (b[5] if rope == 0 else a[5]) - 2
        if e >= 0:
            t[rope + ACT] = e
            t[rope + LAST] = 4
        if t[rope + ACT] >= 0:
            t[rope + MASK] = 1
            t[rope + STUCK] = 1
    return used


@njit(cache=True)
def taps(used, tap, cfg, p):
    """chances of the four coins. tap = how often side 0 is the better one of two honest taps"""
    if used == 0:
        p[0] = 1; p[1] = 0; p[2] = 0; p[3] = 0
        return
    share = cfg[12 + CLAY] / 100.0
    c, f = (used - 1) % 3, (used - 1) // 3
    a = tap
    if c == 1:
        a = share + (1 - share) * tap
    elif c == 2:
        a = (1 - share) * tap
    p[0] = a; p[1] = 1 - a; p[2] = 0; p[3] = 0
    if f == 1:
        p[1] = (1 - a) ** 2; p[2] = (1 - a) * a
    elif f == 2:
        p[0] = a * a; p[3] = a * (1 - a)


@njit(cache=True)
def left(s, o):
    """monsters of this side that can still play"""
    n = 0
    for m in range(s[o + N_]):
        if s[o + STAR + m] < 3 or m == s[o + ACT]:
            n += 1
    return n


@njit(cache=True)
def over(s):
    """-1: goes on, otherwise the result for side 0 (1, 0.5, 0)"""
    a, b = left(s, 0), left(s, S)
    if a and b:
        return -1.0
    if a:
        return 1.0
    if b:
        return 0.0
    return 0.5


@njit(cache=True)
def matrix_game(M, na, nb, it, X, Y):
    """regret matching plus, players in turn, late rounds count more; X, Y get the two mixed answers"""
    ra = np.zeros(na); rb = np.zeros(nb)
    x = np.full(na, 1.0 / na); y = np.full(nb, 1.0 / nb)
    X[:na] = 0; Y[:nb] = 0
    for t in range(it):
        g = 0.0
        u = np.zeros(na)
        for i in range(na):
            for j in range(nb):
                u[i] += M[i, j] * y[j]
            g += u[i] * x[i]
        z = 0.0
        for i in range(na):
            ra[i] = max(0.0, ra[i] + u[i] - g)
            z += ra[i]
        for i in range(na):
            x[i] = ra[i] / z if z > 0 else 1.0 / na
        g = 0.0
        v = np.zeros(nb)
        for j in range(nb):
            for i in range(na):
                v[j] -= M[i, j] * x[i]
            g += v[j] * y[j]
        z = 0.0
        for j in range(nb):
            rb[j] = max(0.0, rb[j] + v[j] - g)
            z += rb[j]
        for j in range(nb):
            y[j] = rb[j] / z if z > 0 else 1.0 / nb
        for i in range(na):
            X[i] += (t + 1) * x[i]
        for j in range(nb):
            Y[j] += (t + 1) * y[j]
    sx = X[:na].sum(); sy = Y[:nb].sum()
    X[:na] /= sx; Y[:nb] /= sy
    r = 0.0
    for i in range(na):
        for j in range(nb):
            r += X[i] * M[i, j] * Y[j]
    return r


@njit(cache=True)
def pack(s):
    """a key for duels (one monster a side)"""
    k = 0
    for o in (0, S):
        for f, b in ((LAST, 3), (MASK, 4), (SMALL, 2), (LOSE, 2), (BOOST, 2), (SEE, 1), (STUCK, 2), (STAR, 2), (PU, 1), (TU, 1), (CH, 2), (TRAP, 3)):
            k = (k << b) | s[o + f]
        k = (k << 1) | (1 if s[o + ACT] >= 0 else 0)
    return (k << 1) | s[DBL]
