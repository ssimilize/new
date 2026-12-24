"""Work at home, played on paper (goes with WORK.md). No packages. Runs in well under a minute:  python work.py

What is taken from NUMBERS.md 6: crews by step, hours of the lamp (store), costs of the steps, home Big, pace 1/2/5/12.
What is a guess: how often a thing is wanted (WISH), how many minutes of play it is part of (the third number), moods, who
plays how. So this shows whether the machine holds together. It does not show whether it is a pleasure.
"""
import random
from collections import Counter, defaultdict

PLACES = "garden mill oven fetch press dye tower collector dynamo post copier rain".split()
TAKES = {"oven": ("garden", "mill"), "press": ("fetch",), "dye": ("fetch",)}
NAMES = ("kitten", "horse", "house", "hill")
COST = (0, 1, 3, 8)
PACE = (1, 2, 5, 12)            # armfuls an hour into the crate, or blocks out of the press
TIME = (1 / 3, 2 / 3, 3, 8)     # hours for one piece
NEED = (1, 3, 8, 20)            # armfuls of each thing it takes
SHELF = (3, 6)                  # uses that hang on the shelf: three fine things, two sets of three
CREW = (2, 3, 4, 5, 6, 7, 8, 9, 10, 12)
LAMP = (2, 3, 4, 5, 6, 7, 8, 9, 10, 12)
STEP_STARS = (300, 900, 2000, 4000, 7000, 11000, 16000, 24000, 36000)
STEP_RAW = (20, 60, 120, 0, 0, 0, 0, 0, 0)
STEP_BLOCKS = (0, 0, 0, 67, 109, 160, 234, 334, 510)  # units of NUMBERS 6 / 3, a block holds three
MEANT = (0.42, 1.2, 2.5, 5, 9, 15, 24, 40, 65)

# place: name, wanted so often an hour played (house, hill: weight), minutes of play it is part of, stays = True: not used up
WISH = {
    "garden": (("scent flower", .5, 2), ("basket of fruit", .8, 1.5), ("beanstalk", 2, 6, False), ("pumpkin to live in", 1, 25, True)),
    "mill": (("pinwheel", .45, 3), ("three gliding leaves", .55, 2), ("bellows", 1.5, 6, True), ("balloon", 1.5, 20, False)),
    "oven": (("lace biscuit", .5, 3), ("tray of buns", .4, 5), ("party cake", 3, 8, False), ("cake to live in", 1, 25, True)),
    "fetch": (("egg cap", .5, 3), ("cart", .35, 6), ("great hammock", 1.5, 6, True), ("island on a rope", 1, 30, True)),
    "press": (("medal", .2, 3), ("twelve dominoes", .4, 4), ("giant spring", 1.5, 6, True), ("bridge", 1, 15, False)),
    "dye": (("pot of dye", .3, 3), ("war paint", .55, 2), ("paint fountain", 1.5, 6, True), ("new colour for the hill", 1, 20, False)),
    "tower": (("lullaby shell", .3, 5), ("three fanfares", .5, 2), ("dinner bell", 2, 8, False), ("horn", 1.2, 15, False)),
    "collector": (("lost button", .35, 4), ("three stardusts", .55, 2), ("hole in a net", 1.8, 6, False), ("moon of your own", 1, 25, True)),
    "dynamo": (("glow-worm", .5, 2), ("string of lights", .25, 5), ("thunder ball", 1.8, 6, False), ("big wheel", 1, 25, True)),
    "post": (("invitation", .3, 4), ("three parcels", .3, 4), ("flying chest", 1.2, 8, True), ("camp in the air", 1.4, 20, False)),
    "copier": (("paper me", .35, 3), ("three of a kind", .4, 4), ("mirror", 1.2, 8, True), ("home in a glass ball", 1, 15, True)),
    "rain": (("dew drop", .4, 3), ("three watering cans", .3, 4), ("bath cloud", 1.5, 6, False), ("weather on a string", 1.5, 15, False)),
}

OFTEN = [1.0]                   # all small wishes so many times as often: is the picture still the same when the guess is wrong?

PLAYERS = {
    #          sessions (hour, minutes)      knows tomorrow, joins in, treat, friend beside, near, own power
    "lazy": dict(day=((18, 15),), know=0, join=1, treat=.1, pal=.2, near=.4, own=.4),
    "regular": dict(day=((16, 26), (20, 26)), know=.6, join=2, treat=.5, pal=.5, near=.6, own=.8),
    "clever": dict(day=((16, 26), (20, 26)), know=.9, join=3, treat=1, pal=1, near=1, own=1),
}


