# What a player can really do in the three open lands (25 Dec 2026, read from the code)

**Read, not played.** Everything below comes from the code of `systems/` and `content/`. Three existing specs were started, each limited to 110 s: `stowaway` is green (8 of 8); `tasks/phone_calm` and `tasks/phone_lands` hit the limit without a result, so they are neither green nor red here. "Phone" below means that a spec exists which plays on a phone with the real client, not that I saw it pass.

**Marks.** `srv` = systems/<id>/src/server, `cli` = src/client. Tasks have their rows in `tasks/src/shared/Config.luau` (PLACES), and unless said otherwise: server `Kinds/<Kind>.luau` through `Tasks:Finish`, a view on the client within 420 studs, a sign standing at the place, stars once a game day (24 min), a flag (best time) and once a heart piece of the land; tomorrow it is another seed at the **same spot**.
**Finding.** None of the task places is on the map (`hud/cli/Screens/Map`: Hills, friends, ranches, three pins). They are found by the sign, the light on her shoulder (`story/shared/Pull`), a friend that tugs (`tasks/cli/Tug`), a hitchhiker (`tasks/srv/Hitch`) and, for 15 kinds, the cap. "Cap n" = the n-th cap; day = her day at 45 min a day and if she does every cap she is shown (my simulation of `Firsts.next`; a house stamping beside a sleeper, or somebody else playing it, is earlier).
**Opening.** `content/Opening.luau` ZERO is nil: today everything built is open. "Day n" there = after the release.

## Sixty activities

