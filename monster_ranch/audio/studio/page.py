"""One page on which the owner hears every own sound: tricks, finales, awakenings, songs of the dreams. For Pagebox.

  for w in jokes awakes show "songs dreams"; do lune run audio/studio/score $w; done      (again only for what changed)
  python audio/studio/page.py                     build/listen/page/index.html with its MP3s and small pictures
  py -I C:/Users/sim/Desktop/claude/pagebox/pagebox.py publish build/listen/page/index.html --root build/listen/page --id monster-ranch-hear-every-new-sound --from "Sound"

The words come from tools/listen.md, the pictures from build/shots (tools/shot.py). What the owner says stands in choices/u_owner:
{ votes: { "trick.staticat": "keep" | "change" }, words: { "trick.staticat": "..." } }.
"""
import html, json, os, re, subprocess, sys
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor

import numpy as np
from PIL import Image

import jokes
from judge import load, path, sections
from render import SR, limit, mix

OUT = path("build", "listen", "page")
WORLDS = "toon jelly clay plush foil painted film fluff moon".split()
GAIN = 10 ** (4 / 20)  # everything by the same amount, so what is louder in the game is louder here


def read(*names):
    return open(path(*names), encoding="utf8").read()


def mp3(job):
    name, y, rate = job
    file = os.path.join(OUT, "a", name + ".mp3")
    y = limit(np.asarray(y, np.float64) * GAIN, 0.89).astype(np.float32)
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", "-b:a", rate, file], input=y.tobytes(), check=True)
    return "a/" + name + ".mp3"


