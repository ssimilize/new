# Contracts of the new game

Goes with `DESIGN.md` (what) and `NUMBERS.md` (how much). This page says who owns what, and how systems talk. The rules of
`ARCHITECTURE.md` hold: a builder edits one folder; systems meet through `ctx` only; the server decides; what no `Contract.luau` declares
does not travel. **The code is the last word:** `systems/<id>/src/shared/Contract.luau` for messages, the header of `src/server/init.luau` for
state and API. Change a border = change both, this page, and tell the systems in "read by" (`yard msg`).

**The one question for every system: who should be big now?**

## 1. Words, ids, units (same everywhere)

| Thing | Form | Notes |
|---|---|---|
| size | `0 kitten, 1 horse, 2 house, 3 hill` | an integer. `Critters` form = size + 1 |
| lights | `0, 1, 3, 8` | `Big.cost(size)`; `Big.sizeOf(lights)` = largest size they fill |
| body | studs high `2, 8, 26, 96` | `Big.SIZES[size + 1]`: also speed `20, 60, 36, 44` studs/s, height of the hero, beat. Old ones asleep: 150 |
| beat | `1.8, 2.0, 2.2, 2.4` s | by the size the **foe** can still hold; the smaller, the quicker |
| land | world ids: `toon jelly clay plush foil painted film fluff moon` | `Lands.ById`; its stuff: `ink jelly clay plush foil paint film fluff moon` |
| line, power, coat | `Lines.ById`, `Powers.ById` (= `line.trick`), `Coats.ById` | nobody invents a second list |
| monster id | `"m7"` | in one player's save, never used twice |
| **body key** | one string for everything that has a size; the first letter is its *kind* | `T.id`, at most 40 letters |
| | `m_<user>_<n>` | somebody's own monster; owner friends |
| | `w_<n>` | a wild one, n 1 to 65,535; owner wild |
| | `t_<land>_<n>` | a thing of a land, the same n on every server; owner land |
| | `h_<user>_<n>` | a piece at a home; owner home |
| | `g_<land>_<1..3>` | an old one asleep; owner hills |
| | `f_<id>` | a foe nobody can touch outside the ring (rival's monster); owner folk |
| in state | user = `"u" .. UserId`, fight `f1`, dream `d1`, site `s1` | never keys of digits only; `false` for empty |
| time | unix seconds, `ctx:Now()` / `ctx:Exact()`; client `ctx:Now()` | never a duration in state: say when it *ends* |

**World.** x east, **north is -z**, water at y = 0. Middle of the Patchwork is 0, 0; each land 1,300 x 1,300, so -1,950 to 1,950. Seams are 40 wide.

| | x -1300 | x 0 | x 1300 |
|---|---|---|---|
| **z -1300** | foil | fluff | moon |
| **z 0** | plush | toon | painted |
| **z 1300** | clay | jelly | film |

Twelve seams (`Lands.SEAMS`, id `toon_fluff`), 24 home sites `s1..s24` on a square just inside Toon's border (`Lands.SITES`).
Dreams stand outside the map: slot 1 to 8 has its middle at `(8000, 0, -7000 + 2000 * (slot - 1))`, 1,000 across.

## 2. What I changed in the cut, one line each

- **No `stuffs` system.** Stuff is a table (`content/Stuffs`); `mount` moves by it, `ring` fights by it, `nests` gives it. A system for it would own nothing.
- **`powers` stays**, but only for casting in the world. In the ring the power is a rule of `ring`, at home a workplace of `work`.
- **`hold` out of `ring`/`friends`:** after the fight, eight touch games, and also used by hills, dreams, tasks. Its own one-session job.
- **`bag` new:** stars, stuffs, treats, pocketed things. Nine systems pay into it; without one owner each would invent a purse.
- **`work` out of `home`:** building and visiting is one job, workplaces and time away another.
- **`tasks` out of `folk`:** mouse holes, wrong-size problems, races are rows with a place and an end; folk are people with teams.
- **`hud` owns the screen edge and the one prompt**, or nineteen systems fight for the right thumb.

## 3. Five rules that keep nineteen systems apart

1. **`big` is the only one that writes a size.** Everybody else asks `Big:SetSize` / `Big:Shake` / `Big:GiveBack` and hears `Big.Sized`. Owners of
   bodies register their kind once: `Big:RegisterKind("t", { Look = fn })`.
2. **`mount` is the only one that knows where a player is**, and who may move her. Whoever takes a player over (fight, flight, dream, film) calls
   `Mount:Take(player, "ring")` and gives her back with `Mount:Give(player, "ring")`. `Take` says no when somebody else has her.
3. **`friends:Join` is the only door** through which a monster gets an owner, for all thirty ways. **`bag` is the only purse.**
   **`story` counts the hearts of a land. `big:Grant` makes the pool grow.** Each reason counts once.
4. **Whoever owns the key draws the body**, on the client, and sets the attribute `Body = <key>` on its root instance. `big` finds what a finger
   touches by that attribute; nobody else casts rays. Sizes in the picture follow the cue `Big.Sized (key, size, was)`.
5. **Edges of the screen, the prompt and marks go through `hud`** (`Hud:Put`, `Hud:Offer`, `Hud:Mark`). The camera belongs to `mount`; a film pushes a
   take on `Stage.Camera` and releases it.

No system lists another one in `Dependencies` unless the table says so; what is only heard (topics) needs no dependency.

## 4. The systems

`P` profile (saved, version 1 for all), `S` session, `G` global. Rates are calls a second. "Cheat" = the laziest one and the most it gains.

### big: who holds how much Big, and what size everything has now
Depends on nothing. Reads `content/Big`. Must not know lines, places, homes or fights.
```
Actions  Size { key, size 0..3 } 6      the ladder, and the slide on a thing  -> { size, free }
         Lend { user, n 1..8 } 2        my lights into a friend's hand for 90 s
Topics   Sized player|nil { key, size, was }          Pool player { pool, why }
Cues     Sized key, size|nil, was|nil   nil = its natural size               Tapped size: a silhouette of the ladder, same frame
P  grants = { [reason] = true }         reasons: "friend" (+2), then a land id (+1 for its Hill): 1, 3, 4 ... 12
P  mine = { [key] = size }              story things: how large they are for this player alone
S  pool, free, loans = { { key, n, back } }      n > 0 borrowed from key, n < 0 lent to it; a list, sent whole
G  sizes = { [key] = size }             only keys that differ from their natural size
Server   Size(key) -> 0..3              Free(player, purse?) -> lights      Pool(player) -> 1..12
         SetSize(player, key, size, wish?) -> boolean, why?      all rules; wish = true when the player asked, not a system
         May(player, key, size, wish?) -> boolean, why?          Look(key) -> what its owner says
         Shake({ player }, key) -> lights   one body smaller; shared out, theirs for 90 s (ring, hills)
         GiveBack(player, key) -> lights      Clock(player | false, key, seconds): the lights she has from it fly home so long from now (a fight holds them while it lasts, 90 s after it); false = those in the air
         Lend(player, friend, n) -> boolean
         Play(player, lights | nil, why)    a round with equal lights: her hand is exactly this many, every monster can hold every size,
                                        her own lights wait outside; nil = over, everything as before
         Grant(player, reason) -> pool
         Forget(key)                    it is gone from the world (its loans still run out by themselves)
         RegisterKind(letter, { Look = fn(key, player?) -> nil | { natural, cap, owner = userId | false, purse = "hand" | "home",
                                may = boolean, x?, z?, mine = true?, hand = 0..3? } })    may = false: awake wild one, a home without invitation
                                mine = true: story things only (mill, underpants): each player has a size of it for himself, in P.mine
                                instead of G.sizes; Size(key, player) and the client's Size(key) look there first
         RegisterPurse(name, fn(player) -> lights)           home registers "home"
         RegisterBlock(name, fn(player, key, wish) -> boolean)     true = not now; mount: too far, or somebody else stands on it
         RegisterLimit(name, fn(player) -> lights | nil)     no more than this just now: a dream floor (12, 8, 4, 3, 1), a cup (3, 8)
         Pour(player, from, to, size) -> boolean, why?       out of one thing into another in one step ("from whom?", a worker into its work)
         Sizes(player, { [key] = size }) -> { [key] = size } many at once: a mood, the giant gets up or lies down. What does not fit any more
                                        stays one smaller, the largest first in line; says what it became
Client   Size(key, natural?), Free(), Pool()      Wish(key, size): shown at once, taken back when the server says no
         OnTap(name, fn(size) -> boolean)          who answers the ladder first, true = done (ring, while it fights)
```
Rules: up needs free lights and `size <= cap`; one hill for each player; at most 8 borrowed; lights go home after 90 s, then own bodies shrink,
the largest first, then what you lent comes home early; a thing somebody else changed in the last 90 s says no. Bodies in the purse `home` cost lights of the home and never go back by themselves.
**A thing at a home may drink from a hand** (the first evening after the first one): `Look` of kind `h` says `hand = 0..3`, up to which size a hand may fill it: 3 for the
owner and whoever is invited, the wished size for everybody while a visitor wishes for it, else nothing. What the home cannot hold itself is a loan of that hand for 90 s
like any other; then the home pays, or the thing sinks back.
Cheat: forged size. The server owns the ledger; gain 0. Budget 0.5 MB, 60 instances (lights that circle 20 players).

### mount: you and your lead monster are one body
Depends on big, land, friends. Reads `Stuffs[..].move`. Must not decide sizes, or draw monsters nobody rides.
```
Actions  Walk { x, y, z, r, on? } 8     sent 5 times a second while moving; on = key she stands on
         Foot { on } 2                  down from the monster, up again      Climb { user } 2, Off {} 2: behind a friend (house or hill)
Events   Put { x, y, z, why }           the server moved you: go there now
Topics   Crossed { land, from }         Dipped { stuff }      Freed { why }
Cues     Popped size, was   Landed force   Crossed land   Taken why | false
S  busy = false | reason, dip = false | { stuff, till }
G  riders = { u1 = { user, key, line, stuff, coat, hat, foot, behind = false | user } }
Server   Where(player) -> { x, y, z, r, land } | nil        Near(player, x, z, reach) -> boolean     Within(x, z, reach) -> { player }
         Lead(player) -> key            Stuff(player) -> stuff id (bath before own)
         Put(player, x, y, z, why)      Take(player, why) -> boolean    Give(player, why)     Busy(player) -> why | nil
Client   Place() -> CFrame    Body(user?) -> critter | nil    Size()    Lead() -> key: big's ladder asks    Busy()    Take(why) / Give(why)
```
`why`: `ring hold leap dream film hill home`. Others' positions come with their character (the engine sends it, streaming follows it); `Walk` is what the
server believes. **To do first in `mount`: `Big:RegisterBlock` (reach 60 studs, somebody else stands on it).** Baths need no action: the server sees where you are. Cheat: forged steps. Faster than 1.5 x the speed of the body = not believed, `Put` sends
her back; gain: half as fast again. Budget 1.5 MB, 900 instances.

### land: the Patchwork itself
Depends on big (kind `t`). Reads `Lands`, `Worlds`, the `Kit` of each `world_*`. Must not spawn monsters or pay anything.
```
Actions  none
Topics   Weather { land, weather }      Hour { hour }: 24 in a day of the land (`Lands.DAY`)      Regrown { key }     Woken { key, power }: a power woke a thing
Cues     Built land   Dropped land
G  weather = { [land] = coat id | "clear" }, gone = { [key] = back }, awake = { [key] = { power, till } }
Both     At(x, z) -> land id            Height(x, z) -> studs       Hour() -> 0..24 (from the time alone)   Weather(land)
         Thing(key) -> { key, recipe, land, x, z, r, natural } | nil        Things(x, z, reach) -> { row }
         Spots(land, kind) -> { { x, z, ... } }      kinds: bath hill print seesaw champion hole gate
Server   Pocket(key) -> recipe | nil, why    only when it is kitten-sized; whoever calls asks Mount:Near first; it grows again after 60 s
Client   Root(key) -> instance | nil    Near() -> { land }
```
Where things stand is a pure function of the land id, the same on both sides, so nothing about it is sent. **The ground's height is one function**; the lab in
`labs/openland` measures it now. Hears `Powers.Cast`. Budget 6 MB with the packs of the lands in sight, 12,000 instances.

### wild: monsters nobody owns
Depends on big (kind `w`), land, mount. Reads `Lands[..].homes`, `Ways`. Must not fight, pay, or give anybody a monster.
```
Actions  Who { ids = { 1..65535 } max 40 } 4         rows of ids the client does not know -> { row }
Events   Herd buffer                    10 a second to each player: all within 260 studs. 8 bytes each, layout below
         Gone { ids }
Topics   Came { key, line, way }        Left { key, why }
P  marks = { { way, land, x, z, at } }  at most three: what you left out there and what comes of it, on any server
Reads `Calendar.guests(day, land)` (17:30Z: two or three new ones every morning, each stays seven days): one herd each of those who are visiting this land today, in its stuff, five places in turn. `Get(key).guest = true`. Nobody else is
of a stuff that is not of this land, except by a way.
Server   Mark(player, way, x, z) -> boolean      Marks(player) -> { mark }
         Get(key) -> { key, id, line, stuff, coat, size, x, z, r, mood, land, way = false | id, only = false | user } | nil
         Near(x, z, reach) -> { row }   Spawn({ line, stuff, coat?, size, x, z, way?, life?, only? }) -> key | nil    Remove(key, why)
         Hold(key, why) -> boolean      Free(key)            it stands still for a fight or in your hands
         Meet(player, key) -> boolean   true the first time today: only then it pays and trusts
         RegisterWay(id, fn(now))       called every 5 s; the system that owns a way spawns by it
Client   Row(key)   Body(key) -> critter | nil    Near(position, reach) -> { row }
```
Herd, little endian: `id u16, x i16, z i16 (1/16 stud, map only), heading u8 (256 = a turn), size (2 bits) + act (6 bits) u8`. Height comes from `Land:Height`. 600 live, ceiling 1,000.
A wild one's size = lights it still has; which body it wears *inside* a fight is in `G.Ring`. Cheat: none asked for anything. Budget 3 MB, 2,500 instances (8 full, 22 light).

### ring: battles
Depends on big, mount, friends, wild. `src/shared/Rules.luau` is pure: server, client and bots use the same. Must not know why a fight is fought.
```
Actions  Challenge { key } 1            a wild one near          -> { fight }
         Answer { fight, beat, size } 6                          -> { size }: only a body you may have; the last word before the close counts
         Shove { fight, beat, off -2000..2000 ms } 4             a tie: she has tapped, so far beside the touch of the ring
         Power { fight, beat } 2        once more: taken back    Swap { fight, id } 2   the one who stands there: taken back
         Join { fight } 1               Flee { fight } 1         Duel { user, cup 3 | 8 } 1     Help {} 1
         Stay { fight, here = boolean } 2     a body of the two has not come to this phone yet: the first beat waits, 4 s at most, once a fight; here = now it has
              Join: a friend of Roblox of whose fight it is; everybody else once `help` is true. Into the first fight (endless) a friend of Roblox, as a kitten:
              only the owner's hits count there, the pay is the same. Not in other fights of the story (brain). No helper makes a fight harder. Help: only from whose fight
              it is, elsewhere it does nothing; by itself after 60 s. Duel: `Folk` puts the question (`MayAsk`, `Ask`); the same action back = yes, to the cup she
              was asked for (`Folk:Said`). Flee after the end does nothing
         Lend { fight, user } 3         her monster has sat down: a light into the hand of a friend in the same fight (Big:Lend) -> { free }

Events   Beat { fight, beat, at, foe, sides = { u1 = { body, won 1 | -1, tie, even?, spared, power?, gain, got, stars, id, monster, hearts?, shows?, slid?, sprung?, law? } }, lost, shaken,
              learnt = { u1 = true }: she knows the habit of this stuff now; law = the weather over them was good for her
              lights, rests, power | false, shows?, slid?, sprung?, over = false | "us" | "foe" | "both", foeStars, foeIndex }
              shows = its stuff did what it does, slid = its power slid off foil, sprung = its echo hit, in this body
              even = a tie that cost nobody a star, hearts = it popped in the body it loves: so many she has now
         Nose { fight, beat, at, long, foe = body, foeIndex, who = { u1 = true }, sides = { u1 = { body, monster } } }      a tie: they stand nose to nose, a
              white ring closes and touches them at `at` after `long` seconds (1.2 in her first two ties, which cost nothing; then 0.6); whoever of `who`
              taps nearest to that pushes the other one over. Then comes Beat
         Sees { fight, beat, kitten | body }        cloud, float, paint: only to her who may know it
         Lent { fight, from = "u1", to = "u2", n }    somebody who has sat down has lent a light, for everybody in it
Topics   Trick player { stuff }: a habit learnt, once for each of the nine
         Began { fight, kind }          Over player { fight, kind, won, draw, first, foe = { key, line, stuff, coat, size }, beats, lights,
                                        hearts = pops in the body it loves, loved = all of them, own = the one on the bridge, real, helped }      first = her
                                        first win over this one today (Wild:Meet, asked here, once): only then it pays and trusts; between two players: the first
                                        ring of the real day with this one, and the loser was there. draw = both laughed: nobody has lost. fled = she has gone before it was over (told while the other one still stands there)
                                        real = she tapped in at least half of the beats; helped = her own fight, or she gave a right answer (else she has watched)
                                        alone = the line of the one monster that has won a wild fight with nobody on the bench and no friend, else false (22.17: the paw in gold)
G  fights = { f1 = { id, kind, x, z, beat, at, ends, patient = seconds | false (can end: a second one comes in), hush = since when nobody has said anything, in a beat that waits for it | false, away = it has trotted off, gone = the user who left a duel | false, again = this wild one can be asked once more at once (lost, not the first fight), hidden, owner = "u1", help, law = the id of a row of shared/Laws (a weather's coat, or the name of a cup's rule) | false, over = false | "won" | "lost" | "draw" | "left",
              foe = { key, line, stuff, coat, name, body, turn, max, stars, need, act, team, cup, user, glows, use, yawns, trick = a wild one whose habit one can learn },

              sides = { u1 = { user, key, line, stuff, coat, body, stars, charge, may, can, stay, answered, act, stands, love, hearts,
                                                                                        team = { { id, line, stuff, coat, stars, charge, may, can } } } } } }
              at = when it changes, ends = the clash, foe.turn = the beat its body is for; may, can (with the power) = sets of bodies as bits; stay = its body if she
              says nothing; patient = the beat waits so long for her tap (1 s in her first ten fights, melts to 0 until the 25th); hush: 8 s waves, 15 s yawns, 30 s sits down, 90 s trots off (a draw, and a line says why); endless = it waits for good (the bridge);
              stands = who of hers stands there; love = the body with the heart (`content/Loves`; on her largest one if she cannot be that big) | false;
              yawns = a kitten comes (moon); glows = its power comes with the next beat, use = with this one; of mine: brings = her power, and only with it, wins the heart in this beat; team[n].lights = what it still has when Big gets used up
   P  fights = n, ties = n, tricks = { [stuff] = true } (the page of nine), habit = { 68 numbers }: what she chooses after what; row 0 = first beat, else (mine, its) of the last beat; four sizes a row. A row over 64 is halved
Server   Start({ player }, { key, line, stuff, coat?, size, kind = "wild"|"rival"|"champion"|"friend", team?, brain?, hops?, habit?, name?, cup?, law? }) -> id | nil, why
              law = the number of a turned rule (CALENDAR.md 3; built: all twelve; 4 = whoever was hit stays what it is, 11 = Big gets used up, 12 = what you were last fights beside you). Without one the weather over the ring counts, from the bow to the end
              (`shared/Laws`: one table); a fight with a `brain` has none. Whoever lies under a blanket for her (`Wild:Waits`) cannot be fought

              team = { { line, stuff?, coat?, brain? } }, each with a brain of its own; hops = true: one with two stars hops out; brain = "champion" plays the
              solver's mix. "champion" and people are hidden, 2.4 s a beat. Without a brain it plays the habit of its stuff (`Brains.of`)
              brain "first" = the bridge: it has one star already, every beat waits, only the kitten is lit in beat one, she cannot lose. Against a wild one
              that is no hill two more of hers may hop in, but the first that rests ends it; a friend who walks in brings one monster

              Only the owner's own three end it; whoever helps and has three stars sits and watches. Afterwards whoever has hopped in is a kitten again
                       Wild ones have their power from the third land on, once; old hills always, once in every body. A wild kitten rests after one star
              What helpers hit stops at the last star of a body: the pop is the owner's, and so is the heart
                  Duel(player, other, cup, law?) -> id | nil, why
         Enter(player, id) -> boolean, why      walks into an open fight by the rules of Join (the bridge calls it); asks Roblox, so it may take a moment


         Of(player) -> fight | nil      Stop(id, why)      Slow(player, seconds) -> boolean: from the next question on every beat of her fight is so much longer, 1 s at most in all; false in no fight and between people      Habit(player) -> { 68 numbers }: with `habit` in Start somebody fights as she does
Client   Fight() -> row | nil     Show()     Ask(user, cup)     Help(): the paw     Leave()     Bows() -> row | nil     Cues Begins(row): before the first picture, pages close Began(row) Changed Ended(won | nil)       puts `ring_*` prompts at who can be asked
Shared   Rules.clash(a, b) -> 1 | 0 | -1      Rules.step(fight, answers) -> result       Brains.pick(name, view, rng) -> body
                  Room.new(land, base) -> room: Clear(deep, wide) Step(dt) Back() Destroy()      what grows before a picture hops aside and home again (hold uses it too)
Stage    while a fight stands, `Stage.Fx.Throw(place, element) -> done, place?` is the ring's, asked for every element of a burst: clods, drops, buttons of this land fly instead of blocks, flat and dusty things stay small for their distance, no cracks

```
A hidden choice (people, champions) is **never** in G before the beat closes. Stars full on a wild one = `Big:Shake`: its lights are yours. On its last body: over, won.
Cheat: late or forged answer. Closing time 0.2 s before the clash by server clock + 0.15 s; `off` decides ties only and is clamped to what the server saw (a tap that says it was in time counts as at most 0.4 s early). Budget 1 MB, 300 instances.

### hold: after the fight it sits in your hands
Depends on big, wild, friends, mount, bag. Hears `Ring.Over`. Must not give a friend itself: it calls `Friends`.
```
Actions  Done { share 0..100 } 1        the touch game is over    Give { back = boolean } 1       Treat { food, id? } 1
Events   Comfort { key | false, line, hearts, need }       it has beaten her three times today (`real`, no draw): one heart, once a week, never the last one
Topics   Held { line, key, right }      Given { key, lights }
S  now = false | { key, line, stuff, coat, size, game, at, lights, done, hearts, need, first, fed, seed, left, pleased, gift, spare, eager, own }
                 left = hearts this meeting can still give, 3 at most (D165): holding 1, a loved pop OR its Big given back 1 (pleased = given), its favourite treat 1; gift = both, or two loved pops: it drops a favourite treat as it leaves, once a real day (spare = not yet today); eager = it loved
                 every pop: it jumps into the hands by itself, half content; own = the first friend of all: only stroked, one light hops back into it, it stays
Client   Now() -> row | nil      Go(): the ribbon      Treat(food, id) -> ok, { love } (the bowl)      Cues Taken(row) Over(joined)        waits until the fight has been seen to its end
Server   Offer(player, { key, line, stuff, coat, size, way, hearts?, loves?, eager?, own? }) -> boolean        hearts: full trust for the other 29 ways
```
Eight games (`rub scratch rock lift still tickle hum look`), each family has one. Cheat: `Done` without playing: not before 2 s; gain one heart that playing gives as
well, once a day for each wild one. `Give { back = false }` before `Done` = the ribbon: it hops off, 10 stars the first time that day. Under a sky of candy every treat
is a favourite. Budget 0.5 MB, 60 instances.

### friends: the monsters you own
Depends on big (kind `m`). Reads `Lines`, `Memories`. Must not move the body you ride (mount), nor place monsters at work (work).
```
Actions  Team { ids 1..3 } 2            the first one is the lead     Name { id, name 0..24 } 0.5     Dress { id, coat?, hat? } 3
         Set { id } 2                   one of the other two stays here, in the size it has     Whistle { id? } 2: it comes back, its lights too
Events   Joined { id, line, stuff, way }          Remembered { id, kind, holds }
Topics   Joined { id, line, stuff, way }   Remembered { id, kind }    Trusted { line, hearts, full }    Team {}
P  monsters = { m1 = { line, stuff, coat = false, hat = false, name = "", way, at, start = 0..3, memories = { [kind] = true } } }, next, team = { "m1" },
   trust = { [line] = hearts }, book = { [line .. "_" .. stuff] = true }
G  out = { [key] = { x, z, r } }       the ones that were set down; the others run behind their rider and are not in state
Server   Out(player) -> { { id, key, x, z, size } }      By(x, z, reach) -> { key }: who stands there (fit, planks, weights)
         Join(player, { line, stuff, coat?, way, start? }) -> id | nil      start = what it can hold at once: wild its size, hatched 0, Big Mama 3
         Get(player, id)   List(player) -> { id }   Team(player) -> { id }   Lead(player) -> id   Key(player, id) -> key   Of(key) -> userId, id
         Holds(player, id) -> 0..3      the larger of start and memories (3, 8, 20)
         Remember(player, kind, id?) -> count        without id: the whole team. Each kind once a monster
         Trust(player, line, hearts) -> hearts, full      Knows(player, line) -> boolean
Client   Body(key) -> critter | nil: the two who walk behind
```
A new player owns Big Mama: `staticat`, ink, start 3. At most 400. Cheat: team of monsters she does not have: refused. Budget 2 MB, 400 instances.

### bag: everything you carry
Depends on nothing. No actions, so nothing to cheat.
```
Events   Got { kind, id, n, why }       Topics   Got { kind, id, n, why }
P  star = { all = n }, stuff = { [stuff] = n }, treat = { [food] = n }, thing = { [recipe] = n }, dream = { [id] = n }, dye = { [coat] = n }
Server   Add(player, kind, id, n, why) -> added      Take(player, kind, id, n, why) -> boolean       Count(player, kind, id?) -> n
         Room(player, kind) -> n        kinds: star (id "all") stuff treat thing dream dye;  RegisterRoom(name, fn(player, kind) -> more)
```
Prices are flat; nothing multiplies. Treats 30, things 12 (home makes it 60). Budget 0.5 MB.

### powers: your monster's trick, out in the world
Depends on big, mount, friends, land. Reads `Powers[..].world`. Must not change things itself: it says what was hit. Its page: `systems/powers/README.md`.
```
Actions  Cast { x, z, key? } 1          -> { ready }      key = the one thing a kitten means
Events   Cast = the topic               to everybody within 260, 320, 450, 1400 studs, by size
Topics   Cast { id, key, line, power, stuff, size, shape, x, z, tx, tz, reach, land, keys, user, step, from = false | key, meet = false | id,
                awake 1 | 2, quiet }    who cares, answers: land, tasks, hills, home, wild. from: a thing cast it (a chain)
         Met { meet, users, x, z, size }        two powers in one place became a wonder: twelve pairs in Meetings
Cues     Cast                           my own at the touch, with id = 0
S  ready = when it may again (8 s)      G  airs = { [id] = { power, size, shape, x, z, tx, tz, reach, land, till } }: what hangs in the air, 16 at most
Server   Cast(player, x, z, key?)       Airs(x, z, reach) -> { air }      RegisterTargets(name, fn(x, z, reach) -> { { key, x, z, size, nature? } })
         RegisterRule(name, fn(player, x, z) -> boolean): false = not here (somebody's home)
Client   Ready()   Cast(x?, z?, key?)   Aim()   Air(x, z) -> lift, light, slow: for whoever moves there (mount)   RegisterSpot(name, fn(key) -> x, z, high)
         Lend({ Power, Fill, Do }) -> back(): the button and its keys for a while (ring)      Stage({ kit, stage, parent?, height? }) -> shows on a stage of one's own
```
Shape by size: kitten one thing (20), horse a line (90), house a ring (120), hill the whole land (650). Cheat: casting afar: only from where mount has you. Budget 1 MB, 250 instances.

### home: your ranch
Depends on big (kind `h`, purse `home`), land, mount, friends, bag. Takes over building from `decor`. Must not run workplaces.
```
Actions  Pocket { key } 2               a kitten-sized thing of a land goes into the bag -> { recipe }
         Place { recipe, x, z, turn 0..7 } 6    Move { slot, x, z, turn } 6    Away { slot } 6       x, z = studs from the middle, -48..48
         Make { id, have } 3            a finished toy of content/Decor, for stars and stuff, into the bag -> { count }
         Step { to } 1                  the next home step       Look { site, rev } 4: what stands there -> { rev, may, pieces, guests, pals }
         Invite { user, on } 2          may change sizes and pieces here      Visit { site } 1: takes me to its gate
         Greet { guest } 2              thanks a visitor -> { gift, likes, joined? }
         Gate { who = all | friends | none } 2     Out { user } 2: a guest to the gate     Hammer { on } 3: so long toys rest for guests (G sites[..].rests)
         Post { site, id } 2            one thing a day into a neighbour's letterbox (step 7)     Mail 2: all that lies in mine -> { got }
         Feed { guest } 2               a treat for it, once a visit -> { food, likes, joined? }
         Place and Move take on?, at?, n?: a thing stands on or in another one; Place takes case?: a suitcase out of the save
         Row { slot, to = { { x, z, turn } } at most 10 } 2 -> { slots }: more of it, each at its own place, so a row may bend
         Copy { slot } 2 -> { slot, slots }: with all that stands on and in it.  Away -> { slot, case? } packs a furnished house as one card
         Mood { n 1..3, keep } 1 -> { sizes }
         Prank { n 1..2 } 2             the nth scene of this morning: she is there -> { gift = { kind, id, n } }, once (S pranks = { { id, who, x, z, done? } })
         Light { user, on } 2           at a friend's gate: one of my free lights burns there till 6:00 (G sites[..].left = { { user, till, found? } })
         Found { user } 2 -> { n }      at mine: I have found it, treats for both     Tuck { user, name } 2: a blanket over a sleeper (G sites[..].tucks), at mine off
         Event Picture { user }         my first hill was made by a friend's light (Big:Givers, asked of big): profile.Home.pairs = { user }, on both walls
         Invite with on = false -> { back = n }: what the guest did in the last ten minutes is set back
         Place, Move, Away, Row, Copy take user?: whose ranch is meant; elsewhere they do nothing
Topics   Greeted { line, likes, joined? }    Placed { recipe, slot, owner } Stepped { step }      Visited { owner }    Moved { site }
         Changed { owner, rev }         something stands, moved, grew, went: whoever counts what stands there looks again
S  site = id | false, lights, free, friends = { [u<id>] = true } who are here      lights of the home: all, and those nobody uses
P  step 1..10, pieces = { p1 = { recipe, x, z, turn, size, on = slot?, at = "top" | "heart" | "shelf" | "corner", n?, stuff?, packed? } },
   moods = { m1..m3 = { [slot] = size } }, cases = { [c1] = { pieces, the carrier first; on = index; size, glow, moods } }, next, invited = { u2 = true },
   guests = { g1 = { line, stuff, slot, body = 0..2, gift } }, likes = { [line] = 1..2 }, came = six-hour period of the last ones
G  sites = { s1 = false | { user, name, step, rev } }
Server   Site(player) -> { id, x, z } | nil     Owner(x, z, y?) -> player | nil  Step(player)      Pieces(player)      May(player, owner) -> boolean
         Lights(player) -> lights of the home: Friends:Families (land open, 36 at most) + 2 a step + Big:Over      RegisterLights(name, fn(player) -> more)
         Frame(player) -> cframe, walks      RegisterFrame(name, fn(player, now) -> cframe | nil): the ranch is not on its hill just now; the same on phones
         (fn(user, now)). Gate at +z, y = the deck; Owner, Spot, Visit and all distances ask it. Solid things lie in Mount:Frames("h_<user>_0") meanwhile
         Spot(player, x, z) -> X, Z     Add(player, recipe, x, z, turn?) -> slot: a present     Find(player, recipe) -> slot, piece
         Pals(player) -> { [id] = row }: friends who laze about at home      RegisterPost(name, fn(player, id) -> boolean): this one has something to do
         RegisterStones(name, count(player) -> n, take(player, n) -> boolean): stones laid by; in a step one stands for three units of stuff that are missing
         RegisterCalls(name, fn(player) -> boolean): visitors come twice as often      Call(player): they come now
         Guests(player) -> { [g1] = row }: who visits, a copy     Like(player, name) -> likes, joined?: it likes it here once more
         RegisterHand(name, fn(player, owner, slot) -> 0..3 | nil): so large may somebody who is not invited fill this thing out of her own hand
         Giant(player) -> 0..3: asleep, waits for a Hill, has seen it, has got up (topic Rises { site }, once)      RegisterStep(name, fn(player, to) -> why | nil): the next step waits (walk)
         Hush(player, on)               nobody builds, no visitor comes: a Suction Night
         Busy(player) -> boolean        hammer out or hushed: do not ask her for anything       Open(player, owner) -> boolean: may she come in at the gate
         Morning(name, fn(player) -> { x, z, y?, act? } | nil)      away for ten minutes she wakes at her gate and up to four things say what happened: world
                                        studs, act = what it does then. The phones hear cue Tells { name, act, at }; a light stays over it until she was there
         Wished(player, name)           this visitor's wish came true: one for each visit, then it wishes for nothing more
P  bricks = false | { x, z } | true (the present of four, action Unwrap), spot = { x, z } | false: where she was, for a line that breaks
Client   Where() -> my gate, wherever he lies     Go(): there
         Root(key)   Placing() -> boolean   Mine() -> site   Yard(user?)   Build(recipe?)
         Rows(fn(recipe) -> { look, act } | nil)     Makes(name, { list, make }): what else is made on the hammer shelf
         Act(user, slot, with?) -> seconds      the thing does its act now (chain, night)
         RegisterSizes(name, fn(user, slot) -> size | nil)      drawn in this size for now, whatever is saved: a night, a row while it falls
         RegisterFrame(name, fn(user, now) -> CFrame | nil)     where the whole ranch is just now: the giant walks with it
Shared   Things.get("toon/cottage@jelly"): any thing of a land in any foreign stuff; nil for its own and for what is no thing of a land
         Stack: what stands on what, and where that is in the world; Rooms: what is joined, what is heart and shelf. Pure, read by all others
```
Claims a site when you join, leaves it when you go. Pieces of others come with `Look` when `rev` moved, never through G. Cheat: building what you do not have:
`Bag:Take` first. Budget 2 MB, 6,000 instances (300 pieces x 20).

### work: the size of the worker decides what comes out
Depends on home, friends, bag, big, mount. Reads `content/Works` (48: id, place, size, tags, act, uses), `content/Marks` (36), `Powers[..].work`. Page: `home/WORK.md`.
```
Actions  Build { place, have } 1        a new place, each for its own price (`Config.PRICE`, 100 to 600) -> { slot }
         Show { place, id } 1           rode it there, did it once; who was at it takes its seat     Rest { place } 2: it comes along     Fetch {} 1: what is ready -> { works }
         Tonight { place, size } 5      from the lantern at the gate: so large she works from now on -> { size }         Woken {} 1: the morning was seen
         Use { what, key? } 2           from the line, out in the land: buns, flower, biscuit (for this wild one), leaves (jump again in the air: `Mount:Lend`);
                                        press: medal (onto the one she rides), dominoes (12 `home_brick` on her own ranch), bridge (from her feet, a game day)
         Join { place } 1               one plays along at garden, mill or oven, once a round
         Joined { place } 1 -> { gave = "done" | "hour" }      played; once a game day it finishes something small or takes an hour off (three a work)
         Stone {} 2                     at my press, one stone against stars -> { n, price } | { short } | { done }: 300 stars, 30 a day, never out of the stars of the next step
         Party {} 1                     the candles of the party cake -> { till }: 5 minutes all dance, visitors come now, then the last small piece is left
Events   Waved { user }: somebody new has crossed my bridge
Topics   Shown { place, id }            Fetched { works }            Partied { owner, till }: she was there until it was eaten
Cues     Made place, work, size
P  places = { garden = { id, size, since, work = 0..1, done = size, on = slot } }, crate = { fruit, flour, bale, stone }, line = { [work] = uses }, played = { [place] = game day of the last round that counted }, first (later: wall),
         medals = { [monster] = { kind, land, size, day } }, bridge = "fresh" | "laid", span = { x, y, z, yaw, rise, till, met }, bought = { day, n }
S  morning = false | { works, short }, lamp, speed      G  crews = { u2 = { [place] = { id, line, .., size, away, done, on } } }, heaps = { u2 = { [good] = 0..5 } },
         lines = { u2 = { [work] = uses } }, out = { u2 = { id, till } }: what she carries now, seen by everybody; party = { u2 = { till, slot } },
         medals = { [body key] = { kind, land, size } }, bridges = { u2 = { x, y, z, yaw, rise, till } }
Server   Busy(player, id) -> place | nil     Works(player, place) -> boolean     Line(player) -> { [work] = uses }     Use(player, work) -> boolean
         Stones(player) -> n     Pay(player, n) -> boolean: stones built into a step (home has to call it from step 5 on)
Shared   Tables.run(state, hours): pure, from event to event; the phone draws the same (Tables.later)
Pieces   a great one is a thing of the home, `made_<work>`; on = its slot. Its look: systems/made, its act: work Places.made
```
One work at a time and place: 20 min, 40 min, 3 h, 8 h by size, then it waits. Up to four notes, a quarter quicker each. A great work holds the lights of whoever made it
(`Big:Pour`) until it is used. Same speed there or away. Cheat: clock: server time only; gain 0. Budget 1 MB, 600 instances.

### hills: the whole server against a mountain
Depends on big (kind `g`), land, mount, friends, hold, bag, story. Must not use `ring`: a Hill is a place, not a foe.
```
Actions  Itch { spot 1..4 } 2     Pull { ms 0..1000 } 2     Call { land } 0.2     Enter {} 1: the Hollow
Topics   Woke nil { key, land, line }   Popped nil { key, size }     Over player { key, land, share }
G  next = unix, awake = false | { key, line, land, x, z, phase 1..4, size, lights, till, hollow = false | till }
Server   Awake() -> row | nil      Wake(key) -> boolean      Friend(player, land) -> boolean: its Hill is hers
         Next() -> { land, hill, at }   what the coming gong will wake      Want(player, land, hill, within) -> at: story asks for the first
                                        evening. A gong of this land that is due within that time becomes this Hill; if none is due it turns
                                        over for her alone (called version, 4 min); if it was awake just now, another Hill of the land
```
The first friend's Hill of a land: `Big:Grant(player, land)`. Pays by help: right sizes, pulled seconds. Cheat: `Pull` without holding: capped at real time, one part in twenty at most. Budget 1 MB, 500 instances.

### clouds: whoever is as big as a hill makes the weather (new, 18:55Z; `tools` builds it)
Depends on big, mount, land. Rows in `content/Skies.luau`: where a cloud fills, with what, which coat it rains. Its page: `CLOUDS.md`. Must not dress anybody, pay for a win or start a fight: it says what the
weather is, `wild` puts it on, `friends` keeps it.
```
Actions  Bat { id, x, z -1..1 the way } 2     Take { id } 1     Wring {} 1 -> { stars }     Drop {} 1        only on a hill, 70 studs from the cloud, flat, from her head
Events   Wrung { id, land, coat | false, x, z } to all     Heart { from, to, coat } to the maker and to her who thanks
Topics   Rain nil { land, coat, by = { userId }, till, x, z }      a cloud was wrung out, or a Hill did it 90 s after it got up
         Made player { coat, first = boolean }              for story, dew, folk
         Shower player { land, x, z }                       a white one: what lies under it is wet            Thanked player { n }
G  clouds = { [id] = { land, x, z, at, path = false | { { x, z } }, hop, coat = false | coat, full 0..1, since = false | unix: it drinks, by = false | { userId } } }     three a land that is open
   rain = { [land] = { coat, at, till, x, z, by } }     where and when a front began: for whoever paints it or dresses somebody
P  made = { [coat] = count }     thanks     paid = { [land] = day }
Server   Rain(land, coat, by = { player }?, seconds?, at = { x, z }?) -> boolean, why   the ONE door to a made weather: it calls `Land:SetWeather`, keeps the rest of 240 s a land, two hills on one cloud = 480 s
         Busy(land) -> unix | nil     Made(player) -> { [coat] = count }     Maker(land) -> player | nil     Thank(maker, player) -> boolean      friends calls it when somebody joins in a weather that has a maker
Client   Near() -> id | nil      the cloud one could take now     Held() -> id | nil     Where(id) -> Vector3 | nil
```
Weather belongs to the server's `land`: `Land.Weather { land, coat, till, by }`. **Under a great weather** (one of the ten) the wild ones of that land wear its coat: the front runs over the land in 8 s from where it began, member by member
(wild); a fight begun in it ends in it; whoever joins keeps the coat (friends). The sky's own great weathers do the same. Cheat: `Wring` from afar or without a full cloud: held against mount's place and `full` on the server. Budget 1 MB, 200 instances.

### dreams: three sleepers make a dungeon
Depends on friends, big, mount, bag, hold, wild. Reads `content/Dreams`.
```
Actions  Begin { ids 1..3 } 0.5   Enter { dream } 1    Reach { dream, floor, door 0..3 } 2     Call { dream, id } 1: a sleeper's power    Wake {} 1
Topics   Began { dream, place, trouble, wish }         Floor { dream, floor }      Woke { dream, floors, wish }
P  depth, seen = { [place] = true }
G  open = { d1 = { id, slot, seed, place, trouble, wish, first, floor, door, allows, began, ends, users = { userId }, power, bed = { x, y, z },
                  sleepers = { { id, line, stuff, coat, size, calls } }, done, gate, grown = { per room }, guard, found, wished } }
Events   Act { what, room?, user?, size? }: struck, won, lost, found, wish ...      Morning { floors, wish, stars, gift, depth, record }
Cues     Opened { floor, place }      Closed
Server   Of(player) -> dream | nil      what a floor allows goes to big: Big:RegisterLimit("Dreams", fn)
Client   Now() -> row | nil   Fall(ids)   Enter(id)   Call(monster)   Wake()   At() -> x, y, z, size
Things of a dream are bodies of kind `d`: `d_<slot>_<floor>_<room>` (Big:RegisterKind). A dream floor lies at y 60: riding takes ground below 0 as water.
```
Everything of a dream comes from its seed. Cheat: jumping floors: at least 20 s a floor, doors by size. Budget 2 MB, 1,500 instances.

### nests: eggs, and the land gives the stuff
Depends on big, friends, home, land, mount, bag.
```
Actions  Lay { a, b } 0.5         Carry { egg | "none" } 2     Bed { egg, stuff } 1     Open { egg } 1     Adopt {} 1: the egg that hops after me
         Pour { egg, coat } 1     a jar of weather over it              Stroke {} 2 -> { wish }: the one on my back thinks of something
Events   Liked { egg, kind, granted, x, z }     Dyed { egg, coat }     Sat { egg, sits, well }     Born { user, id, line, stuff, coat, x, z } to all within 300 studs
Topics   Laid { egg, line, way }          Hatched { id, line, stuff, coat, way }
P  eggs = { e1 = { line, coat, way, at, seed, warm = { [land] = seconds }, likes = { [land] = n }, bed = false | stuff, till, of?, sits?, ask } },
   next, carry = false | egg, tail = false | egg
S  stray = false | { x, z, line, till }, place = false | { x, z, count }
G  backs = { [u<id>] = { user, line, coat, land = false | land, stage = 0..3 } }
   egg also: wish = false | { kind, land, at }, granted = n, seen = { [kind] = n }, dyed = false | "sky" | "jar", sky = { [coat] = seconds }      jars = { [coat] = n }      lived = { ["m1 m4"] = { n, n } }
Server   Give(player, { line, coat?, way }) -> egg     Carried(player) -> egg | nil     Eggs(player)     Stray(player, line?) -> boolean
         Jar(player, coat) -> n: she won a weather
```
40, 60 or 80 minutes carried in one land (rarity in `Lines`), counted for each land; three wishes in its life, a sixth of that off for each one granted; or 40 stuff and a night at home, one egg a real day, the one beside the biggest sleeper. **Wishes** are things one does: a ring won
here, a mouse hole, the head of a hill, a song in three sizes, wet, another egg close by, a place. One at a time, a new one when one strokes it. **No nest rests:** two who share three
first times lay, and again when each of them has a new one (`lived`). **Look:** a whole minute under a great weather (`Land:Weather`) with it on the back, or a jar, else the second
parent's. No dice: the first parent gives the family, the second the coat. The corner 36 west and 36 north of the middle of a ranch, 13 studs around, belongs to the nests. Cheat: none can choose the land without being there; who does not move warms nothing. Budget 0.5 MB, 60 instances.

### story: the first minute, footprints, hearts, Baron Most
Depends on big, mount, land, friends, bag. Must not hold rewards of others: it counts.
```
Actions  Seen { step } 2
Events   Film { id }              Topics   Step { step }     Heart { land, hearts, piece }     Print { land }
P  step = "mama", sewn = { [land] = bits }, silver = { [land] = bits }, prints = { [land] = true }, seen = { [step] = true }
Server   Step(player) -> id       Hearts(player, land) -> 0..10     Sewn(player, land, piece) -> boolean
         Sew(player, land, piece) -> hearts      `content/Hearts` names the twenty pieces and the ten silver ones, and which system sews which. A piece
                                                 twice is nothing, so nobody has to remember it. Silver only when the land has given its light
```
`"friend"` (3 lights) is granted when the first new friend has joined. Cheat: `Seen` skips a film, pays nothing. Budget 1 MB, 200 instances.

### tasks: half a minute to a quarter of an hour, and a size they want
Depends on big, mount, land, bag, story, friends; wild if there. Mouse holes, wrong-size problems, races, trails: rows in its `Config`, one module for each kind.
Places are written in studs from the middle of their land, as on its page; `Rules.places()` has them in the world, only of open lands. In Plush and Jelly the same things are made of plush and jelly (`client/Dress`).
```
Actions  Begin { task } 2         Act { task, what, n? } 6         Leave {} 2
Events   Solved { task, kind, stars }        Oops { task, what }; what = "yawn": 15 s more without a deed and she is outside        Boo { x, z, studs, stars }
Topics   Done { task, kind, land, problem, paid }        Opened { task, kind, land, x, z }
P  done = { [task] = game day }, boo = { day, n }, tries = { [way] = n }, ponds = { [task] = { size, at, play, full } }: my footprints
S  hitch = false | { seed, land, x, z, act = waits rides off, wish, glad?, to? }: who rides along with me (`Hitch(player)`)
   now = false | { task, kind, at, ... }: own rounds (race, copy) live here; dash, sumo, seek, cork and hat are one for all in G
   ways = { [way] = { line, stuff, tries } }: who waits for me here (plank, race, cork, hat, pond, herd; herd: + wait = { x, z, near, size, till })      run = { [task] = unix }: mouse holes of late
G  open = { [task] = { kind, land, x, z, seed, till, now } }
Server   Open(land) -> { row }    Place(task) -> row    Finish(player, task) -> boolean    Hint(player, task?) -> what to do next
Bodies   p_<task>_<n>_<which time>: a thing of a task (letter `p`)
```
For two: `Tasks.Rules.two(land?) -> { { id, kind, x, z } }` (shared): the games for two, for a pin on the map while a friend is here. They wake by
themselves when two stand at them. `through` on a hole: it comes out somewhere else. `inside`: who lives in it. `Config.OWN[land]`: the kinds only
this land has; the first of them she solves sews its piece `game`, a race never.
Cheat: nobody can say "done": the server sees sizes, places and powers itself. Paid once a game day for each place. Six mouse holes in every land; all within 20 minutes sew the silver piece `run`. Budget 1 MB, 500 instances.

### dew: the first go of every kind each morning warms the egg on your back
Depends on nothing: anybody may name it in `OptionalDependencies`, on both sides. How to use it: `systems/dew/README.md`.
```
P  day, kinds = { [kind] = true }          a day begins at 05:00 UTC (`Calendar.day`); the drops wait all day
Server   Take(player, kind) -> boolean: call it when the thing is done; pays no stars       Fresh(player, kind) -> boolean
Topics   Shaken { kind }        nests: like four minutes of carrying, up to five wait for the next egg (`NUMBERS.md` 17.5)
Client   Drops(thing | place | fn, kind, wide?) -> stop: nine drops in the grass around it until the save says it is done       Fresh(kind)
```
Words: every kind of `tasks` by its id (done); asked for: ring, hill, chain, bath, work, nest, leap, folk. Only servers can take. Budget 0.2 MB, 60 instances.

### caps: every sunrise wakes somebody (new, 20:30Z; a helper of the lead builds it)
Rules `NUMBERS.md` 21.1; rows `content/Firsts.luau` (order, what proves it, what she needs). A new row is content, never code here.
- **P** `woken = { [id] = own day }` done, its cap hangs on her line · `been = { [id] = true }` its cap has hung over the land, or she came to it · `up = { id, land, x, z } | nil` the one that hangs now · `sun`, `day` the sunrise and the real day of the last one
- **API** `Caps:Awake(player, kind) -> boolean` false: this kind of play sleeps for her (only rows with `sleeps`; everything else is always awake) · `Caps:Wake(player, kind) -> boolean` stamped awake by a house, or she joins a game somebody else is playing; the next sunrise then brings none · `Caps:Up(player) -> { id, land, x, z } | nil` · `Caps:Register(id, fn(player, land | nil) -> { x, z } | nil)` where it is just now (kinds of tasks need none; without a place the row is skipped)
- **T** `Rose` player { id, land, x, z } · `Woke` player { id, n }: done for the first time, n = how many now
- **When** the first one two minutes after her house stands; then one at every sunrise (`Firsts.sun`) at which none hangs, and one at once when she leaves her ranch on a new real day. She comes within 40 studs: it is awake (`been`), the cap comes down, the next sunrise brings the next one, whether she plays it or not. The topic of the row says it was done (`woken`), also when no cap ever hung there.
- **Client** the cap flies up out of its place with a comet's tail and hangs there like a kite on a thread: from any distance at least 28 pixels, never through the ground, gone when she is there. `client/Cap.luau`: `Cap.new(row) -> model` for whoever puts one on a sleeper's head (tasks) or on a line.
- **Tests** a day of sunrises without playing brings one cap; a quarter of an hour a day brings one a day; what was done before never hangs; a land that is folded or a place that is gone never holds a cap; leaving and coming back keeps the one that hangs.

### folk: people with teams, and what friends do for each other
Depends on ring, big, friends, land, mount, bag, story, home. Muchlings with sacks, champions, cups 3 and 8, swaps and gifts.
```
Actions  Greet { who } 1 -> { fight }       Untie {} 4 -> { step } | { slip = size | still } | { id, line, stuff, legend }
         Cup { cup 3 | 8 } 0.5              at the lanterns of a square; again while they wait: out
         Offer { user } 1   Put { id | none } 2   Shake {} 2   Leave {} 1   Return { n } 1          swaps
Events   Met { who, won, sack, prize, stars }      Swapped { user, got }
Topics   Beaten { who, kind, land }   Freed { id, line, stuff, legend }   Swapped { user, got }   Cup { cup, sash, wins }
P  beaten = { [who] = n }, met, sack = false | row, opened, things, swaps = { row }, cup = { day, paid, sashes }
S  swap = false | { user, name, mine, theirs, ready, theirReady, opens, x, z, turn, first }      asked = false | { user, name, till }
G  out = { [who] = { x, z, till } }: only who stands still for somebody; else both sides compute the road
   cups = { [id] = { land, x, z, cup, phase, till, round, rounds, who = { [u<id> | f_<who>] = { name, user, wins, sash, out } } } }
Server   Beaten(player, who) -> boolean     Where(who) -> x, z     Sack(player)          Client  Near(), Where(who)
```
**A camp is a real team:** when somebody leaves, folk puts her three and `Ring:Habit` into one shared shelf (no name, no user id shown); every land has one camp a day, drawn from it by
strength, made up while the shelf is empty. Whoever wins gets `Nests:Jar(player, camp.coat)`; the other one loses nothing and finds the meeting in `met`. **Champions of the week:**
`Calendar.champions(week)` walk the roads again under the turned rule, for a jar and a silver piece.
Fights only through `Ring:Start` and `Ring:Duel`; monsters change hands only through `Friends:Move`. Cheats with a spec: from afar, a sack
twice a day, a body changed in the last moment, the same one given away twice, half a swap, gifts of the only one, stars for rings that
were none. Budget 1 MB, 500 instances.

### plays: rounds on the lawn (new, 24 Dec; lane plays)
One lawn in Toon, Plush and Jelly (`systems/plays/src/shared/Config.luau` LAWNS, 126 studs across, ground raised by `Mount:Floor`; rows in `lands/TAKEN.md`). Whoever stands on it is in, whoever walks off is out.
Server `Plays:In(player) -> land | nil`, `Plays:Row(land) -> row`, `Plays:Wake(land, game?)`; client `Plays:In()`, `Plays:View(land)`. G `lawns = { [land] = row }` (what stands in it: head of `server/Lawn`), `ribbons = { [u<id>] = { game, till } }`.
P `paid = { [land] = game day }`, `ribbons = { [game] = n }`. Topics `Began` player { land, game }; `Done` player { land, game, place, of, paid }. Events `Go` (folk and the ball, five times a second, only to those near), `Paid`.
In a round `Big:Play(player, 8, "plays")` holds, wishes are refused (`RegisterBlock`), but in football for the own body and for the ball: `Big` kind `l`, key `l_<land>`. `Mount:Busy` is "plays" while somebody flies and in the picture at the end.
A game is a row in `Config.GAMES` and three modules `Games/<Name>` (shared, server, client): `hot`, `sock`, `soup`, `relay`; bodies of the soup are `l_<land>_<n>`.

### leap: the seesaw as travel
Depends on big, mount, land, bag. Copies what it needs from `flight` and `seesaw` into its own folder (they need the old `pets`).
```
Actions  Jump { seam, off -999..999, aim? left | right } 1     -> { flight = Rules.Flight }      aim: the corner land a Hill flies to
         Land { flight, stars 0..60 } 1
Topics   Leapt { seam, to, size, with = false | user }         Landed { to, stars }
Cues     Leapt flight, Landed { to, stars }                    my own, in the same frame
S  now = false | Rules.Flight + { at }
Server   Now(player) -> flight | nil      Boards(land?) -> { { x, y, z, seam, to, land } }      Client  Flying(), Go(seesaw), Boards()
```
Who leaps within 6 s after somebody on the same seesaw is thrown as far as the larger of the two. Her size changes only in the picture: no light moves.
Cheat: 60 stars each flight: a flight takes 8 s at least and pays what hung there at most, less than walking about. Who never lands is put down 6 s after the end. Budget 1 MB, 400 instances.

### chain: things that set each other off (new, after the first evening)
Depends on home, big, bag. Reads its own `shared/Verbs` (one row for each piece: verb, hears, says, reach) and `Home.Stack`. Page: `home/BUILDING.md` 3, 4, 7.
```
Actions  Tickle { site, slot } 1        anybody, also when the owner is away
Events   Chain { site, slot, user, by, rev, at }  every phone plays the same row from its own list
Topics   Ran { owner, by, kinds, links, hill = boolean, laugh, seconds }
P  best = { slot, kinds = { recipe } }, played = { [recipe] = true }      flags over the gate; 15 stars for each kind once
Shared   Chain.run(pieces, start) -> { { slot, at, verb, to } }    pure, the same on server and phone; Verbs.of(recipe) -> { verb, verbs, act, hears, says }
         Chain.sum(pieces, links) -> { seconds, links, kinds, hill, laugh }     Verbs.FAMILIES = the twelve acts of a night, and plain
Client   Playing(user) -> boolean     Laugh(user, seconds)           the one underneath laughs: every body hops, every bell rings (home, walk)
```
Nothing is simulated: a fall is a hinge. One law: a thing topples what is at most four times as high as itself, towers add up. One chain at a time on a home, 5 s of
rest, none while the hammer is out. Two seconds later all stand up again. Budget 0.5 MB, 24 things in motion near you.

### jelly: what the lagoon asks of the hands
Depends on mount, land, big, bag, friends, wild. Page: `lands/jelly.md`; what is what: `systems/jelly/README.md`. A bounce is only movement (`Mount:Fling`): no message, no pay.
```
Actions  Tune { notes } 0.5     Toe {} 1 -> { stars, toes }     Swallow {} 1     Bubble {} 1 -> { stars }     Out {} 1
Topics   Bubble { stars }: up all the pearls Under the Bell      Cured { line }: way 7, the hiccups
P  day, toe = the last day of each, toes = bits of five          G  tune = { { key, half beats } }: what the frog hums
Client   Flight() -> flight | nil     Count() -> landings in time     Cues Bounced { recipe, tapped, high, count .. }  Song
Shared   Clock (heart, bubble, cow, Long Breath) and every toy are pure and follow `Stage.LandBeat`: nothing is sent, everybody sees the same
```
Cheat: `Toe` as a kitten beside the jar without playing: ten stars once a day. Bubble not before 8 s and only up there. The hiccups are judged by the server alone.

### night: Suction Night (new, after the first evening)
Depends on big, home, friends, powers, mount, bag, chain (the family of an act). Page and numbers: `home/NIGHT.md`, `home/night.py`.
```
Actions  Bell { size 0..3 } 1           the owner, at his own table; 0 = an old one again, 1 = the next, 2 = five further, 3 = until the doll's house
         Draw { from, to, size } 6      a light from thing to thing, hand (`me`) or ground      Bump { id } 2      Leave {} 1
Events   Born { bytes }   Turn { bytes }: bundled five times a second to everybody within 260 studs; the phone walks each one along its line in between
Topics   Won { night, users, first }    Lost { night, wave }    Machine { id, first }
P  best, set = { [slot] = size }, laughs = { [kind] = n }, toys, beads, mark, day, count
G  nights = { u1 = { night, wave, seed, began, riders = { userId }, five = the largest things } }      all that somebody far away needs
Shared   Waves.of(night) -> five waves; Yard: ways round what stands there; Light: the ledger of a night, pure, its sum never changes
```
**The night is a copy.** It has its own ledger (12 lights awake + 6 a guest) and never writes into `home` or `big`: things are drawn through `Home.RegisterSizes`, the rider's own
body through `Big:Play`. Whoever crashes finds the home as it was. At dawn nothing has to be put back. Cheat: waves known ahead; gain: what every friend knows who has
played this night. Budget 2.5 MB, 700 instances, 40 Muchlings of 8 numbers.

### walk: the one underneath (new, after the first evening)
Depends on big, home, land, mount, hills (the clock). Page: `home/TOGETHER.md` 2 to 4. He is the piece `h_<user>_0` of the purse `home`, cap 3.
```
Actions  Go { land } 0.5                where he shall sleep next      Hum { on } 1: whoever hums along makes him quicker
Topics   Stood { owner, on }            Left { owner, land }          Lay { owner, land, bed }
P  bed = site id, patches = nine bits, lent = { [slot] = size }        what gave him its light gets exactly that back, also after leaving
G  walks = { u1 = { path = "s20>foil1", at, set = { { s, pace } } } }   60 bytes; no position is ever sent
Server   Bed(land) -> id | nil          On(user) -> { player }
Shared   Walk.pose(row, now) -> CFrame  pure; his feet come from it too. home draws the ranch there (`RegisterFrame`)
```
`mount` gives `Frames(name, fn(now) -> CFrame)`: whoever is on deck lives in the numbers of the ranch and is put into the world last. `land` gives `Lands.BEDS`, four a land.
**Build in this order, each playable: stands up on the spot; falls asleep here and wakes there; walks.** Budget 1 MB, 600 instances, under 4 ms a frame on the weakest phone.

### village: who moves in, and what visitors wish for (new, after the first evening)
Depends on home, big, bag, folk. Reads `shared/Shops` (18), `shared/Wishes` (46). Page: `home/TOGETHER.md` 5 to 7.
```
Actions  Welcome { who } 1              touch the door: they move in      Wave { who } 1: off they travel      Buy { site, who, size 0..3 } 1
         Fit { site, wish, size } 1     somebody's light is the one that was missing (goes through big, `hand`)
Topics   Moved { owner, who }           Fitted { owner, by, wish }
P  shops = { [who] = { slot, since } }, thanks = { [wish] = true }, birds
G  streets = { u1 = { [who] = slot } }, wishes = { u1 = { { wish, slot, size, till } } }
```
Shop goods are looks, toys, treats and jokes; what is on the shelf depends on how large the house is tonight. Streets are worked out, never saved. Budget 1 MB, 500 instances.

### hero_studio: who I am, and where clothes come from
Depends on nothing; asks bag, mount, story, friends, home, hud when they are there. Without `Bag` it is the old game's (parcels, hearts). Page: `HERO.md` 4, 5.
```
Actions  Save { outfit, code } Wear { outfit } Buy { path } Wish { path } Move { path }
Hears    Story.Heart, Hills.Over, Friends.Joined, Dreams.Began, Dreams.Woke
G  looks = { [u<id>] = code }                     what everybody wears; nobody's name is in it
Server   Earn(player, source) -> new?             "wonder/toon": the next piece one lacks from there      Give(player, path, why) -> new?   Has  Code
Client   Look(userId?) for Hero.New               New() -> has never chosen     First(done?)     Open(page?)     Tailor(land): the fitting
Table    content/Wardrobe: every piece has exactly one source, nothing is chance; the spec `wardrobe` names a piece without one
```
Buying: the tailor of a land (he sews only there, for its stuff), the shop (stars). Gulp stands at home at `Home.Config.GULP`.

### hud: the edge of the screen (client only)
Depends on nothing; everything else asks for it with `ctx:Get("Hud")` in `Start` and lives without it.
```
Client   Put(id, build) -> function that takes it away      into its place on ctx.UI.Hud (which has slots and modes), by one table PLACES:
                                    ladder power lights team prompt map ring toast. Nobody else calls ctx.UI.Hud:Add
         Offer(id, { icon, x, z, reach, order, fn }) -> function that takes it away       one prompt is shown: highest order, then nearest
         Mark(id, { icon, x, z, till, order }) -> same       three at most     Quiet(on): a film, a fight: only "ring" stays
```
Budget 0.5 MB, 250 gui objects.

**Memory.** (17:20Z: `night`, `walk`, `village`, the wardrobe and every cup are *not* loaded with the game: the client requires them on first use and drops them when one leaves; so they never stand in one heap together.) The nineteen take 26 MB of the client's Luau heap (budget 40, `budgets.json`) and 26,700 instances (budget 40,000). `bodies things settings` take 3,
the hero 8 while playing: 37. The rest of the wardrobe (12 more) may load only while the studio is open.

**What is there today.** `big`, `land`, `bag` work and have specs. The others are stubs: every API function exists and answers with nothing, every message is declared
(an action nobody handles yet answers `NotAvailable`). `core/tests/WildBoot.spec.luau` starts all nineteen together: keep it green.

## 5. Shared tables: who may edit

| File | Owner | Others |
|---|---|---|
| `content/Big` sizes, costs, pool, memory steps, clash | big | ask |
| `content/Lands` map, seams, sites, families by floor | land | wild may change `homes` |
| `content/Stuffs` | mount | ring its `ring` column, nests its `bath` word |
| `content/Powers` | powers | ring its `ring` column, work its `work` column |
| `content/Memories` (36), `content/Ways` (30) | friends, wild | each system fills in only rows with its own name in `system` |
| `content/Works` (48), `content/Marks` (36) | work | decor builds the works that are pieces; others only read |
| `Lines`, `Coats`, `Worlds`, `Dreams`, `Release`, `core/**`, `packages/**`, `scripts/**` | lead | say what you need, with the exact change |
| `default.project.json` | nobody | `lune run scripts/project` after a new folder or a merge |
| `world_*` kits | their lanes | land only asks for recipes by name |

**Two games in one tree:** `content/Release.luau`, `Set = "sky"` (old) or `"wild"` (new). In "wild" these old systems run on: `bodies things settings hero hero_*
world_*`, `hero_studio` too. `decor toys band postcards season shop starbirth` need `Pets`/`Worlds`: each is moved later by one session.

**Changes wanted in `core` (lead, before the first play in Studio, nobody waits for them in tests):** (a) `ctx.Net:Stream(player, event, buffer)` on an
`UnreliableRemoteEvent`, for `Wild.Herd` (until then `Fire`); (b) Layout: the new place without the flat `Ground`, with streaming on, 20 players; (c) `Critters.New{ stuff = }`:
nine skins; (d) the hero at any height (0.25 to 1).

## 6. Order of building

1. **Loop** (together they prove the game): `big`, `mount`, `ring`; beside them `wild`, `friends`, `hold`, `land`, `hud`.
2. **First evening:** `bag`, `home`, `powers`, `story`, `tasks`, `leap`.
3. **First hours:** `hills`, `work`, `nests`, `folk`, `dreams`.
4. **Home, which the owner wants first after the first evening** (`HOME.md`): `home` (stack, rooms, rows, moods), `chain`, `work` in sizes; then `night`, `walk`, `village`.

Startup order follows from the dependencies: big, bag | land, friends | mount | wild, powers, story, home, leap | ring | hold | work, nests, tasks, folk, hills, dreams.

| System | First useful result | Needs from whom |
|---|---|---|
| big | slide on a mushroom, it grows, 90 s later the lights fly home | nobody (land's things to look at) |
| mount | ride through grass as a kitten, tap, and look over the roofs as a house | big, friends (lead), land (height) |
| land | Toon and Plush side by side with a seam, walkable, things in four sizes | the lab's ground, kits |
| wild | sixty monsters graze in Toon, smooth on a phone | land (height, spots), Critters |
| ring | a won fight against a wild house, all four bodies | big, wild (hold still), friends (team) |
| hold | rub its belly, give its Big back, a heart | ring (`Over`), friends (trust) |
| friends | team of three, album with real pictures | big |
| hud | ladder, team, one prompt, three marks | big, friends (state) |
| bag | what you got flies to its place | nobody |
| home | pocket a mushroom house, put it down, make it big | bag, land (`Pocket`), big (purse) |
| powers | bolt lights one lamp as a kitten, the whole fair as a hill | land (`Woken`), mount |
| story | minute one, playable | mount (`Take`), friends (Big Mama), ring |
| tasks | one mouse hole, one gap that wants a house | land (spots), big |
| leap | from Toon to Fluff Peaks in ten seconds | mount (`Take`, `Put`), land (seams) |
| hills | a Hill wakes for three players and pops to a kitten | big (`Shake`), hold (`Offer`), land (spots) |
| work | budling in the garden, treats after a break | home (place), bag |
| nests | an egg from Toon hatches in the lagoon as jelly | land (`At`), friends (`Join`) |
| folk | a Muchling with three stolen monsters | ring (`Start` with a team) |
| dreams | three floors from three sleepers | mount (`Put`), hold (`Offer`), big |

## 6b. Changes since the lanes started (newest first; lane named = please build it)
- 24 Dec, late, **land**, all in: `Land:Stitch(player, n, why) -> n` (server): n stitches in her colour on the hem of the next land. `Land:Round(id, { x, z, r } | nil)`
  (client): the grass lies there, mushrooms and stones go under. `Land:Dark() -> 0..1` (client): how much night it is. `Land:Touch(key) -> boolean` (client): she touches a
  golden thing, true = it answers itself; topic `Land.Touched` (server) for whoever rewards it, cue `Golden` for whoever sounds it. `Ground.RegisterTop(name, fn, x, z, r)`:
  **say the circle**, a top without one is asked at every step of everybody. **Toys** that stand in a land or on an empty home site (`decor_*` in `Rows`) play their act of
  the ranch with whoever comes near (client only; `Mount:Busy()` is `home` while one carries her). The dog's back is now what is drawn (`Dog.lying`), 0.6 studs of tread under every hoof.
- 25 Dec, **land**: `Land:Over(name, fn(x, z) -> coat | "clear" | nothing | nil)`, said on BOTH sides with the same rule: a place with a weather of its own;
  `Land:WeatherAt` and the sky over the eye ask it first, `Land:Weather(land)` does not know of it; nil takes it away. `Land:Settled(far?) -> boolean` (client): everything near
  is there; with true also the coarse ground of the distance. **The water draws its own shore** (white foam, small waves), so nobody needs foam of his own at a bank.
- 20:30Z **after eight fresh readers** (`NUMBERS.md` 21; the number behind each line). Whoever is named builds it after what is red in his own system, smallest first.
  - **body** 9: `Big` lets every friend be every body; what `Friends:Holds` does not carry yet sinks back after 12 s (topic `Big.Dizzy` player { key, left } at the start, so that the face and the ladder can show it), hold for good from 3 / 8 / 20 memories. 13: two leads that touch noses: `Big:Lend` one light for 90 s to both, once a day of the land for each pair, two at most. 2: aurora: everybody jumps twice as high and far (`Mount`); frost: water carries whoever is not a hill.
  - **ring** 9: every body the lights allow, no `holds` any more. 15: `Join` only for friends of Roblox or while the owner holds up the paw (`ring.Help` {} from the owner; G `fights[id].help`); a helper's star never pops, it stops one short; the heart asks only the owner. Not in a first fight, not in one of the story. 2: laws under a weather, one table `Laws` shared with the cups: behind gets a light (golden), hidden until the clash (shadow), powers after one beat (thunder), two lights more (comet), a tie counts for both (candy), the hit one keeps its body (frost), the last body stays for a beat (prism).
  - **wild** 4: guests: nine families of Foil Fair, Film City and Moon, the k-th due on her own day 2(k-1) (`content/Calendar`: `Calendar.due(line, own) -> days left | nil`); not due = a lump under a blanket for her, `Ring:Start` refuses. The other places are filled by families of the open lands that visit each other. 10: one name (`names[1]`), Pitterpat and Hushling in `content/Lines`. 2: shadow: who only comes at night is out while it rains shadow; candy: every treat is a favourite.
  - **folk** 3: after a win at a fire the next team sits down at once: `Folk:Row(player)`, save `row = { now, best }`, topic `Row` player { n, best }; each third one a band stronger; stars and jar only the first of a real day. The scarf is `best` hands long (hero and wear draw it). 17: one asking at a time, ten minutes of quiet after a no. 14: Baron Most: hat, slippers, nose, each far too large in its land.
  - **games** 1: the ten kinds that sleep (`Caps:Awake / Wake`), with a nightcap on, no mark, out of `Watch`, `Hint` and the offers. 6: three flags for each place with a clock or a score: `P.flags[place] = { won = 1 done + 2 well done + 4 clean, s }`, `G.quick[place] = { user, name, s }` (stands). 12: `zip` in Plush, `mould` in Jelly, each two bodies at once. 29: a place pays once a day of the land.
  - **start** 5: three marks (now, today, this week); `Pull` gets `cap` behind hill and cloud. 7: with borrowed Big the light points at the nearest thing that wants that body. 11: the sentence of the game by minute six. DAY2 changed: he walks before step 3.
  - **home** 22: `Rules.cost` = the whole sum of the row spread over the open kinds. 23: eight lamps on his collar, `Rises` at the next `Hills.Up`, step 3 after the walk. 24: the sign shows what a step brings. 28: a workplace has its own flat price. 19: the gate with three pictures; a tap on a guest walks him out. 27: what does not fit goes to `Land:Stitch`.
  - **land** 15 of section 20 and 27: `Land:Stitch(player, n, why)`, the hem, on the shelf for all servers. 2: golden: crumbs count three times and every size sees them.
  - **hills** 16: only who held an itch or pulled in the last 20 s counts. 23: `Up` is what the home waits for. A minute before the gong the skyline pricks its ears.
  - **tools** 2: thunder: every trick out in the world one body larger; comet: `Big:Lend` two lights to everybody in the land; the picture of the law on the page of the weather.
  - **hero, hud** 18: the wheel of eight feelings are the eight signs, the paw is *help!*, hide works in both directions (`Hud:Hidden(player, other)`, everybody who shows, asks or lets in asks it), blocked in Roblox = hidden. 17: who may ask me, in the settings.
  - **everybody** 27: nothing is ever thrown away; 21: what a whole server builds counts on `ctx.Services.Shelf`.

- 16:50Z **home and building** (`HOME.md`, chosen by the owner as what comes right after the first evening; nobody drops a piece of the first evening for it). New blocks
  above: `chain` (tools), `night` (dreams), `walk` (hills), `village` (folk); `work` counts in works, not in units an hour (games); `home` gives the doors all of them need
  first: `Changed`, `Act`, `RegisterSizes`, `RegisterFrame`, `Stack` (home). `big`: `Pour`, `Sizes`, and `hand` in a kind's `Look` (body). `mount`: `Frames` (body).
  `land`: `Lands.BEDS`, four a land, film's second bed at (530, -530) (land).

- 16:35Z **two numbers from the simulated players** (`NUMBERS.md` 1, 5, 13.14). **nests** (folk): an egg takes 40, 60 or 80 minutes in one land, has exactly
  three wishes, each granted one takes a sixth off and is a memory for lead and egg family; warmth beside a big lead 1, 1, 1.25, 1.5; at home one egg a real day
  hatches over night, the one beside the biggest sleeper. **story** (start): `Story:Needed(player, land) -> 6..10` = min(10, 6 + lands already sewn), and
  `Heart` says when a land has enough; the Hill of that land may be called then. All ten stay to be sewn, the patch shows them. Champions come at 2, 4 and 6 hearts.
  **Weekly, not for the first evening:** a guest held for the first time that week gives a piece of `content/Decor` in the stuff of the land it visits
  (`Bag:Give`, recipe `<piece>@<stuff>`) (wild, home); ribbons count three a week (ring, folk).

- 15:55Z **the long run** (`NUMBERS.md` 13, from the simulated players; the blocks above say it already). Two shared tables are in: `content/Hearts.luau`,
  `content/Calendar.luau` (day, week, guests, champions; hills adds wonders and the turned rules), spec `core/tests/LongRun`.
  **story** `Sew(player, land, piece)` instead of `AddHeart`, bits instead of twelfths; sews `baron` and `family1..4` itself (start).
  **tasks** sews `wrong1..3`, `hole1..6`, `game`, `shape` (a picture on which one sees what the whole land is: from a hill's back, a leap, a far seat); a mouse hole pays 90; once a game
  day a lost egg lies in one of the six (`Nests:Give`) (games). **folk** sews `champion1..3`, camps, champions of the week, jars (folk). **hills** sews `hill`; a gong pays 500 the first
  time of a real day (`Calendar.day`), then 150 (hills). **wild** guests instead of `WANDERER`; a way gives each of its families once, for one you know its egg (`Nests:Give`, with the
  weather of the moment); a way at most once a real day gives a page (wild). **ring** `habit` (ring). **nests** wishes, weather, jars, no resting nest (folk). **friends**
  `book = { [line_stuff] = bits }`: bit 0 plain, then the ten coats in the order of `content/Coats`; topic `Page { line, stuff, look, first }`; `Friends:Kin(player, stuff) -> n` families
  in this stuff, sews `kin12 kin24 kin36` (wild). **dreams** any floor down to the record; the first dream of a real day brings a family she lacks, else a page; one seed a week is the same
  for everybody, how deep her friends came hangs there as night lamps (dreams). **home** lights = families that live there (36 at most) + 2 a step; from step 5 on in blocks; no pay
  by the minute, 45 stars for each first new kind of thing (home). **hud** the patch of a land with twenty pieces, a page of the book with eleven patches (hud).
  Silver pieces, camps, champions of the week and habits are not needed for the first evening.
- 15:25Z all nine land pages are in. **A way may be awake in several lands** (the four of a land are drawn from the seed; a page only says where one fits
  best) (wild). **Laws of the stuffs, starting numbers** for whoever moves a body: jelly gives back 0.8 of a fall on the beat, 0.5 off it; clay squeezes to
  1 stud and runs 1.3 times as fast through gaps; plush climbs 14 studs/s; foil glides 70 / 52 / 42 / 40 studs/s and sinks 45 / 30 / 20 / 14 from kitten to hill;
  paint's own trail 2.2 times as fast; ink runs on for 2 s; film goes 5 s back; moon jumps three times as high (body owns them in `content/Stuffs`).
  **Ground that moves** (Plush's giggle, Jelly's breath): one server time, drawn and felt on the client: `Land:Lift(x, z, now) -> studs`, which `mount`
  adds to the height (land, body); not needed for the first evening.
- 15:20Z **`CALENDAR.md`:** the server has one clock for everything great: gong, dusk giant, wonder of the day, patch. It belongs to `hills`
  (`Hills:Next` also answers for these); pure rules in `content/Calendar.luau` (hills). Not needed for the first evening.
- 15:15Z after eight land pages. **Every seam lies at y 20**, Toon's too. **Where a road crosses a seam is written in the `gate` rows of the two
  pages**, not in `Lands.SEAMS` (Fluff to Moon at z -120, Moon to Painted at x 240) (land). **New rows in `spots`:** `place name x z r` (a name on
  the map, a spot for story and tasks) and `door name x z size` (a passage that wants a body) (land). **Story things have a look for each player
  too:** `story` keeps `P.lands[land] = { step, done }`, and whoever draws the thing reads that step: pencil lion, flock on the cat, the risen
  moon are different for everybody (story; hills and land only read) (start).
- **Footprints:** nine in nine lands (lake, pond, pool, puddle, tub, plate, coin, pea, pinhead). In the book they lie in a row by size, in whatever order
  one finds them. With nine found a tenth begins to glow under the own doorstep, too small for the eye: only a kitten sees it (start).
- 15:10Z after the page of Toon Meadows. **Story things have a size for each player:** `mine = true` in what a kind's `Look` returns, `P.mine`
  (body). **`hills:Next / Want`** (hills). **Two seesaws at each seam**, one on either side, 28 studs beside the road: the `seesaw` rows of the
  land pages, no longer one for each `SEAMS` row (land, tools). **Homes:** `Lands.SITES` with `OFF` 552 and -407, -262, -117, 117, 262, 407;
  a ranch is 100 across, its free ground 145 x 145 (land edits the table; home builds for it). **`w` of a ridge and a road's stroke:** ridge = half
  its width, road = 14 wide in all.
- 15:00Z `big:Play` (body), `friends:Set / Whistle / Out / By` and `G.out` (wild), `wild:Mark / Marks` and its save (wild). Reason: `NUMBERS.md` 12.

## 7. The contract most likely to be wrong

**`Mount:Take`**: six systems want the player, and one that forgets `Give` leaves her stuck. Test it cheaply now: join, start a fight, leave in the middle, rejoin, be thrown by the
seesaw; `Busy` must be nil after each. Second: the loan ledger of `big` when fight, thing and friend overlap: a thousand random calls, for every source by itself: lights in it + lights lent from it = what it cost (17:20Z; the sum of a whole server changes, that is right). A thing grows again only when its light is home.
Third: ground height: server numbers, client terrain and far shell must come from the same function, or wild monsters sink.
- 17:20Z, after the critics (`NUMBERS.md` 14): `Home:Lights(player)` = **families** living there + 2 a step (home). `Story:Needed(player, land)` must exist and `hills` reads it in place of its own `CHORD` (start, hills). Light of a great moment: `Big:Grant(player, reason)` (it exists) with reason = the land id (as now), `step_3|5|7`, `families_9|18|27`, `champions_9|18|27` in `content/Big` GRANTS; each once, the pool stops at 12; `Big:Over(player) -> lights` = what is granted beyond 12, and `Home:Lights` adds it (body writes both; callers hills, home, wild, ring). After the last pull of a Hill: `Big:Play(player, 8, "hill")` for 90 s for everybody who helped, no loan (hills). The ring's first fight: foe starts with one star, brain `first` stays { house, kitten, horse, kitten }, its beats wait for the tap (ring). `Dreams` has 20 places (dreams).
- 17:35Z, camps (folk): one fire a day in every land; `ctx.Services.Shelf` (Get, Update; one store `MonsterRanch2_Shelf_v1`, no names, no user ids) holds teams that play as their owner plays. Topic `Camp` player { land, coat }; `Greet` who = `camp_<land>`; G `camps = { [land] = { x, z, turn, day, coat, team } }`; fight key `f_camp_<land>`. Nobody is told whom her own three met: the shelf does not know whose they are, and that is right.
- 17:40Z, folded lands (land): `Lands.open(id)` in `content/Lands` says whether a land can be entered in this build; `Lands.FIRST` = toon, plush, jelly. `Land:Spots, All, Rows, Things, Thing` are empty for a folded one. Whoever walks over `Lands.List` asks it. Specs and pictures of all nine: `Lands.choose()`, then `Ground.Forget()`. New from hud: `Hud:Lit(size)`, `Hud:Finger(kind, where?, wait?)`. New from friends: client `Friends:Place(id)`.
