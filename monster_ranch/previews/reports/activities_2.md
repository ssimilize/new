# The sixty activities counted again (working tree at 22:10 local, 24 Dec by the PC clock; read, not played)
**Sixty: PLAYS 23 / HALF 24 / PAPER 13. Before (20:42): 21 / 13 / 26.** Thirty ways: 30 of 30 play by their code, 16 surely in the first seven days.
New PLAYS: Hot Big (25) and All for one (50). Eleven more left paper but are HALF: most are written and have never run, or are switched off (train, kites).
Care before you count on it: the last boot spec that ended was red (`core/tests/WildBoot`, 22:00, a step of `story/src/client`; the file was rewritten at 22:02, not rerun).
Rules as in `activities.md`, and: **new code that has never run, or whose only end-to-end run is red, is HALF.** Old rows keep their verdict; red runs stand under proof.

Proof words: "green x" / "red x" = newest log of spec x in `build/line` (or the direct output in `build/`); "no run" = the spec is there, no log; "builder" = only the builder's sentence.

## Sixty activities

| # | Name | Where | Now | Before | What is missing | Proof |
|---|---|---|---|---|---|---|
| 1 | Boo | tasks `boo` | PLAYS | PLAYS | - | red boo_phone (13:01); boo no run |
| 2 | Mouse hole | tasks Hole, Through | PLAYS | PLAYS | - | green hole; red client_hole (19:36, spec fixed since, not rerun) |
| 3 | Living bridge | tasks Bridge | PLAYS | PLAYS | - | no run client_bridge |
| 4 | Steam cork | tasks `plug` | HALF | HALF | one hole, one step; no second hole, no ledge | no run phone_calm |
| 5 | Snore organ | tasks Organ, 3 lands | HALF | PAPER | never run on a server or phone; its nightcap row is not in Firsts | builder: pure rules green; no run organ, client_organ |
| 6 | Look-out | tasks LookOut | PLAYS | PLAYS | - | green lookout |
| 7 | Honest scales | tasks Scales | PLAYS | PLAYS | - | green scales |
| 8 | Through the keyhole | tasks Keyhole | PLAYS | PLAYS | - | no run keyhole, client_keyhole |
| 9 | Downhill | plush Sledges | HALF | HALF | only in the weekly round or after the cord; no lights lost on the way, no slope of the day | green plush/slope; red plush/client (19:50) |
| 10 | Wrong-size picture | tasks Picture, 3 lands | HALF | PAPER | never run on a server or phone | builder: pure rules green; no run picture, client_picture |
| 11 | Copy the rock | tasks Copy | PLAYS | PLAYS | - | green copy |
| 12 | Sneeze | - | PAPER | PAPER | all | - |
| 13 | Lamp lighter | tasks Lamps (now also Jelly) | HALF | HALF | by touch; powers and sleeping babies play no part | no run phone_shut |
| 14 | Wet run | - | PAPER | PAPER | all | - |
| 15 | Five seconds ago | - | PAPER | PAPER | all | - |
| 16 | Muchling dash | tasks Dash | PLAYS | PLAYS | - | green dash |
| 17 | Bedtime | tasks Bedtime | PLAYS | PLAYS | - | green bedtime |
| 18 | Parcel throw | tasks Parcel | PLAYS | PLAYS | check: the spec cannot solve it since before 20:42 | red parcel 3/2 (19:36) |
| 19 | Pancake sumo | tasks Sumo | HALF | HALF | no player against player | green sumo |
| 20 | Thin ice | tasks Pudding | PLAYS | PLAYS | - | green pudding |
| 21 | Four-gate race | tasks Race | PLAYS | PLAYS | check: flags and phone run were red | red flags (19:36), phone_run (13:52), phone_lands |
| 22 | Herd crossing | tasks Herd | PLAYS | PLAYS | - | green herd |
| 23 | Any-size hide and seek | tasks Seek, plush Hunt | HALF | HALF | a player is never one of the hidden | green tasks/seek, plush/seek |
| 24 | Floor is soup | plays `soup` | HALF | PAPER | never run; not in `Config.GAMES` | no run soup, client_soup |
| 25 | Hot Big | plays `hot`, 3 lawns | PLAYS | PAPER | a run after the last changes | builder: ran on server and phone earlier; no run hot, client_hot |
| 26 | Kaiju matinee | - | PAPER | PAPER | all | - |
| 27 | Giant's bath | care Bath | HALF | PAPER | never run | no run bath, client_bath |
| 28 | The thorn | care Thorn | HALF | PAPER | never run | no run thorn, client_thorn |
| 29 | Wrong-size kitchen | village Wishes | HALF | HALF | the order in a picture; no dish, no kitchen | - |
| 30 | Relay of lights | plays `relay` | HALF | PAPER | written both sides at 22:06, never run; not in `GAMES` | no run relay, client_relay |
| 31 | Sock football | plays `sock` | HALF | PAPER | never run; taken out of `GAMES` until it has | builder: "never run"; no run sock, client_sock |
| 32 | Night light | tasks Night | PLAYS | PLAYS | check one red case (first light) | red night 3/1 (19:36) |
| 33 | Storm kites | kites | HALF | PAPER | `Opening` kites built=false, so it never opens; no kite after stepping on the reel; no nightcap row | builder: phone spec red; no run |
| 34 | Grass safari | wild Scenes | HALF | HALF | no shutter, no page | - |
| 35 | Octave band | Band switched off | PAPER | PAPER | all | - |
| 36 | Machine doctor | - | PAPER | PAPER | all (next in lane games) | - |
| 37 | Colouring in | hills Blot | HALF | HALF | one Hollow; body size is no brush | red hills/blot (20:56) |
| 38 | Moon bounce | jelly Bouncer | HALF | HALF | no craters, count or pay | green jelly |
| 39 | River works | - | PAPER | PAPER | all | - |
| 40 | Dusk giant | dusk | HALF | HALF | only the king is proven; kitten, angler, kraken written, never run; sheep closed; nobody rides him | green dusk/server; red visit 5/2 (20:56); no run of the new giants |
| 41 | Footprint trail | tasks Trail | PLAYS | PLAYS | - | green trail |
| 42 | Night watch | dreams Call | HALF | HALF | nobody outside changes the sleepers | green dreams/server |
| 43 | Hill raft | raft | HALF | PAPER | ride spec red; phone never run; client files uncommitted; no nightcap row | red ride 3/2 (21:31); no run phone |
| 44 | Village under the doorstep | home Tiny | HALF | HALF | the tiny one with a suitcase now wishes and they build on: never run; nothing says what the plank is for | no run tiny, tiny_client |
| 45 | The hill's breakfast | care Breakfast | HALF | PAPER | the phone run does not reach the end | red client_breakfast (21:34, code changed since) |
| 46 | Suction train | train | HALF | PAPER | `Opening` and `Firsts` built=false, so it never comes; client never run | builder: server and rules green; no run client |
| 47 | Cup evening | folk Cups | PLAYS | PLAYS | - | green cups, client |
| 48 | Lost Halls | - | PAPER | PAPER | all | - |
| 49 | The long walk | - | PAPER | PAPER | all | - |
| 50 | All for one | warm | PLAYS | PAPER | Jelly run again | green Toon case, red Jelly case of client_warm (21:30; cause mended 22:02) |
| 51 | Three lights, nine lands | - | PAPER | PAPER | all | - |
| 52 | Raising the house | home Place | HALF | HALF | no piece wants the lights of several | green home/together |
| 53 | Night shift | work Evening | PLAYS | PLAYS | check the finger and pad cases | green day; red work/client 12/5 (20:47) |
| 54 | One light left burning | home Left | PLAYS | PLAYS | - | green together |
| 55 | The traveller | - | PAPER | PAPER | all | - |
| 56 | Slow seed | home Grown | PLAYS | PLAYS | - | green guests |
| 57 | First times | friends, Tug | PLAYS | PLAYS | - | red friends 25/2 (20:48, not enough lights) |
| 58 | Big sister | - | PAPER | PAPER | all | - |
| 59 | The great patch | - | PAPER | PAPER | all | - |
| 60 | Moving day | walk | PLAYS | PLAYS | - | green walk, server; client red (21:26), builder: green after |

