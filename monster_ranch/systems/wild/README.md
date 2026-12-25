# Wild

Monsters nobody owns, as numbers on the server and as bodies on the screen.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section wild. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`.

## What the player sees

About 65 monsters in every land, in 13 herds of 36 families. They graze, nap, wash, play, drink, look up at you and move on. Every family
does one thing no other does (`shared/Habits`, one row each, with the sentence of the book): Batterfly play in an orchestra, Pebblet are
stones until one sneezes. A herd has a leader, goes to other places through the day and sleeps at night; night families do it the other way round.

They take you by your size (`server/Notice`, gap = your size minus its own):

| You are | What they do |
|---|---|
| the same, both small or horses | come, stop, look, come: nose to nose |
| galloping beside a horse | it races you |
| the same, a house or a hill | leans on you |
| two sizes bigger | small ones run and look back; some babies take you for their mother |
| smaller | it looks down, lies down, you see its face |

Whoever liked it **bows**: chest down, rump up. That is the only way a fight begins, never by touching. The cue `Bowed` goes to the ring.

## How it works

| File | |
|---|---|
| `herds.py` -> `shared/Herds.luau` | who lives where, from the tables in `design/wild/lands/*.md`. Run it again after a land changed |
| `server/Life`, `Scenes`, `Notice` | walking, needs and mood; what a herd does together; how one takes a player |
| `shared/Perches`, `server/Aloft`, `client/Perch` | places on roofs, in lamps, in pockets, on strings: where, how one gets there, how it looks |
| `server/LostBaby` | way 22. A way in a file of its own is the pattern for the next |
| `server/Blankets`, `client/Blanket` | nine families that come early, each under a blanket until its day |
| `server/Bowl`, `client/Bowl` | way 18: a bowl at your gate, one or three of your lights in it; after two hours away somebody sits there |
| `shared/Herd` | eight bytes a monster, ten times a second for those who do something new, twice for those who stand |
| `client/Track`, `Body`, `Far` | the way between two packets (0.2 s late); a critter; four balls for those who are small in the picture |

A herd nobody is near is not moved at all: it is put where it would be now when somebody comes.

## Decided here

- How far one hears of a monster goes by its size (170, 260, 420, 800 studs): all are then equally small in the picture when they appear.
- A monster that came with a `way` takes no notice of anybody and never bows: whoever owns the way leads it (`Tell`, `Follow`).
- What came for a while leaves only when nobody looks, however late that is.
- A monster that was told something (`Tell`) finishes it before it notices anybody.
- The lights of a wild one can be borrowed only while its herd sleeps, or in a fight.
- By day a herd is where one sees it: in one of three clearings around its home, level, without anything tall in it and with a free view to a
  road (`server/Glade`). Its bed stays at home.
- Until a player has three lights only kittens bow to them; the larger ones look and go on eating (`NUMBERS.md` 15.3).
- How a family would love to be beaten is in `content/Loves.luau`; the ring and the hands read it.
- Nobody lives in a land that is still folded up (`Lands.open`).
- Eighteen families are guests (`content/Calendar.guests`), in the stuff of the land they visit: five of each, in one of eight open places the
  server finds by itself (level, dry, away from everybody's home). As long as lands are folded they are nine that creep out of Foil Fair,
  Film City and the Moon, and nine of the open lands that visit each other; the families of the other three stay a secret (NUMBERS.md 21.4).
  Six come each morning at 05:00 UTC; after three days each goes on to another land. They go when nobody looks.
- **Somebody under a blanket** (`server/Blankets`, `client/Blanket`, `shared/Lump`, `shared/Kit`): the k-th of those nine is due on her own day
  2(k-1). Until then, for her alone, a lump lies beside the road where one sees their clearing, with a knot for each day left; the family
  takes no notice of her, is not on her screen, and `Wild:Waits` says so to the ring. On its day it waits until she is there: the wool flies
  off, all five tumble out to where they really are, a kitten comes and asks. In her book already = no blanket. They are up all day.
- A guest has a bit of cloud on its head for everybody who has none of its family yet (`Who` says `cloud`; made in `client/Body`): it crept
  out under the hem. No legend among them (NUMBERS.md 17).
- Every family has one gesture that points at something (`Habits.sign`, `Life:Sign`): it turns to somebody big, it hides behind the smallest
  one from somebody big, or it looks over to another land; a guest looks to its home under the cloud. About every eleventh act.
- One that somebody leads (`own`) has its home where it is, so it never falls asleep behind her.
- `Meet` counts game days of 24 minutes (NUMBERS.md 17.4), by player, and at most eight a day of one family in one size: on another server
  everybody would be a stranger again.
- **A great weather dresses the herds** (NUMBERS.md 18.4). Nothing is sent: server and client both ask `Land:WeatherAt` where one stands, so the
  front runs through a herd one by one. `Wild:Get(key).coat` is that look; from `Wild:Hold` on it stays as it was. The client paints ahead.
- What a guest leaves for the home when it is held for the first time in its week is home's (`Rules.brings`).
- **The law of shadow** (NUMBERS.md 21.2): where that weather hangs it is night at noon, and herds that only come at night are up; those of the day
  stay up. Meeting one of them counts for the maker (`Clouds:Use`).
- Whoever is won by a way while a weather hangs keeps its look, as in the ring; the first look of a family sews a quarter heart.
- In the first great weather of somebody whose book has no look, the nearest one she lacks and could win runs to her and asks (19.4).
- Who sits in the bowl has a moment: it turns and waves, the lights fly into it one by one, then it goes into her hands.
- The lost baby comes with eight lights, or after ten hours of play without them; one at a time in a land; a rest is two hours of play.
- The bowl is there after forty minutes of play. Its lights are lent only while you are away, so nobody plays with fewer. The two hours may
  be several absences together. One light brings a horse, three a house. Who sits there is seen by its owner only.

## Cheats and their specs

A fight with one that is held already, a second first meeting, asking for `Who` of one that belongs to somebody else, a baby without a hill,
a bowl filled from afar or with lights one does not have:
`tests/server.spec.luau`. The cost of 600: `tests/life.spec.luau`.

## Specs and films of herds

The server moves a third of the herds every thirtieth of a second. `h:Advance(60)` lets it tick once a second only: enough for rules, but
nobody gets anywhere and standing herds fall silent on the screen. Whatever is about walking steps in thirtieths; a
picture scene calls `h.adapters._step()` after each of them, for `s:Step` too ticks the server once a second only.

## Not on the ground (shared/Perches, server/Aloft, client/Perch)
- A family may have places that are not on the ground: `Habits.up` (where it is most of the day) and `Habits.bed` (where it sleeps).
  `Perches.of` finds the places in the land; the wire tells only x and z and the act, each side works out how high that is.
- Inklets hang from the eaves of the washing street, a big one over a whole roof, and drip pictures that live for five seconds.
  Cometkits sleep in the six lamps over the beanstalk by day and fall down as stars at nine. Mochibuns look out of pockets, drizzlets
  float on strings and water flowers, penglings walk in one long scarf (scene `scarf`), the Tinselkit hill shows its railway.
- Up there nobody notices a player unless she comes right under it, slowly: then it drops down before her and is like any other.
- Thunder (`Habits.storm`): Tempestrays come in from the sea and leap through the lagoon in a wedge; staticats do not sleep.
- The hill that is none (`Perches.mound`, Toon 430, 430): a Budling as tall as a hill under grass one can climb. A kitten that walks on it
  for five seconds makes it open an eye, sneeze, look who that was and sleep on; then it rests 50 seconds. The turf ends over its forehead
  like a blanket: whoever stands before its face is followed by one eye.
- Cloth in a recipe is `Snow`, never `Fabric`: Roblox draws that almost black. A family she knows in full gives its egg (`Wild:Give`).

## Nobody is bare near by (client/Tuft)
- Nearer than 150 studs, or larger than 24 pixels, nobody is shown as a mere shape. Until its body is there, or as long as there are more
  than the limit of bodies (`Config.BODIES`), it sits under a leaf as large as itself (`wild/leaf`,
  green in Toon, pink in Plush, with two eyes looking out), hops along with the leaf when it has to go, and asks nobody for a fight. Then the leaf flies off.
- `Wild:Soon(x, z)`: whoever moves her (a film, a flight) says where she will be; the bodies of the nearest eight kinds there are made first.
- `Wild:Stats().leaves` says how many still lie under one: zero is what a film of the game should show after a few seconds.

## Whom she is about to meet (client/Nearing)
- Bus 6 (24 Dec 2026) filmed forty seconds of a sleeping bun, in the fight and in her hands: its body was sewn behind those of a herd.
- Three times a second `Nearing` says whom she walks towards (when she stands: looks towards), from four seconds of her run away, asleep or
  awake. `Critters.Foe` makes its four bodies before those of every herd (`core/client/Critters/Meshes`, rank 2); its critter comes first too.
- It stays with the one it chose: every change throws away what is half made. A bow, or one held right beside her, goes before.
- `Wild:Meets()` says who it is and whether all four are here. `tests/client_near.spec.luau` measures the seconds (`NEARING=1` compares), with
  estimated costs of a body, not costs measured in Studio.

## One piece says "wild" (client/Mark)
- Everybody nobody owns has one thing stuck in the fur of the head, by what it is made of: a leaf (`wild/mark_leaf`, Toon and all lands
  without a piece of their own), a yellow safety pin (Plush), a red berry (Jelly). One mesh each; nobody's friend ever has one.
- It stands up freely on the right side of the head, before hair, crests and clouds. Where exactly is in `shared/Stuck` for each of 118 bodies,
  worked out by `tools/stuck.py` on their real skin: seen from before and from behind, no eye covered. Run that again when a head has changed.
- A guest that still has cloud on its head has only that.
- A critter that another system makes for a wild one (the other one in a ring, whoever sits on her lap) gets it with `Wild:Wear(critter, stuff)`;
  `off(true)` in the moment it becomes a friend: it shakes, and the piece flies off.

## Who comes by itself stays (server/Notice, `stay`)
- Whoever came to her (sniffs at her, creeps up behind her, runs to her in her first great weather) keeps her company at least 40 seconds and
  until she has looked at it for three, 90 at the most; one at a time. When she comes close it is glad, and asks her once more.
  It leaves when she is far off. Before, it was gone at once when there was nothing to ask (seen in Studio: nine seconds).

## Somebody leans on it (server/Notice, `nudge`)
- A house or a hill that somebody smaller has stood right up against for a second turns its head, then itself, and bends down until one sees the
  face, also asleep and from behind; then it sleeps on. For kittens and horses the rule of the boo stays (nobody hears a kitten behind it).
- `Wild:Bulks(x, z, reach)` are the round feet of the large ones, and mount (client) lets whoever is smaller slide off them.
- The dark green "back" that land saw at the foot of the beanstalk was, by its look, a leaf (client/Tuft) over a body that had not come for
  fifteen seconds. Its eyes took the green too; since then they are a piece of their own (`wild/peep`).
