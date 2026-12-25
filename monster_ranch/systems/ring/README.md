# Ring: a beat, a body, a clash

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section ring. Rules: `design/wild/RING.md`. Messages: `src/shared/Contract.luau`. State and
API: the headers of `src/server/init.luau` and `src/client/init.luau`.

## What the player sees
She bows, the grass between them is the ring, and the ladder of four bodies is hers. On the beat the wild one pops into a new body. She taps another
one, and her monster is it in the same frame. On the next beat they run at each other. A hill flattens a house, a house sits down on a horse, a horse
carries a kitten off by the scruff, and a kitten tickles whatever is large. A star for whoever was hit. Two stars and the wild one falls out of its
golden skin, one body smaller, and its lights fly to her. When it has nothing smaller left it sits down, and `hold` begins.

No health bar, no level, no word on the screen.

## Where things are
| File | What |
|---|---|
| `shared/Rules` | one beat, pure: answers in, stars out. Server, bots and the clash on the screen use the same |
| `shared/Tricks` | twelve powers and nine stuffs, one row each; a new one is a new row |
| `shared/Brains` | how somebody chooses: habits of wild ones, rivals, champions, and `herself` (`Ring:Habit`) |
| `shared/Answers` | what a champion plays, from the solver. Made by `tests/solver_rows.py` |
| `shared/Places` | where everybody stands and where the lens is |
| `shared/Side` | from which of sixteen sides one looks: flat and dry first, then not into the sun, then with something of the land behind the two |
| `shared/Mirror` | a fight between two people, seen from the other side |
| `server/Bout` | one fight on the clock: who may answer, when it closes, who is hidden |
| `client/Show` | one fight as one sees it; the row of the state and the event `Beat` are all it knows |
| `client/Clashes` | sixteen meetings as functions of time. Ten everybody knows, six only a power makes possible |
| `client/Seconds` | the other end of each of those ten; one sees the first one first, then they take turns |
| `shared/Room` | what grows in the picture hops aside and home again; a room of its own for `hold` |
| `client/Magic` | the stage and the clock of powers and stuffs: light of the world, stillness, both bodies act. `Spells` the twelve powers and `Traits` the nine stuffs, a row each; `Signs` puts up the drawings of `shared/Kit/Signs`. The wonders of two friends are drawn by the hand of system `powers` |
| `client/Podium` | who has won: up on the drum, and the bird of the ring holds its arrow that way |
| `client/Verdict` | the woven label at the end, what follows from it, and `Again` |
| `client/Mark` | who is who: a ribbon in the hero's colour for hers, the leaf of `wild` for the wild one |
| `client/Doors` | who can be asked, joined, answered; `Doors:Again` |
| `client/Field` | the ring in the grass: sheaves tip over in three circles, flowers at the edge, four small guests that duck and cheer (`shared/Kit/Field`) |
| `client/Clods` | what flies in a crash: clods, petals, drops, buttons of this land, eight at most; Stage asks through `Fx.Throw` |
| `client/Pour` | mine has sat down: a slide up on a friend's monster is a light for her |

Pictures: `python tools/shot.py ring/<scene> --size 568x320` with `first` (the bridge), `house` (a whole fight), `three` (three against three), `clashes` (every second ending; `tools/Pairs` holds any two sizes at any moment), `spells_a`, `spells_b`, `stuffs`. In six seconds and without the queue: `python systems/ring/tools/sketch.py all [mine] [its] [--small]` (powers and stuffs, stand-in bodies), `python systems/ring/tools/board.py` (all drawings).
`tools/` holds what the scenes share.
A scene has no server that bakes the kit: this client makes the drawings itself, 3 ms a frame, and a power that comes too early shows its light and
rims but **no drawing**. `tests/Drawings(kit, names, step)` puts them before the meadow in the kit's queue and waits (62 frames); a scene of your own must do the same. In the game they are baked when the server
starts and fetched when a fight begins (24 Dec 2026, found because the first film had no bolt).

## Decided here
- **The last tap counts**, until 0.2 s before the clash. Whoever says nothing stays as she is and loses ties.
- **A tie has a moment of its own.** Both stand nose to nose, a ring closes round them and touches (four notes up, a thud): whoever taps nearest to that
  pushes the other one over. The first two of a life are slow (1.2 s, then 0.6) and cost whoever does not tap nothing: both bounce off, `even`. From the
  third on, not tapping loses it. So an answer needs no rhythm any more, only a tie does. The ring is white, because gold means Big and nothing else.
  Three beats without any tap still end in laughter: ties nobody taps in give no star.
- **The first fight** (brain `first`, the bridge) is four beats exactly: it has one star when it begins, its ink does not run on, in beat one only the
  kitten is lit, every beat waits for her without end (hiccup every 2.2 s, after 6 s the right silhouette breathes, after 12 s a finger of light), her
  last star never falls, and it wears no heart: one new thing at a time.
