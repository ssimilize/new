# Friends

The monsters a player owns, and what each of them can hold.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section friends. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`.

## What the player sees

- **Big Mama** from the first second; on the screen she is called Mama Mountain. Every friend can be every body, if the lights are there: what
  has lived too little for it gets dizzy after 12 s and sinks back (`Holds`, Big; NUMBERS.md 21.9). All four sizes have one name (21.10).
- **Three walk together.** You ride the first. The other two are kittens and run behind you; when you gallop they jump on your back, when you
  are a house one sits on your head; when you stand they get off, play with each other, and curl up when you stay long (`client/Pal`).
- **The album** (`Screens/Album`): one friend a page; its four bodies as outlines that fill (3, 8 and 20 different first times), and the 36
  first times, each on a patch of the land where it was. A real photo lies on it as long as the visit lasts.
  The hanger beside the hoop lays coats and hats over the page, the bowl the three best treats of the basket (`Hold:Treat`).
- **First times** are told by whoever sees them (`Remember`). `server/Firsts` sees eleven itself: bridge, leap, swim, view, grass, bath, new land,
  rain, night, the first thing grown and the first lights borrowed. A spec holds that every kind of `content/Memories` has a caller.
- **A guest from under the cloud** fills its page at once and does everything a friend does, but it counts as a family (`Families`) only
  when its own land is open. At the first join after that `Home { families }` says whose lights come flying home.
- **The page of a swapped friend** is written when it has been hers for twelve hours and over a change of day (05:00 UTC):
  no book goes round in one evening, nor in the minute in which the day changes.
  `MayMove` says beforehand what `Move` would say; nobody gives or takes in a fight.
- A look this family has never worn in her book, won in a great weather, sews `rain1` to `rain8` at the patch of that land (`Story:Sew`); eggs,
  swaps and presents do not. Whoever made that weather gets a heart for it (`Clouds:Thank`).
- A family or stuff this version does not know is laid aside (`lost`) and comes back when it is known again.
- **The book** (`Screens/Book`): 36 families in nine stuffs, 324 patches; each family with the sentence it is known by and its hearts. Behind the
  lands the nine tricks (saved by ring, `profile.Ring.tricks`; all nine: the page glows and a sock theatre comes home) and the weathers she made.
- A friend that comes along at once because her hands are full says so on a label (`Join { tell }`).

- **The evening of the twelfth light** (`server/Abreast`, DAY14.md 6): her three grow once by themselves, one every 1.2 s, a hill, a house and a horse
  side by side: twelve is exactly that. It waits until she has three, is free and stands where there is room; whoever has lived most is the hill. It
  stays so until she changes it (who has lived too little gets dizzy, as always). Once for ever: `grown` in the save.

## Decided here

- Of other players you see the monster they ride and those they have set down; the two that run behind them are not drawn (`NUMBERS.md` 14.11).
- A page of the book is a number: bit 0 the plain coat, then the ten coats in the order of `content/Coats`: that place is in
  every save, so **a new coat goes to the end of the list, never between**. A patch gets a band in the colour of each. `Page` writes it; 25, 50
  and 75 pages give a light of your own (`Big:Grant`; NUMBERS.md 17), 12, 24 and 36 families in one stuff sew silver into the patch of its land (`Story:Sew`).
- Where a follower runs is up to each screen; only who they are is told (`global.packs`). Their place is never used for a rule.
- One touch for both (`Friends:Place`): who runs behind you stays here, who was set down comes back.
- In the ring all three may have lights, but only the ring gives them; nobody joins or leaves the team meanwhile.
- A set-down friend comes back by itself from 260 studs away. Its lights come back with it.
- A memory is written as `"<land> <size> <day>"`: enough to draw its patch again; photos are not saved, the engine has no place for them.
- A friend that goes over to another player (`Move`, both at once: `Swap`) goes through `ctx.Handover` (kind `friend`): never in two saves,
  never in none, whenever the server dies. It takes its first times and its coat along, not its given name. The coat stays on it.
  Big Mama never goes, nor the last one, nor one that is set down or at work.
- `Wish` chooses for all ways who comes: first a family she lacks, then one she lacks in the stuff of this land.
- What works at home is told by `RegisterPost`: then its lights come from the purse `home`.

## Cheats and their specs

Riding what one does not own, the same one twice, a coat she does not have, lights for one that runs behind, a friend
in two saves: `tests/friends.spec.luau`.

## Names (design/wild/PEOPLE.md, 4)
- A given name is seen by its owner only: `packs` does not carry it, others read the name of the family, and it is gone when the monster
  changes hands. One name in 60 seconds for all monsters together (`named` is in the save, so leaving does not help).
- When she comes, every stored name waits in `given` until the filter has passed it again; silence of the filter: asked again each minute.
