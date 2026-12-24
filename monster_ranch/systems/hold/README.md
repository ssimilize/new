# Hold: after the fight it sits in your hands

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section hold. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`.

## What the player sees
Two hands in white gloves, and in them somebody very small who looks up. Its body asks: a belly that is held up, an ear that leans over, a shiver, a
hum. The finger answers. When it is right it shuts its eyes and leans into the hand, and a heart fills. Then two pictures: keep its lights for a
while, or give them back. Given back, they fly into it, it hops home and is large again. With all its hearts it comes along.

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

Pad: A holds, the left stick moves the hand. Keys: Space and the arrows. Nobody shows it in words; after 2.6 s without a finger a pale hand does.

## Decided here
- **Any touch gives the heart.** How right it was (from 50 %) is only told in the topic `Held`: nobody goes home without a heart for being clumsy.
- **Keeping its Big never makes it join**, except when somebody else has given it full trust (`hearts = true`).
- **Without lights** there is nothing to give back, so the only question is its favourite treat.
- **Its favourite** is something to eat from its own world.
- **It ends by itself**: a game after at most 20 s (from 9 s on it helps along), holding after 45 s. Whoever puts the phone away loses nothing.
- **White gloves for everybody.** The hands are the same whatever she wears.
- **Two fingers, never a whole hand**, a third as wide as its face, from the side of the thumb and a little from below. They never lie on its
  eyes or its mouth: a finger that is there strokes its cheek or its chin (`Lap:_skin`, with a spec).
- **Hearts fly into the row** above, into the next one, and stay on the glass. On a second visit the same day they only rise a little.

Pictures: `python tools/shot.py hold/<scene> --size 568x320` with `look`, `eight`, `eight2`, `back`.
