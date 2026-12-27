# python labs/body/smooth.py: before (build/body/smooth_before.json) and now, by size, and the worst lines
import json, sys
if sys.argv[1:] == ["join"]:
    out = {}
    for n in range(4):
        got = json.load(open(f"build/body/smooth_{n}.json"))
        out.update(got if isinstance(got, dict) else {})
    json.dump(out, open("build/body/smooth.json", "w"))
    sys.exit()
a, b = (json.load(open(f"build/body/{n}.json")) for n in ("smooth_before", "smooth"))
for s in "234":
    for f in ("up", "on", "jerk", "start", "hz"):
        x, y = (sorted(((v[f], k[:-1]) for k, v in d.items() if k[-1] == s), reverse=True) for d in (a, b))
        print(s, f"{f:6}", "median", x[len(x) // 2][0], "->", y[len(y) // 2][0], " worst", x[0][0], "->", [f"{k} {v}" for v, k in y[:6]])
print("starts at picture", sorted(((v["start"], k, v["when"]) for k, v in b.items()), reverse=True)[:14])
