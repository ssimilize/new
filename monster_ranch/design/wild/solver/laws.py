"""The turned rules of the cups (CALENDAR.md 3): is the best answer really another one than without the rule? One monster against one,
no powers, solved exactly: python laws.py   writes laws.json (the rows with an id) for systems/ring/tests/answers.py

For each rule and both cups: how the best player wins against somebody who plays as if there were no rule ("old"), and against one who
only presses anything; how many bodies the best answer really mixes (1 = the ring has become a script); how often the turn alone decides
(edge = win chance of whoever is a good body ahead after the first beat, 50 = nothing)."""
import json, os, sys
import numpy as np
from functools import lru_cache
from scipy.optimize import linprog

K, H, U, G = range(4)
BASE = np.array([[0, -1, 1, 1], [1, 0, -1, -1], [-1, 1, 0, -1], [-1, 1, 1, 0]])  # W[mine, its]
CATCH = BASE.copy(); CATCH[U, K], CATCH[K, U] = 1, -1  # no horse: the house catches the kitten, which only tickles the hill


class Law:
    def __init__(self, name, id=None, W=BASE, bodies=(0, 1, 2, 3), need=3, more=0, free=False, jelly=False):
        self.id = id
        self.name, self.W, self.bodies, self.need, self.more, self.free, self.jelly = name, W, bodies, need, more, free, jelly


def mix(M):
    """the best mix of the rows of M (what the row player wins), and its worth"""
    n, m = M.shape
    r = linprog(np.r_[np.zeros(n), -1], A_ub=np.c_[-M.T, np.ones(m)], b_ub=np.zeros(m), A_eq=np.r_[np.ones(n), 0][None], b_eq=[1],
                bounds=[(0, 1)] * n + [(None, None)], method="highs")
    x = np.clip(r.x[:n], 0, 1)
    return x / x.sum(), r.x[n]


class Game:
    def __init__(self, law, big):
        self.law, self.big = law, min(3, big + law.more)
        self.memo = {}

    def may(self, last, other):
        list_ = [b for b in self.law.bodies if b <= self.big]
        if last < 0 or last == other or self.law.free or self.law.jelly and other >= 0 and self.law.W[last, other] < 0:
            return list_
        return [b for b in list_ if b != last] or list_

    def solve(self, la, lb, sa, sb):
        """best mix of a, and its chance to win; s = stars got"""
        key = (la, lb, sa, sb)
        if key not in self.memo:
            A, B = self.may(la, lb), self.may(lb, la)
            M = np.array([[self.after(a, b, sa, sb, lambda *s: self.solve(*s)[2]) for b in B] for a in A])
            x, v = mix(M)
            self.memo[key] = (A, x, v)
        return self.memo[key]

    def after(self, a, b, sa, sb, worth):
        w, need = self.law.W[a, b], self.law.need
        win = 1.0 if sb + 1 == need else None
        lose = 0.0 if sa + 1 == need else None
        up = lambda: win if win is not None else worth(a, b, sa, sb + 1)
        down = lambda: lose if lose is not None else worth(a, b, sa + 1, sb)
        return up() if w > 0 else down() if w < 0 else 0.5 * (up() + down())

    def against(self, other):
        """the best player (a) against a fixed one: other(last of his, last of a, bodies) -> chances"""
        memo = {}

        def worth(la, lb, sa, sb):
            key = (la, lb, sa, sb)
            if key not in memo:
                A, x, _ = self.solve(la, lb, sa, sb)
                B = self.may(lb, la)
                y = other(lb, la, B)
                memo[key] = sum(p * q * self.after(a, b, sa, sb, worth) for a, p in zip(A, x) for b, q in zip(B, y) if p * q > 0)
            return memo[key]
        return worth(-1, -1, 0, 0)

    def reads(self, other):
        """whoever knows how that one plays: the best answer to it"""
        memo = {}

        def worth(la, lb, sa, sb):
            key = (la, lb, sa, sb)
            if key not in memo:
                B = self.may(lb, la)
                y = other(lb, la, B)
                memo[key] = max(sum(q * self.after(a, b, sa, sb, worth) for b, q in zip(B, y)) for a in self.may(la, lb))
            return memo[key]
        return worth(-1, -1, 0, 0)

    def table(self):
        out = {}
        for la in [-1] + [b for b in self.law.bodies if b <= self.big]:
            for lb in [-1] + [b for b in self.law.bodies if b <= self.big]:
                A, x, _ = self.solve(la, lb, 0, 0)
                row = [0.0] * 4
                for a, p in zip(A, x):
                    row[a] = round(float(p), 2)
                out[f"{la} {lb}"] = row
        return out


