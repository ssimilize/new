# Mount

You and your lead monster are one body in four sizes. The body moves on your screen in the same frame as your thumb; the server is told where it is
and believes it, or puts it back softly.

| File | What it does |
|---|---|
| `src/shared/Motion.luau` | how a body runs, jumps, falls, changes, and the nine laws of the stuffs, as pure numbers |
| `src/shared/Solids.luau`, `Shapes.luau` | what it bumps into and stands on: slices of the real meshes, written by `lune run labs/body/solids` |
| `src/shared/Sight.luau` | where the eye is behind her, and that nothing stands between it and the rider |
| `src/shared/Frames.luau` | ground that moves (the giant under a home, the dog that gets up), as pure numbers; `Mount:Frames` |
| `src/shared/Seats.luau` | from where one sees the hero on every house and hill; written by `python labs/body/seat.py` |
| `src/shared/Config.luau` | how each size feels, what the server lets through, the camera of each size |
| `src/server/init.luau` | where everybody is, who has her (`Take` / `Give`), climbing up behind a friend, baths |
| `src/client/init.luau` | thumb, steps, the others, what stands around |
| `src/client/Body.luau`, `Eye.luau`, `Feel.luau` | monster and hero; the camera; dust, wind, things that hop, bend and are flat |
| `src/client/Rooms.luau`, `Trail.luau` | walls of real parts (dreams, homes); the paint behind a painted one |

`lune run labs/body/quick systems/mount/tests/motion.spec.luau` runs a pure spec in a second (`motion`, `sight`, `frames`). `labs/body/solids -- --missing`
cuts the shape of every new thing in a land, `labs/body/noshape` says which has none, `labs/body/folded` walks every size into a folded land and out.

`lune run labs/body/feel` prints what a number in `Config.FEEL` does: how high, how far, how fast it answers. Try it in Studio: `labs/body`.

## Decided here

- **The character of Roblox only carries messages.** Its state machine is off. A capsule cannot be 96 studs high, step over a house and shoot through
  a mouse hole, so the body moves by its own numbers and the root goes along for the others to see.
- **Small things do not collide.** What is lower than 42 % of a body is stepped over and gets flat for a moment. So a hill walks through a village
  without a single wall, and "who is big enough" is answered by looking.
- **In the air the rider stays where he is.** Growing lets the feet down (a slam), shrinking pulls the small body up to him. A hill that jumps and
  becomes a kitten is higher than any hill can jump. That was not planned; it is the best move we have.
- **What shrinks or grows under you throws you.** By the number of sizes. Nobody else may change what you stand on.
- **Too fast is a gift.** Speed above one's own only fades (0.9 s on the ground, 6 s in the air); nothing brakes it at once.
- **No room, no change.** Growing looks for a free place near by; without one the body says no with a wobble before anything has changed.
- **On ink** you run on air only while you run. **On jelly** every fall comes back, more with the jump held. **On film** a second jump in the air goes
  back five seconds. **On foil** holding the jump glides. No new button for any of the nine.
- **Speed limit on the server:** 1.5 times the fastest she could be in the last 4 seconds, saved up for 1.5 seconds. Slow lines are believed. Who is put
  back begins with nothing saved. Somebody who throws her further says so first (`Mount:Lend`).
- **Leaves and clouds are decks.** She jumps up through them and lands on top; their rim is no wall. Every other roof stops her head, and never pushes
  her aside. That makes the beanstalk climbable: a hill jumps beside it, is a kitten at the top, 150 studs high, and comes down on the third leaf.
- **A kitten sinks at exactly its own speed,** a sail at exactly that of its foil; nothing pulls harder.
- **The eye.** What is thin or small and stands between eye and rider becomes glass in 0.15 s. Before a large thing the eye comes forward, over a hill it
  rises. When somebody beside me grows, the eye is out of the way first.
- **On a house and on a hill he is on her head.** Behind a tail, wings or drums nobody sees him. While she runs the eye is right behind him: he is in the
  middle, a sixth of the picture high, only tips of her in the lower edge. Every monster has a seat of its own, searched with rays against her measured
  parts; the eye is never in one of them. `false` in Seats: a shell or a high back hides him from everywhere near, she is seen from far out (scarabit,
  eclipsette, pebblet, ...). When she stands for a moment the eye goes out until one sees all of her.
- **Ground that moves carries you.** On a deck she runs in its numbers; only the last step puts her into the world. Who jumps off keeps its speed.
- **What lies on its side bumps into nobody** (more than 20 degrees): whoever put it there brings its top (`Land:RegisterTop`).
- **Water stands as high as `Land:Water` says.** `Mount:Floor` lays ground over it for one player.
