"""How far apart whole teams are: python spread.py <files of teams.py ...>. Fits members and pairs, then asks every team
of a large random sample how often it beats an average one."""
from pairs import *
from teams import teams

if __name__ == "__main__":
    for cup in ("small", "great"):
        D = [np.load(f) for f in sys.argv[1:] if cup in f]
        PW, TR, y = (np.concatenate([d[k] for d in D]) for k in ("PW", "TR", "y"))
        a, b = one_hot(PW[:2], TR[:2])
        w, e = fit(lambda p, t: together(p, t)[:, :21], PW, TR, y, .01)
        print(f"{cup}, {len(y)} games: " + ", ".join(f"{NT[k][0]} {w[k]:+.1f}" for k in range(21)) + f" (error {e.mean():.1f})")
        w, e = fit(together, PW, TR, y, 300)
        P, T = teams(40000, np.random.default_rng(5))
        v = np.concatenate([together(P[i:i + 4000], T[i:i + 4000]) @ w for i in range(0, len(P), 4000)]) / 25
        q = np.sort(1 / (1 + np.exp(-v)))
        print(f"  random team against random team: the stronger one is given {np.maximum(q, 1 - q).mean():.0%} on average; "
              f"{np.mean((q > .4) & (q < .6)):.0%} of all pairings lie between 40 and 60 %; the most uneven of 40,000: {max(q[-1], 1 - q[0]):.0%}")