class Alone:
    """Rule 6: one monster does it all, five stars, and its power is ready again after every two beats. Which question changes is not the
    body but who is sent and when the power goes: three powers that need nothing to be remembered, exactly."""
    POWERS = ("none", "comet", "bubble", "copy")

    def __init__(self, p, q, need=5, again=(True, True), charge=3):
        self.p, self.q, self.need, self.again, self.charge, self.memo = p, q, need, again, charge, {}

    def acts(self, last, other, c, power):
        list_ = [(b, False) for b in range(4) if last < 0 or last == other or b != last]
        if power != "none" and c == self.charge and (power != "copy" or last >= 0):
            list_ += [(b, True) for b, _ in list_]
        return list_

    def next(self, c, used, again):
        return (0 if again else -1) if used else c if c < 0 else min(self.charge, c + 1)

    def solve(self, *s):
        if s not in self.memo:
            la, lb, sa, sb, ca, cb = s
            if sa >= self.need or sb >= self.need:
                self.memo[s] = (None, None, 0.0 if sa >= self.need else 1.0)
                return self.memo[s]
            A, B = self.acts(la, lb, ca, self.p), self.acts(lb, la, cb, self.q)
            M = np.array([[self.after(s, a, b) for b in B] for a in A])
            x, v = mix(M)
            self.memo[s] = (A, x, v)
        return self.memo[s]

    def after(self, s, a, b, worth=None):
        worth = worth or (lambda *s: self.solve(*s)[2])
        la, lb, sa, sb, ca, cb = s
        (x, u), (y, w) = a, b
        won = BASE[x, y]
        if u and self.p == "copy" and not (w and self.q == "copy") and BASE[la, y] > 0:
            won = min(1, won + 1)
        if w and self.q == "copy" and not (u and self.p == "copy") and BASE[lb, x] > 0:
            won = max(-1, won - 1)
        na, nb = self.next(ca, u, self.again[0]), self.next(cb, w, self.again[1])
        up = 0 if w and self.q == "bubble" else 2 if u and self.p == "comet" else 1
        down = 0 if u and self.p == "bubble" else 2 if w and self.q == "comet" else 1
        win = lambda: worth(x, y, sa, sb + up, na, nb)
        lose = lambda: worth(x, y, sa + down, sb, na, nb)
        return win() if won > 0 else lose() if won < 0 else 0.5 * (win() + lose())

    def worth(self):
        return self.solve(-1, -1, 0, 0, 0, 0)[2]

    def against_old(self, table):
        """the best player against one who takes the bodies of the plain ring, uses the power once as soon as it is ready, and never looks again"""
        memo = {}

        def worth(la, lb, sa, sb, ca, cb, used):
            key = (la, lb, sa, sb, ca, cb, used)
            if sa >= self.need or sb >= self.need:
                return 0.0 if sa >= self.need else 1.0
            if key not in memo:
                A, x, _ = self.solve(la, lb, sa, sb, ca, cb)
                B = self.acts(lb, la, cb, self.q)
                now = not used and any(u for _, u in B)
                B = [one for one in B if one[1] == now]
                y = np.array([table[f"{lb} {la}"][b] for b, _ in B])
                y = y / y.sum() if y.sum() > 0 else np.ones(len(B)) / len(B)
                memo[key] = sum(i * j * self.after(key[:6], a, b, lambda *s: worth(*s, used or now))
                                for a, i in zip(A, x) for b, j in zip(B, y) if i * j > 1e-9)
            return memo[key]
        return worth(-1, -1, 0, 0, 0, 0, False)


