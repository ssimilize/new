# Kaiju Bay

The second dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): an old film about monsters, up in the sky, and everybody plays along.
The monsters are pets in suits of cardboard, the sea is a row of paddling pools, and the most dreadful monster of all is held up by the
player's **own pets**. No server and no contract: `src/client/Place.luau` goes to the Stack like any world pack.

| File | Holds |
|---|---|
| `src/shared/Kit/giants.luau` | cat, bun and duck in their suits (one common head), their arms, five faces that fit all three, the sole that treads on the pool |
| `src/shared/Kit/city.luau` | storey, windows with neighbours, railway around the tower, house and its roof, floors of rubber, floating block of streets |
| `src/shared/Kit/water.luau` | paddling pool, the bag of water with the octopus asleep in it, splash, ship |
| `src/shared/Kit/air.luau` | helicopter, rotor, beam, engine, carriage, loop of rails |
| `src/shared/Kit/mask.luau` | the mask and its jaw: painted in front, bare cardboard behind; the sun in two halves; `puff`, a cloud of paper (sneeze, steam, what the crew stands on) |
| `src/shared/Kit/items.luau` | star with fangs, swimming ring, sirens (dive), hazard (a toy tank), `ball` (to bounce off), nest (a parcel), cell |
| `src/shared/Bay.luau` | colours and small parts: boards with a cut edge, tape, teeth, eyes, windows, "this side up" |
| `src/client/Place.luau` | tower and its two trains, near and far islands, helicopters, scraps and sparks that fly with the lens |
| `src/client/Ceiling.luau` | the floor: two rings of pools, soles that tread on the beat, giants who stand in the inner ring |
| `src/client/Moments.luau` | roofs (0.18), sneeze (0.5), mask (0.8), trains on the dive |

What one tells friends: "I flew into the mouth of the monster, and in it stood my own cat, as high as a house, and waved."

## Traps

- Faces are things of their own and lie on the head at the same pivot. Whoever changes `BODY` in `giants.luau` changes it for all three and all faces.
- A house and its roof hop in the same phase; the roof hops higher. Give both the same `phase`, or it looks like a mistake.
- `Moments.Pets` is set by `init.luau`. Who owns fewer than three pets sees neighbours in the free places, so the moment never stands empty.
- Own pets are Critters, not Kit things: `place:Own` destroys them with their layer.
- The tower of rubber stands in the way and is bent aside 0.6 s before the flyer. Its lean grows from floor to floor (`each`), so it bows and does not fall.
- The mask opens at the pivot of each half: upper edge at y = 0 for both, 5 times as large in the moment. It opens in two stages: a gap in which
  somebody stands, then wide enough (250 studs) that every ranch flies through with 22 free studs. `tests/way.spec.luau` counts it frame by frame.
- Two half suns of cardboard (`kaiju/burst`) stand behind the pets: without them a yellow pet is lost on a yellow sky. They part 0.3 s before the flyer.
- One word at a time. "HOLD ON!" was a third shout within a second and is gone: the faces of the houses say it.
- Neon burns white: glasses, skins and bellies are paint. Flat scenery (sun, paper clouds) is Neon on purpose, painted two thirds as bright as it
  shall look: under `Calm` a half that hangs upside down is lit from below and was the darker one.
- A face with > < and a wide mouth laughs. A sneeze is a small round mouth, a red nose, spit to both sides, and something that flies away.
- The blast (`BLAST`, clouds of paper) is over before the flyer is there, and the baby is thrown back by it: its box reaches 90 studs to the side.
- Before it sneezes the baby comes up to 60 studs nearer (`closer`, by the speed of the flight): a slow flyer is near anyway.
- A mouth is a mouth only with both rows of teeth in the picture: the upper half opens less than the lower one at first, and the mask keeps its
  distance (`LUNGE`, `LOWER`). Nearer, the lower teeth alone were a fence. Who flies slowly sees it open earlier (`slow`).
- `tests/way.spec.luau` names only the nearest thing: with that one mended the next may show. The jaw is nearest from ranches of middle height, while
  the mask lunges and its mouth is still at the first stage.
- The sky (`core/client/Stage/Sky/Painters/kaiju.luau`) stays warm and without ink: painted as dark as the outlines in front, its giants were as
  loud as the actors.
- The next world begins at 1.0 of the way. What stands 150 studs behind a moment at 0.84 hangs in its floor; the mask stands at 0.8 for that.
- The teeth of the hood end above the eyes. At 256 pixels teeth over eyes are only noise.

Three strangers saw the poster at 256 pixels: "cute giant monster attacks the toy city", "a children's take on a kaiju film, in papercraft",
"a kaiju parody". None named a title for the world. The sun behind the crew is teal and cream: on an orange one an orange pet was lost.

**Flashes:** at most three a second, none with reduced motion (`Calm` in `Ceiling` and `Moments`): spec `flash`.

## Numbers

Parts and triangles are nearly full (limits 320 and 60,000; `lune run scripts/kit -- --of WorldKaiju` counts them in two seconds). Whoever adds
something takes something away. Pictures: `world_kaiju/climb` and `/dive` (WHAT = one view), `/poster`, `/sheet`.