class Spot:
    def __init__(s):
        s.size = None
        s.work = 0.0            # share of the piece that is begun
        s.table = None          # the one finished work that lies there: (place, size)
        s.kept = False          # its last great work still stands beside it, small: only the crate is filled
        s.crate = 0.0
        s.speed = 1.0


class Home:
    def __init__(h, who, seed, force=None, only=None):
        h.p, h.name, h.rng = PLAYERS[who], who, random.Random(seed)
        h.force, h.only = force, only
        h.spots = {id: Spot() for id in PLACES}
        h.built = ["mill", "garden"]
        order = PLACES[2:5] + h.rng.sample(PLACES[5:], len(PLACES) - 5)
        h.order = order if who != "lazy" else PLACES[2:]
        h.step, h.hours, h.stars, h.raw, h.purse = 1, 0.0, 0.0, 0.0, 0.0
        h.blocks = 0.0
        h.shelf = Counter()     # uses of small things
        h.great = Counter()     # great works in the pocket or the yard
        h.made, h.used, h.wanted, h.minutes = Counter(), Counter(), Counter(), Counter()
        h.byday, h.reached = defaultdict(float), {}
        h.idle = h.worked = h.wall = 0
        h.evenings = Counter()
        h.open = []             # great wishes that wait
        h.lit = h.lights_seen = 0
        h.wait_blocks = {}

    def families(h):
        return int(min(36, 1 + 3 * min(h.hours, 1) + 2.5 * max(0, h.hours - 1)))

    def lights(h):
        whole = h.families() + 2 * h.step
        return whole if h.hours < 3 else int(whole * .5)      # the other half stands in the yard (BUILDING.md: a third to a half works)

    # ---- nobody plays: everybody works
    def away(h, hours):
        lamp, dt, t = LAMP[h.step - 1], .1, 0
        crew = [id for id in h.built if h.spots[id].size is not None]
        rain, dyn = "rain" in crew, "dynamo" in crew
        fast = set([c for c in crew if c != "dynamo"][:2]) if dyn else ()
        while t < hours:
            busy = False
            for id in crew:
                s = h.spots[id]
                on = t < lamp
                poured = (s.table or 0) >= 2     # her Big is in her work, she sleeps on it
                speed = s.speed * (1.5 if id in fast else 1) * (2 if rain and id == "garden" else 1)
                if on and not poured and id in ("garden", "mill", "fetch"):
                    room = 1.5 * PACE[s.size] * lamp + 12
                    s.crate = min(room, s.crate + PACE[s.size] * speed * dt)
                if on and not poured and id == "press" and h.step >= 3:
                    n = min(PACE[s.size] * speed * dt, h.spots["fetch"].crate)
                    h.spots["fetch"].crate -= n
                    h.blocks += n
                if s.table is not None or s.kept or not on and s.work <= 0:
                    continue            # one work each time, then she sits beside it (or, a great one, on top of it)
                busy = True
                share = speed * dt / TIME[s.size]
                n = NEED[s.size] * share
                if any(h.spots[what].crate < n for what in TAKES.get(id, ())):
                    share *= .5         # a crate is empty: she goes and picks for herself, twice as long
                else:
                    for what in TAKES.get(id, ()):
                        h.spots[what].crate -= n
                s.work += share
                if s.work >= 1:
                    s.work, s.table = 0, s.size
                    h.made[WISH[id][s.size][0]] += 1
            t += dt
            if not busy and t > lamp:
                break

    # ---- an evening or an afternoon at home and outside
    def fetch(h):
        for id in h.built:
            s = h.spots[id]
            h.worked += s.size is not None
            if s.table is None:
                continue
            thing = WISH[id][s.table][0]
            if s.table >= 2:
                h.great[thing] += 1
            elif h.shelf[thing] + (1, 3)[s.table] <= SHELF[s.table]:
                h.shelf[thing] += (1, 3)[s.table]
            else:
                h.idle += 1         # no hook is free: it stays on the table, she has time to play
                continue
            s.table = None

    def day_wishes(h, minutes):
        """What tomorrow holds: rows (place, size)."""
        rng, out, hours = h.rng, [], minutes / 60
        for id in PLACES:
            for size in (0, 1):
                n, rate = 0, WISH[id][size][1] * hours * OFTEN[0]
                while rng.random() < rate / (1 + rate) and n < 3:
                    n += 1
                out += [(id, size)] * n
        if h.hours + hours > 2:
            houses = [WISH[id][2] for id in PLACES]
            pick = lambda n: rng.choices(range(12), [row[1] for row in houses], k=n)
            if rng.random() < (1 / 3 if minutes > 20 else 1 / 5):      # a Suction Night
                out += [(PLACES[i], 2) for i in set(pick(3))]
            if rng.random() < .3:                                      # a party, a wall too high, somebody to impress
                out += [(PLACES[i], 2) for i in pick(1)]
        return out

    def play(h, minutes, wishes):
        h.fetch()
        # Joining in: 20 to 40 seconds each, one small piece at once.
        for _ in range(h.p["join"]):
            want = [w for w in wishes if w[1] < 2 and w[0] in h.built and h.shelf[WISH[w[0]][w[1]][0]] < 1]
            id, size = h.rng.choice(want) if want and h.p["know"] else (h.rng.choice(h.built), h.rng.randint(0, 1))
            thing = WISH[id][size][0]
            h.made[thing] += 1
            h.shelf[thing] = min(SHELF[size], h.shelf[thing] + (1, 3)[size])
        day = int(h.now // 24)
        for id, size in wishes:
            thing = WISH[id][size][0]
            h.wanted[thing] += 1
            if size < 2 and h.shelf[thing] >= 1:
                h.shelf[thing] -= 1
            elif size == 2 and h.great[thing] >= 1:
                h.great[thing] -= not WISH[id][size][3]
            else:
                continue
            h.credit(thing, WISH[id][size][2], day)
        for wish in list(h.open):       # a great thing somebody is waiting for
            thing = WISH[wish][3][0]
            if h.great[thing] >= 1:
                h.great[thing] -= 1
                h.open.remove(wish)
                h.credit(thing, WISH[wish][3][2], day)
        h.hours += minutes / 60
        h.stars += minutes * 90 * .32
        h.purse += minutes * 90 * .10
        h.raw += minutes * 2
        h.grow()

    def credit(h, thing, minutes, day):
        h.used[thing] += 1
        h.minutes[thing] += minutes
        h.byday[day] += minutes

    def grow(h):
        while h.step < 10:
            k = h.step - 1
            if h.stars < STEP_STARS[k] or h.raw < STEP_RAW[k]:
                break
            if h.blocks < STEP_BLOCKS[k]:
                h.wait_blocks.setdefault(h.step + 1, h.hours)
                break
            h.stars -= STEP_STARS[k]
            h.raw -= STEP_RAW[k]
            h.blocks -= STEP_BLOCKS[k]
            h.step += 1
            h.reached[h.step] = h.hours
        while h.order and h.purse >= 150 * len(h.built):
            h.purse -= 150 * len(h.built)
            h.built.append(h.order.pop(0))

    # ---- who is big at home tonight, for what I want tomorrow?
    def evening(h, wishes, last):
        p, rng = h.p, h.rng
        left, crew = h.lights(), {}
        hills, houses = 1 + int(h.hours / 2), 1 + int(h.hours * .9)       # who can hold so much by now
        most = CREW[h.step - 1]
        if last and len(h.open) < 1 + (h.hours > 10) and (rng.random() < .6 or not h.evenings["set"]) and h.hours > .5:
            have = lambda id: WISH[id][3][3] and h.used[WISH[id][3][0]] >= 1 + h.hours / 40
            pick = [id for id in h.built if id not in h.open and not have(id)] or list(h.built)
            wish = "oven" if h.hours < 1.5 and "oven" in h.built else rng.choices(pick, [WISH[id][3][1] for id in pick])[0]
            h.open.append(wish)
            h.wanted[WISH[wish][3][0]] += 1

        def put(id, size):
            nonlocal left, hills, houses
            if h.force is not None:
                size = h.force
            if h.only and id not in h.only:
                return False
            if id not in h.built or id in crew or len(crew) >= most:
                return False
            if size == 3 and hills < 1:
                size = 2
            if size == 2 and houses < 1:
                size = 1
            while COST[size] > left:
                size -= 1
            crew[id] = size
            left -= COST[size]
            hills -= size == 3
            houses -= size == 2
            for feeder in TAKES.get(id, ()):
                if size >= 1:
                    put(feeder, 1)
            return True

        if h.name == "lazy" and h.force is None:
            # Same as yesterday. Once a week she looks round; else the friends who can, volunteer.
            if h.evenings["set"] % 7 == 0 or not h.kept:
                h.kept = [(id, rng.choice((1, 1, 2, 3))) for id in rng.sample(h.built, len(h.built))]
            for id, size in h.kept:
                put(id, size)
        else:
            known = [w for w in wishes if rng.random() < p["know"]]
            short = h.step < 10 and STEP_BLOCKS[h.step - 1] > h.blocks and "press" in h.built
            hot = short and h.stars > .55 * STEP_STARS[h.step - 1]
            if hot:
                put("fetch", 2)
                put("press", 2)
                h.evenings["stones"] += last
            if last:
                for id in h.open:
                    if not h.great[WISH[id][3][0]]:
                        put(id, 3)
            for id, size in sorted(known, key=lambda w: -WISH[w[0]][w[1]][2]):
                thing = WISH[id][size][0]
                if (h.great if size == 2 else h.shelf)[thing] < 1:
                    put(id, size)
        if h.name != "lazy" and h.force is None:       # lights left over: a great thing she does not have yet
            for id in rng.sample(h.built, len(h.built)):
                if left >= 6 and not h.great[WISH[id][2][0]] and rng.random() < p["know"]:
                    put(id, 2)
        for id in sorted(h.built, key=lambda i: h.shelf[WISH[i][1][0]] / 3 + h.shelf[WISH[i][0][0]] + rng.random()):
            put(id, 1 if h.shelf[WISH[id][1][0]] <= h.shelf[WISH[id][0][0]] * 2 else 0)
        h.evenings["set"] += 1
        if last:
            top = max(crew.values(), default=0)
            h.evenings[NAMES[top]] += 1
            for z in set(crew.values()):
                h.evenings["with " + NAMES[z]] += 1
        for id in PLACES:
            s = h.spots[id]
            if s.table is not None and s.size != crew.get(id) and crew.get(id) is not None:
                s.table = None      # somebody else begins here: the old piece goes on the wall by the gate, for whoever walks past
                h.wall += 1
            s.size = crew.get(id)
            s.work, s.kept = 0, False
            if s.size is None:
                continue
            thing = WISH[id][s.size][0]
            if s.size >= 2 and WISH[id][s.size][3] and h.great[thing]:
                s.kept = True
            own = rng.random() < p["own"] * (1 - (1 - h.families() / 36) ** 3)
            notes = 2 * own + sum(rng.random() < p[k] for k in ("treat", "pal", "near"))
            s.speed = 1 + .25 * min(4, notes)

    kept = None

    def run(h, days):
        day = h.p["day"]
        h.now = day[0][0]
        plan = h.day_wishes(day[0][1])
        # The first evening is one piece of 60 minutes for everybody (lands/toon.md 8).
        for part in range(4):
            h.play(15, plan if not part else [])
        for d in range(days):
            for i, (hour, minutes) in enumerate(day):
                if d or i:
                    h.play(minutes, plan)
                last = i == len(day) - 1
                nxt = day[0] if last else day[i + 1]
                plan = h.day_wishes(nxt[1])
                h.evening(plan, last)
                gap = (24 - hour + nxt[0] if last else nxt[0] - hour) - minutes / 60
                h.away(gap)
                h.now += gap + minutes / 60
        return h


def many(who, days, n=24, **k):
    return [Home(who, seed, **k).run(days) for seed in range(n)]


def mean(rows, fn):
    rows = [fn(r) for r in rows]
    rows = [r for r in rows if r is not None]
    return sum(rows) / len(rows) if rows else None


def show(x, n=1):
    return "-" if x is None else f"{x:.{n}f}"


def by_size(h, table, size):
    return sum(table[WISH[id][size][0]] for id in PLACES)


if __name__ == "__main__":
    print("1. Home steps, reached after hours played (NUMBERS 6 says)")
    long = {who: many(who, 80 if who != "lazy" else 280, 8) for who in PLAYERS}
    print("step  meant  " + "  ".join(f"{w:>8}" for w in PLAYERS))
    for s in range(2, 11):
        print(f"{s:>4}  {MEANT[s - 2]:>5}  " + "  ".join(f"{show(mean(long[w], lambda r: r.reached.get(s))):>8}" for w in PLAYERS))
    for w in PLAYERS:
        waits = Counter(s for r in long[w] for s in r.wait_blocks)
        print("  waited for stones:", w, {s: f"{n}/8" for s, n in sorted(waits.items())})

    print("\n2. Thirty days")
    rows = {who: many(who, 30) for who in PLAYERS}
    print("player    hours  step  crew  places  made  used  idle  wishes met: kitten horse house hill   minutes a day")
    for who, r in rows.items():
        met = [mean(r, lambda h: 100 * by_size(h, h.used, z) / max(1, by_size(h, h.wanted, z))) for z in range(4)]
        print(f"{who:<9} {mean(r, lambda h: h.hours):>5.1f} {mean(r, lambda h: h.step):>5.1f} {mean(r, lambda h: CREW[h.step - 1]):>5.1f} "
              f"{mean(r, lambda h: len(h.built)):>6.1f} {mean(r, lambda h: sum(h.made.values())):>6.0f} {mean(r, lambda h: sum(h.used.values())):>5.0f} "
              f"{mean(r, lambda h: 100 * h.idle / max(1, h.worked)):>4.0f}%               {met[0]:>4.0f}%  {met[1]:>4.0f}% {met[2]:>4.0f}% {met[3]:>4.0f}%   {mean(r, lambda h: sum(h.minutes.values()) / 30):>6.1f}")

    print("\n3. The same regular player with one idea only (minutes of play a day that a home-made thing is part of)")
    ideas = [("reads tomorrow", {})] + [(f"always {NAMES[z]}", dict(force=z)) for z in range(4)] + [
        ("only the oven chain", dict(only=("garden", "mill", "oven"))), ("only fetch and press", dict(only=("fetch", "press")))]
    for name, k in ideas:
        r = many("regular", 30, 24, **k)
        part = [mean(r, lambda h: by_size(h, h.minutes, z) / 30) for z in range(4)]
        print(f"{name:<22} {sum(part):>5.1f}   " + "  ".join(f"{NAMES[z]} {part[z]:.1f}" for z in range(4)) + f"   step {mean(r, lambda h: h.step):.1f}")

    print("\n4. The largest work of each night (share of 30 nights)")
    for who, r in rows.items():
        print(f"{who:<9}" + "  ".join(f"{n} {100 * mean(r, lambda h: h.evenings[n] / 30):.0f}%" for n in NAMES) +
              "   at work at all: " + "  ".join(f"{n} {100 * mean(r, lambda h: h.evenings['with ' + n] / 30):.0f}%" for n in NAMES) +
              f"   nights for stones {mean(r, lambda h: h.evenings['stones']):.0f}")

    print("\n5. Every product: used in 30 days (lazy / regular / clever), and its share of the regular's minutes")
    whole = mean(rows["regular"], lambda h: sum(h.minutes.values()))
    top = 0
    for id in PLACES:
        cells = []
        for z in range(4):
            t = WISH[id][z][0]
            share = 100 * mean(rows["regular"], lambda h: h.minutes[t]) / whole
            top = max(top, share)
            cells.append(f"{t} " + "/".join(show(mean(rows[w], lambda h: h.used[t])) for w in PLAYERS) + f" ({share:.1f}%)")
        print(f"{id:<10}" + " | ".join(cells))
    print(f"largest share of one product: {top:.1f}%")

    print("\n6. First night: what waits in the morning (regular, 24 seeds)")
    first = Counter()
    for seed in range(24):
        h = Home("regular", seed)
        h.p = dict(h.p, day=((20, 52),))
        h.run(1)
        first.update(t for t, n in h.made.items() if n)
    for name, n in first.most_common(12):
        print(f"  {name}: {n}/24")

    print("  hours until the first cake to live in is done: ", end="")
    done = []
    for seed in range(24):
        for hours in range(2, 40):
            h = Home("regular", seed)
            h.p = dict(h.p, day=((20, 52),))
            real, h.away = h.away, lambda gap, hours=hours, h=h: Home.away(h, hours)
            h.run(1)
            if h.made["cake to live in"]:
                done.append(hours)
                break
    print(f"from {min(done)} to {max(done)}, in the middle {sorted(done)[len(done) // 2]} ({len(done)}/24)")

    print("\n7. The same as 3 when small things are wanted half or twice as often as guessed")
    for often in (.5, 2):
        OFTEN[0] = often
        print(f"  x{often}: " + "   ".join(f"{name} {mean(many('regular', 30, 12, **k), lambda h: sum(h.minutes.values()) / 30):.1f}" for name, k in ideas[:5]))
