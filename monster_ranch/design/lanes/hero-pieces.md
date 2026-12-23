# Pieces for the hero: what holds for every lane that makes them

For `hero-hair`, `hero-wings`, `hero-fx`, later `hero-wear`. Read `design/lanes/README.md` first (it wins), then `design/HERO.md` (the design and the contract), then this page, then your own.

The owner, 23 Dec 2026: "players should be able to choose from 100s of customization options from hair to wings ... insane effects and look extremly high quality ... make skin inspired by viral ideas like anime and popular media ... recognizable
look players would click on". And the same day about pets that were made in a hurry: "some of the pets sessions seem to be getting lazy and modeling the pets to a way lower quality than they should". So: **quality before number.** There is no time limit
and no number to reach. Ten pieces somebody wants to have beat fifty that are "fine".

## Complete sets first

`design/hero/sets.json` has twenty-two sets with their idea, and `art/hero/sets/<id>.jpg` the drawn sheet of each: our own hero in four views wearing the whole set. **Every lane builds its part of the same sets, in the order of the list**, exactly in the
colours and measures of the sheet, so that hair, wings, clothes and effects of different sessions become one skin. After the sets come the pieces that belong to no set (lists on your page).
A set is one look with its own colours; every piece must also work in other colours (channels), at least: its own, white with gold, black with neon.

## How a piece is made

1. **The idea in one sentence**: what a child says who sees only the outline, and the twist that is ours. A piece without an idea is not made.
2. **The target.** Set pieces: the sheet of the set. Others: `python tools/concept.py wings/ember "<what it is, colours, mood>"` draws our hero in four views with it (two takes in `build/concepts/`); look at them large, choose or correct
   (`--fix 1 --ask "..."`), keep one (`--keep 2` puts it into `art/hero/<slot>/<id>.jpg`). Codex always runs `gpt-6-luna` at max effort (the tool does it). Nothing painted there goes into the game.
3. **Build** `systems/<your system>/src/shared/Wear/<slot>/<id>.luau`: one file, plain numbers, like the finished pieces in `systems/hero/src/shared/Wear/`. Files of all systems whose name begins with `hero` are found by themselves.
4. **Look, at full size, beside the target.** `lune run systems/hero/tools/view <look> turn|wide|head|poses|moves <name>` draws in seconds, `python tools/shot.py <scene>` is the real picture. Put sheet and model under each other at the same height, four
   views, and write down the five worst differences and everything that looks cheap: corners one can count on a round outline, thin or doubled ink, muddy tones, a flat card seen from the side, parts that float or poke, a bald spot, a hole at the root.
   Mend, look again. Ten rounds are normal, three are suspicious.
5. **Move it**: run, fly, dive, fall, cheer, carry. Nothing cuts through head, hair, arms or ground; soft things follow with their bones and come to rest; wings open and fold. Look at the strip, not only at the still.
6. **From afar and small**: the far version (8,000 triangles for the whole hero, with its ink line) and a picture of 256 px: it is still the same thing.
7. **A judge who did not build it**, for every three pieces: `yard-verifier` (sonnet, high) gets sheet, pictures and this page: "the ten clearest differences, worst first, and everything that looks cheap". Mend, then a new judge.
8. **Then the lead**: `SendMessage` to `local_f224f2a0-5494-4a0d-b236-758b1de0b42a`, one line and the path of one picture (sheet above, model below). Your first three pieces at once, later in groups of five. Go on while you wait.

## The bar

`build/shots/hero_faces/hero_faces-strip.png`, `build/shots/hero_wings.png`, `build/shots/hero_awake/hero_awake-strip.png`: this hero stands. What you add must not be the poorest thing on it. A still of it could be the picture of the game in the store.

## What four strangers found on the first hero (23 Dec 2026): do not build it again

- **The face stays free from the side too.** Locks beside the face stand at 80 degrees or further round, at most 0.42 wide; no lock hangs before the eye in a three-quarter view.
- **The back belongs to the flight.** The camera is behind and below her: long hair, tails and wings leave jacket and trousers visible (hair ends above the waist or is narrow), and both wings are still two when she leans.
- **Shade is a shape, not a stain**: a wide band where the light does not reach, few folds. Loose drops, small lilac strokes and anything that turns into a blot when the arm goes up are left out.
- Something that ends in something else (belt under a hem, boot in trousers) is clearly inside or clearly outside; two surfaces at the same height make ragged edges.
- What hangs long and thin rises badly when she awakens: look at `view <look> awake`.
- **Signs that belong to somebody**: a star in a ring on a shoe, white-gold spikes with an aura, purple spikes with a gold puzzle. When a stranger says a name, change it.

## Rules

- **Own designs only** (`design/HERO.md`, section 11). Genre and archetype are free; characters, names, logos, costumes, songs of somebody are not. The test: a fan names the genre, never a title. When a drawn sheet looks like somebody we know: change it.
- Looks only: no piece changes weight, height, stars or luck. No chance for money, no "never again".
- Colours come from channels (`hair tip main second accent metal glow skin`), never fixed numbers, except eyes, food and such.
- Limits are in `systems/hero/tests/Pieces.luau` (triangles with ink near and far, four bones a vertex, nothing over the eyes). They fail the piece, not the spec.
- `packages/Wear`, `core/client/Hero`, `systems/hero` belong to the lane `hero` (`yard msg lane:hero`); the figure is frozen since 23 Dec 2026, it is added to, never changed. Need a new way to build something? First in a file of your own (`systems/<yours>/src/shared/Build/`);
  when two lanes want it, ask hero to take it in. A fault in the kit: `yard msg` with the exact line.
- Name and one sentence of every piece in English, Spanish and Portuguese (`Text.luau`). Its row says set, tier (1 to 5) and how one gets it (parcel, set, milestone, hearts, season): `design/HERO.md`, section 9.
- Commit after every finished piece (`python tools/commit.py`), keep a table of your pieces in the README of your system: id, set, tier, triangles near and far, state (built, judged, passed by the lead).
- Helpers: up to three at a time, a finished piece as example, one piece each, model and effort stated: `yard-builder-hard` (opus, high) builds, `yard-verifier` (sonnet, high) judges. You open every picture of theirs yourself before it counts.
