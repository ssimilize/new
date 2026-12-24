"""Plays the numbers of TOGETHER.md through: how long a walking home is under way, whether beds are free, how often two
giants meet, and whether somebody who comes home on day 90 still finds something new. Runs in a few seconds:
    python design/wild/home/together.py
"""
import math
import random

random.seed(24)

# ─── The map ───────────────────────────────────────────────────────────────────────────
MID = dict(foil=(-1300, -1300), fluff=(0, -1300), moon=(1300, -1300), plush=(-1300, 0), toon=(0, 0), painted=(1300, 0),
           clay=(-1300, 1300), jelly=(0, 1300), film=(1300, 1300))
BEDS = dict(  # as the pages of the lands have them, local studs
    clay=[(520, 270), (508, -506)], film=[(-530, -530), (530, 530)], fluff=[(-535, -340), (535, -340)],
    foil=[(-535, 535), (535, -535)], jelly=[(-520, -210), (520, -210)], moon=[(-520, 500), (-535, -490)],
    painted=[(-530, -315), (110, 540)], plush=[(-478, 520), (538, 540)])
SEAM, END, PACE, SONG, UP, DOWN = 650, 1950, 12, 18, 8, 10
SITES = []
for sx, sz in ((0, -1), (1, 0), (0, 1), (-1, 0)):
    for along in (-407, -262, -117, 117, 262, 407):
        SITES.append((sx * 552 or along, sz * 552 or along))


def world(land, bed):
    return MID[land][0] + bed[0], MID[land][1] + bed[1]


def far(p):
    """studs to the nearest seam"""
    return min(abs(abs(p[0]) - SEAM), abs(abs(p[1]) - SEAM))


def way(a, b):
    """studs from a to b, along the four seams only (x = +-650, z = +-650)"""
    def doors(p):
        return [((s * SEAM, p[1]), abs(p[0] - s * SEAM), "x") for s in (-1, 1)] + \
               [((p[0], s * SEAM), abs(p[1] - s * SEAM), "z") for s in (-1, 1)]
    best = math.inf
    for da, la, ka in sorted(doors(a), key=lambda d: d[1])[:2]:
        for db, lb, kb in sorted(doors(b), key=lambda d: d[1])[:2]:
            if ka != kb:  # one corner
                run = abs(da[0] - db[0]) + abs(da[1] - db[1])
            elif (da[0] == db[0] and ka == "x") or (da[1] == db[1] and ka == "z"):
                run = abs(da[0] - db[0]) + abs(da[1] - db[1])
            else:  # two parallel seams: over one of the two cross seams
                i = 1 if ka == "x" else 0
                run = 2 * SEAM + min(abs(da[i] - c) + abs(db[i] - c) for c in (-SEAM, SEAM))
            best = min(best, la + run + lb)
    return best


print("BEDS, studs to the nearest seam")
for land, beds in BEDS.items():
    print("  %-8s" % land, [round(far(world(land, b))) for b in beds])

BEDS["film"][1] = (530, -530)  # proposed: the paper meadow in the north-east instead of End Credits
print("WALKS in seconds, getting up and lying down included (pace %d, everybody humming %d)" % (PACE, SONG))
every = []
for land in BEDS:
    t = [min(way(s, world(land, b)) for b in BEDS[land]) for s in SITES]
    every += t
    print("  Toon -> %-8s %4d to %4d, middle %4d" % (land, min(t) / PACE + 18, max(t) / PACE + 18, sorted(t)[12] / PACE + 18))
