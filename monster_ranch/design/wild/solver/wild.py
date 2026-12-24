"""A player against wild ones (his friends may hop in, but the first one that is out ends the fight; an old hill meets all three): python wild.py [table|habits|friends]
A player is: time to answer (mean, spread, seconds), knows the right answer, foresees a habit, wins an equal tap, hops in.
"""
from ring_rules import *
import sys
import numpy as np
from numba import njit

#                 mean  spread knows foresees tap  hops
PLAYER = {"new": (1.15, .40, .75, .05, .40, 0.0), "middling": (.85, .28, .90, .35, .50, .5), "good": (.62, .18, .98, .70, .62, 1.0)}
HABIT = ["stairs", "giant-kitten", "copycat", "sulker", "hider", "careful", "song", "answerer", "dreamer"]
BEAT = np.array([1.8, 2.0, 2.2, 2.4])


@njit(cache=True)
def habit(h, big, last, mine, hit, n, up):
    """the wild one's next body. last: its body, mine: the player's last body, hit: it was hit just now, n: beat"""
    if big == 0:
        return 0
    if last < 0:
        return big
    y = -1
    if h == 0:  # stairs: up and down, step by step
        y = last + up[0]
        if y > big or y < 0:
            up[0] = -up[0]; y = last + up[0]
    elif h == 1:  # after a big body always a kitten, after the kitten the biggest it has
        y = big if last == 0 else 0
    elif h == 2:  # copycat: takes the body you have just had
        y = min(mine, big)
    elif h == 3:  # sulker: hit, it makes itself as big as it can; otherwise one smaller
        y = big if hit else last - 1
    elif h == 4:  # hider: hit, it hides as a kitten; otherwise one bigger
        y = 0 if hit else last + 1
    elif h == 5:  # careful: only one step at a time, up or down as it likes
        y = last + (1 if np.random.random() < 0.5 else -1)
        if y < 0 or y > big:
            y = 2 * last - y
    elif h == 6:  # song: the same three bodies again and again
        y = (big, 0, max(1, big - 1))[n % 3]
    elif h == 7:  # answerer: takes what would have beaten your last body
        y = (1, min(2, big), 0, 0)[mine]
    if y < 0 or y > big or y == last or h == 8:  # dreamer, and whenever the habit is not possible
        while True:
            y = np.random.randint(0, big + 1)
            if y != last:
                break
    return y


@njit(cache=True)
def fight(h, size, per, show, twice, big, P, players, games, seed, beat, power, mine, old):
    """returns win share, beats, stars taken, seconds, share of right answers"""
    np.random.seed(seed)
    r = np.zeros(5); up = np.zeros(1, np.int64)
    hits = 0.0
    for g in range(games):
        wmax, wst, last, hit, n = size, 0, -1, False, 0
        st = np.zeros((players, 3), np.int64); act = np.zeros(players, np.int64); out = 1 if mine == 1 else 3; hop = np.zeros(players, np.int64)
        song = h; wring = 0; ml = np.full(players, -1); free = np.zeros(players, np.int64)
        ring = np.zeros((players, 3), np.int64)
        up[0] = -1
        lastmine = 1
        while wmax >= 0 and act.min() < out and n < 60:
            if old and hit and wst == 0:  # an old one changes its habit with every body
                song = np.random.randint(0, 9)
            y = habit(song, wmax, last, lastmine, hit, n, up)
            T = beat[y] - show - (0.6 if twice and wmax > 0 and np.random.random() < 0.5 else 0.0)
            hit = False
            r[3] += beat[y]
            tie = False
            for p in range(players):
                a = act[p]
                if a >= out:
                    continue
                L = np.zeros(4, np.int64); c = 0
                for b in range(min(3, big) + 1):
                    if b != ml[p] or free[p]:
                        L[c] = b; c += 1
                t = P[0] + P[1] * np.random.normal()
                if big == 1:
                    t -= 0.2  # two bodies are quicker to choose from than four
                right = (t < T and np.random.random() < P[2]) or (song != 8 and song != 5 and np.random.random() < P[3] * (0.5 if old else 1.0))
                x = L[np.random.randint(c)]
                if right:
                    best = -2
                    for i in range(c):
                        if W[L[i], y] > best:
                            best = W[L[i], y]; x = L[i]
                    if best < 1 and y >= 2 and a < 2 and hop[p] < 2 and np.random.random() < P[5]:  # a friend hops in as a kitten
                        st[p, a], st[p, 2] = st[p, 2], st[p, a]
                        ring[p, a], ring[p, 2] = ring[p, 2], ring[p, a]
                        x = 0; hop[p] += 1
                w = W[x, y]
                hits += w > 0
                free[p] = 0
                if w == 0:
                    w = 1 if np.random.random() < P[4] else -1
                    free[p] = 1
                    tie = True
                r[4] += 1
                ring[p, a] += 1
                if w > 0 and old and wring >= 3:
                    wring = -99  # its power, once in every body: counted as one hit that did not happen
                elif w > 0:
                    wst += 1; hit = True
                elif power and ring[p, a] > 3 and ring[p, a] < 90:
                    ring[p, a] = 90  # any power, counted as one hit that did not happen
                else:
                    st[p, a] += 1; r[2] += 1
                    if st[p, a] >= 3:
                        act[p] += 1
                        free[p] = 1
                ml[p] = x
                lastmine = x
            last = y
            wring += 1
            while wmax >= 0 and wst >= (per if wmax > 0 else per - 1):  # a kitten has one star less; what is too much counts for the next body
                wst -= per if wmax > 0 else per - 1
                wmax -= 1
                wring = 0
            n += 1
        r[0] += wmax < 0; r[1] += n
    res = r / games
    res[4] = hits / r[4]
    return res


