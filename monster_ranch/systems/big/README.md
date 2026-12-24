# Big

The ledger of all golden lights: who holds how many, what size everything has. A light is 1 Big: kitten 0, horse 1, house 3, hill 8.

| File | What it does |
|---|---|
| `src/server/init.luau` | the ledger: purses, loans of 90 seconds, story things, rounds with lights of their own. API in its header |
| `src/client/init.luau` | sizes as one sees them (at once, taken back when the server says no), the ladder, things one can touch |
| `src/client/Lights.luau` | the balls that circle, fly out, come home, and try although they are too few |
| `src/client/Touch.luau`, `Rim.luau` | the finger that slides on a thing, and the golden line around what it would take |

## Decided here

- **A slide starts on a thing, or it is a look.** Up or down first, or a moment of rest on the thing: it slides. Sideways first: the picture turns.
- **One golden line, not twenty.** It is around the thing under the finger or the pointer, else around the nearest one ahead.
- **A "no" is shown, not written.** Too few lights: those you have fly half the way, shake their heads and come back; the thing shakes its head too.
- **Lights you have asked for are already gone from the ladder** before the server has answered.
- **A hand in somebody's home** (`hand` in what a kind's `Look` says): the home pays first, the hand what is missing, for 90 seconds; then the home
  pays or the thing sinks. Who is not invited gives everything out of the own hand and can only make a thing bigger, up to the wished size.
  Several hands may be in one thing. Only a player's wish opens a hand, never a system: a mood or a worker gets what the home has.
- **`Big:Pour` takes as little as is enough**, step by step out of the first thing; when it cannot be, nothing has happened and nobody is told.
- **A golden line only where something happens:** around the twelve kinds of each land (`Land:Rim`) and what belongs to players. A finger may still
  change scenery, and then sees the line.
- **What is granted beyond twelve is not lost:** `Big:Over(player)`, it burns at home.
- **`Held` and `Refused` say everything a picture needs:** where the finger is, what it wants, how many lights are missing.
- **Story things** keep a size for each player; when a system sets one, no light moves.