## The ten to finish next (by how often, how many together, how new for the hands)

| | Row | Why | Smallest next step |
|---|---|---|---|
| 1 | 31 Sock football | every 11 min, two teams, the only ball sized by sliding | run sock + client_sock; put `"sock"` into `plays/shared/Config.GAMES` |
| 2 | 24 Floor is soup | 2 to 12 on one tower: the one game where all need each other | run soup + client_soup; add `"soup"` |
| 3 | 40 Dusk giants | every 71 min, the whole server; three giants one run away | run client_kitten, _angler, _kraken; mend the 2 red cases of visit |
| 4 | 45 Breakfast | every game day, three lands, many hands; the turn of the pancake is new | find why `client_breakfast.spec:24` fails |
| 5 | 27 Giant's bath (and 28 with it) | same daily giant, rubbing and pouring are new | run bath, client_bath, then thorn |
| 6 | 46 Suction train | six wagons, the richest new content, 1 to 6 together | run train/client, then built=true in `Opening` and `Firsts` |
| 7 | 23 Hide and seek | players become the content, any time | let one player sit as one of the five in `tasks` Seek |
| 8 | 19 Pancake sumo | two players laugh within a minute, 90 s apart | judge a second player on the pan with `Sumo.meets` |
| 9 | 30 Relay | teams; the Big as a baton is a new gesture | run relay + client_relay; add `"relay"` |
| 10 | 43 Raft | always there, calm, a place to sit together | make `ride` green, run `phone`, commit the new files |