- **The heart** (NUMBERS.md 15.4): whoever won the beat in which it pops, in the body it loves, gets one. Friends each have a heart of their own.
- **The length of a beat follows the largest body the wild one can still have**, not the one it takes now: steady music, and no hint in it.
- **Cloud and float in the wild** show its next body at once; they do not stretch the beat.
- **Its last body always gets a beat of its own**, however many stars came at once: the last picture is a kitten.
- **Two ropes at once** (lasso) pull both. A rope brings in the one of the bench who has the most stars; nobody has to point.
- **My own hand counts until the clash.** Whatever the server last heard of this beat never undoes a newer tap on the screen.
- **In her very first fight** nobody waits on the bench: one thing at a time. From then on her friends may hop in against anybody, but against a
  wild one that is no hill the first of hers that rests ends it.
- **A champion** plays the solver's mix with one beat in five by chance; after a tie its "anything goes" row.
- **Somebody new** is waited for: a second in her first ten fights, from then on evenly less until the twenty-fifth (`Config.patience`).
- **An old hill feints** from the seventh land on, in every second beat at most: for 0.7 s it is something else, then what it will be, with the
  same time to answer as always. Never in the beat of its trick.
- **A beginning nobody can miss** (`Show:_begin`, `_question`): both hop in from their sides while the lens draws back, the grass lies down where they
  land, and whoever asks the first question steps up to the lens as near as its head fits. Somebody new is waited for in this first beat.
- **Nobody says anything** (`Bout.lull`, `row.hush`): one silent beat, and the fight waits. After 8 s it waves its paw and the right silhouette
  breathes, after 15 it yawns, after 30 it sits down, and only after 90 it trots off with a grin: a draw, nobody has lost, and a
  line says that it has waited (studio_night_1: at 40 s a fight was gone without a word). Two people: three silent beats, both laugh.
- **Helpers.** Only the owner's own three end a fight. The monster of a helper with three stars sits down and watches. Whoever gave no right answer
  has watched: no pay, no trust, nothing to hold.
- **No helper makes a fight harder** (NUMBERS.md 22): the wild one takes as many stars as it would alone.
- **Whoever has sat down lends light** (`client/Pour`, `Ring.Lend`): a slide up on a friend's monster is a light out of her hand into the friend's, a
  loan like every other. The friend may be the larger body in the same beat, and it glows on her ladder. It counts as help for nobody's pay.
- **A friend at the bridge** stands beside hers as a kitten without trick or stuff. The first fight stays the same four beats: only the owner's hits
  count, the beat waits for her alone, a friend's tie just bounces. The pay is the same; the one she has won goes only with her.
- **Two people** count for each other once a real day, and only when the loser tapped in at least half of the beats (`first`).
- **Nobody stands before the two.** Plants hop aside on their own feet when it begins, stay away for the whole fight, and hop home. What is too
  large sinks. Both faces are in the picture in every clash (`tests/picture.spec.luau`: at least 78 % of the time, except for the catapult).
- **Who may walk in** (NUMBERS.md 21.15): Roblox friends of whoever began it. Everybody else once she holds up the paw, or once it has lasted a
  minute. Into the first fight only friends of Roblox, into no other fight of the story. If the owner leaves, it is the fight of whoever still stands there.
- **The bow waits for the bodies.** While one of the two has not come to her phone the first beat is put off (`Ring.Stay`), four seconds at most and
  once a fight; with the last "it is here" the bow begins there and then. Whoever has both already notices nothing.
- **They look at each other as actors do**: the eyes go to the other one, the face stays within 50 degrees of the lens (`Places.gaze`). Whoever really
  looked across the rows would show us the back of its head.
- **The body of glass** stands to the right of whoever has left it, a step behind (`Places.glass`): between the two for mine, before the ladder for
  the other one's. It jumps and breaks when it hits, and is gone with a twinkle when it does not.
- **Every fight ends with one picture of who has won**, about 2.5 s: the winner rises on a drum, the bird of the ring points its arrow at it, a woven
  label says it and what follows from it. Lost against a wild one: one press on `Again`. A tie: the arrow spins between both. Left, trotted off, hugged:
  words only, no drum. A lost fight never takes the ride away.
- **The finger points twice for seven seconds at a silhouette, then never again at that one**, and only at a size she can take at this moment.
- **Hers wears a ribbon, the wild one a leaf.** In a duel each has a ribbon in their own hero's colour, a rival's in the colour of their flag, never golden.
- **Whoever was hit is the clearest thing** for the half second after it: before the winner, face to the lens, never covered by more than a quarter
  (`tests/picture.spec.luau`). Dust stays behind the two.
- **Nothing large and flat before this lens.** It stands a stud over the ground, and where that falls a wave as wide as a house hangs before it like a
  ceiling (seen in Studio). So waves and dust stay small for their distance, and nothing cracks (`Stand:_burst`).
- **Never `CFrame.Angles` with the clock of the server**: a CFrame counts in single precision, and every piece of a ring points the same way. Take the
  rest of a full turn first.
