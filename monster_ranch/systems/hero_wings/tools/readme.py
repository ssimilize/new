# python systems/hero_wings/tools/readme.py: writes systems/hero_wings/README.md, its two tables from the files themselves.
# The text above them stands here in HEAD: change it here.
import glob, re
P = 'systems/hero_wings/README.md'
MARK = '## The parts (written by tools/readme.py)'
HEAD = '''# Wings, tails, capes and packs

What the hero wears on her back. Every piece is built in code from `packages/Wear`: no picture, no AI mesh, nothing to upload. Looks only: none of
them makes her faster or stronger. The clothes are in `systems/hero_wear` (its README tells how a set gets from the drawing to the hero), the kit in
`packages/Wear`, who wears what in `systems/hero`.

## One file, one piece
`src/shared/Wear/<wings|tail|cape|pack>/<id>.luau` returns `{ id, slot, name, set?, tier, channels, make = function(w) ... end }`. `make` puts shapes
with `w:Put` and hangs them on bones of their own with `w:Chain`. The name is English; Spanish and Portuguese stand in `src/shared/Text.luau` (the older
ones in `systems/hero_studio/src/shared/Text.luau`).

Triangles with ink: wings 7000, tail 2400, cape 2400, pack 2600, from afar three tenths of it. The whole hero stays below 34000 near and 8000 far.

## Rules that came from looking
- Players see her from behind, flying. A piece is judged there first, then standing, then from the front.
- Four things must read: at rest, in the beat, in a dive (it folds), in a landing (it follows late). `s.flat` is 0 standing and 1 flying, `s.sweep` grows
  in a dive, `s.beat` and `s.phase` are the strokes, `s.jolt` a push, `s.turn` a curve, `s.open` the moment she shows herself.
- Nothing moves alone: root first, tip late and further (`Move.beat(s.phase - 0.55)`), and nobody is ever quite still.
- A set piece is measured on the sheet (`python systems/hero_wear/tools/cells.py <set> grid 6 0`). What stands above her head goes 0.45 higher than
  drawn, because the head of the model is taller.
- Thin sheets: two forms that touch show no ink between them, so frames and borders are painted on the sheet. Cloth next to a spar is weighted to the wood.
- Colours come from `w.colours` and go through `Tint` where two of them must stay apart: every piece is also looked at in white with gold and in black with neon.
- From afar only large things have ink; a small one needs `far = true` to be there at all.

## Looking and checking
`sh systems/hero_wings/tools/see.sh <set or piece> sheet|wear|back|flight|poses|far` (`WIDE=2000`, `INK=gold|neon`; `<set>-hair-hat` leaves pieces out),
`python systems/hero_wear/tools/strip.py <set> drawing model flight poses` for one JPG of all, `lune run systems/hero_wear/tools/check <set>` for the rules
of the spec in seconds, `lune run systems/hero_wear/tools/count <set>` for triangles. The full spec is `systems/hero/tests/pieces_*`.

'''
def first(t):
    m = re.search(r'^--(?:\[\[)?\s*(?:\n\s*)?([^\n]*(?:\n(?!\n|\]\]|return|local|--!)[^\n]*)*)', re.sub(r'^(--!.*\n)+', '', t))
    s = re.sub(r'\s*\n(?:--)?\s*', ' ', m[1]) if m else ''
    return s.replace('|', '/')
out = HEAD + MARK + '\n\n| part of `src/shared/Build` | what it makes |\n|---|---|\n'
for p in sorted(glob.glob('systems/hero_wings/src/shared/Build/*.luau')):
    s = first(open(p, encoding='utf-8').read())
    n = re.split(r'[\\/]', p)[-1][:-5]
    s = re.split(r'(?<=[a-z])\. |\.$|  ', s.replace(n + ': ', '', 1))[0]
    out += f'| `{n}` | {s} |\n'
out += '\n## The pieces (written by tools/readme.py)\n\n| id | name | slot | set | tier | what it is |\n|---|---|---|---|---|---|\n'
for slot in ('wings', 'tail', 'cape', 'pack'):
    for p in sorted(glob.glob(f'systems/hero_wings/src/shared/Wear/{slot}/*.luau')):
        t = open(p, encoding='utf-8').read()
        end = t[t.rindex('\nreturn {'):]
        g = lambda k: (re.search(r'\n\t' + k + r' = "?([^",\n]+)', end) or ['', ''])[1]
        s = first(t).replace(g('name') + ': ', '', 1)
        s = re.split(r'(?<=[a-z\)])[.:] ', s)[0].rstrip('.')
        out += f'| {g("id")} | {g("name")} | {slot} | {g("set") or "free"} | {g("tier")} | {s[:1].upper() + s[1:]} |\n'
open(P, 'w', encoding='utf-8', newline='\n').write(out)
print(len(out.splitlines()))