Close behind: 33 Kites (eight on a hill, needs its reel mended and built=true), 5 and 10 (one line run each).

## Thirty ways: 30 of 30 play by their code; 16 are sure to come in Toon, Plush and Jelly in a player's first seven days (45 min a day)

Seven more only for a fast collector (8, 10, 11, 15, 21, 27, 28: they open by friends or pictures); seven not in week one (9, 14, 16, 17, 19, 20, 29).
Gates from the `Config` of each system; a nightcap over a way opens it at once, and no late cap was counted. Ways 12, 23, 26 use the hands of activities 7, 22, 21.

| # | Name (id) | Where | Now | Week 1 | What is missing | Proof |
|---|---|---|---|---|---|---|
| 1 | Give its Big back (giveBack) | hold | PLAYS | yes | - | green hold/client, touch; hold/server per `status/ring.md` |
| 2 | The Hill's cub (cub) | hills | PLAYS | yes | **prove again after the new gong clock** | green client_g_* 8 of 9 (14:44); **red hills/server 14 of 16 (21:02)** |
| 3 | The visitor (visitor) | home Guests | PLAYS | yes | - | green home/guests |
| 4 | The nest (nest) | nests | PLAYS | yes | - | green nests/server, client |
| 5 | The hopping egg (lostEgg) | nests | PLAYS | yes | - | green nests/client |
| 6 | The stowaway (stowaway) | stowaway | PLAYS | yes | - | green stowaway |
| 7 | Hiccups (hiccups) | jelly Hiccups | PLAYS | yes | - | green jelly/hiccups |
| 8 | The missing note (missingNote) | chords | PLAYS | fast only | - | green note, client_note |
| 9 | The shadow (shadow) | odd | PLAYS | no | - | green shadow, phone_shadow |
| 10 | The braggart (braggart) | chords | PLAYS | fast only | - | green braggart per `status/ring.md`; line log red 3/1 (21:05) |
| 11 | Carried off (carriedOff) | plush Mother | PLAYS | fast only | - | green mother (server only, no phone spec) |
| 12 | The plank (plank) | tasks Ways, Scales | PLAYS | yes | - | green ways, scales |
| 13 | The house that breathes (breathingHouse) | tasks House | PLAYS | yes | - | green ways |
| 14 | One lamp too many (extraLamp) | odd | PLAYS | no | - | green lamp, phone_lamp |
| 15 | The hat thief (hatThief) | tasks Hat | PLAYS | fast only | - | green hat; no result for phone_ways |
| 16 | One player too many (extraPlayer) | odd Copy | PLAYS | no | - | green copy, phone_copy |
| 17 | On your back (onYourBack) | odd Back | PLAYS | no | an effect error on the phone (`core/client/UI/Make.luau:72`) | green back; red phone_back 0/2 (21:24) |
| 18 | The bowl (puddle) | wild Bowl | PLAYS | yes | - | wild/server 23/3 (19:24), the three red are other families |
| 19 | The dreamer (dreamer) | dreams | PLAYS | no | - | green dreams/server |
| 20 | The exchange (exchange) | chords | PLAYS | no | phone run to the end | green exchange; red client_guest (21:05) |
| 21 | The twin egg (twinEgg) | chords | PLAYS | fast only | - | green twin |
| 22 | The lost baby (lostBaby) | wild LostBaby | PLAYS | yes | - | as 18 |
| 23 | The herd you led (herd) | tasks Herd | PLAYS | yes | - | green herd, ways |
| 24 | Out of the Baron's bag (freed) | folk Sack | PLAYS | yes | - | green folk/server, client |
| 25 | The cork (cork) | tasks Cork | PLAYS | yes | - | green cork |
| 26 | The one with the short cuts (race) | tasks Rival | PLAYS | yes | - | green ways |
| 27 | The footprint (footprint) | tasks Pond | PLAYS | fast only | - | green ways |
| 28 | The photo (photo) | odd | PLAYS | fast only | - | green photo, phone_photo |
| 29 | The yawn (yawn) | chords | PLAYS | no | - | green yawn |
| 30 | The eared cloud (earedCloud) | chords | PLAYS | yes (8 lights) | phone run to the end | green eared; red client_cloud (21:05) |

## Worth knowing

- **The raft is in the game although unfinished:** `Opening` says raft built=false, but its server never asks. Train and kites do ask, so they never appear.
- Only Hot Big stands in the rotation of the lawns (on purpose, commit 1c92133c).
- Builders committed all the while (last seen 22:09); a row can be older than the tree by the time this is read.
