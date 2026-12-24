# Eight heads for the eight anime sets (brief, 24 December 2026)

Until today all eight wear `spark`, the starter hair, in another colour. Three outside judges named that first in every report. How a
hairstyle is built, its rules and the loop: `new_hair.md` in this folder. This page says only what is new.

**What must come out:** eight heads that one tells apart at 60 pixels *by outline alone, from behind*. Nobody looks at the front while
playing. So each has one large idea, and the idea is in the outline. Not one of them is a crown of spikes.

**The line.** Anime *kinds* of hair are free, a character is not: a head never repeats the hair AND the colours of a known figure in the
clothes that go with it. Two drawn briefs did, so they are changed below (`limitbreaker`, `pilotzero`). When in doubt, choose the odder shape.

| Set | Pieces | The idea, seen from behind at 60 pixels |
|---|---|---|
| `limitbreaker` | hair `heavythoughts` Heavy Thoughts | Dark chestnut, ends sand. Two braids as thick as her arm, to the hips, and at the end of each a **grey stone ring as large as her fist**, scratched and chipped. They hang dead straight, pull the head a little back, and come late and heavily after every turn: she trains even with her hair. The top combed down flat to a parting, a rope band round the brow. No tuft stands up, nothing is teal, nothing glows |
| `pilotzero` | hair `landingpad` Landing Pad | Apricot orange, ends cream (her suit is white and lilac, from behind head and suit ran into each other). Smooth as a bowl on top, and all around below the ears the ends flip **out and up in one round brim**, like a saucer. On the brim small mint landing lights that run round one after another. No clips, no bob that lies against the cheek |
| `ribbonvow` | hair `doubleknot` Double Knot | Peach, ends cream. Half of the hair is tied on top into **a bow made of hair**: two fat loops as wide as her head, a knot, a star clip in it; the rest falls in three broad waves to the shoulder blades only, so that the bow of cloth on her back stays free |
| `nightschool` | hair `lopsided` Lopsided | Straight, ash grey. Cut on a slant: at her left ear it ends at the ear, at her right it reaches the collar bone, **one clean slanting edge** all round the back. One plum strand on the long side. Heavy, smooth, blunt: swings like a curtain |
| `moonpatrol` | hair `halfmast` Half Mast | Dark teal. A high knot folded over once and tied with a cream cord: a fat loop that leans forward, its **ends stand out behind like a paint brush**. Two long strands before the ears to the chest, the nape combed up and bare (hair on the skull, no skin gaps) |
| `grandvoyage` | hair `saltandwind` Salt and Wind + hat `knottedcloth` Lucky Dots | Sea green, short, thick, blown to ONE side by a wind that always comes from her left. Over it a **coral cloth with cream dots**, tied at the right side with two long ends that flutter. The cloth covers the top of the head |
| `setpoint` | hair `timeout` Time-Out | Warm chestnut. A broad sky blue sweatband with a cream stripe; out of its top the fringe stands up and falls over like **a fountain**, behind it the hair is cropped short and neat |
| `pawcorps` | hair `undercut` Behind the Ear + hat `rubberduck` Missed a Spot | Sandy, a short wet bob, one side behind the ear. On top a **heap of white foam with a yellow rubber duck** in it: she has washed a giant again. A bubble rises from the foam now and then, a flake slides down at the back |

Colours are in `design/hero/palettes.json` (then `python systems/hero_wings/tools/palettes.py`); hair and tip of `limitbreaker` and
`pilotzero` are already changed there.

**Room.** The whole hero may have 34,000 triangles near. `lune run systems/hero_wear/tools/count <set>` says what the clothes take: for
`pawcorps` and `limitbreaker` a head, hat included, may take about 5,500; for the others 8,000. Far 30 % of that.

**Names** go in through `python build/tailor/names.py hair "English|es|pt" ...` (hats too), rows into `systems/hero_hair/README.md`.

**Done** when for each: `lune run systems/hero_wear/tools/check <set>` 0 failed, `count <set>` without TOO MANY or WRONG, seen from
front, side, back and in flight with its clothes (`sh systems/hero_wings/tools/see.sh <set> sheet back flight`), and once shrunk to
60 pixels beside the other seven: `build/tailor/strips/heads_60.jpg`.
