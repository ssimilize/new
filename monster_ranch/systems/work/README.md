# Work

One place makes one work each time, and how large its worker is decides which one: a kitten one fine thing, a horse a set, a house an engine,
a hill a place to live in. Page: `design/wild/home/WORK.md`, short: `design/wild/HOME.md`. Contract, cheat and budget:
`design/wild/CONTRACTS.md`, section work. Messages: `src/shared/Contract.luau`. State and API: the headers of `src/server/Day.luau`,
`src/server/init.luau` and `src/client/init.luau`. What comes out: `content/Works.luau`; how it looks: `systems/made`; the numbers and the pure
rules, for both sides: `src/shared/Tables.luau`.

## What the player sees

- **Shown, not assigned:** ride a monster to a place, touch the picture over it: both do it once, it nods and goes on. Nobody opens a list.
- **Taken off:** over a place with somebody at it the picture is a paw. Tapped on foot, it hops down and comes along, at the end of the team
  (with three already it stays at home). Tapped with another one under her, the two change seats. It gives way to the hand of a round.
- **A thought over every place** (`Thoughts`): the real thing, small, in a cloud. Another size of the worker, another thing. Over a place where one
  could show something floats what the monster one rides would make in the size it has just now.
- **The great ones hold her light:** what a house or a hill has finished stands in the yard (`made_cake`), and she sleeps on it as a kitten. Make
  it small and she is large again. There is one of each kind. No room or no light: it hangs over its place like a balloon.
- **The small ones lie on a table before the place.** Whoever walks up takes along what has a free peg on the washing line, from everywhere.
- **Crates:** garden, mill and fetching fill one beside themselves. A maker runs there and carries it on her head, a large one has it thrown. Crate
  empty: she runs to the meadow and picks it herself, which takes twice as long. Nothing ever stands still or spoils.

- **Evening:** the lantern at the gate, offered from sunset to sunrise (`shared/Night`), by day never. One press and she and her friend lie down
  beside each other; one line says that they sleep until morning and how many minutes that is. Nobody can skip a night, for the clock is the whole
  server's: she wakes at dawn by herself, or "Get up" (B, or a push of the stick) ends it at once. With workers a second button shows the ranch from
  above: every work floats as a thought over its place, and a finger on a sleeper makes it large or small for the night (`Evening`). On a pad: left and
  right choose the worker, up and down drag it, A lets go. **Morning:** what was made in the night stands dark against the sun, its maker asleep on it, and all come running (`Morning`).
- **The party cake** (`Party`, both sides): touch its flame and everybody at home dances around it for five minutes, visitors come at once; then only
  the last small piece is left and the baker bakes the next. One cake, one party. Topic `Partied` for each who was there at the end.
- **Joining in** (`shared/Rounds`, `client/Rounds`): a hand floats over whoever works at garden, mill or oven. Pull a root until it squeaks,
  jump off the sail at the top, catch the dough (arrows, thumbstick or a finger). The way out is the ribbon of the hud. 20 to 40 seconds, any slip is a joke. Once a game day at each place it finishes something small on the
  spot or takes an hour off something great (three at most). Models: `toon/round_*` in `systems/made`.
- **Out in the land:** buns bring a herd, the flower shy ones, a biscuit shows what somebody loves; jump again high in the air and the leaves carry you (`Uses`).

## The press (open)

- **Stones:** it takes bales and stacks stones, one for one; with no bales it picks them itself and makes half as many. The next step of a
  home takes them by itself, one for three units of stuff that are missing (`Home:RegisterStones`, from `Work:Stones` and `Work:Pay`).
- **Stones against stars:** at her own press, while somebody is at it: one touch shows the price, a second buys. 300 stars, thirty a real day
  (`Config.BUY`). Only while her stars hold the whole price of the home's next step on top; else the worker holds them back and points at the
  giant's eye.
- **Medal** (kitten): from the line onto the one she rides, the newest first time it has lived. It stays for ever, hangs on its chest wherever it
  runs or works, and whoever stands near may hold up its picture.
- **Dominoes** (horse): on her own ranch, twelve of home's bricks in a row, the way she looks. System chain makes them fall.
- **Giant spring** (house): whoever steps into it flies some 60 studs up, on any ranch. Only her own screen is asked: nothing has a value.
- **Bridge** (hill): from her feet 120 studs the way she looks, over anything but a home, for a game day. The great one in the yard becomes small and
  its maker gets up. Everybody walks on it (`Mount:Frames`); from underneath one passes it. Each new one who crosses the middle waves to her.

## The fetching post (open)

It stacks bales for the press, and its four works are these (`server/Fetching`, `client/Fetching`).

- **Egg cap** (kitten): at the washing line, or standing still, onto the egg on her back; at her nests onto one that lies there. System
  nests says whether it goes on (`Nests:Cap`); if not, the cap stays on the line.
