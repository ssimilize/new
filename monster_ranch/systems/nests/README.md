# Nests

Eggs, and the land in which they hatch.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section nests. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`. Numbers: `src/shared/Config.luau`.

## What the player sees
1. **Two friends lay it.** In the corner of the ranch stands a cradle. With two friends in the team who share three memories, and a pool of four lights,
   the cradle shows a heart: feathers, and an egg with the colours of the first one falls into the straw.
2. **It comes along.** Touch it and it hangs on your back in a knitted cloth. Everybody sees it. It sways, hiccups, purrs; stroke it and it squeaks.
   No nest rests: the same two lay again when each of them has lived something new.
3. **It hears the land.** After a while there is a hole and an eye looks out, at you or at a place. Then the land climbs up the shell
   (clay, foil, wool...). Then its cracks shine and it knocks, once, twice, impatiently: a tap on it
   opens it here, or she carries it on to where she wants it. 40 minutes of play for a common family, 60 for a rare one, 80 for a legend.
4. **It wants to see something.** One wish at a time, a picture above it: a place it leans to (it knocks, faster the nearer you are), getting wet, a
   mouse hole, the head of a hill, a song in three sizes, a ring won, another egg. There: hearts, and a sixth less to wait. Then it shows
   a hand: stroke it, and it thinks of the next one. Three in its life, so half the time for whoever takes the long way round.
5. **Big bodies are warm.** A house warms a quarter faster, a hill half again as fast, also a friend's.
6. **Three taps.** It hops off your back, cracks three times, and somebody made of that land comes out in its own way: an ink blot that shakes itself,
   jelly that cannot stop bouncing, a clay pancake, a plush sneeze, foil blown up too far, wet paint, three takes of film, a ball of wool with eyes, a
   moon child that nobody has told to come down. Then it looks up, and finds you.
7. **Or a bed at home.** With 40 of a stuff small baskets stand beside the nests: that bed, and no walking.
   One egg a night hatches there (the morning is 05:00 UTC): the one beside the biggest sleeper, a moon hangs over it. So: who sleeps big tonight?
   Taken out early, all 40 come back.
8. **The egg that hops** (way `lostEgg`): follows on two red boots, stands still when you turn round, and now and then wishes for one size to sit on it.
   Four times, then it opens wherever you are.

9. **It wears the weather.** A whole minute under thunder, snow, candy, a comet ... with it on your back, and it has got into the shell. Or a jar of weather
   out of a ring (`Nests:Jar`): the jars stand beside the nests, one of them poured over an egg.
10. **A cap** (work of the place that fetches, `Nests:Cap`): knitted, with a bobble. Its next wish counts twice, and the little one comes out with the cap on.

## Decided here
- Wishes come out of what can be done here and now (`may` in the server), what it has seen least first. None has a clock; ride into another land and it
  wants the same there, or something else.
- **Dew:** the first go of each kind of thing on a real day warms the egg on her back like four minutes of carrying, one shower a second. Without an egg five wait.
- **A sky:** only with system `clouds` and somebody in the land who can be a hill. Others see that wish as high as a house, up to 500 studs away: whoever sits on a hill reads it.
- A wish granted is a memory for the two: the lead remembers its first egg, and the little one hatches with as many memories as it had wishes granted.
- Beside the biggest sleeper: the largest body whose fur reaches the cradle, ridden or set down, also a guest's; of two eggs beside the same one the nearer.
  What was last seen counts for the night. The others follow, one every morning, also while nobody is there.
- A song in three sizes: three sizes near it within ten seconds, whether you change yours or friends stand around you.
- The first weather that had its minute stays, so that a wanted one is not lost on the way home. A jar has the last word.
- `native` (silver) is sewn when it hatches in the land whose sky it wears.
- No dice: the first of the two gives the family, the second the coat (else the first).
- Warmth is counted for every land by itself and never lost. The stuff is that of the land where you open it.
- Who has not moved for 90 seconds only holds the egg. A dream is no land.
- A full nest lays none; the egg on her back and the one that hops leave their place free, and a gift always fits. Cradles, and so beds: 1, and one more at home steps 3, 6 and 9.
- "Home" works from everywhere. No egg can be lost, broken, sold or stolen.
- The corner at -36, -36 from the middle of a ranch, 13 studs around, is kept free by `home`.
- No gold on eggs: gold means Big. Yellow families show the colour of their light.

## Files
`client/World`: `Egg` (alive, every state), `Back`, `Nest`, `Tail` (hops), `Hatch` (three taps, nine births, what others see), `Toys` (shells), `Puppet`, `Me` (where
and how large somebody is). `shared/Kit`: recipes `nest/...`; the nine shells are those of `systems/eggs`. Pictures: `nests_kit`, `nests_back`, `nests_hatch`.

## Still to come
Twin eggs with a friend (way 21), a visitor's monster as a parent, `lostEgg` through `Wild:RegisterWay`, eggs on the walking home (`home/TOGETHER.md`: the stuff outside
the door for nothing).
