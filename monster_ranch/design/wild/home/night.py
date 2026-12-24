"""Suction Night on paper: a yard with lanes, things, monsters, Muchlings and one to six pairs of hands.

    python night.py            all tables of NIGHT.md 11 (under a minute, no packages)
    python night.py 37         what comes in night 37: traits, lanes, waves

What is played: light is never made or lost, it is in a thing, in the air, in a sack or in the Baron's cart. A thing that has made
somebody laugh is out of breath; its light is not. A joke is not funny twice running. Who beats whom is the ring's rule.
What is simplified: a lane is a line from the fence (60) to the bell (0); a machine is a list of sizes asked at places.
"""
import random
import sys
import time
from math import log2

COST = [0, 1, 3, 8]
SPEED = [6.5, 5.0, 3.6, 2.2]  # studs a second, by size
BREATH = [4, 6, 9, 12]  # seconds a thing rests after its joke, by size
GROW = [0.2, 0.5, 1.0, 2.2]  # until it can do something again
REACH = [6, 10, 17, 60]  # studs along the lane; a house reaches the next lane near the middle, a hill all
MOST = [1, 3, 6, 40]  # how many one joke hits
LAUGHS = [1, 1, 2, 3]  # laughs until somebody rolls down the hill
TICK = 0.5
OLD = 12  # seconds until one telling of a joke is forgotten by the crowd; the fourth in a row makes nobody laugh
GAP = 50  # seconds from wave to wave

# act: push back, hold (seconds), slow (seconds at half speed), extra reach, extra targets
ACTS = {
    "bounce": (7, 0, 0, 0, 0), "slide": (10, 0, 0, 0, -1), "wet": (0, 0, 6, 0, 0), "roll": (4, 0, 0, 4, 1),
    "ring": (0, 1.5, 0, 3, 1), "throw": (14, 0, 0, 0, -2), "light": (0, 1, 0, 6, 0), "room": (0, 6, 0, -2, -1),
    "music": (0, 2.5, 0, 0, 1), "spin": (3, 2, 0, 0, 0), "leaf": (5, 0, 2, 0, 1), "hug": (0, 4, 0, 0, -1),
}
# power as a post: laugh, push, hold, slow, and what it does for the yard
POWERS = {
    "bolt": (1, 0, 0, 0, "breath"), "updraft": (1, 6, 3, 0, None), "copy": (1, 0, 0, 0, "again"),
    "comet": (2, 0, 0, 0, None), "bubble": (1, 0, 2, 0, "shield"), "float": (1, 0, 4, 0, None),
    "blackhole": (1, 0, 0, 0, "spill"), "slam": (1, 0, 1, 0, "cap"), "lasso": (1, 22, 0, 0, None),
    "cloud": (1, 0, 0, 7, None), "bloom": (1, 0, 0, 0, "breath"), "echo": (1, 0, 0, 0, "again"),
}
# kind: natural size, speed, what makes it laugh double, what does not work, first night
KINDS = {
    "Nib": (1, 1.0, "bounce", "hug", 1), "Pip": (0, 1.0, "slide", "roll", 1), "Tub": (2, 1.0, "wet", "spin", 2),
    "Vroom": (1, 1.7, "spin", "music", 3), "Snatch": (0, 1.3, "throw", "light", 4), "Dusty": (1, 0.9, "leaf", "wet", 5),
    "Drip": (0, 0.8, "light", "slide", 6), "Coat": (2, 0.9, "music", "leaf", 7), "Shh": (1, 0.8, "ring", "throw", 8),
    "Plug": (2, 0.7, "roll", "bounce", 9), "Doze": (2, 0.6, "room", "ring", 10), "Stamp": (1, 1.4, "slide", "room", 11),
    "Nephew": (2, 1.0, "hug", "slide", 12), "Same": (1, 1.0, None, None, 13),
}
# machine: what it asks for, in turn: lists of (size of the thing that answers)
MACHINES = [
    ("The Long Nose", [[0], [0], [0]]), ("Box in the box", [[0], [0], [2], [1]]), ("The wash", [[2, 2], [0]]),
    ("The stork", [[1, 1, 1, 1], [0]]), ("The fan", [[3], [0]]), ("The scales", [[1, 1], [2, 2]]),
    ("The organ", [[0], [1], [2], [1]]), ("The mirror", [[0], [1]]), ("The plughole", [[2], [2]]),
    ("The Baron's bath", [[0], [1], [2], [0, 1, 2]]),
]
# trait: speed, sight (seconds one sees ahead), breath, reach, growing, all of one size, extra lanes, how many come
TRAITS = {
    "plain": (1, 18, 1, 1, 1, None, 0, 1), "fog": (0.9, 7, 1, 1, 1, None, 0, 1), "snow": (0.75, 18, 1.3, 1, 1.5, None, 0, 0.7),
    "no moon": (1, 10, 1, 0.8, 1, None, 0, 1), "all kittens": (1, 18, 1, 1, 1, 0, 0, 1.2), "riding boots": (1, 18, 1, 1, 1, 1, 0, 0.6),
    "tail wind": (1.35, 18, 1, 1, 1, None, 0, 0.9), "sleepy yard": (0.85, 18, 1.5, 1, 1, None, 0, 1),
    "back door": (0.9, 14, 1, 1, 1, None, 2, 1), "tough crowd": (0.9, 18, 1, 1, 1, None, 0, 0.6),
}
FIXED = {}  # night -> names, for tests