- **Cart** (horse): at the washing line while riding, or out with full things. It rolls behind the one she rides for half a game day, and
  three things more find room in the bag meanwhile. Everybody sees it. Three rides.
- **Great hammock** (house): a piece of the yard. Whoever runs or falls into it is thrown on; its maker sleeps in the net.
- **Island on a rope** (hill): a piece of the yard that carries others: home has 25 places on its lawn.
- The cart carries things, nobody rides in it: seats behind a small monster are not in the first release. The island is solid
  (`toon/made_island` in mount's shapes): one stands on it.

## Fetching post: state on 24 Dec 2026, 16:45

- Stands: open; cap, cart, hammock and island wired on both sides; stones go into a home's next step; wings, lid, clapper and net are drawn.
- Checked: stylua and selene clean, kit without WRONG, the three blocks of `tests/fetch.spec` without a kernel and the client lab
  (`build/labs/work_fetch.luau`) pass.
- Not run: the four blocks of `tests/fetch.spec` with a kernel, the changed line in `tests/work.spec`, any picture, anything in Studio.
- Half done: only the maker sleeps in the hammock.
- Next, first: read `build/line/games/*fetch*` and `*made_made*` and mend what is red; then look at the cart, the hammock and the island.
- Mount has the shape of the island since 24 Dec; seats in the cart are not in the first release.

## The dye tub (open)

It takes bales, and its four works are these (`server/Dye`, `client/Dye`, rules `shared/Dye`, numbers `Config.DYE`). All of it is looks:
nothing is earned and no collection counts it.

- **Pot of dye** (kitten): at the washing line, riding, a drop over her: the monster wears a colour (a look of `content/Coats`, one after the
  other) for a game day, ridden, running along or at work.
- **War paint for three** (horse): near a wild one: her monster wears stripes and struts, the wild one starts. Everybody sees it.
- **Paint fountain** (house): a piece of the yard. Whoever runs through, on any ranch, wears its colours for a game day and leaves a trail.
- **The hill's colour** (hill): a tap at the great one in her yard: meadows and trees of the colour grow along her fence and petals fall. It
  stays until the next; the great one becomes small and its maker gets up.

What the page asks for and no system offers yet, so it is not there:

- colour of hair and scarf: system hero_studio, e.g. `HeroStudio:Tint(player, "hair" | "scarf", colour, till)`; of a saddle: system mount;
- a coat for good, counted in the book: system friends, `Friends:Dye(player, id, coat)`;
- war paint in the ring (the other shows its next body early): system ring, e.g. `Ring:Peek(player) -> boolean`;
- grass and sky of the hill themselves (now only what grows on it is coloured): systems home and land.

## The call tower (open)

Its four works are these (`server/Tower`, `client/Tower`, rules `shared/Tower`, numbers `Config.TOWER`). One tap each;
the shell takes two (the thing, then one of three pictures).

- **Lullaby shell** (kitten): at the washing line, riding: the monster she rides holds one of three pictures (moon, song, party) in a thought
  cloud for a game day, seen by everybody. **The dream itself does not change yet.**
- **Fanfares** (horse): near a wild one they are made ready; a fight that begins within a minute spends one and her song plays for everybody
  near. **The beat is not yet longer.**
- **Great dinner bell** (house): a piece of the yard. Rung, every friend on this server hears it and has a mark to the way to her gate. With no
  friend here it is not spent. Then it is small again and its maker gets up.
- **Horn** (hill): blown, the next Hill to wake is the one of her own land nearest her gate, at the next gong. With a Hill awake, or somebody
  else's turning over, it is not spent. Then it is small again.

What the page asks for and no system offers yet, so it is not there:

- a wish for the next dream or egg: `Dreams:Wish(player, monster id, "moon" | "choir" | "party")` (already called if it is there), or
  `Nests:Wish(player, egg, wish)`;
- each beat of this fight a quarter second longer: `Ring:Slow(player, seconds)` (already called if it is there);
- the Hill waking in front of her gate: `Hills:Come(player, x, z)` (already asked for first if it is there).

## The post (open)

Its four works are these (`server/Post`, `client/Post`, rules `shared/Post`, numbers `Config.POST`). One tap each; the invitation takes two
(the thing, then a face).

- **Invitation** (kitten): at the washing line, up to three of those she has met (her book, who trusts her, who is a guest): the chosen one
  comes to her gate and only she sees it, with a mark for the way. **It is a wild one outside the gate, not yet a guest of the home.**
- **Three parcels** (horse): at the washing line, a friend on this server who has had none today gets one treat (the one she has most of) and
  one of another kind comes back. With no friend, no treat or a full basket over there nothing is spent. **Friends who are away get
  nothing, and there is no picture yet.**
- **Flying chest** (house): whistled at the great one in her yard, or anywhere once she carries twelve things: it flies beside her for a game
  day and six things more find room. It stays in the yard. **It does not snap at hats; it snaps when tapped in the yard.**
- **Camp in the air** (hill): out in the land, standing still, a tap: a house stands there for a game day, friends here get a mark, and at it
  a tap takes her home. Then the great one is small again. **No bed or table yet, and it does not follow her.**

What the page asks for and no system offers yet, so it is not there:

- the invited one as the next guest: `Home:Expect(player, line, stuff) -> boolean` (already asked for first if it is there);
- a parcel to a friend who is not here, with a picture: a mailbox across servers (systems friends or home);
- the chest snapping at hats: system hero_studio or folk;
- bed, table and door in the camp: system home, e.g. `Home:Camp(player, at)`.

## The rain cloud (open)

| work | used | what it does |
|---|---|---|
| Dew drop | washing line | for a game day a lens wobbles over every hidden way of the land within 220 studs, for her eyes only |
| Three watering cans | washing line | the garden works twice as quickly for a game day (not counted while she is away). Filling a footprint pond waits for `Tasks:Water(player) -> boolean`; the call and the offer at a pond are there |
| Bath cloud | great one in the yard, once | everybody who lies at home remembers a bath, and a visitor comes (`Home:Call`) |
| Weather on a string | out in the land, standing still, once | rainbow rain on that land for ten minutes, for everybody (`Clouds:Rain`); not while a cloud is up |

Not built: leading the cloud by its string, soap, showering one giant.

## The collector (open)

| work | used | what it does |
|---|---|---|
| Lost button | washing line | a thread and a mark lead to the nearest open activity of her land she has never done (else the nearest) |
| Three pinches of stardust | washing line | for a minute she jumps three times as high. Waits for `Powers:Refresh(player, seconds)` to ready her trick as well; the call is there |
| Hole in a net | great one, or out in the land standing still, once | everything finished on the tables at home comes in, from anywhere |
| A moon of your own | stays in the yard | in that yard everybody jumps three times as high |

Not built: stardust in a fight (no call in `Ring`), a net for loose things on the ground (no `Crumbs:Sweep(player, reach)`), the moon growing full
with a friend there, a thank-you at the end of the thread.

## The dynamo (open)

| work | used | what it does |
|---|---|---|
| Glow-worm | washing line | for a game day a lamp goes with her wherever she is deeper than 100 studs under the ground |
| String of twelve lamps | washing line | for a game day twelve lamps hang round her yard, on every screen. They burn day and night: the lawn has no night to ask for |
| Thunder ball | great one in the yard, once | every workplace works four times as quickly for ten minutes (not counted while she is away) |
| Big wheel | stays in the yard | anybody beside it rides once round (`Mount:Carry`) |

Not built: roof-to-roof strings, visitors finding the way along them, rolling the ball as the start of a chain, seats that stay and turn while
somebody sits.

## The copier (open)

| work | used | what it does |
|---|---|---|
| Paper you | out in the land, wild ones near | a paper one of her monster stands there; up to six wild ones within 80 studs walk up and look, for a minute |
| Three of a kind | washing line, three times | one brick into her bag each time (nothing to sell; a brick costs 5 stars otherwise) |
| Mirror | great one in the yard, once a game day | her own team steps out and fights her with her habits (`Ring:Start` as a rival: nothing is paid) |
| Home in a glass ball | great one in the yard, shaken with a friend here, once a game day | it snows over her ranch for everybody, and every friend here is shown the way to her gate |

Not built: laying a piece on it, the other two copies of that very piece, putting the ball on a friend's shelf and standing at the gate by a
touch (no call to put a piece into another home or to set a player down there).

## Decided here

- Whoever walks in the team pauses at its place and works while the player is away, as large as the home has light for.
- Another size in the middle of a work: the hours count, not how far she was. So nobody turns nineteen minutes of a kitten into a cake house.
- All twelve places can be built (`Config.OPEN`), one of each: nobody needs a second one of a kind.
- The very first great one is there whenever one comes back, after two hours.
- Each place has its own price, 100 to 600 stars (`Config.PRICE`); none grows dearer because more of them stand. As many as one likes may stand; the step of the home says how many work.

## Checks

`lune run scripts/test -- work/tests/night work/tests/lantern work/tests/work work/tests/client work/tests/day work/tests/tables work/tests/press work/tests/fetch work/tests/dye work/tests/tower
work/tests/post work/tests/rain work/tests/collector work/tests/dynamo work/tests/copier`; pictures: `python tools/shot.py work/night --strip 3 --size 844x390`, `work/evening
--strip 2 --size 568x320`, `work/places`, `made/made`.
