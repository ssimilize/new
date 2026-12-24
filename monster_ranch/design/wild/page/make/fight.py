"""Copies the playable toys into the page and puts them in the place that is kept for them:
labs/webring -> fight/ (FIGHT), labs/webnight -> night/ (NIGHT). Only what they play with, never their tools.
A toy that is not whole yet, or that its builder has not committed yet, stays out, and its waiting picture stays (--now takes it all the
same as soon as it is whole). Run again before every publishing.
`--only night` or `--only fight` takes one of them.
Run from monster_ranch: python design/wild/page/make/fight.py"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image

PAGE = Path("design/wild/page")
FIRST = {"fight": "?fight=a&amp;go"}  # what the first tap asks for: straight into the first fight
TOYS = [("webring", "fight", "FIGHT", "The fight, to play"), ("webnight", "night", "NIGHT", "Suction Night, to play")]
SKIP = {"make", "tests", "node_modules"}


def missing(src):
    """What the toy asks for and does not have; [] when it is whole."""
    if not (src / "index.html").exists():
        return ["index.html"]
    page = (src / "index.html").read_text(encoding="utf-8")
    need = [n for n in re.findall(r'(?:src|href)="([^"#:?]+)"', page) if not n.startswith("data")]
    code = "".join((src / n).read_text(encoding="utf-8") for n in need if n.endswith(".js") and (src / n).exists())
    if "`prop_${" in code:  # the ring asks for its five props by number
        need += [f"pics/prop_{i}.webp" for i in range(1, 6)]
    need += re.findall(r'["\'](pics/[\w./-]+\.(?:webp|png|jpg|svg))["\']', code)
    return sorted({n for n in need if not (src / n).exists()})


def open_work(src):
    """Files of the toy that its builder has not committed; [] when all is saved."""
    said = subprocess.run(["git", "status", "--porcelain", "--", *(str(src / n) for n in ("index.html", f"{src.name}.js", "pics"))], capture_output=True, text=True, check=True).stdout
    return [line[3:].split("/")[-1] or line[3:] for line in said.splitlines()]


html = (PAGE / "index.html").read_text(encoding="utf-8")
for lab, to, mark, title in TOYS:
    if "--only" in sys.argv and to != sys.argv[sys.argv.index("--only") + 1]:
        continue
    src, dst = Path("labs") / lab, PAGE / to
    lack = missing(src)
    if lack:
        print(f"{mark}: stays a waiting picture, labs/{lab} lacks {', '.join(lack[:6])}")
        continue
    if "--now" not in sys.argv and (busy := open_work(src)):
        print(f"{mark}: stays a waiting picture, its builder has not committed {len(busy)} files of labs/{lab} yet (--now takes it all the same)")
        continue
    files = [f for f in src.rglob("*") if f.is_file() and not SKIP & set(f.relative_to(src).parts) and f.suffix in {".html", ".js", ".css", ".webp", ".png", ".jpg", ".svg", ".woff2", ".json"} and not f.name.startswith("trial")]
    for f in files:
        out = dst / f.relative_to(src)
        out.parent.mkdir(parents=True, exist_ok=True)
        if not out.exists() or out.stat().st_mtime < f.stat().st_mtime or out.stat().st_size != f.stat().st_size:
            shutil.copy2(f, out)
    # a still picture with a button: page.js puts the toy there when somebody taps it, so nothing runs, sounds or holds a finger before
    w, h = Image.open(PAGE / f"img/{to}_cover.webp").size
    frame = f'<div class="arena play" data-src="{to}/index.html" data-first="{FIRST.get(to, "")}" data-title="{title}"><img src="img/{to}_cover.webp" width="{w}" height="{h}" loading="lazy" alt=""><button type="button" class="sewn"><i class="knob"></i><span>Play</span></button></div>'
    html, n = re.subn(rf"<!--{mark}-->.*?<!--/{mark}-->", lambda m: f"<!--{mark}-->\n    {frame}\n    <!--/{mark}-->", html, flags=re.S)
    assert n == 1, mark
    print(f"{mark}: {len(files)} files, {sum(f.stat().st_size for f in files) // 1024} KB, playable in the page")
(PAGE / "index.html").write_text(html, encoding="utf-8", newline="\n")
