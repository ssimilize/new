#!/usr/bin/env python3
"""Play the game by eye, without Roblox and without knowing it: a picture, a few commands, the next picture. Time passes only in between.

  python labs/eyes/eyes.py start <name> [--size 800x450] [--seed 1] [--minute 0] [--fps 60]   a new player on a phone, and the first picture
  python labs/eyes/eyes.py start <name> --on            goes on with a game that has ended (full memory), from its last picture on
  python labs/eyes/eyes.py do <name> "<commands>"       plays them one after the other, then the next picture and what one heard and felt
  python labs/eyes/eyes.py stop <name>                  (a game nobody talks to for 15 minutes ends itself)
  python labs/eyes/eyes.py diary <name>                 for whoever watches, not for the player: how far the story came, and when

Commands, with ; between them. x and y are pixels of the large picture, 0 0 is its upper left corner; seconds as 1.5:
  wait 2 · tap 400 220 · hold 400 220 1.2 · drag 500 200 420 200 0.5
  stick 0 -1 2           the left thumb pushes that way for 2 s (0 -1 is up = away from you, 1 0 is right), then lets go
  keep tap 400 220       the thumb of the last stick stays down meanwhile

In the picture: large, how it looks now; below, small, what was seen on the way (left to right), and the seconds played.
README.md says what these pictures cannot show.
"""
import argparse, ctypes, json, os, re, subprocess, sys, time, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import shot  # noqa: E402  (the drawing, its queue and its paths)

NUMBERS = {"measure": 1, "wait": 1, "tap": 2, "hold": 3, "drag": 5, "stick": 3}
LONGEST = 60  # seconds of play in one do: whoever plays by eye looks more often
GAP, BAND = 6, 16  # pixels between the small pictures; the line with the time


def home(name):
    if not re.fullmatch(r"[\w-]+", name):
        sys.exit("a name is letters, digits and -")
    return ROOT / "build/eyes" / name


