"""Plays the numbers of BUILDING.md through. python design/wild/home/building.py   (no engine, one second)"""
import math, re, pathlib
ROOT = pathlib.Path(__file__).resolve().parents[3]
COST, HIGH = [0, 1, 3, 8], [2, 8, 26, 96]
DELAY = [0.15, 0.30, 0.60, 1.20]             # other verbs: from being touched to saying something
def fall(s): return 0.20 * math.sqrt(HIGH[s]) * 0.6    # seconds until a brick touches the next one

print("1. LIGHTS of the home: families + 2 a step. A third of them stays with workers (normal), half (busy)")
for name, hours in {"casual": [(.7,3,1),(2.3,6,3),(11.9,17,5),(29.4,36,6),(44,36,7)],
                    "regular": [(.7,3,1),(2.2,6,3),(10.1,18,5),(21.7,36,6),(28.7,36,7),(104,36,9)],
                    "heavy": [(.7,3,1),(1.5,6,3),(9,20,5),(14.9,36,6),(19.3,36,7),(84,36,10)]}.items():
    print(f"  {name:8}", "  ".join(f"{h} h: {f+2*s} ({round((f+2*s)*2/3)}/{(f+2*s)//2})" for h, f, s in hours))

print("2. CHAINS: links, seconds, lights beyond nature, different things, seconds of laughing (2 + different, 14 at most)")
def chain(name, rows):
    """rows: (what, size, how many, natural size, studs to the next, verb is fall)"""
    links = sum(r[2] for r in rows); sec = sum(r[2] * (fall(r[1]) if r[5] else DELAY[r[1]]) for r in rows)
    lights = sum(r[2] * max(0, COST[r[1]] - COST[r[3]]) if r[3] == 0 or r[1] != 1 else 0 for r in rows)
    lights = sum(r[2] * (0 if r[1] <= r[3] else COST[r[1]]) for r in rows)
    kinds = len({r[0] for r in rows}); path = sum(r[2] * r[4] for r in rows)
    print(f"  {name:34} {links:4} links {sec:5.1f} s {lights:3} lights {kinds:3} things {path:4.0f} studs long  laugh {min(14, 2+kinds)} s"
          f"{'' if any(r[1] == 3 for r in rows) else ' (no hill: a twitch, 2 s)'}")
B = "brick"
chain("first evening, four bricks", [(B,0,1,1,2,1),(B,1,1,1,5,1),(B,2,1,1,16,1),(B,3,1,1,0,1)])
chain("lazy: 60 bricks as they come", [(B,1,60,1,5,1)])
chain("lazy with a hill at the end", [(B,1,60,1,5,1),(B,2,1,1,16,1),(B,3,1,1,0,1)])
chain("normal, hour 10", [(B,0,10,1,2,1),(B,1,14,1,5,1),("cannon",1,1,1,20,0),("drums",1,1,1,8,0),("box",1,1,1,6,0),("yarn",1,1,1,14,0),(B,2,2,1,16,1),(B,3,1,1,0,1)])
other = [(f"toy{i}",1,1,1,7,0) for i in range(16)] + [(f"kit{i}",0,1,0,2,0) for i in range(12)]
chain("clever, month 2", [(B,0,30,1,2,1),(B,1,24,1,5,1)] + other + [("whale",2,1,1,20,0),("totem",2,1,1,16,1),(B,2,2,1,16,1),(B,3,1,1,0,1)])
print(f"  round the rim (radius 44): {2*math.pi*44:.0f} studs; a spiral of 3 turns inside: {2*math.pi*(44+34+24):.0f}")

print("3. WHAT BUILDINGS COST in lights")
for name, sizes in {"doll in doll in doll (one thing, four sizes)": [3,2,1,0], "first house": [2], "mansion shoe + teapot + whale": [2,2,2],
                    "tower hill + house + house + horse": [3,2,2,1], "ranch at 56: 2 hills, 9 houses, 13 horses": [3,3]+[2]*9+[1]*13}.items():
    print(f"  {name:46} {sum(COST[s] for s in sizes)}")

print("4. THINGS: what a full ranch costs beside the lights")
hearts = [int(h) for h in re.findall(r'^row\(\s*"\w+",\s*"[^"]+",\s*(\d+)', (ROOT/"content/Decor.luau").read_text(encoding="utf8"), re.M)]
toys = [h for h in hearts if h > 0]
print(f"  toys made at home: {len(toys)}, {sum(toys)*60} stars, {sum(toys)*3} stuff for one of each; dearest {max(toys)*60}, middle {sorted(toys)[len(toys)//2]*60}")
for name, new, copies in [("lazy: 30 fetched, 270 copies", 30, 270), ("normal: 120 different, 180 copies", 120, 180), ("clever: 220 different, 80 copies", 220, 80)]:
    toy = min(len(toys), new // 2); stars = toy * sum(toys) / len(toys) * 60 + copies * 40
    print(f"  {name:36} {stars:6.0f} stars = {stars/90/60:4.1f} h of playing at 90 a minute; walking to fetch {((new-toy)*1.5)/60:.1f} h at 1.5 min each")

print("5. SAVE AND WIRE for 300 pieces")
print(f"  save about {300*62/1024:.0f} KB; to a visitor 8 bytes each and the names once: {(300*8+120*16)/1024:.1f} KB; a chain: 1 message of about 16 bytes, not {300*24/1024:.0f} KB")
print("6. SIDES of the size law: 4 visitors x 4 things =", 16, "pairs, but only 5 cases; 22 verbs x 5 =", 110, "small acts instead of", (121+423)*16)
print("7. ROOMS that differ: shells x hearts x linings(9 stuffs):", "37 x 121 x 9 =", 37*121*9)
print("8. PUSH: a thing (or a tower, heights added) topples what is up to 4 times as high")
for name, high in {"1 kitten brick": 2, "4 kittens stacked": 8, "1 horse": 8, "2 horses stacked": 16, "3 horses stacked": 24, "1 house": 26}.items():
    print(f"  {name:18} {high:3} high, topples up to {4*high:4}: {[n for n, h in zip(['kitten','horse','house','hill'], HIGH) if h <= 4*high][-1]}")
print("9. FAR PICTURE: 20 homes, the 3 largest things of each at 1,500 triangles:", 20*3*1500, "triangles; all hills at 8 lights and 56 a home would be", 20*7*1500)