def avg(kind, name, players=1, per=None, games=1500, hs=range(9)):
    _, size, stars, show, twice, big, mine, old = kind
    return np.mean([fight(h, size, per or stars, show, twice, big, np.array(PLAYER[name]), players, games, 7 + h, BEAT, name != "new", mine, old)
                    for h in hs], 0)


#         name, its biggest body, stars a body, shows itself after (s), changes twice, my biggest body, my monsters, old
KINDS = [("kitten", 0, 3, .5, False, 1, 1, False), ("horse, 1 Big", 1, 2, .5, False, 1, 1, False),
         ("horse, first land", 1, 2, .5, False, 2, 1, False), ("house, first land", 2, 2, .5, False, 2, 1, False),
         ("horse, third land", 1, 2, .7, False, 2, 1, False), ("house, third land", 2, 2, .7, False, 2, 1, False),
         ("horse, last land", 1, 2, 1.0, False, 3, 1, False), ("house, last land", 2, 2, 1.0, False, 3, 1, False),
         ("old hill, first land", 3, 3, 1.0, False, 2, 3, True), ("old hill, third land", 3, 3, 1.3, False, 3, 3, True),
         ("old hill, last land", 3, 3, 1.6, True, 3, 3, True)]

if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "table"
    if what == "table":
        for k in KINDS:
            print(f"{k[0]:24s}", end="")
            for p in PLAYER:
                r = avg(k, p)
                print(f" | {p}: {r[0]:4.0%} {r[1]:4.1f} beats {r[3]:3.0f} s, lost stars {r[2]:.1f}, hits {r[4]:.0%}", end="")
            print(flush=True)
    if what == "habits":
        for k in (KINDS[3], KINDS[5], KINDS[7]):
            for p in PLAYER:
                print(f"{k[0]:24s} {p:9s}" + " ".join(f"{HABIT[h]} {avg(k, p, hs=[h])[0]:.0%}" for h in range(9)), flush=True)
    if what == "friends":
        for k in (KINDS[3], KINDS[9]):
            for n in (1, 2, 3, 4, 6):
                per = k[2]
                for q in sorted({per + n - 1, per + 2 * (n - 1)}):
                    print(f"{k[0]:24s} {n} players, {q} stars a body: " + "; ".join(f"{p} {a[0]:.0%} in {a[1]:.1f}" for p in PLAYER for a in [avg(k, p, n, q)]), flush=True)
    if what == "masher":  # taps wildly: never reads, never remembers, a tie is a coin toss; without a power, then with one
        for k in KINDS:
            PLAYER["new"] = PLAYER["masher"] = [0.2, 0.1, 0.0, 0.0, 0.5, 0.0]
            a, b = avg(k, "new"), avg(k, "masher")
            print(f"{k[0]:24s} {a[0]:4.0%} in {a[1]:4.1f} beats, with a power {b[0]:4.0%}", flush=True)