COST = (0, 1, 3, 8)


class More:
    """The laws that remember something. ice: whoever was hit is that body in the next beat, too. glass: the last body stands beside her
    and hits what it beats. purse: each body costs its lights in every beat, and nobody gets new ones."""

    def __init__(self, big=2, need=3, ice=False, glass=False, purse=None):
        self.big, self.need, self.ice, self.glass, self.purse, self.memo = big, need, ice, glass, purse, {}
        self.begin = (-1, -1, 0, 0, 0, purse, purse)  # last bodies, stars, who was hit (-1 a, 1 b), purses

    def limit(self, purse):
        return self.big if purse is None else max(b for b in range(self.big + 1) if COST[b] <= purse)

    def acts(self, last, other, hit, purse):
        list_ = list(range(self.limit(purse) + 1))
        if self.ice and hit and last >= 0:
            return [last]
        return [b for b in list_ if last < 0 or last == other or b != last] or list_

    def both(self, key):
        la, lb, _, _, hit, pa, pb = key
        return self.acts(la, lb, hit < 0, pa), self.acts(lb, la, hit > 0, pb)

    def after(self, key, a, b, worth):
        la, lb, sa, sb, _, pa, pb = key
        ga = int(self.glass and la >= 0 and BASE[la, b] > 0)
        gb = int(self.glass and lb >= 0 and BASE[lb, a] > 0)

        def with_(won):
            x, y = min(sa + gb + (won < 0), self.need), min(sb + ga + (won > 0), self.need)
            if x == self.need or y == self.need:
                return 0.5 if x == y else float(y == self.need)
            hit = int(np.sign(won))  # also in a tie: the tap has hit
            return worth((a, b, x, y, hit, None if pa is None else pa - COST[a], None if pb is None else pb - COST[b]))
        won = BASE[a, b]
        return with_(won) if won else 0.5 * (with_(1) + with_(-1))

    def solve(self, key):
        if key not in self.memo:
            A, B = self.both(key)
            M = np.array([[self.after(key, a, b, lambda k: self.solve(k)[2]) for b in B] for a in A])
            x, v = mix(M) if M.size > 1 else (np.ones(1), M[0, 0])
            self.memo[key] = (A, x, v)
        return self.memo[key]

    def turned(self, key):
        la, lb, sa, sb, hit, pa, pb = key
        return lb, la, sb, sa, -hit, pb, pa

    def against(self, table, knows):
        """the best player against one who plays as in the plain ring; knows: whoever knows that this one does"""
        memo = {}

        def worth(key):
            if key not in memo:
                A, B = self.both(key)
                y = np.array([table[f"{key[1]} {key[0]}"][b] for b in B])
                y = y / y.sum() if y.sum() > 0 else np.ones(len(B)) / len(B)
                each = [sum(q * self.after(key, a, b, worth) for b, q in zip(B, y) if q > 0) for a in A]
                memo[key] = max(each) if knows else float(np.dot(each, self.solve(key)[1]))
            return memo[key]
        return 100 * worth(self.begin)

    def table(self):
        """{ "largest it can be, largest the other can be": { "its last, the other's last": mix } }, as often as two best players come there
        who do anything in one beat of ten: a champion has to know as well where only a bad player leads him"""
        now, sums = {self.begin: 1.0}, {}
        while now:
            then = {}
            for key, p in now.items():
                (A, x, _), (B, y, _) = self.solve(key), self.solve(self.turned(key))
                for who, acts, q in ((key, A, x), (self.turned(key), B, y)):
                    if len(acts) < 2:
                        continue  # nothing to choose: in the row it would look like a wish
                    at = sums.setdefault(f"{self.limit(who[5])}{self.limit(who[6])}", {}).setdefault(f"{who[0]} {who[1]}", np.zeros(4))
                    for b, share in zip(acts, q):
                        at[b] += p * share
                for a, i in zip(A, 0.9 * x + 0.1 / len(x)):
                    for b, j in zip(B, 0.9 * y + 0.1 / len(y)):
                        if p * i * j > 1e-7:
                            def go(k, share=p * i * j):
                                then[k] = then.get(k, 0) + share * (0.5 if BASE[a, b] == 0 else 1)
                                return 0.0
                            self.after(key, a, b, go)
            now = then
        return {pair: {last: [round(float(q), 2) for q in row / row.sum()] for last, row in sorted(rows.items())} for pair, rows in sorted(sums.items())}


