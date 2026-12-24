"""Plays the waves of systems/night through the simulation of the page (design/wild/home/night.py), beside its own waves.

    python labs/night/played.py [runs]      won of 100 / light kept of 100, for the four players
"""
import json
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor

sys.path.insert(0, "design/wild/home")
import night as sim  # noqa: E402

NAMES = {"fog": "fog", "snow": "snow", "nomoon": "no moon", "kittens": "all kittens", "boots": "riding boots", "tail": "tail wind",
         "sleepy": "sleepy yard", "backdoor": "back door", "tough": "tough crowd"}
PLAYERS = ("never", "mash", "late", "well")


def ours(nights):
    before = [0]  # the first night has three waves; the simulation asks for them as 1, 2, 1

    def wave(w, night, rng, hands, lanes, only, many=1.0):
        rows = nights[str(night)]["waves"]
        last = len(rows) == 5 and w not in [row["w"] for row in rows[:4]]
        row = rows[4] if last else rows[2] if night == 1 and before[0] == 2 else rows[(w - 1) % 5]
        before[0] = w
        return [(h["at"] / (1.4 if last else 1), (h["way"] - 1) % lanes, h["kind"].capitalize(), h["size"]) for h in row["list"]]
    return wave


def cell(job):
    who, band, runs, nights = job
    if nights:
        sim.wave = ours(nights)
        won = kept = 0
        for night in band:
            one = nights[str(night)]
            sim.FIXED[night] = [NAMES[t] for t in one["traits"]] or ["plain"]
            asks = one["machine"]["asks"]
            sim.MACHINES = [(one["machine"]["id"], asks[:-1] if night > 30 else asks)] * 10
            for seed in range(runs):
                row = sim.play(night, who, seed)
                won, kept = won + row[0], kept + row[2]
        size = len(band) * runs
        return f"{won / size * 100:.0f}/{kept / size * 100:.0f}"
    return "{:.0f}/{:.0f}".format(*sim.many(band, who, runs))


if __name__ == "__main__":
    runs = int(sys.argv[1]) if len(sys.argv) > 1 else 5
    every = [str(n) for band in sim.BANDS.values() for n in band]
    nights = json.loads(subprocess.run(["lune", "run", "labs/night/waves", *every], capture_output=True, text=True, check=True).stdout)
    jobs = [(who, band, runs, data) for data in (None, nights) for who in PLAYERS for band in sim.BANDS.values()]
    with ProcessPoolExecutor(3) as pool:
        cells = list(pool.map(cell, jobs))
    wide = len(sim.BANDS)
    for part, title in enumerate(("night.py", "systems/night Waves")):
        sim.line(title, sim.BANDS)
        for index, who in enumerate(PLAYERS):
            start = (part * len(PLAYERS) + index) * wide
            sim.line("  " + who, cells[start:start + wide])
