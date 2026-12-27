# Hold: after the fight it sits in your hands

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section hold. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`.

## What the player sees
Two hands, and in them somebody very small who looks up. Its body asks: a belly that is held up, an ear that leans over, a shiver, a
hum. The finger answers. When it is right it shuts its eyes and leans into the hand, and a heart fills. Then two pictures: keep its lights for a
while, or give them back. **Whoever wins has a new friend** (27 Dec 2026): most families come along after one won fight, whatever the hands do. Only a rare
one wants to be met twice and the rarest three times; then the screen says how many hearts are missing, and that giving its light back is worth one.

| Game | It asks | One does |
|---|---|---|
| rub | belly up | strokes across, not too fast |
| scratch | bends an ear, then the other one, then its chin | scratches there |
| rock | sways | sways it, slowly |
| lift | stretches up, then wants down | up, and down |
| still | shivers | a hand that does not move |
| tickle | wriggles where it wants it | taps there |
| hum | opens its mouth and hums | holds while it hums |
| look | peeps through its paws, looks away | comes closer only while it looks away |

Pad: A holds, the left stick moves the hand. Keys: Space and the arrows. One line of words under the hearts says what to do ("Rub its belly"); after 2 s without a finger a mitten of chalk does.

## Decided here
- **Any touch gives the heart.** How right it was (from 50 %) is only told in the topic `Held`: nobody goes home without a heart for being clumsy.
- **Who is sure to come along is sure** (`sure`): it joins also when she keeps its Big, goes away or loses the line, and its lights fly home by themselves.
- **A rare one whose Big is kept does not join**: giving it back is the heart that is missing.
- **Without lights** there is nothing to give back, so the only question is its favourite treat.
- **Its favourite** is something to eat from its own world.
- **It ends by itself**: a game after at most 20 s (from 9 s on it helps along), holding after 45 s. Whoever puts the phone away loses nothing.
- **Nobody waits for a picture.** After three seconds the game begins with the body that is there. When the hands have not come it sits
  in the grass until they are there, and is lifted (they are made from the bow on, `Lap.Soon`); nothing ever stands in for them.
- **They are her own hands**: her skin or gloves, her sleeves, fingers that close until they lie on its fur (`Hero:Hands()`, lane hero, 25 Dec). One strokes,
  the other goes on carrying. The mitten of chalk that shows her how is never one of hers: while it strokes, both of hers lie under it.
- **It wears its leaf on the lap** (`Wild:Wear`), as in the meadow and in the ring, and shakes it off in the moment it becomes a friend.
- **Two fingers, never a whole hand**, a third as wide as its face, from the side of the thumb and a little from below. They never lie on its
  eyes or its mouth: a finger that is there strokes its cheek or its chin (`Lap:_skin`, with a spec).
- **Hearts fly into the row** above, into the next one, and stay on the glass. On a second visit the same day they only rise a little.

- **Three hearts a meeting at most**: one for holding, up to two for pops in the body it loves, one for its Big, one for a treat, whichever come first.
  Whoever has beaten it as it loves gets it eager: it jumps into the hands by itself and is half content.
- **The first friend** (`own`) is only stroked, hiccups one light back and stays. No picture to choose.
- **Three honest defeats** by one family on one day are a heart (`Comfort`): it comes over and is nice. Once a week, never the heart that makes a friend.
- **Whoever has only watched** a fight has nothing to hold.
- **The ribbon** (HANDS.md 4): it may go before it is content. It hops off and waves: no heart, ten stars the first time that day (a loved treat
  brings a heart, which is worth more than any number of stars, so ten is only a thank you). The first friend of all has no ribbon.
- **Under a sky of candy** every treat is its favourite; the one she has most of is offered.
- **Without a hero** (a stage, a spec) two of cloth do it: `HANDS` in `src/client/Lap.luau`.
- **What grows before the hands** hops aside while they are there (`Ring.Room`).

Pictures: `python tools/shot.py hold/<scene> --size 568x320` with `look`, `first`, `eight`, `eight2`, `back`.