- **Things of the kit are moved into place, never scaled**: one that is not baked yet is an empty model and is filled in its full size later.
- **What lies under them** is a soft pool of light, gold for hers and blue for the other one: no hard discs.
- **A weather is a law** (`shared/Laws.luau`, 21.2). It is what it was at the bow, to the end. Behind (golden) is what everybody sees: fewer who can
  still play, then more stars round the head; a wild one never is, its lights have flown off. A tie under candy asks for no tap. Ice holds the body,
  not the monster: another one may hop in. The glass of a prism hits only what it beats, never the same body. A weather that comes in the middle changes nothing.
- **A turned rule of a cup is a law too** (CALENDAR.md 3), and `design/wild/solver/laws.py` has to say that whoever plays as always is beaten by
  whoever has understood it. *Small beats big* (1): the whole circle runs the other way round, so house and hill sit on the kitten; with three bodies
  that is the same game again, so everybody has the lights for a hill (knowing it wins 86 of 100 against playing as always, 56 without a rule).
  *No horses* (2): just leaving it out makes the kitten win everything, so the house catches the kitten, the kitten tickles the hill, the hill
  flattens the house, lights for a hill again (94 of 100). *Everybody is jelly* (5): not once but every time one is hit one may stay as one is (77 and 81).
  Champions play the solver's own table for the law. The monsters are jelly only in there.
  *One does it all* (6): whoever comes in first stays, five stars, and its power is ready after two beats, again and again: with one use nothing would
  be another game (whoever plays as always wins 35 to 44 of 100; one without a power 29 to 36 against one that has any). *The team of the other one* (8): each plays what the
  other has brought, so one brings what one would hate to play. Lent ones have names of their own (`lent1`), no memory and no light is written to them.
  *Whoever was hit stays what it is* (4, the ice of a frost week, a hill for all: 77 and 86 of 100). *Powers only as duets* (3): a power goes off with that
  of the next one of the team that has one left, also one that sits already; both are used up, nobody alone has any. Two different ones are
  now better than twice the best: bloom and updraft win 92 of 100 against a champion, updraft twice 86 (without the rule 80 and 81, without powers 59). *Big gets used up* (11): eight lights
  for each monster, every beat costs what its body costs, and they do not come back (68 and 96). *What you were last fights beside you* (12, the glass of a
  prism week with five stars: 61 and 87). 4, 11 and 12 are not the lines of the calendar: a beat in which one only braces, dodges or pushes leaves
  whoever plays as always at 50 (77 for whoever knows it) and wants three clashes of its own, two rings under one thumb had the same
  best answer as one, and two friends against two need four people at the same minute.
- **The ring is a round of grass** that bows outward and stays down until the end (`Land:Round`).
- **Asking for a play fight** is folk's: one question at a time, one tray for everything. The ring only knows who asked whom, for 25 s.
- **Hopping in by keys**: Z and C, LB and RB, the letters stand on the felt.
- **The power wears the small heart** in the beats in which it, and only it, wins the body it loves now (`Rules.pops`, a beat played on a copy from what
  everybody sees; a tie is no promise). If she can do it without the power the heart on the ladder is enough.
- **A duet** (two friends' powers in the same beat) is one of the twelve wonders of `powers`, and no star more.

## What a power is worth (24 Dec 2026, `tests/powers.spec.luau`, 1,200 fights each, the same fights with and without it)
Points of a hundred fights that are won more. She reads what a power does and uses it when it is good; the other one has none.

| | hole | bloom | bolt | bubble | cloud | comet | copy | echo | float | lasso | slam | updraft | without |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Champion, three against three | 12 | 18 | 14 | 14 | 18 | 12 | 14 | 17 | 13 | 8 | 19 | 24 | 58 % |
| Champion, one against one | 7 | 8 | **4** | 8 | 12 | 5 | 8 | **1** | 6 | 5 | 13 | 11 | 56 % |
| Old hill, sees 45 % in time | **3** | 7 | **2** | **4** | 6 | **4** | **1** | **4** | 5 | **2** | **1** | 5 | 89 % |
| House, sees 45 % in time | **2** | 11 | **3** | 5 | 8 | **1** | **3** | **3** | 5 | **2** | **3** | 5 | 64 % |
| Old hill, sees 60 % in time | 0 | 2 | 1 | 1 | 2 | 1 | 0 | 1 | 1 | 1 | 0 | 1 | 98 % |

Against champions all twelve count (bolt and echo come late in a fight of one: it takes six beats). In the wild the other one shows its body first, so what
narrows its choice says little; and whoever looks wins there anyway.

## Cheats, each with a spec
A late, early or forged answer; a body one has no Big for; an answer for somebody else's fight; reading a hidden choice out of the state; asking after
one has seen (whoever has looked is locked); joining from afar, or as a stranger nobody has called; popping somebody else's wild one; leaving to keep the lights; the same win paid twice.
