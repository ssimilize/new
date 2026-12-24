# Lane `hero`: the player's character, alive in the open world

**What it must be:** `design/wild/HERO.md` 1 to 3. The person the player looks at for a hundred hours: rides in four sizes, pulls light with their own hands, holds a kitten in their arms, commands with the whole body, and has a face that answers.

**Yours:** `core/client/Hero`, `packages/Wear`, `systems/hero`. The outfits belong to lane `wear`, the creator to lane `studio`.

**Read:** `design/wild/HERO.md`, `design/HERO.md` (all of 5), `status/hero.md` (tail), `systems/mount/README.md` and its `Body.luau` (who places you on the monster), `systems/ring`, `systems/hold`, `systems/leap`, `systems/story` (what they need you to do), `core/tests/HeroSize.spec`, `HeroCarried.spec`.

**First useful result:** one film strip and then one film in Studio: pull light out of a mushroom, pour it into the kitten, be thrown up as it pops to a horse, gallop, pop to a house, stand on its head. The rider never looks glued on.
**Then:** minute one (kitten in your arms, sneeze; with lane start) · the four commands and twelve calls in the ring (with ring) · the hands of the eight holding games (with ring) · six pops up and six down · swim, climb, slide, glide, clay, bath, sleep (with body, dreams) · twelve jobs shown by hand (with home) · looks that find what matters · eight feelings on the wheel (with hud) · others from afar, thirty people, memory and frame time measured.
**It is good when** one can tell from the rider alone, monster hidden, which size it is and whether the last fight was won.
**Traps:** a rider who sits like a doll; hands beside the thing they hold; four sizes with one pose scaled; a face that smiles through everything.
**You meet:** `body` (`Mount` owns where you are, you own how), `ring`, `start`, `tools`, `dreams`, `home`. Offer one door: `Hero:Do(name, { ... })` with the list in the README, so nobody poses you from outside.
