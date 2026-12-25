# Big

The ledger of all golden lights: who holds how many, what size everything has. A light is 1 Big: kitten 0, horse 1, house 3, hill 8.

| File | What it does |
|---|---|
| `src/server/init.luau` | the ledger: purses, loans of 90 seconds, story things, rounds with lights of their own. API in its header |
| `src/client/init.luau` | sizes as one sees them (at once, taken back when the server says no), the ladder, things one can touch |
| `content/Light.luau` | what THE LIGHT looks like, as pure numbers: `orb` and `glow` for a point of it, `draw` for a whole picture |
| `src/client/Glow.luau` | the one maker of it in the world: orb, glow with rays, breath, sparks, tail, lamp. `Big:Glow(size)` gives one to everybody |
| `src/client/Lights.luau` | the balls that circle, fly out, come home, and try although they are too few; `Lay` for those that lie or stand in a bag |
| `src/client/Touch.luau`, `Rim.luau` | the finger that slides on a thing, and the golden line around what it would take |

## Decided here

- **THE LIGHT is painted, not a ball of Neon.** Neon is one flat yellow in the sun. A picture that always looks at the eye has a white core, honey, a
  darker rim and a soft glow with slow rays at noon and at night. Four instances each; 30, 48 or 64 of them by quality, the own ones always come first.
- **Several lights that go in are one sound that climbs** (`light.pour`), one alone rings (`light`), out of a thing it is `light.fly`.
- **A slide starts on a thing, or it is a look.** Up or down first, or a moment of rest on the thing: it slides. Sideways first: the picture turns.
- **The thumb that walks takes nothing.** A touch in the lower left (42 % of the width, two thirds of the height) is the stick, whatever lies under it.
- **Over scenery, up and down is looking up and down;** a rest of 0.35 s takes the thing. Over one of the twelve kinds up and down slides at once.
- **A finger that belongs to somebody else** (`Big:Fingers`): the night pulls lights with it, `Touch` stays out.
- **One golden line, not twenty.** It is around the thing under the finger or the pointer, else around the nearest one ahead.
- **A "no" is shown, not written.** Too few lights: those you have fly half the way, shake their heads and come back; the thing shakes its head too.
- **Lights you have asked for are already gone from the ladder** before the server has answered.
- **A hand in somebody's home** (`hand` in what a kind's `Look` says): the home pays first, the hand what is missing, for 90 seconds; then the home
  pays or the thing sinks. Who is not invited gives everything out of the own hand and can only make a thing bigger, up to the wished size.
  Several hands may be in one thing. Only a player's wish opens a hand, never a system: a mood or a worker gets what the home has.
- **What leaves the world gives its lights back at once** (`Big:Forget`); what a hand has put into a thing at a home comes home with `Big:GiveBack`.
- **`Big:Play(player, nil, "stay")`** ends a round and every body keeps its size, as far as her own lights carry it.
- **`Big:Pour` takes as little as is enough**, step by step out of the first thing; when it cannot be, nothing has happened and nobody is told.
- **A golden line only where something happens:** around the twelve kinds of each land (`Land:Rim`) and what belongs to players. A finger may still
  change scenery, and then sees the line.
- **What is granted beyond twelve is not lost:** `Big:Over(player)`, it burns at home.
- **`Held` and `Refused` say everything a picture needs:** where the finger is, what it wants, how many lights are missing.
- **Every friend can be every body** (21.9). Nothing on the ladder is locked. What has not lived enough for a size (friends say so: `holds`) keeps it for twelve
  seconds, sways, says hic and sinks back to what it can hold; its lights are home at once. Changing again starts the clock anew, a round (`Play`) and a
  fight (`RegisterSteady`) stop it.
- **The sky lends too** (`Big:Shine`): two lights in a comet's weather, one for two noses. Nobody has to give them back: they go out by themselves, are not
  counted as borrowed, and what stands with them pops softly. The sum stays right through all of it (spec, a thousand random calls).
- **A light can stay behind** (`Big:Leave`): it burns at a friend's gatepost, nobody else has it, no clock ends it; it is back when home says 0 or she leaves.
- **The first hand may begin.** A house takes five lights to be a hill and each friend has three or four: whoever comes first puts in all she has when a
  friend stands there (`Big:RegisterHelp`, mount says who), pale ones show what is missing. With a stranger beside her it stays a no; her
  screen has let the lights fly by then, and they come back, shaking their heads.
- **Two friends fill one thing together.** A wish that is too large for one hand puts in what this hand has, when a friend's lights are in the thing already:
  the size follows the sum, each one's lights fly home by their own clock. On the screen each friend has a glow of his own (the first hand gold, then rose,
  sky, mint, violet), all of them climb one row of sounds, they circle over the thing, and pale ones show how many are missing. A thing at a home has no such
  ring: there the home pays. Topic `Big.Together`. A thing counts from its edge: what has become a hill still gives its lights back to who stands before it.
- **Whose lights are in it** (`Big:Giver`): mine when I have asked, else those of whoever stands nearest. The hero's arm asks that.
- **Story things** keep a size for each player; when a system sets one, no light moves.