def read(path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None


def write(path, value):
    part = path.with_suffix(".tmp")
    part.write_text(json.dumps(value), encoding="utf-8")
    for left in range(100, -1, -1):
        try:
            return os.replace(part, path)
        except PermissionError:  # the game reads it just now
            if not left:
                raise
            time.sleep(0.02)


def lives(state):
    k = ctypes.windll.kernel32
    k.OpenProcess.restype = ctypes.c_void_p
    handle = k.OpenProcess(0x1000, False, state["pid"]) if state else None
    if not handle:
        return False
    code = ctypes.c_ulong()
    k.GetExitCodeProcess(ctypes.c_void_p(handle), ctypes.byref(code))
    k.CloseHandle(ctypes.c_void_p(handle))
    return code.value == 259


def parse(text, size):
    acts = []
    for one in filter(None, (part.strip() for part in re.split(r"[;\n·]", text))):
        words = one.split()
        keep = words[0] == "keep"
        name, *rest = words[keep:] or ["?"]
        try:
            numbers = [float(w) for w in rest]
        except ValueError:
            numbers = []
        if len(numbers) != NUMBERS.get(name):
            sys.exit(f"I do not understand: {one}\n\n{__doc__}")
        if name in ("tap", "hold", "drag"):
            for x, y in zip(numbers[0:4:2], numbers[1:4:2]):
                if not (0 <= x < size[0] and 0 <= y < size[1]):
                    sys.exit(f"{one}: that is not on the large picture ({size[0]} x {size[1]})")
        if name not in ("tap", "measure") and not 0 < numbers[-1] <= LONGEST:
            sys.exit(f"{one}: between 0 and {LONGEST} seconds")
        acts.append({"act": [name, *numbers], "keep": keep})
    if not acts or sum(a["act"][-1] for a in acts if a["act"][0] not in ("tap", "measure")) > LONGEST:
        sys.exit(f"say what to do, at most {LONGEST} seconds at once")
    return acts


def answer(folder, n):
    """Waits until the game has played part n; tells what the queue says meanwhile."""
    told = 0
    while True:
        got = read(folder / "answer.json")
        if got and got["n"] == n:
            return got
        log = (folder / "shot.txt").read_text(encoding="utf-8", errors="replace")
        if not got and len(log) > told:
            print(log[told:].strip(), flush=True)
            told = len(log)
        if not lives(read(folder / "state.json")):
            sys.exit(f"the game has ended.\n{log[-2500:]}")
        time.sleep(0.05)


def launch(folder, kind, command):
    """Starts a program that stays, through the queue; what it says is in <kind>.txt."""
    env = {"SLOT_AHEAD": "900", "SLOT_FAST": "1", **os.environ}  # the lead, 24 Dec 2026: gate M1.4, until a stranger has played one whole evening. Then take it out
    with open(folder / f"{kind}.txt", "w") as log:
        flags = subprocess.CREATE_NO_WINDOW | subprocess.CREATE_NEW_PROCESS_GROUP
        return subprocess.Popen([sys.executable, str(ROOT / "tools/slot.py"), kind, *command], cwd=ROOT, env=env, stdin=subprocess.DEVNULL,
                                stdout=log, stderr=log, creationflags=flags).pid


def ask(folder, what):
    """An order to the browser that stays open (draw.mjs); None when there is none."""
    at = read(folder / "draw.json")
    try:
        with urllib.request.urlopen(f"http://127.0.0.1:{at['port']}/{what}", timeout=120) as got:
            return json.loads(got.read() or "{}")
    except (OSError, TypeError, ValueError):
        return None


def picture(folder, got, size):
    """Draws the shots of the last part: the end large, the way there small below."""
    from PIL import Image, ImageDraw, ImageFont

    for old in folder.glob("shot-*.png"):
        old.unlink()
    drawn = ask(folder, "draw")
    if drawn is None:  # the first picture, or the browser went to sleep
        (folder / "draw.json").unlink(missing_ok=True)
        launch(folder, "draw", ["node", "labs/eyes/draw.mjs", str(folder), shot.roblox_content(), str(shot.ART)])
        for _ in range(1200):
            if read(folder / "draw.json"):
                break
            time.sleep(0.1)
        drawn = ask(folder, "draw") or {"ok": False, "said": ["the browser did not start"]}
    files = sorted(folder.glob("shot-*.png"), key=lambda f: int(f.stem[5:]))
    if not drawn["ok"] or not files:
        sys.exit("the picture could not be drawn:\n" + "\n".join(drawn["said"]))
    images = [Image.open(f).convert("RGB") for f in files]
    each = (size[0] - 4 * GAP) // 5
    tall = round(each * size[1] / size[0])
    sheet = Image.new("RGB", (size[0], size[1] + (GAP + tall if images[1:] else 0) + BAND), (24, 24, 30))
    sheet.paste(images[-1], (0, 0))
    for i, image in enumerate(images[:-1]):
        sheet.paste(image.resize((each, tall), Image.LANCZOS), (i * (each + GAP), size[1] + GAP))
    ImageDraw.Draw(sheet).text((4, sheet.height - BAND + 1), f"{got['played']:.1f} s", fill=(190, 190, 200), font=ImageFont.load_default(12))
    out = folder / f"{got['n']:03}.jpg"
    for quality in (88, 80, 70, 60, 45):
        sheet.save(out, quality=quality)
        if out.stat().st_size <= 150_000:
            break
    return out, drawn["said"][:-1]


def show(folder, got, text, began):
    state = read(folder / "state.json")
    ready = time.time()
    out, warns = picture(folder, got, state["size"])
    row = {"seconds": round(got["played"], 2), "command": text, "picture": out.name, **{k: got[k] for k in got if k not in ("n", "played")}}
    row.update(drawing=warns, real={"play": round(got["ran"], 1), "write": round(got["dumped"], 1), "draw": round(time.time() - ready, 1)})
    with open(folder / "diary.jsonl", "a", encoding="utf-8") as f:
        f.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(out.as_posix())
    print(f"played {got['played']:.1f} s")
    felt = [f"{kind} buzz" + (f" x{got['felt'].count(kind)}" if got["felt"].count(kind) > 1 else "") for kind in dict.fromkeys(got["felt"])]
    print("heard: " + (", ".join(got["heard"]) or "nothing") + ("; felt: " + ", ".join(felt) if felt else ""))
    print(f"({time.time() - began:.1f} s)")


def saved(minute):
    """The save the evening bot (scripts/evening) had last before this minute, and the step it had done."""
    best = None
    for file in (ROOT / "build/evening").glob("*.json"):
        got = read(file) if file.stem.isalpha() else None
        if got and "start" in got and (got["unix"] - got["start"]) / 60 <= minute:
            best = max(best or (0, None), (got["unix"], file))
    if not best:
        sys.exit("there is no save for that: run `lune run scripts/evening -- --brief` first, or choose a later minute")
    return best[1].relative_to(ROOT).as_posix()


def start(o):
    folder, began = home(o.name), time.time()
    if not lives(read(folder / "state.json")):
        size = [int(v) for v in o.size.lower().split("x")]
        keep, n = read(folder / "keep.json") if o.on else None, 0
        if o.on and not keep:
            sys.exit(f"{o.name} has no game to go on with")
        folder.mkdir(parents=True, exist_ok=True)
        for old in [folder / "ask.json", folder / "answer.json"] if keep else [*folder.glob("*.jp*g"), *folder.glob("*.json*"), *folder.glob("scene.*"), *folder.glob("quit")]:
            old.unlink(missing_ok=True)
        save = saved(o.minute) if o.minute else "-"
        if keep:
            size, n, save = read(folder / "state.json")["size"], keep["n"] + 1, f"build/eyes/{o.name}/keep.json"
        command = [str(shot.LUNE), "run", "labs/eyes/game", "--", f"build/eyes/{o.name}", str(size[0]), str(size[1]), str(o.seed), save, str(o.fps)]
        write(folder / "state.json", {"pid": launch(folder, "shot", command), "size": size, "n": n})
    elif (folder / "000.jpg").exists():
        sys.exit(f"{o.name} is being played already: do, or stop it first")
    show(folder, answer(folder, read(folder / "state.json")["n"]), "start", began)


def do(o):
    folder, began = home(o.name), time.time()
    state = read(folder / "state.json")
    if not lives(state):
        sys.exit(f"{o.name} is not running: start it (--on goes on with a game that was ended)")
    acts = parse(" ".join(o.commands), state["size"])
    state["n"] += 1
    write(folder / "state.json", state)
    write(folder / "ask.json", {"n": state["n"], "acts": acts})
    show(folder, answer(folder, state["n"]), " ".join(o.commands), began)


def stop(o):
    folder = home(o.name)
    state = read(folder / "state.json")
    ask(folder, "quit")
    if not lives(state):
        print("it is not running")
        return
    write(folder / "ask.json", {"n": 10**9, "stop": True, "acts": []})
    for _ in range(300):
        if not lives(state):
            print("stopped")
            return
        time.sleep(0.1)
    subprocess.run(["taskkill", "/F", "/T", "/PID", str(state["pid"])], capture_output=True)  # still in the queue, or it hangs
    print("ended")


def diary(o):
    rows = [json.loads(line) for line in (home(o.name) / "diary.jsonl").read_text(encoding="utf-8").splitlines()]
    print("   at  took  still  studs  what had changed in the save")
    since, still, moved = 0.0, 0, 0.0
    for row in rows:
        still, moved = still + row["still"], moved + row["moved"]
        news = [c for c in row["changed"] if row["command"] != "start" and not re.search(r"(?i)\b(at|unix|seconds|time|when|began)\b", c.split(" = ")[0])]
        if news:
            print(f"{row['seconds']:5.0f} {row['seconds'] - since:5.0f} {still:6} {moved:6.0f}  {'; '.join(news)[:230]}   [{row['picture']}]")
            since, still, moved = row["seconds"], 0, 0.0
    if rows:
        print(f"{rows[-1]['seconds']:5.0f} {rows[-1]['seconds'] - since:5.0f} {still:6} {moved:6.0f}  (the end)")
    taps = [(row, tap) for row in rows for tap in row["taps"] or []]
    lost = [(row, tap) for row, tap in taps if not tap.get("button") and not tap["answered"]]
    print(f"\n{len(lost)} of {len(taps)} touches hit nothing (no button, and neither the server nor the phone answered):")
    for row, tap in lost:
        print(f"{tap['at']:6.1f} s  {tap['what']} {tap['x']:.0f} {tap['y']:.0f}   [{row['picture']}]")
    print("\nWhat the server refused, and what went wrong:")
    for row in rows:
        for text in [*(f"refused: {a}" for a in row["asked"] or []), *(row["problems"] or [])]:
            print(f"{row['seconds']:6.1f} s  {text[:300]}")


def main():
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parts = parser.add_subparsers(required=True)
    for fn in (start, do, stop, diary):
        part = parts.add_parser(fn.__name__)
        part.set_defaults(fn=fn)
        part.add_argument("name")
        if fn is start:
            part.add_argument("--on", action="store_true")
            for flag, usual, kind in (("--size", "800x450", str), ("--seed", 1, int), ("--minute", 0, float), ("--fps", 60, int)):
                part.add_argument(flag, default=usual, type=kind)
        elif fn is do:
            part.add_argument("commands", nargs="+")
    o = parser.parse_args()
    o.fn(o)


if __name__ == "__main__":
    main()
