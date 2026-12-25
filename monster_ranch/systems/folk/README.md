# folk

People with teams of monsters, and what friends do for each other. Contract: `src/shared/Contract.luau`; save and API: header of
`src/server/init.luau`.

## What there is
- **Nib**, a Muchling of Baron Most, walks the roads of Toon with a wriggling sack (`Rules.road`, `Rules.walk`: the same on server and
  client, nothing is sent), up and down for ever, also when the day of the land turns. Talk to him: a ring of three against three. Won: he laughs and leaves the sack.
- **The sack** (way 24): three knots, thread, rope, chain, for a kitten, a horse, a house, each while it wriggles. A slip costs nothing. It
  waits; whoever goes on finds it at home. Every ninth holds a legend. Empty ones hang on the line beside his pot. **Tuck** does the same in Plush Hills, **Drip** in Jelly Lagoon:
  one sack for each of them a day, one waiting sack at a time.
- **Three champions** of Toon: Madame Honk ducks before she changes, Conductor Baa keeps to a timetable, Grandpa Bean plays musical
  chairs. Each opens with the hearts of the land and gives a thing for the ranch, and sews its piece of the patch. One week in three (as many as lands are open) it is on
  the road (`Calendar.champions`): beaten once more it throws you a jar of the weather on its scarf, and sews a silver piece.
- **Three of Plush Hills:** Mister Hold holds on to what was nice (the body that hit you comes back two beats later), Professor Darn wears his
  bodies in pairs (first and third the same), Sir Thimble gets braver with every star. **Three of Jelly Lagoon:** Moo is no kitten while her
  ring holds, Custard has nerves (hit: a kitten; has hit: one larger), Pulpino juggles horse, house, kitten, the other way round after a star.
  Their brains are `shared/Habits`, rows added to those of `ring`; what gives them away on the body is `Person:_tell`.
- **Banners** (`client/World/Banner`): a champion is ten pixels tall from fifty steps, so a pole of 39 studs, higher than the roofs, stands beside him, with a cloth in his colour
  (`flag` in Looks) and the rule of the week on it, turned to whoever comes. It hangs down while he has something for her, else it is rolled up.
- **He knows her** (`Rules.back`, `back` in Cast): new words after a win, after a loss, for a hill, for a monster of his own family; each once a visit.
- **Cups** (`server/Cups`): eight lanterns on the square of each land. Small Cup 3 lights, Great Cup 8. Everybody rings everybody once,
  folk fill up to four, everybody goes home with a sash for something she has really done.
- **The rule of the week** (`shared/Turns`, played by `ring`: `Laws.ByCup`): every Saturday another one, the same on every server; one that ring has
  not built is passed over and never shown. The board over the square acts it out in a row of silhouettes (`shows` in Turns; a spec holds its arrows against
  `Laws.wins`) with one line under it. Its picture hangs on the lanterns and on the chest of the champions (`pin` in Looks), and a cup keeps the
  rule it was opened with. The first real ring won under it sews its patch on her belt (`cup.belt`, `global.Folk.belts`, `client/World/Belt`): at
  most twelve, and with all of them the belt is a size larger. Topic and event `Patch`.
- **One light too few** (NUMBERS 22.8, `Fire:Reach`): who rides by a fire and lacks exactly one light for the hill sees the first of them get up, stretch its neck
  and hold that light before its nose. When the noses touch (`Mount.Nosed`) the light is hers for 90 seconds and her monster is a hill. No words. Once a game day a fire.
- **Swaps** go through `Friends:Swap` and `:Move` (`ctx.Handover`): one step for both, whatever the store or the server does. Hiding somebody ends the swap and
  the question (`Hud.Hid`); after three no to the same one it is quiet for the day; a given name is never shown to the other one.
- **Camps** (`shared/Camp`, `server/Camps`): one fire a day in every land, beside a road, somewhere else each day (a fire at which somebody sits stays until they have gone), a paper lantern on a string over the trees. Around it sits the real
  team of somebody who has gone home, and it plays as she plays (`Ring:Habit`). The first win of the day is the jar beside the fire. Whoever
  leaves with three monsters and 40 choices behind her goes onto a shared shelf (`Services.Shelf`), without name or user id; so nobody can
  be told whom her own three met. The first of the three can be touched with the nose (`Mount:RegisterNoses`): a light more for 90 seconds. While the shelf is empty, somebody made up sits there.
- **From fire to fire** (`server/Rows`): after a win the next team hops in at the same fire, a little stronger every third time. A lost ring or ten
  minutes elsewhere end the row; the best one stays, as hands on her scarf (`global.Folk.rows`) and as topic `Row` from the second fire on.
- **One prompt over another player** (`client/World/Beside`): her face; it opens the tray with gift, ring, saddle and ear.
- **Asks** (`server/Asks`): one question at a time for everybody who asks a player something. A no is quiet for ten minutes; `asks` = all, friends, none.
- **Baron Most** (`client/World/Baron`, `Cast.Barons`) stands beside his work in Toon, Plush and Jelly with one part far too large: hat, foot, nose.
  He is there from Mama Mountain on, and shrinks to himself when his piece of the land is sewn.
- **Swaps and gifts** (`server/Swaps`): two friends on a blanket.
- **The shop** (`Kit/shop`, look `chester`): a suitcase as large as a room, and Chester, a chest of drawers on legs. A hand of foam shows how
  many pieces one may still take this week (`Body:Hold("folk/many_<n>")`, mood `show`); none: he waves until Saturday. Selling is hero_studio's.

## Decided here
- A body of the folk is built like the Baron (`systems/story`, Kit/most): body, head, arm, foot; one rig for all (`World/Body`), numbers in
  `shared/Looks`. A new one is a row in Cast, a row in Looks and four recipes; what all share in the making is `shared/Dress`. Recipes carry the
  name of their land (`plush/folk_hold`), because the limit of triangles counts for each land. Others may borrow bodies: `Folk:Body`, `Folk:Thing`.
- Nobody gets stuck: each ring lost to somebody shows his next body 0.2 s earlier, 0.8 s at most.
- Knots never ask for more lights than she has.
- Swaps: the server reads each body from the owner's save, when it is laid down and again at the last handshake. Any change takes back
  both handshakes and starts five seconds of looking. Both monsters move or none. Big Mama never. Gifts only of what is there twice,
  three a day. Back within a day, once, if both agree. Before the first one moves, both ways are asked for (`Friends:MayMove`), and nobody
  shakes hands while one of the two is in a ring or on a ride. When both have, the store has to take both saves (`ctx:SaveNow`) before anything moves, and
  all is asked once more after that: nobody doubles a monster while the store is down.
- Cups open by what she has done (`Rules.cup`, `content/Opening`): own day 8 and three winners, the great one after three evenings of the small one.
- A sack at home goes along when the ranch walks off, and the glass shows where it waits.
- No names of players, neither on the screen (`World/Face`: the head of the hero) nor in a save; the user id of a swap goes after a day.
- A prize without room goes to the ranch, else into the bag, else he keeps it (`things[who] = "owed"`) and it comes as soon as there is room.
- A cup pays 150 stars a ring to both, nine rings a day, and only for a ring of three beats or more.

## Later
Muchlings and champions for the six lands after the first release.