LAWS = [
    Law("plain"),
    Law("small", W=-BASE),
    Law("small, hill for all", "small", W=-BASE, more=1),
    Law("horseless, only gone", bodies=(0, 2, 3)),
    Law("horseless, house catches", W=CATCH, bodies=(0, 2, 3)),
    Law("horseless, hill for all", "horseless", W=CATCH, bodies=(0, 2, 3), more=1),
    Law("jelly", "jellies", jelly=True),
    Law("jelly, hill for all", jelly=True, more=1),
    Law("nobody must change", free=True),
    Law("alone, five stars", need=5),
]

if __name__ == "__main__":
    result = {}
    for law in LAWS:
        for big in (2, 3):
            game, plain = Game(law, big), Game(LAWS[0], min(3, big + law.more))
            old_table = plain.table()

            def old(last, its, list_):
                y = np.array([old_table[f"{last if last in (-1, 0, 1, 2, 3) else -1} {its}"][b] for b in list_])
                return y / y.sum() if y.sum() > 0 else np.ones(len(list_)) / len(list_)

            anything = lambda last, its, list_: np.ones(len(list_)) / len(list_)
            table = game.table()
            mixed, script = [], 0
            seen = {(-1, -1): 1.0}  # how often each pair of last bodies comes up between two best players
            total = {}
            for _ in range(6):
                new = {}
                for (la, lb), p in seen.items():
                    A, x, _ = game.solve(la, lb, 0, 0); B, y, _ = game.solve(lb, la, 0, 0)
                    total[la, lb] = total.get((la, lb), 0) + p
                    for a, i in zip(A, x):
                        for b, j in zip(B, y):
                            if i * j > 1e-9:
                                new[a, b] = new.get((a, b), 0) + p * i * j
                seen = new
            weight = sum(total.values())
            many = sum(p * np.exp(-sum(q * np.log(q) for q in game.solve(la, lb, 0, 0)[1] if q > 1e-9)) for (la, lb), p in total.items()) / weight
            print(f"{law.name:26s} {'small' if big == 2 else 'great'} cup   against old: {100*game.against(old):5.1f}   knows old: {100*game.reads(old):5.1f}"
                  f"   against anything: {100*game.against(anything):5.1f}   bodies really mixed: {many:4.2f}")
            if law.id:
                result.setdefault(law.id, {})[str(min(3, big + law.more))] = table
    print()
    for id_, how in (("frost", dict(ice=True)), ("pairs", dict(glass=True, need=5)), ("burn", dict(purse=8))):
        for big in (2, 3):
            game, table = More(big, **how), Game(LAWS[0], big).table()
            print(f"{id_:26s} {'small' if big == 2 else 'great'} cup   against old: {game.against(table, False):5.1f}   knows old: {game.against(table, True):5.1f}")
            rows = game.table()
            if id_ != "burn":
                result.setdefault(id_, {})[str(big)] = rows[f"{big}{big}"]
            elif big == 3:
                result[id_] = rows
    json.dump(result, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "laws.json"), "w", newline="\n"), indent=1)
    print("\nalone: five stars, the power is ready after two beats, again and again. Row against column, percent; then three stars and one use after three")
    for need, again, charge in ((5, True, 2), (3, False, 3)):
        for p in Alone.POWERS:
            row_ = [100 * Alone(p, q, need, (again, again), charge).worth() for q in Alone.POWERS]
            print(f"  {need} stars  {p:7s}", " ".join(f"{v:5.1f}" for v in row_), f"  mean {np.mean(row_):5.1f}")
    for p in Alone.POWERS[1:]:
        print(f"  {p}: against whoever plays as always: {100 * Alone(p, p, 5, (True, True), 2).against_old(plain.table()):.1f}")
