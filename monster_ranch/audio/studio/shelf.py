"""Shelf: every effect has a place on a shelf of loudness; this measures them and writes `loud` into Sounds.luau.

  lune run audio/studio/score sounds && python audio/studio/shelf.py          (--look: only says what is off)

A climb plays at -21.5 LUFS and a fever at -19, so what counts must stand above that and what happens often below it.
"""
import re, sys
from judge import path, table

SHELF = {
    -12: "bang evolve legendary trick.slam",
    -13.5: "thud thunder",
    -15: "floor launch fullbeat birth step.giant bullseye trick.comet",
    -16.5: "fever hatch rare splash rocket parachute record fanfare",
    -18: "perfect duet trick.bolt trick.updraft trick.blackhole trick.lasso shatter crack burp bump",
    -20: "great chain ring unlock land rip whoosh trick.cloud trick.copy trick.bloom trick.echo trick.float trick.bubble sweep honk moo chuff weather clank",
    -22: "good jar miss jump feverEnd charge breath fall splat sticker gulp grow wood step.heavy alarm unwrap rule gust deflate rewind clunk poof slide near nope tally aim lock click",
    -24: "star coin pop bubble bounce bell eat wobble bend creak flap sizzle roll spin ding",
    -27: "toast error ready page back open close heart clink rustle blip flick sniff plink ratchet pick",
    -30: "press tab toggle pour tick",
    -33: "tap release step.light",
    -37: "count",
}
wanted = {name: loud for loud, names in SHELF.items() for name in names.split()}
file = path("core", "client", "Stage", "Sounds.luau")
text = open(file, encoding="utf8").read()
off = []
for name, loud, *_ in table("sounds"):
    key = f'["{name}"]' if "." in name else name
    at = text.find(f"\n\t{key} = {{")
    if at < 0:
        continue  # Jokes.luau, Awakes.luau: jokes.py --shelf
    body = at + text[at:].index("{") + 1
    head = text[body : body + 40]
    if re.match(r"\s*says = ", head) or name in ("wind", "rain", "fire"):
        continue  # a voice: throats.py; the loops have the volume their caller gives
    if name not in wanted:
        off.append(f"{name}: no place on the shelf")
        continue
    gap = wanted[name] - loud
    if abs(gap) > 1:
        off.append(f"{name} {loud:.1f} should be {wanted[name]}")
    if "--look" in sys.argv:
        continue
    old = re.match(r"(\s*)loud = ([\d.]+),", head)
    now = (float(old.group(2)) if old else 1) * 10 ** (gap / 20)
    rest = text[body + (old.end() if old else 0) :]
    text = text[:body] + f" loud = {now:.3g}," + rest
if "--look" not in sys.argv:
    open(file, "w", encoding="utf8", newline="\n").write(text)
print(len(off), "off:", "; ".join(off))