pairs = [way(world(a, p), world(b, q)) for a in BEDS for b in BEDS if a != b for p in BEDS[a] for q in BEDS[b]]
pairs.sort()
print("  bed -> bed      shortest %d, middle %d, longest %d; longest humming %d" % (
    pairs[0] / PACE + 18, pairs[len(pairs) // 2] / PACE + 18, pairs[-1] / PACE + 18, pairs[-1] / SONG + 18))

# ─── Is there a bed? ─────────────────────────────────────────────────────────────────────
print("BEDS FREE? 20 homes, a share of them out of Toon, one land three times as much loved as the others")
for beds in (2, 3, 4):
    for share in (0.4, 0.7):
        no = asked = 0
        for _ in range(4000):
            took = {}
            for _ in range(20):
                if random.random() < share:
                    land = random.choice(["foil"] * 3 + [l for l in BEDS if l != "foil"])
                    asked += 1
                    if took.get(land, 0) >= beds:
                        no += 1
                    took[land] = took.get(land, 0) + 1
        print("  %d beds a land, %d%% away: %2d%% find their land full" % (beds, share * 100, 100 * no / asked))

# ─── How many are on their feet, how often do two meet? ─────────────────────────────────
print("ON THEIR FEET at once, 20 homes")
mean = sum(pairs) / len(pairs) / PACE + 18
for hours in (2, 1, 0.5):
    rate = 20 / (hours * 3600)
    busy = rate * mean
    over = 1 - sum(math.exp(-busy) * busy ** k / math.factorial(k) for k in range(5))
    lane = 4 * 2 * END  # studs of seam
    meets = busy * (mean * PACE * 2) / lane  # others on the same net, half of them coming the other way, both moving
    print("  one walk each %3.1f h: %.1f walking, more than four %4.1f%% of the time, meets %.2f others a walk" % (
        hours, busy, over * 100, meets / 2))

# ─── Ninety days at home ─────────────────────────────────────────────────────────────────
STEP_AT = [0, 0.42, 1.2, 2.5, 5, 9, 15, 24, 40, 65]
# id, step, friends, patches (lands he has slept in), pieces, chance that hour and weather fit on a visit
EVENTS = """lash 1 0 0 1 1|sneeze 2 0 0 8 .6|numb 2 0 0 0 .7|hic 2 6 0 0 .7|nose 2 0 0 6 .7|bubble 1 2 0 3 .4|tooth 5 0 0 0 1|over 4 0 0 0 .5
cake 1 0 0 0 .04|turned 3 0 0 0 .7|patch 1 0 1 0 .7|cold 1 0 0 0 .1|swap 1 4 0 0 .8|carry 2 8 0 0 .4|tower 3 10 0 0 .8|play 2 5 0 10 .4
stuck 2 5 0 10 .8|tea 2 0 0 12 .8|shell 2 6 0 0 .4|crumbs 4 8 0 0 .7|choir 3 12 0 0 .3|copy 2 0 0 15 .8|twins 3 14 0 0 .5|hide 2 9 0 12 .8
stuckcloud 3 0 0 20 .4|balloon 2 0 0 0 .6|birds 3 0 0 25 .6|star 2 0 0 5 .25|parcel 2 0 0 0 .5|passing 1 0 0 0 .3|herd 3 0 1 0 .3|reunion 4 10 0 20 .6
guard 3 0 0 0 .6|back 5 0 0 30 .6|bow 3 0 0 20 .14|oldest 4 0 0 30 .7|moon 3 0 0 20 .12|dark 4 0 0 30 .3|slot 3 0 0 0 .4|hush 5 16 0 40 .2"""
ROWS = [r.split() for r in EVENTS.replace("\n", "|").split("|")]
assert len(ROWS) == 40, len(ROWS)
PLAYERS = {  # days a week, visits a day, hours a day, walks a week
    "lazy": (4, 1, 0.3, 0.1), "normal": (5, 2, 1.0, 1), "clever": (7, 5, 3.0, 4)}
print("NINETY DAYS: first times, paced: one a day at home for the first 12, then one every third day at home")
for name, (week, visits, daily, walks) in PLAYERS.items():
    runs = []
    for _ in range(300):
        hours = 0.8 if name == "lazy" else 1.5
        seen, last, days, gaps, log, lands, first8 = set(), -9, 0, [], {}, 0, None
        for day in range(1, 91):
            if random.random() < week / 7:
                days += 1
                hours += daily
                lands += walks / week if first8 else 0
                step = sum(hours >= h for h in STEP_AT)
                pals = min(36, 1 + 3 * hours if hours < 1 else 4 + 2 * (hours - 1))
                if not first8 and pals + 2 * step >= 8:
                    first8 = hours
                pieces = min(300, 6 + 6 * hours)
                gap = 1 if len(seen) < 12 else 3
                if days - last >= gap:
                    fit = [r[0] for r in ROWS if r[0] not in seen and step >= int(r[1]) and pals >= int(r[2])
                           and lands >= int(r[3]) and pieces >= int(r[4]) and random.random() < 1 - (1 - float(r[5])) ** visits]
                    if fit:
                        seen.add(random.choice(fit))
                        gaps.append(days - last if last > 0 else 0)
                        last = days
            log[day] = (len(seen), hours)
        runs.append((log, max(gaps), days, step, pals, days - last))
    n = len(runs)
    mean = lambda f: sum(f(r) for r in runs) / n
    print("  %-6s seen on day 7 / 30 / 90: %4.1f %4.1f %4.1f of 40; longest wait %.1f days at home; on day 90 step %d, %d friends, %d lights" % (
        name, mean(lambda r: r[0][7][0]), mean(lambda r: r[0][30][0]), mean(lambda r: r[0][90][0]), mean(lambda r: r[1]),
        mean(lambda r: r[3]), mean(lambda r: r[4]), mean(lambda r: r[4] + 2 * r[3])))
for tenth in range(5, 30):
    h = tenth / 10
    if (1 + 3 * h if h < 1 else 4 + 2 * (h - 1)) + 2 * sum(h >= s for s in STEP_AT) >= 8:
        print("EIGHT LIGHTS at home for the first time after %.1f hours" % h)
        break
