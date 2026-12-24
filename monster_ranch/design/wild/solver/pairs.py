"""Which members are better together, and what beats what: python pairs.py <files of teams.py ...>
Points of win chance of the team that has the pair, on top of what the two are worth alone."""
from ring_rules import *
import sys
import numpy as np

IU, JU = np.triu_indices(12, 1)
IT, JT = np.triu_indices(9, 1)


def one_hot(PW, TR):
    n = len(PW)
    a = np.zeros((n, 2, 3, 13), np.float32); b = np.zeros((n, 2, 3, 10), np.float32)
    i, q, m = np.ogrid[:n, :2, :3]
    a[i, q, m, PW] = 1; b[i, q, m, TR] = 1
    return a[..., 1:], b[..., 1:]


def together(PW, TR):
    a, b = one_hot(PW, TR); A, B = a.sum(2), b.sum(2)
    n = len(PW)
    d = lambda x: (x[:, 0] - x[:, 1]).reshape(n, -1)
    same = np.einsum("nqmi,nqmj->nqij", a, b)                      # power and trait on one monster
    mixed = A[:, :, :, None] * B[:, :, None, :] - same              # on two monsters of the team
    return np.concatenate([d(A), d(B), d(A[:, :, IU] * A[:, :, JU]), d(same), d(mixed), d(B[:, :, IT] * B[:, :, JT])], 1)


NT = [(p,) for p in POWERS[1:]] + [(t,) for t in TRAITS[1:]] + [(POWERS[i + 1], POWERS[j + 1]) for i, j in zip(IU, JU)] \
    + [(p + " in one body with", t) for p in POWERS[1:] for t in TRAITS[1:]] + [(p, t) for p in POWERS[1:] for t in TRAITS[1:]] \
    + [(TRAITS[i + 1], TRAITS[j + 1]) for i, j in zip(IT, JT)]


def against(PW, TR):
    a, b = one_hot(PW, TR); Z = np.concatenate([a.sum(2), b.sum(2)], 2)
    i, j = np.triu_indices(21, 1)
    v = Z[:, 0][:, i] * Z[:, 1][:, j] - Z[:, 1][:, i] * Z[:, 0][:, j]
    return np.concatenate([Z[:, 0] - Z[:, 1], v], 1)


ALL = POWERS[1:] + TRAITS[1:]
NA = [(x,) for x in ALL] + [(ALL[i], ALL[j]) for i, j in zip(*np.triu_indices(21, 1))]


def fit(f, PW, TR, y, l2):
    k = f(PW[:2], TR[:2]).shape[1]
    w = np.zeros(k); L = np.full(k, float(l2)); L[:21] = .01
    for _ in range(3):
        H = np.diag(L).astype(float); g = -L * w
        for i in range(0, len(y), 8000):
            x = f(PW[i:i + 8000], TR[i:i + 8000]).astype(float)
            q = 1 / (1 + np.exp(-x @ w))
            H += (x * (q * (1 - q))[:, None]).T @ x; g += x.T @ (y[i:i + 8000] - q)
        w += np.linalg.solve(H, g)
    return 25 * w, 25 * np.sqrt(np.diag(np.linalg.inv(H)))


if __name__ == "__main__":
    D = [np.load(f) for f in sys.argv[1:]]
    PW, TR, y = (np.concatenate([d[k] for d in D]) for k in ("PW", "TR", "y"))
    print(f"{len(y)} games")
    w, e = fit(together, PW, TR, y, 60)
    o = np.argsort(-w[21:]) + 21
    print("better together (points, error {:.1f}):".format(e[21:].mean()))
    for k in o[:26]:
        print(f"  {w[k]:+.1f}  {' + '.join(NT[k])}")
    print("worse together: " + ", ".join(f"{' + '.join(NT[k])} {w[k]:+.1f}" for k in o[-12:]))
    w, e = fit(against, PW, TR, y, 60)
    z = [(w[k], NA[k]) if w[k] > 0 else (-w[k], NA[k][::-1]) for k in range(21, len(w))]
    print("counters (points, error {:.1f}):".format(e[21:].mean()))
    for v, (x, q) in sorted(z, reverse=True)[:26]:
        print(f"  {v:+.1f}  {x} against {q}")