def still(job):
    name, file = job
    sheet = re.match(r"(.*)#(\d+)$", file)  # a sheet of 4 by 4 pictures, and which one
    file, k = (sheet[1], int(sheet[2])) if sheet else (file, None)
    if not os.path.exists(file):
        return None
    im = Image.open(file).convert("RGB")
    if k is not None:
        w, h = im.width // 4, im.height // 4
        im = im.crop((k % 4 * w, k // 4 * h, k % 4 * w + w, k // 4 * h + h))
    im.thumbnail((640, 400), Image.LANCZOS)
    im.save(os.path.join(OUT, "p", name + ".jpg"), quality=82)
    return "p/" + name + ".jpg"


def fade(y, end=0.05):
    y = np.array(y, np.float64)
    n = int(end * SR)
    y[-n:] *= np.linspace(1, 0, n)
    return y


def climb(name):
    """The climb of a song: its tune and its hook, 32 s."""
    score = load(name)
    a, b = next((a, b) for label, a, b in sections(score) if label == "climb")
    score["voices"] = [[v[0], v[1] - a, *v[2:12], [[c[0] - a, *c[1:]] for c in v[12]]] for v in score["voices"] if a - 0.01 <= v[1] < b]
    for what in ("rooms", "volumes"):
        score[what] = [dict(row, t=row["t"] - a) for row in score[what] if row["t"] < b]
    score["seconds"] = b - a
    return fade(mix(score)[: int((b - a) * SR)], 1.5)


def over():
    """Each joke over the song it was tried with (score show)."""
    score = load("show")
    y = mix(score)
    return {m["name"]: fade(y[int(m["t"] * SR) : int((m["t"] + 2.9) * SR)], 0.4) for m in score["marks"] if m["name"].startswith(("trick.", "finale."))}


def main():
    for folder in ("a", "p"):
        os.makedirs(os.path.join(OUT, folder), exist_ok=True)
    says = dict(re.findall(r"^\| \[.\] \| ([\w.]+) \| [^|]*\| ([^|]*?) \|", read("tools", "listen.md"), re.M))
    lines = re.findall(r'\bline\(\s*"(\w+)",\s*"(\w+)",\s*(\d)[^{]*\{\s*"([^"]+)",\s*"([^"]+)",\s*"([^"]+)"', read("content", "Lines.luau"))
    duets = read("systems", "flight", "src", "client", "Tricks", "Duets.luau")
    titles = dict(re.findall(r'sound = "(finale\.\w+)",\s*name = "([^"]+)"', duets))
    dreams = dict(re.findall(r'id = "(\w+)",\s*name = "([^"]+)"', read("content", "Dreams.luau")))
    words = dict(re.findall(r'id = "(\w+)",\s*name = "([^"]+)"', read("content", "Worlds.luau")))
    alone = jokes.cuts("jokes")
    awakes = jokes.cuts("awakes")
    ids = [n[6:] for n in sorted(awakes) if n.startswith("awake.")]
    songs = [d for d in dreams if os.path.exists(path("build", "score", d + ".json"))]
    audio, pictures, cards = [], [], []

    with ProcessPoolExecutor(3) as pool:
        both = pool.submit(over)
        climbs = dict(zip(songs, pool.map(climb, songs)))
        both = both.result()

    def card(group, name, title, small, buttons, picture, text):
        cards.append(dict(group=group, id=name, title=title, small=small, text=text, sounds=[[label, f"a/{key}.mp3"] for label, key, _ in buttons]))
        for _, key, y in buttons:
            audio.append((key, y, "128k" if group == "songs" else "96k"))
        pictures.append((name, picture))

    for world in WORLDS:
        for i, row in enumerate([r for r in lines if r[1] == world]):
            name = "trick." + row[0]
            buttons = [("Alone", name, alone[name]["y"])]
            if name + "/baby" in alone:
                buttons.append(("As a baby", name + "_baby", alone[name + "/baby"]["y"]))
            buttons.append(("In a song", name + "_song", both[name]))
            card(world, name, row[3], f"grows into {row[4]}, {row[5]}", buttons, path("build", "shots", f"flight-flight_shows_{world}", f"flight-flight_shows_{world}-{7 * i + 5:02d}.png"), says[name])
    films = {}
    for n in range(1, 5):
        for i, (a, b) in enumerate(re.findall(r'Duet\("(\w+)", "(\w+)"', read("systems", "flight", "preview", f"flight_duets{n}.scene.luau"))):
            films[(n, i)] = (a, b)
    order = "storm sun tornado cheese burp boing catch bath popcorn candy strike disco".split()  # as Duets films them
    for one, (n, i) in zip(order, sorted(films)):  # the last film is the heart, which any two others make
        name = "finale." + one
        a, b = (next(r[3] for r in lines if r[0] == one) for one in films[(n, i)])
        card("finales", name, titles[name], f"{a} and {b}, for example", [("Alone", name, alone[name]["y"]), ("In a song", name + "_song", both[name])], path("build", "shots", f"flight-flight_duets{n}", f"flight-flight_duets{n}-{i * 4 + 2:02d}.png"), says[name])
    for id in ids:
        piece = read("systems", "hero_fx", "src", "shared", "Wear", "awakening", id + ".luau")
        born = float(jokes_time(piece, "BORN"))
        rise, hit = awakes["rise." + id]["y"], awakes["awake." + id]["y"]
        y = np.zeros(SR + len(hit))
        y[: len(rise)] += rise[: len(y)]
        y[SR:] += hit
        shot = None
        preview = path("systems", "hero_fx", "preview")
        for file in sorted(os.listdir(preview)):
            text = read("systems", "hero_fx", "preview", file) if file.startswith(id + "_") else ""
            times = re.search(r"P\.awaken\(\s*s,\s*\"\w+\",\s*\{([\d., \n\t]+)\}", text)
            if times and not re.search(r"_(short|night|go|come)\.", file):
                at = [float(x) for x in times[1].split(",") if x.strip()]
                k = next((k for k, t in enumerate(at) if t >= born + 0.35), len(at) - 1)
                film = "hero_fx-" + file.replace(".scene.luau", "")
                shot = path("build", "shots", film, f"{film}-{k + 1:02d}.png")
                if os.path.exists(shot):
                    break
                shot = path("build", "shots", film.replace("hero_fx-", "fx_") + f".png#{k}")
        card("awakenings", "awake." + id, re.search(r'\bname = "([^"]+)"', piece)[1], "one second of rise, then the hit", [("Play", "awake." + id, y[: int(3.4 * SR)])], shot or "", f"{says['rise.' + id].split(': ', 1)[-1]}; {says['awake.' + id]}")
    for id in songs:
        card("songs", "song." + id, dreams[id], "the climb, 32 seconds", [("Play", "song." + id, climbs[id])], path("build", "shots", f"world_{id}-poster", f"world_{id}-poster.png"), SONGS.get(id, ""))

    with ThreadPoolExecutor(4) as pool:
        list(pool.map(mp3, audio))
        have = list(pool.map(still, pictures))
    for one, picture in zip(cards, have):
        one["picture"] = picture
        if not picture:
            print("no picture:", one["id"])
    groups = [[w, words.get(w, w), "four pets"] for w in WORLDS] + [["finales", "Finales", "two tricks at once"], ["awakenings", "Awakenings", "the hero"], ["songs", "Dream worlds", "one song each"]]
    page = read("audio", "studio", "page.html").replace("/*CARDS*/", json.dumps(dict(groups=groups, cards=cards), ensure_ascii=False).replace("</", "<\\/"))
    open(os.path.join(OUT, "index.html"), "w", encoding="utf8", newline="\n").write(page)
    size = sum(os.path.getsize(os.path.join(root, f)) for root, _, files in os.walk(OUT) for f in files)
    print(len(cards), "cards,", len(audio), "sounds,", round(size / 1e6, 1), "MB:", OUT)


def jokes_time(text, name):
    for names, values in re.findall(r"^local ([A-Z][A-Z_, ]*) =\s*([-\d., \n]+)$", text, re.M):
        table = dict(zip([n.strip() for n in names.split(",")], values.split(",")))
        if name in table:
            return table[name]


SONGS = {
    "shrine": "A flute over a koto and the big drums of a summer night",
    "kaiju": "Tubas, left foot, right foot; in the hook it only wants to dance",
    "neon": "Four on the floor, a bass that jumps, a tune the hall can sing",
    "comic": "A walking bass, and trumpets that shout between the panels",
    "temple": "Pan pipes on a white stair, neither sad nor merry",
    "halls": "The music of a lift that has looked for its floor since 1974",
    "castle": "A tavern full of knights: lute, squeezebox, feet on the boards",
    "toys": "A band the size of a thumb",
}

if __name__ == "__main__":
    main()