| # | Name | Where (server / what she sees) | From | Found by | Hands; does size matter | Pays / stays | Tomorrow | Spec | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Boo | tasks/srv/Boo `boo` / the family's startle | first evening | any wild one she passes | creep small, grow; yes | stars, treat, limited a day / memory | other families | boo; boo_phone (phone) | PLAYS |
| 2 | Mouse hole | tasks Hole / rooms Through | first evening, all lands | hole beside a thing; story leads | shrink, room, a way through; yes | 90 stars, 6 stuff / flag | other room | hole; client_hole (phone) | PLAYS |
| 3 | Living bridge | tasks Bridge / sheep at the brook | first evening, Toon only | story leads there | lie down as a house, hold; yes | 100 / heart | who crosses | client_bridge (phone) | PLAYS |
| 4 | Steam cork | tasks Problem, kind plug (bale_cork) / Problems/Steam | first evening, Toon only | jet with washing in the air | stand on it as a house 2.5 s: one press; yes | 40-100 / heart | the same | phone_calm (phone) | HALF: one hole, one step; no second hole, no flight to a ledge |
| 5 | Snore organ | nothing | - | - | (sizes as notes live in the dents and in way 8) | - | - | - | PAPER |
| 6 | Look-out | tasks LookOut / view | her 8 lights or lent ones, all lands | place; light on shoulder | be a hill, look; yes | 25 / flag | other thing to spot | client_lookout (phone) | PLAYS |
| 7 | Honest scales | tasks Scales / beam | first evening, all lands | scales by the road | put sizes until level; yes | 60 / heart | other weights | scales; phone_calm (phone) | PLAYS |
| 8 | Through the keyhole | tasks Keyhole / little house | first evening, all lands | house with an eye | shrink, look, answer; yes | 40 / heart | other scene | client_keyhole (phone) | PLAYS |
| 9 | Downhill | plush/srv/Sledges, shared/Slope / quilt as a slope | three minutes in the weekly round of Plush, or after its cord | everybody is told of the wonder | tap at the seams; size = speed or height | stars of the round / - | own lane | plush/slope, client | HALF: three minutes a week, no lights lost on the way, no slope of the day |
| 10 | Wrong-size picture | nothing (hud Photo is only a camera) | - | - | - | - | - | - | PAPER |
| 11 | Copy the rock | tasks Copy / three rocks | first evening, all lands | three rocks posing | be three sizes in a row; yes | 80 / flag | other row | copy; phone_calm (phone) | PLAYS |
| 12 | Sneeze | hills/cli/Gulp only blows her out of a Hollow | - | - | none | - | - | - | PAPER |
| 13 | Lamp lighter | tasks Lamps / ring of lamps | cap 28, day 14; Toon, Plush | cap | touch low ones small, high ones large before they go out | 100 / flag | more lamps, other ring | phone_shut (phone) | HALF: by touch; powers and sleeping babies play no part |
| 14 | Wet run | baths exist (`Mount.Dipped`), no run | - | - | - | - | - | - | PAPER |
| 15 | Five seconds ago | belongs to Film, folded | - | - | - | - | - | - | PAPER |
| 16 | Muchling dash | tasks Dash / runaway sack | cap 18, day 9; Toon, Jelly | cap; the sack runs | ride and cut off at the right size | 120, 3 stuff / flag | other way | dash; phone_run (phone) | PLAYS |
| 17 | Bedtime | tasks Bedtime / snorers | cap 16, day 8; Toon only | cap; one lies across the road | change its size only while it breathes in, take it to its bed; yes | 100 / flag | other sleeper, other rhythm | bedtime; phone_calm (phone) | PLAYS |
| 18 | Parcel throw | tasks Parcel / post | awake at once; Jelly only, corner (-450, -484) | sign | size = how far it flies | 110 / own heart of Jelly | other goals | parcel (server) | PLAYS |
| 19 | Pancake sumo | tasks Sumo / giant pan | cap 10, day 5; Toon, Jelly | cap; pan | dodge small, nudge, stand; yes, very much | 90 / flag | other berries, other sizes | sumo; phone_run (phone) | HALF: only against one who pushes by the clock, never against a player |
| 20 | Thin ice | tasks Pudding / skin on a pudding | awake at once; Toon only, corner | sign | small to walk, grow for a shove, small again | 100 / own heart of Toon | other sweets, holes | pudding; phone_run (phone) | PLAYS |
| 21 | Four-gate race | tasks Race, Rival / gates | cap 1, minute 13 of the first evening; all lands | first cap | steer and change at each gate; yes | 135 / best time | new course each game day | phone_run, phone_lands (phone) | PLAYS |
| 22 | Herd crossing | tasks Herd / geese | cap 2 (3 lights); Toon only | cap; geese | be one size larger and it follows, two and it runs | 150 / flag, way 23 | other leaders | herd; phone_run (phone) | PLAYS |
| 23 | Any-size hide and seek | tasks Seek (she seeks five) cap 23, day 12, all lands; plush/srv/Hunt (she hides) any day | see left | cap; Granny Bun's whiskers | find five who play things, as large as the thing; or hide behind something as large as oneself | 120; 135, week 270 / flag | other hiding places | seek, phone_run (phone); plush/seek | HALF: both halves exist, but never player against player |
| 24 | Floor is soup | nothing | - | - | - | - | - | - | PAPER |
| 25 | Hot Big | nothing | - | - | - | - | - | - | PAPER |
| 26 | Kaiju matinee | nothing (WorldKaiju is switched off) | - | - | - | - | - | - | PAPER |
| 27 | Giant's bath | nothing (washing clouds in Mizzle's Hollow, bath of way 6) | - | - | - | - | - | - | PAPER |
| 28 | The thorn | nothing (ribbons of the Hill event are the nearest) | - | - | - | - | - | - | PAPER |
| 29 | Wrong-size kitchen | village/shared Wishes, Fits / picture over a guest's head | first guests at home | guest at her gate | slide a thing to the size he shows; yes | stuff, treat, stars, thing, seed / guest likes it | 46 wishes | village, wishes (server) | HALF: the order in a picture is there, there is no dish and no kitchen |
| 30 | Relay of lights | nothing | - | - | - | - | - | - | PAPER |
| 31 | Sock football | nothing | - | - | - | - | - | - | PAPER |
| 32 | Night light | tasks Night / basket | awake at once; Plush only, corner (500, -530) | five mushrooms, sign | move light from mushroom to mushroom where the shadows come; yes | 120 / own heart of Plush | other shadows | night (server) | PLAYS |
| 33 | Storm kites | nothing | - | - | - | - | - | - | PAPER |
| 34 | Grass safari | wild/srv Scenes, Notice / herds do their own thing | always | she rides past | none: watching; her size decides who runs | nothing | other scenes | wild/life (server) | HALF: scenes live, but no shutter, no page for them |
| 35 | Octave band | Band is switched off (`content/Release`) | - | - | - | - | - | - | PAPER |
| 36 | Machine doctor | nothing (pairs: turnip, zip, mould use two bodies) | - | - | - | - | - | - | PAPER |
| 37 | Colouring in | hills/cli/Blot, shared/Sketch / paper Hollow | only in Blot's Hollow, after he was awake | door of the Hollow | run a loop, size of the loop = which animal | the animal comes along; picture keeps its colour | six pictures | hills/sketch, blot | HALF: one Hollow, drawn by running, body size is no brush |
| 38 | Moon bounce | jelly/shared/Bounce, cli/Bouncer | always in the lagoon | she falls on jelly | tap in time; size = height | nothing | the same | jelly, client_jelly | HALF: the bounce is there, without craters, count kept or pay |
| 39 | River works | nothing | - | - | - | - | - | - | PAPER |
| 40 | Dusk giant | dusk/srv, Wishes / pudding king on the horizon | every third sunset (72 min); after release from day 7 | everybody is told, he is seen from afar | three of four wishes, each another size; then dance | 150-500 / six presents | same giant, other wishes | dusk/server, visit, cheat | HALF: one giant of fifteen; one stands beside him, not on his back |
| 41 | Footprint trail | tasks Trail / prints | cap 7, day 4; all lands | cap; prints | follow, fit the print; yes | 150 / flag | other way | trail; phone_trail (phone) | PLAYS |
| 42 | Night watch | dreams/srv Enter, Call | friends in one dream; after release day 35, own day 15 (guest: at once) | beds at the ranch | run the rooms, call a sleeper's power | stars, week lamps | another seed | dreams/server, client, room | HALF: friends only inside; nobody outside changes the sleepers |
| 43 | Hill raft | nothing | - | - | - | - | - | - | PAPER |
| 44 | Village under the doorstep | home/shared/Rules `village` / cli/World/Place `_tenants` | home from the first evening | not at all: a plank on four legs says nothing | put kitten-size things within 15 studs; size yes | four houses = one more visitor a visit time | - | none found | HALF: tiny tenants move in by themselves, but none has a wish, none builds on, and nobody tells her |
| 45 | The hill's breakfast | nothing | - | - | - | - | - | - | PAPER |
| 46 | Suction train | nothing (Suction Night at home is a defence) | - | - | - | - | - | - | PAPER |
| 47 | Cup evening | folk/srv/Cups / lanterns on the square | small cup: release day 28, own day 8, three winners | lanterns; cap | fights under the rule of the week; yes | sash, stars | rule of the week | folk/cups, client | PLAYS |
| 48 | Lost Halls | nothing (WorldHalls is switched off) | - | - | - | - | - | - | PAPER |
| 49 | The long walk | nothing (hills Round is a lift for all, walk is her own ranch) | - | - | - | - | - | - | PAPER |
| 50 | All for one | nothing (cord of a land pulled by many is the nearest) | - | - | - | - | - | - | PAPER |
| 51 | Three lights, nine lands | nothing; six lands are folded | - | - | - | - | - | - | PAPER |
| 52 | Raising the house | home/srv Place, Copy, Row, Step, Invite | first evening | her ranch | build, sizes of rooms; yes | ten steps / everything | endless | home/* | HALF: building together works, no piece that wants the lights of several |
| 53 | Night shift | work/cli/Evening, srv Day | step 1-2 of the home | lantern beside the gate | slide each worker to a size; yes, it decides the morning | goods of the morning | other choice | work/client, day | PLAYS |
| 54 | One light left burning | home Light, Found / cli/World/Left | after the first Hill, at a friend's gate | gate of a friend | one touch | treat for both, their home one light more till morning | another friend | home/together | PLAYS |
| 55 | The traveller | nothing (Postcards is switched off) | - | - | - | - | - | - | PAPER |
| 56 | Slow seed | home Config.SEED / cli/World/Grown | when a guest brings a seed | present; it hums | give it a light: 48, 16 or 6 hours | a flower of a house | another one | home/guests | PLAYS |
| 57 | First times | friends memories, story, tasks/shared/Tug | first evening | a friend tugs, the light flies there | whatever the thing asks | memory in the album | until all 36 are there | tug, friends (server and client) | PLAYS |
| 58 | Big sister | nothing | - | - | - | - | - | - | PAPER |
| 59 | The great patch | nothing | - | - | - | - | - | - | PAPER |
| 60 | Moving day | walk/srv Go / the giant under the ranch gets up | 8 lights at home and a Hill that woke | he gets up by himself the first time; cushion | choose the land, hum | patch of the land he slept in | other land | walk/client, server | PLAYS |

## Thirty ways

Each way that gave a friend rests for two hours of play (`wild` REST). What stays is always the friend, or its egg when she knows the family.

| # | Name (code id) | Where | From | Found by | Hands; does size matter | Spec | Verdict |
|---|---|---|---|---|---|---|---|
| 1 | Give its Big back (giveBack) | ring, then hold/srv Offer / touch game | first evening | every wild one | fight by sizes, then hold it as it likes | hold/client, touch; story/phone_first (phone) | PLAYS |
| 2 | The Hill's cub (cub) | hills/srv `cub` | first gong, every 20 min | gong, everybody is asked | itches by size, storm, gallop, hide, pull | hills/client_g_* | PLAYS |
| 3 | The visitor (visitor) | home/srv Greet, Feed, shared/Guests | first evening; one every six hours, stays after the third liking | at her gate | thank, feed; what stands there draws him | home/guests | PLAYS |
| 4 | The nest (nest) | nests/srv | two friends with three memories in common, 4 lights | at home | put them together, warm the egg; stuff of the land decides | nests/server, client | PLAYS |
| 5 | The hopping egg (lostEgg) | nests/srv `wander`; tasks holes since D165 | 7 friends or 4 h | paw prints behind her; last door of a hole | sit on it four times | nests/client; tasks/egg | PLAYS |
| 6 | The stowaway (stowaway) | stowaway/srv | 8 lights, all three lands without a bath | itch, pin | bathe, shrink one size at the right moment, three times | stowaway (seen green) | PLAYS |
| 7 | Hiccups (hiccups) | jelly/srv/Hiccups, every land | 15 min of play | it hics | creep up behind, grow between two hics | jelly/hiccups | PLAYS |
| 8 | The missing note (missingNote) | chords/shared/Note | 19 friends or 8 h; cap 54 | pin, an empty cushion hums | three sit down in three sizes: a chord calls a family; then fetch it | chords/note, client_note | PLAYS |
| 9 | The shadow (shadow) | odd/srv/Shadow | 37 friends or 14 h; cap 47; late afternoon | a shadow with nobody | stand at its feet as large as it is, three times, three sizes | odd/phone_shadow (phone) | PLAYS |
| 10 | The braggart (braggart) | chords | 16 friends or 7 h; cap 51 | kitten with a sash, pin | read the ring and lose on purpose three times | chords/braggart | PLAYS |
| 11 | Carried off (carriedOff) | plush/srv/Mother | 20 families, 7 to 9 o'clock (2 of every 24 min), one corner of Plush | cap 33 (day 17); she looks under hats | sit still as a kitten, then five wishes by size | plush/mother (rules and server only) | PLAYS |
| 12 | The plank (plank) | tasks Scales with a guest on it | 6 friends or 2 h | at the scales | level it | tasks/ways | SAME as activity 7 |
| 13 | The house that breathes (breathingHouse) | tasks/srv/House | 4 friends or 1.5 h, one street of Toon | one cottage holds its breath | take its Big, then sit as large as it | tasks/ways | PLAYS |
| 14 | One lamp too many (extraLamp) | odd/srv | 43 friends or 16 h, 20 pieces at home | one lamp too many | grow to a house in the yard: all hops, one holds on; tap it | odd/phone_lamp (phone) | PLAYS |
| 15 | The hat thief (hatThief) | tasks Hat | 20 friends or 8 h (the game itself at once) | his den | creep up as a kitten, stand still when he looks, grow beside him | tasks/hat, phone_ways (phone) | PLAYS |
| 16 | One player too many (extraPlayer) | odd/srv/Copy | 46 friends or 17 h; cap 48 | somebody in her clothes, a beat late | three sizes it has not done yet | odd/phone_copy (phone) | PLAYS |
| 17 | On your back (onYourBack) | odd/srv/Back | 58 friends or 21 h; cap 49 | others see it, she only at water or foil | see it in the mirror, change size, it falls off | odd/phone_back (phone) | PLAYS |
| 18 | The bowl (puddle) | wild/srv/Bowl | 40 min of play | bowl at her gate | lay 1 or 3 lights in, be away two hours | wild/server | PLAYS |
| 19 | The dreamer (dreamer) | dreams/srv | own day 15, release day 35; a guest at once | in a dream | make the wish of the third sleeper come true | dreams/server | PLAYS |
| 20 | The exchange (exchange) | chords | 61 friends or 22 h; cap 56 | pin, one with a suitcase at a fire | set one of hers down as large as the sign says, then do three new things with the guest | chords/exchange | PLAYS |
| 21 | The twin egg (twinEgg) | chords | 16 friends or 7 h; cap 53 | pin | carry it left and right in one size through three gates; alone, a village child helps | chords/twin | PLAYS |
| 22 | The lost baby (lostBaby) | wild/srv/LostBaby | 8 lights or 10 h | it cries | be the hill it follows, bring it home | wild/server | PLAYS |
| 23 | The herd you led (herd) | tasks Herd | 13 friends or 5 h, Toon only | after the crossing one stays | none of its own | tasks/ways, herd | SAME as activity 22 |
| 24 | Out of the Baron's bag (freed) | folk/srv Sack | first rival | Muchling on the road | three fights, then three knots by size | folk/client, server | PLAYS |
| 25 | The cork (cork) | tasks Cork | 14 friends or 5 h | a giant that is stuck | pull while he breathes out, let go while he breathes in | tasks/cork, phone_ways (phone) | PLAYS |
| 26 | The one with the short cuts (race) | tasks/shared/Kinds/Rival | 9 friends or 3 h | at the race | be quicker than his time | tasks/ways | SAME as activity 21 |
| 27 | The footprint (footprint) | tasks Pond | 17 friends or 7 h; kind asleep until cap 29, day 15 | cap | stamp a print, wait, sit still as a kitten; who comes has the size of the print | tasks/ways (server) | PLAYS |
| 28 | The photo (photo) | odd, on hud Photo | 55 friends or 20 h, or third picture of a land; cap 58 | somebody on her picture who was not there | take the same picture again, same bodies, same places | odd/phone_photo (phone) | PLAYS |
| 29 | The yawn (yawn) | chords | 52 friends or 19 h; cap 50; night | yawns, pin | be the link between sleepers, large where the gap is wide | chords/yawn | PLAYS |
| 30 | The eared cloud (earedCloud) | chords, clouds | 8 lights; cap 52 | cloud with ears; pin | push it as a hill, wring it out | chords/eared, client_cloud | PLAYS |

## Counts

| | PLAYS | HALF | PAPER | UNREACHABLE | SAME |
|---|---|---|---|---|---|
| Activities (60) | 21 | 13 | 26 | 0 | 0 |
| Ways (30) | 27 | 0 | 0 | 0 | 3 |

Nothing is locked for good. But eight ways (9, 14, 16, 17, 19, 20, 28, 29) open only after 14 to 22 hours of play, 37 to 61 friends or their cap (47th to 58th); a player who comes a few evenings will not see them. Nothing tells her what the plank of 44 is for.
Built, but in neither list: Hollows, champions and camp fires, clouds, seesaws, cords, beanstalk, hat cannon, balloon, washing machine, lining, piano, goldfish lift, Suction Night, chains.

## One page: does it run out?

**Standing in the middle of the land** (places of the task list that are awake; 350 studs = six seconds as a horse; at 45 min a day)

| Land | Day 1: 350 / 500 studs | Day 7 | Day 30 | Beside them within 350 studs |
|---|---|---|---|---|
| Toon | 3 / 8 kinds | 6 / 11 | 9 / 19 | the dog, the four stones in the lake, Conductor Baa |
| Plush | 2 / 4 | 4 / 6 | 6 / 11 | zip and lining, mobile, ducks |
| Jelly | **0** / 5 | **0** / 8 | **0** / 11 | bounce, goldfish lift, Under the Bell, Aunt Pancake |

Everywhere, on top: wild ones to fight, boo, hitchhikers from day 1; stray eggs, sacks, hiccups in the first week; clouds and the lost baby from eight lights; a Hill every 20 min, a wonder on every full hour, the king every 72 min.

**Ten rows that carry the most minutes** (my estimate from their lengths and how often they return, not measured): way 1 fights; 52 building; way 2 Hill and Hollow; way 24 with champions and fires; 53 the ranch in the morning and evening; 2 mouse holes; 21 race; 41 trail; 40 king; 42 dreams from day 35.

**The same action under several names**
- *Pull:* cork (way 25), turnip, zip, rope, tug of the sheep, cords of Plush.
- *Creep up small, grow at the right moment:* boo, hiccups, hat thief.
- *Stand on a mark in the right size:* bridge, plug, scales, copy, trail, dents, mould, look-out.
- *Same thing twice:* ways 12, 23, 26 are activities 7, 22, 21 with a friend at the end.

**The five weakest places**
1. **The middle of Jelly is empty.** No place of the list within 350 studs, ever. *Proposal:* three rows in PLACES.jelly round Aunt Pancake, of kinds that Jelly lacks and whose code exists: lamps, rope and bridge (their pieces in the look of jelly are to be checked first).
2. **The news stops.** Five kinds sleep until day 14 to 18, the last cap but the dream's flies on day 29 at 45 min a day; at 90 min the everyday ones are through on day 15. After that `Firsts.next` gives nothing. *Proposal:* let the cap then hang over a place whose third flag she lacks (`Flags`), so every sunrise still shows something.
3. **Nothing is played against or with another player.** Rows 23 to 31 are paper or half; what two can do is ring, cup, seesaw, the pair tasks and dreams. *Proposal:* in sumo let two players on the pan push each other by the table that is already there (`Sumo.meets`); in Seek let a friend be one of the five who hide.
4. **One place for ever, one land only.** Bridge, bedtime, herd, boats, pudding, turnip, plug exist only in Toon; bell, night, zip only in Plush; parcel, bubble, mould only in Jelly; and each lies on the same spot every day. *Proposal:* two or three spots a place, chosen by the seed of the day in `Rules.places`; and herd and bedtime also for Plush and Jelly.
5. **The largest evening is always the same guest.** One king with four wishes every 72 min: after a week everybody has seen him. *Proposal:* further rows in `dusk/Config.Giants` with the figures of the nine Hills, each with its own order of wishes and its own presents.