def beats(a, b):
    return (a > b and not (b == 0 and a >= 2)) or (a == 0 and b >= 2)


def size_of(lights):
    return 3 if lights >= 8 else 2 if lights >= 3 else 1 if lights >= 1 else 0


def traits(night):
    if night in FIXED:
        return FIXED[night]
    rng = random.Random(night * 7919)
    count = 0 if night < 5 else 1 if night < 15 else 2 if night < 50 else 3
    return rng.sample([name for name in TRAITS if name != "plain"], count) or ["plain"]


def wave(w, night, rng, hands, lanes, only, many=1.0):
    """A wave out of rules: budget, form, kinds, sizes. Returns [(second, lane, kind, size)]."""
    step = (w - 1) % 5  # each night begins softly
    budget = (2.6 + 1.5 * log2(1 + w / 5)) * (0.7 + 0.1 * step) * (1 + 0.5 * (hands - 1)) * many
    known = [name for name, row in KINDS.items() if row[4] <= night]
    cast = rng.sample(known, min(len(known), 2 + (night >= 8) + (night >= 25)))
    if known[-1] not in cast and night <= 13:
        cast[0] = known[-1]  # who is new comes first
    form = rng.choice(["row", "pair", "feint", "crowd", "ladder", "late"])
    base, out, when = rng.randrange(lanes), [], 0.0
    window = 20.0
    while budget > 0 and len(out) < 40:
        kind = rng.choice(cast)
        size = KINDS[kind][0]
        if rng.random() < min(0.6, w / 300):
            size = rng.choice([0, 1, 1, 2])
        if kind == "Same":
            size = rng.choice([0, 1, 2])
        if only is not None:
            size = only
        lane = {"row": base, "pair": base + len(out) % 2, "crowd": rng.randrange(lanes), "ladder": base + len(out) // 3,
                "feint": base if when < 8 else base + lanes // 2, "late": base + (len(out) % 4 == 3)}[form] % lanes
        out.append((when, lane, kind, size))
        budget -= [0.55 if only is None else 0.8, 1.0, 1.4, 3][size]
        when += rng.uniform(0.3, 1.0) * window / (4 + budget)
    return out


class Thing:
    __slots__ = ("lane", "d", "act", "power", "size", "ready", "shield", "mine")

    def __init__(self, lane, d, act, power):
        self.lane, self.d, self.act, self.power = lane, d, act, power
        self.size, self.ready, self.shield, self.mine = 0, 0.0, 0.0, 0


class Muchling:
    __slots__ = ("kind", "born", "size", "lane", "d", "need", "last", "sack", "hold", "slow", "out", "at", "source")

    def __init__(self, kind, size, lane, tough):
        self.kind, self.born, self.size, self.lane, self.d = kind, size, size, lane, 60.0
        self.need, self.last, self.sack = LAUGHS[size] + tough, None, 0
        self.hold = self.slow = self.at = 0.0
        self.out, self.source = False, None


def yard(lanes, rng, acts, powers, each=8, posts=6):
    """Things along the ways, as a child would set them: anywhere. posts of them are monsters."""
    things, names = [], list(acts)
    rng.shuffle(names)
    for index in range(lanes * each):
        lane = index % lanes
        things.append(Thing(lane, 8 + (index // lanes) * 44 / (each - 1) + rng.uniform(-2, 2), names[index % len(names)], None))
    for thing, power in zip(rng.sample(things, min(posts, len(things))), rng.sample(list(powers) * 6, posts)):
        thing.power = power
    return things


def play(night, player, seed=0, lights=12, hands=1, acts=ACTS, powers=POWERS, endless=False, each=8, posts=6, count=None):
    """One night. Returns won, minutes, lights kept, moves, first wave lost."""
    rng = random.Random(seed * 1009 + night * 31 + 5)
    rows = [TRAITS[name] for name in traits(night)]
    fast = breath = reach = grow = 1.0
    sight, only, more, many = 18, None, 0, 1.0
    for row in rows:
        fast, sight, breath, reach, grow = fast * row[0], min(sight, row[1]), breath * row[2], reach * row[3], grow * row[4]
        only, more, many = row[5] if row[5] is not None else only, more + row[6], many * row[7]
    tough = "tough crowd" in traits(night)
    first = 5 * (night - 1) + 1
    lanes = min(6, (1 if first < 4 else 2 if first < 11 else 3 if first < 60 else 4 if first < 250 else 5) + more + (hands - 1) // 2)
    fast *= 1 + min(0.5, first / 900)
    things = yard(lanes, rng, acts, powers, each, posts)
    # The table is set: houses and horses spread over the ways, near the middle first. Everybody sets it the same.
    left = lights
    for want in (2, 1, 1, 2, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1):
        lane = min(range(lanes), key=lambda l: sum(COST[t.size] for t in things if t.lane == l))
        free = [t for t in things if t.lane == lane and t.size == 0]
        if COST[want] <= left and free:
            pick = free[len(free) // 2]
            pick.size, left = want, left - COST[want]
            pick.mine = lane % hands  # whose light it is: only she pulls it out again
    hand, cart, air = [0] * hands, 0, []  # hand: loose light round each rider; air: (when, thing, lights)
    hand[0] = left
    crowd, queue, now, w, moves, last_wave = [], [], 0.0, first, 0, first
    machine, asks, ask_till, grabs = None, [], 0.0, 0
    kept = None  # share of the light at home before the machine gave the rest back
    nights = 3 if night == 1 else 5  # waves; the first night is 90 seconds
    busy = [0.0] * hands
    rider = [[0, 0.0] for _ in range(hands)]  # lane, may bump again
    used = {}  # act -> times it was seen lately
    next_wave, done_waves = 4.0, 0
    react, slip, look = {"never": (9, 0, 0), "late": (2.6, 0.35, 5), "well": (1.5, 0.08, sight), "mash": (1.0, 1, sight)}[player]

    def loose(m):  # its sack bursts: the light goes back into the hand, or home if nobody moves it
        if m.sack:
            if player == "never" and m.source and m.source.size == 0:
                m.source.size = size_of(m.sack)
                m.source.ready = now + 2
                hand[0] += m.sack - COST[m.source.size]
            else:  # whoever is nearest: here whoever has the way
                hand[m.lane % hands] += m.sack
            m.sack = 0

    def joke(m, points, act):
        if m.kind == "Same" and act == m.last:
            return False
        if act == m.last or points <= 0:
            return False
        m.need -= points
        m.last = act
        return m.need <= 0

    while True:
        now += TICK
        # who comes
        if now >= next_wave and (endless or done_waves < nights):
            if done_waves % 5 == nights - 1:
                name, asks = MACHINES[0] if night == 1 else random.Random(w).choice(MACHINES[: min(10, 1 + night // 3)])
                asks = [list(a) for a in asks] + ([[random.Random(w + 1).choice([0, 1, 2])]] if night > 30 else [])
                machine, ask_till, grabs = name, now + 14, 0
                queue += [(now + a * 1.4, b, c, d) for a, b, c, d in wave(max(1, w // 2), night, rng, hands, lanes, only, many)]
            else:
                queue += [(now + a, b, c, d) for a, b, c, d in wave(w, night, rng, hands, lanes, only, many)]
            w, done_waves = w + 1, done_waves + 1
            next_wave = now + (20 if night == 1 else GAP)
        for row in [q for q in queue if q[0] <= now]:
            if len(crowd) < 40:
                crowd.append(Muchling(row[2], row[3], row[1], tough))
                queue.remove(row)
        for row in [a for a in air if a[0] <= now]:
            air.remove(row)
            thing = row[1]
            total = COST[thing.size] + row[2]
            thing.size = size_of(total)
            hand[thing.mine] += total - COST[thing.size]
        # what the yard does by itself
        for t in things:
            if t.ready > now:
                continue
            act = t.act
            far = (REACH[t.size] + (ACTS[act][3] if not t.power else 0)) * reach
            near = [m for m in crowd if beats(t.size, m.size) and not (m.hold > now + 3)
                    and (abs(m.d - t.d) <= far and (m.lane == t.lane or t.size == 3
                         or (t.size == 2 and t.d < 22 and abs(m.lane - t.lane) == 1)))]
            if not near:
                continue
            near.sort(key=lambda m: m.d)
            if t.power:
                laugh, push, hold, slow, extra = POWERS[t.power]
                hit = near[: MOST[t.size]]
                for m in hit:
                    m.d = min(58, m.d + push)
                    m.hold, m.slow = max(m.hold, now + hold), max(m.slow, now + slow)
                    if extra == "cap" and m.size > 1:
                        m.size = 1
                    if extra == "spill":
                        loose(m)
                    if joke(m, laugh, t.power):
                        loose(m)
                        crowd.remove(m)
                if extra in ("breath", "again", "shield"):
                    for other in things:
                        if other is not t and other.lane == t.lane and abs(other.d - t.d) < 12 + 6 * t.size:
                            if extra == "shield":
                                other.shield = now + 6
                            elif not other.power:
                                other.ready = min(other.ready, now + (1 if extra == "again" else 2))
                t.ready = now + BREATH[t.size] * breath * 1.25
                continue
            push, hold, slow, _, wide = ACTS[act]
            stale = used.get(act, 0)
            funny = [m for m in near if act != m.last and KINDS[m.kind][3] != act][: max(1, MOST[t.size] + (wide if t.size else 0))]
            if not funny:
                continue
            if count is not None:
                count[act] = count.get(act, 0) + len(funny)
                count[t.size] = count.get(t.size, 0) + len(funny)
            for m in funny:
                m.d = min(58, m.d + push)
                m.hold, m.slow = max(m.hold, now + hold), max(m.slow, now + slow)
                points = (2 if KINDS[m.kind][2] == act else 1) if stale < 3 else 0
                if joke(m, points, act):
                    loose(m)
                    crowd.remove(m)
            used[act] = stale + 1
            t.ready = now + BREATH[t.size] * breath
        for act in used:
            used[act] = max(0, used[act] - TICK / OLD)
        # what they do
        for m in list(crowd):
            if m.hold > now:
                continue
            pace = SPEED[m.size] * KINDS[m.kind][1] * fast * (0.5 if m.slow > now else 1) * TICK
            if m.out:
                m.d += pace * 1.2
                if m.d >= 60:
                    cart += m.sack
                    crowd.remove(m)
                continue
            goal = None
            for t in things:
                if t.lane == m.lane and t.size > 0 and t.shield < now and abs(t.d - m.d) <= 4:
                    goal = t
                    break
            if goal:
                m.at += TICK
                if m.at >= 1.8:  # one light sucked: the thing gets smaller, the Muchling larger
                    m.at = 0
                    was = COST[goal.size]
                    goal.size = size_of(was - 1) if was > 1 else 0
                    got = was - COST[goal.size]
                    m.sack += got
                    m.source = goal
                    m.size = max(m.born, size_of(COST[m.born] + m.sack))
                    m.need = max(m.need, LAUGHS[m.size])
                    if m.sack >= (1 if m.born == 0 else 2) or goal.size == 0:
                        m.out = True
                continue
            m.d -= pace
            if m.d <= 2:
                rest = [t for t in things if t.size > 0]
                if sum(hand) > 0:
                    hand[hand.index(max(hand))] -= 1
                    m.sack, m.out, m.d = m.sack + 1, True, 4
                elif rest:
                    m.lane, m.d = min(rest, key=lambda t: t.d).lane, 3
                    m.d = min(rest, key=lambda t: t.d).d + 3
                else:
                    m.out = True
        # the machine asks
        if asks:
            want, met = asks[0], 0
            for size in want:
                met += sum(1 for t in things if t.size == size and t.ready <= now) >= want.count(size)
            if met >= len(want) and now > ask_till - 11:
                for size in want:
                    free = [t for t in things if t.size == size and t.ready <= now]
                    if free:
                        free[0].ready = now + BREATH[size]
                asks.pop(0)
                ask_till = now + 14
                if not asks:  # it laughed: the cart tips over and all light rolls home
                    kept = (lights - cart) / lights
                    hand[0], cart = hand[0] + cart, 0
            elif now >= ask_till:  # it takes what it can get, and asks again
                big = max(things, key=lambda t: t.size)
                if big.size:
                    cart += COST[big.size] - COST[big.size - 1]
                    big.size -= 1
                ask_till, grabs = now + 10, grabs + 1
                if grabs == 4:  # full: it burps and rolls home
                    asks = []
        # the hands
        for index in range(hands):
            if crowd and rider[index][1] <= now:  # every player rides: one bump, whoever is nearest to a light
                m = min(crowd, key=lambda m: m.d if not m.out else 30 - m.d / 2)
                away = 0.6 if m.lane == rider[index][0] else 1.6
                rider[index] = [m.lane, now + 2.6 + away]
                if rng.random() < (0.75 if player != "mash" else 0.45) and m.size != 1:
                    if joke(m, 1, "rider"):
                        loose(m)
                        crowd.remove(m)
                elif m.size == 1:
                    m.hold = max(m.hold, now + 1)
            if player == "never" or busy[index] > now:
                continue
            busy[index] = now + react * rng.uniform(0.8, 1.25)
            if player == "mash":
                pick, size = rng.choice(things), rng.choice([0, 1, 2])
            else:
                pick = size = None
                best = 0.5  # less than half a laugh is not worth a hand
                if asks:
                    for size_ in asks[0]:
                        if sum(1 for t in things if t.size == size_ and t.ready <= now + 1) < asks[0].count(size_):
                            fresh = [t for t in things if t.size != size_ and t.ready <= now + 1]
                            if fresh:
                                pick = min(fresh, key=lambda t: abs(COST[t.size] - COST[size_]))
                                size, best = size_, 3.0
                                if ask_till - now < 7:
                                    best = 9.0
                coming = [m for m in crowd if m.hold < now + 2 and (m.d - 10) / (SPEED[m.size] * fast) < look]
                for t in things:
                    if t.ready > now + 1.5 or not coming:
                        continue
                    for s in (0, 1, 2, 3):
                        if s == t.size:
                            continue
                        lead = 0.5 + GROW[s] * grow + 0.12 * COST[s]
                        value = 0.0
                        for m in coming:
                            if m.lane != t.lane and s < 3:
                                continue
                            there = m.d + (1 if m.out else -1) * SPEED[m.size] * fast * lead
                            if beats(s, m.size) and abs(there - t.d) < REACH[s] * reach + 3 and t.act != m.last:
                                value += (2 if KINDS[m.kind][2] == t.act else 0 if KINDS[m.kind][3] == t.act else 1) * (1.6 if m.sack else 1)
                                if beats(t.size, m.size):
                                    value -= 1.2
                        value = min(value, MOST[s]) - 0.12 * COST[s] - (0.5 if hands > 1 and t.lane % hands != index % lanes % hands else 0)
                        if value > best:
                            pick, size, best = t, s, value
            if pick is None or size == pick.size:
                continue
            if rng.random() < slip:
                size = rng.choice([0, 1, 2])
            short = COST[size] - COST[pick.size]
            if short <= 0:
                hand[pick.mine] -= short
                pick.size = size
                pick.ready = max(pick.ready, now + GROW[size])
                moves += 1
                continue
            other = pick.size > 0 and pick.mine != index
            if other:
                short = COST[size]
            # pull it out of what is out of breath, or stands where nobody comes
            givers = sorted((t for t in things if t is not pick and t.size > 0 and t.mine == index),
                            key=lambda t: (t.ready <= now, any(m.lane == t.lane and beats(t.size, m.size) for m in crowd), COST[t.size]))
            for t in givers:
                if hand[index] >= short:
                    break
                if t.ready <= now and any(m.lane == t.lane and beats(t.size, m.size) and -6 < m.d - t.d < 40 for m in crowd):
                    continue  # it is just about to be funny there
                hand[index] += COST[t.size]
                t.size = 0
                busy[index] += 0.35
            if hand[index] >= short:
                hand[index] -= short
                if other:  # what was in it flies back to whoever poured it
                    hand[pick.mine] += COST[pick.size]
                    pick.size = 0
                pick.mine = index
                air.append((now + 0.5 + 0.12 * short, pick, short))
                pick.ready = max(pick.ready, now + 0.5 + 0.12 * short + GROW[size] * grow)  # nobody else pours into it now
                moves += 1
        have = sum(hand) + sum(COST[t.size] for t in things) + sum(a[2] for a in air)
        inside = sum(m.sack for m in crowd)
        assert have + inside + cart == lights, (have, inside, cart)
        if have + inside == 0:
            return False, now / 60, 0, moves, w - 1
        if not endless and done_waves == nights and not queue and not crowd and not asks:
            return True, now / 60, kept or have / lights, moves, w
        if endless and w - first > 995 or now > 60 * 60:
            return True, now / 60, have / lights, moves, w
        if not endless and now > 60 * 9:
            return have * 2 > lights, now / 60, have / lights, moves, w


BANDS = {"1-2": (1, 2), "3-5": (3, 4, 5), "6-12": (6, 8, 10, 12), "15-24": (15, 18, 21, 24), "30-42": (30, 34, 38, 42),
         "50-65": (50, 55, 60, 65), "90-105": (90, 95, 100, 105), "150-200": (150, 170, 190, 200)}


def many(nights, player, runs, **more):
    """Won of 100, light kept of 100, minutes, moves a minute."""
    rows = [play(night, player, seed, **more) for night in nights for seed in range(runs)]
    size, minutes = len(rows), sum(row[1] for row in rows)
    return [sum(row[0] for row in rows) / size * 100, sum(row[2] for row in rows) / size * 100, minutes / size,
            sum(row[3] for row in rows) / minutes, sorted(row[1] for row in rows)[size // 10], max(row[1] for row in rows)]


def show(night):
    rng = random.Random(night * 31 + 5)
    print("night", night, "waves", 5 * night - 4, "to", 5 * night, "traits:", ", ".join(traits(night)))
    only = next((TRAITS[t][5] for t in traits(night) if TRAITS[t][5] is not None), None)
    machine = MACHINES[0] if night == 1 else random.Random(5 * night).choice(MACHINES[: min(10, 1 + night // 3)])
    print("  machine:", machine[0], "asks for sizes", machine[1], "  (. kitten, - horse, = house, # hill)")
    for w in range(5 * night - 4, 5 * night + 1):
        rows = wave(w, night, rng, 1, 4, only)
        print(" ", w, " ".join(f"{a:.0f}s:{b + 1}:{c}{'.-=#'[d]}" for a, b, c, d in rows))


def line(name, cells):
    print(f"  {name:<22}" + "".join(f"{cell:>9}" for cell in cells), flush=True)


def tables():
    start = time.time()
    print("1. Alone, 12 lights: won of 100 / light kept of 100")
    line("night", BANDS)
    short = []
    for player in ("never", "mash", "late", "well"):
        rows = [many(nights, player, 5) for nights in BANDS.values()]
        line(player, [f"{row[0]:.0f}/{row[1]:.0f}" for row in rows])
        short.append((player, rows))
    for player, rows in short:
        line(player + ", minutes", [f"{row[2]:.1f}" for row in rows])
    line("well, moves a minute", [f"{row[3]:.0f}" for row in short[-1][1]])
    print("   shortest tenth and longest, night 3 on:", [(p, f"{min(r[4] for r in rows[1:]):.1f}", f"{max(r[5] for r in rows[1:]):.1f}")
                                                   for p, rows in short])
    print("2. Won of 100 by awake light and hands")
    for title, who, more in (("5 lights", "never well", {"lights": 5}), ("8 lights", "never well", {"lights": 8}),
                             ("24, nobody helps", "never", {"lights": 24}), ("56, nobody helps", "never", {"lights": 56}),
                             ("2 players, 18", "never late well", {"hands": 2, "lights": 18}),
                             ("6 players, 42", "never late well", {"hands": 6, "lights": 42})):
        for player in who.split():
            line(f"{title}: {player}", [f"{many(nights[::2], player, 5, **more)[0]:.0f}" for nights in BANDS.values()])
    print("3. Things of one act only (well): won/kept, nights 15-24")
    for name, more in [("mixed", {})] + [(a, {"acts": {a: ACTS[a]}}) for a in ACTS]:
        line(name, ["{:.0f}/{:.0f}".format(*many(BANDS[b], "well", 4, **more)) for b in ("15-24",)])
    print("   things on each way, mixed (never, late, well)")
    for each in (4, 8, 14):
        line(f"{each} things a way", ["{:.0f}/{:.0f}".format(*many(BANDS["15-24"], p, 4, each=each)) for p in ("never", "late", "well")])
    print("4. All monsters with one power (well): won/kept, nights 30-42")
    for name, more in [("mixed", {}), ("no monsters", {"posts": 0})] + [(p, {"powers": {p: POWERS[p]}}) for p in POWERS]:
        line(name, ["{:.0f}/{:.0f}".format(*many(BANDS[b], "well", 5, **more)) for b in ("30-42",)])
    print("5. One trait at night 30: won/kept, never, late, well; the acts and sizes that made most of the laughs (well)")
    for name in TRAITS:
        FIXED[30] = [name]
        count = {}
        cells = ["{:.0f}/{:.0f}".format(*many((30,), p, 10)) for p in ("never", "late", "well")]
        many((30,), "well", 10, count=count)
        acts = sorted((a for a in count if a in ACTS), key=lambda a: -count[a])[:3]
        whole = sum(count.get(size, 0) for size in range(4))
        line(name, cells)
        print(" " * 52, ", ".join(acts), " sizes", " ".join(f"{count.get(size, 0) / whole * 100:.0f}" for size in range(4)))
    FIXED.clear()
    print("6. Endless from wave 1: waves until the home is a doll's house, median of 8")
    for player in ("never", "mash", "late", "well"):
        line(player, [sorted(play(1, player, seed, endless=True)[4] for seed in range(8))[4]])
    print(f"{time.time() - start:.0f} s")


if __name__ == "__main__":
    if len(sys.argv) > 1:
        show(int(sys.argv[1]))
    else:
        tables()
