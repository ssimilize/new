# The ring: exact rules, twelve powers, nine stuffs, measured (24 Dec 2026)

Goes with `DESIGN.md` section 4 and `NUMBERS.md` sections 3 and 11; where they differ, this file is newer. Everything marked % comes from `solver/`. "Star" = a hit one has taken. "Last body" = the body one had in the beat before.

## 1. The rules, in the order of a beat

**The clash.** Hill beats house and horse, house beats horse, horse beats kitten, kitten beats house and hill. Same size: the tap that was closer to the beat wins. The loser gets one star.

**Setting up**
1. Bodies by Big: 0 kitten, 1 horse, 3 house, 8 hill, and nothing else (`NUMBERS.md` 21.9: no monster is too young for a body in the ring). Small Cup: everybody has 3 (three bodies). Great Cup: everybody has 8 (all four). The Big of the ring is not spent, it only opens bodies.
2. Rivals, champions, friends: three monsters a side, one of each in the ring. **A wild kitten, horse or house is alone: your friends may hop in, but only your own first one ends it when it is out; a helper's sits down and watches.** Who gave at least one right answer has helped (`NUMBERS.md` 17.8). (With three times three stars nobody would ever lose, see 7.) An old hill takes on all three until the last one sits.
3. Yours rests at 3 stars until the fight is over. No side has levels, damage or luck.

**One beat**
1. *Choose.* Tap a silhouette. The last tap before the clash counts, for *what* and for *when*. Grey are: bodies you have no Big for, and **the body you have now. You must change.**
2. **After a tie nobody has to change:** same size bounces both apart, all silhouettes are lit again for one beat. (New. Without it the Small Cup is solved after the first tie, see 7.)
3. *Or hop.* Tap a friend's picture instead: the friend hops in **as a kitten**, and that is your answer for this beat. So a kitten after a kitten is possible, if somebody else is the kitten. **Two hops a fight.** Stars and power charge stay with each monster.
4. *Power.* Tap the power button before the clash, together with a body; tap again to take it back. Ready when this monster has fought three beats in the ring (in the wild two, and there a hit made with it counts one star more: `NUMBERS.md` 19.7, 19.8) (three lights on its collar, they stay lit on the bench). Once a fight for each monster; the "twice with 36 memories" of `NUMBERS.md` 3 should go, it would be strength by hours played. **Who hops in, or comes in for one that is out, may use a ready power at once**: that is what makes teams.
5. *Open.* Both bodies pop on the beat. Order in the machine:
   a. foil wipes off powers that are aimed at it; b. who has *looked* (cloud, float, paint) turns the look into its answer; if both sides look in the same beat, nobody sees anything and the first tap counts; c. a star left over from a comet lands on a newcomer (never as its third); d. bloom takes its star off; e. the clash is judged, with slam, copy, float, then tie, clay, film; f. stars fall: bubble first, then jelly's or ink's rule, comet doubles; g. a hanging echo strikes; h. what holds for the next beat is set (bolt, updraft, black hole, lasso, plush, paint, tie). Effects of the beat before end here. What holds the other one holds its side, also after a hop, and ends when one goes out. An echo's star does not set off jelly, plush or paint.
6. *Out.* Three stars: it sits down laughing. In the next beat its side picks any friend in any body it can pay (a newcomer has no last body). The winner stays in with its stars and must still change.
7. If a limit leaves no body to change into, the monster stays as it is. Everybody can see that; it is a present.
8. No tap: the monster stays in its body, and loses every tie.
9. **The first fight** (the bridge) keeps every rule above; only its beginning and its patience are special. The big one starts as a house *with one star* (it has bumped its head) and changes house, kitten, horse, kitten: the first hit already pops it. Its beats do not close: they wait for the tap, the hiccup comes again every 2.2 seconds, after 6 seconds the right silhouette swells, after 12 a finger of light taps it once. She takes two stars at most, ties are hers, nobody is "gone" for not tapping.

**The end.** A side with nobody left has lost. Among all measured fights the longest had 24 beats, because every beat gives a star or uses something up. So a draw is needed only for people who are not there: **three beats without a tap from either side, or beat 30: both laugh, friendly draw, both keep what a draw gives.** The guess of "16 beats" would cut off two of five fights of three against three (16 beats in the middle, eight of ten between 13 and 19; 40 % last longer than 16). If both last monsters go out in the same beat (ink, echo): draw as well.

**Time table of a beat** (seconds after the last clash)

| | People, cups, champions | Wild, first land | Wild, third land | Wild, last land | Old hill |
|---|---|---|---|---|---|
| Stars fall, loser wobbles | 0 to 0.5 | 0 to 0.5 | 0 to 0.5 | 0 to 0.5 | 0 to 0.5 |
| Your silhouettes answer | from 0 | from 0 | from 0 | from 0 | from 0 |
| It shows its new body | on the beat | 0.5 | 0.7 | 1.0 | 1.0 / 1.3 / 1.6 by land |
| Length of the beat | 2.4 | its new body decides: hill 2.4, house 2.2, horse 2.0, kitten 1.8 | same | same | same |
| Answers close | 2.4; then cloud 0.8 more, float 0.6 more, only for who used it, the other one is already fixed | at the clash | same | same | same |

Server: closing time by its own clock with 150 ms grace; tap time comes from the device, is held to 0 to 0.5 s from the beat and is only used in a tie. Taps equal to the hundredth: the side with more stars wins it. In the first ten fights of a player the beat waits up to one second for the tap. Music follows the wild one's body: smaller is quicker.

## 2. The twelve powers

"Duel" = win chance of a monster with this power against the same one without, both perfect, Small Cup / Great Cup. "Child" = two simple players against each other who read the other's body in 70 % / 40 % of the beats and use the power as soon as it is ready. "Team" = points of win chance it adds to a team of three in which everybody else has a power too, Small / Great. Aimed = foil wipes it off.

| Power | The rule (one line, exact) | What one sees | When it is good | Duel % | Child % | Team |
|---|---|---|---|---|---|---|
| **Bolt** (aimed) | Next beat the other one must stay in the body it has now and cannot hop. | It stands there, stiff and sparkling, hair on end | After you lost or tied: then you hold the answer. After you won you often have to change away from it | 61 / 63 | 60 / 59 | 5.2 / 5.3 |
| **Updraft** (aimed) | For the next two beats the other one can only be kitten or horse. In the second of them everybody knows which one | It whirls up and lands small, twice | You can still be a house or horse | 58 / 62 | 56 / 55 | 4.5 / 5.5 |
| **Copy** | Your last body stays standing beside you for this beat. If it beats the other one, a lost clash becomes a tap and a tie becomes your hit | Two of yours in the ring, the old one see-through | Old and new body cover each other: kitten + hill, horse + house | 57 / 58 | 54 / 54 | 3.6 / 3.4 |
| **Comet** | If you hit in this beat, two stars fall. What is too much falls on the next one that hops in | A shadow on the ground, then the bang on the loser. If you lose it goes up in smoke | When you are nearly sure: it is stuck, small, or in the fog | 56 / 59 | 57 / 57 | 3.5 / 3.5 |
| **Bubble** | Nothing can hit you in this beat | A bubble, the hit boings off | At two stars; against comet and echo | 57 / 60 | 58 / 58 | 4.3 / 4.2 |
| **Float** | You answer last: you hang in the air until the other one has opened, then land one size up or one size down. Same size: you win | A feather, slow as if the music held its breath | As a horse or a house (two ways to land). As a hill or a kitten there is only one | 64 / 63 | 55 / 57 | 5.7 / 4.9 |
| **Black hole** (aimed) | Its loose lights are sucked away: next beat it cannot be bigger than it is now | Its circling lights vanish into the hole, big silhouettes go out | The smaller it is now. A kitten then has to stay a kitten | 61 / 61 | 56 / 55 | 4.1 / 3.9 |
| **Slam** (aimed) | In this beat your bigger body wins against everything smaller, kittens too | The ground jumps, the tickler flies up | As the biggest body you have, when a kitten is likely | 60 / 62 | 56 / 57 | 4.2 / 4.9 |
| **Lasso** (aimed) | If the other one is not bigger than you in this beat: next beat the friend of it that you point at stands there, as a kitten. Alone, it is itself the kitten. Also if the old one has just gone out | Rope, a pull, somebody else lands on its bottom | Pull out the one with two stars; send home the one whose power is ready. Too small, and the rope slips | 62 / 63 | 56 / 55 | 5.3 / 5.0 |
| **Slow cloud** (aimed) | Fog: before you answer you see whether a kitten is in it (nothing to see) or something bigger (a shadow). You get 0.8 s more for it | Fog, and a shadow or none | Any time, best with three bodies to choose from | 60 / 62 | 60 / 61 | 4.1 / 4.3 |
| **Bloom** | Answer as a kitten or horse, only they fit into the flower: one of your stars falls off | A flower closes over it, a star becomes a petal | With one or two stars. The other one knows you will be small | 58 / 59 | 59 / 60 | 6.0 / 5.7 |
| **Echo** (aimed) | Your body of this beat stays hanging in the ring as an echo, from the next beat on. The first one that comes in the same body or in one it beats gets a star from it (on top of the clash); then it is gone. Only what beats the echo gets past | A still-shaking outline of your body | Early. As a hill only a kitten gets past it, as a kitten only a horse: then you know what comes | 56 / 57 | 56 / 56 | 5.2 / 4.8 |

In the wild "shows itself first" already gives away the body. There cloud and float give *time*: cloud stretches this and the next beat to double length, float lets the clash wait until you have landed. All others work unchanged.

## 3. The nine stuffs

| Stuff | The rule | What one sees | Duel % (Small / Great) | With powers % | Child % | Team |
|---|---|---|---|---|---|---|
| **Ink** | When it goes out it fights on for one more beat and can still give a star | It runs over the edge and has not noticed yet | 53 / 54 | 56 / 57 | 54 / 54 | 3.1 / 3.5 |
| **Jelly** | After the first hit it takes, it may come back in the same body | Boing | 59 / 55 | 59 / 55 | 54 / 53 | 2.9 / 1.9 |
| **Clay** | A close call is clay's: if both taps in a tie are less than 0.05 s apart, clay wins (about every fifth tie) | Squeezes flat and pushes the other one off | 56 / 56 | 56 / 56 | 53 / 53 | 4.6 / 4.1 |
| **Plush** | After its first hit the other one is stuck to it for the next beat: no hop, and it can only get bigger (the biggest stays as it is) | A tuft sticks to it, it pulls and pulls | 56 / 55 | 57 / 57 | 53 / 52 | 5.7 / 5.2 |
| **Foil** | Powers aimed at it slide off. Always | Ping, and a flash | 50 / 50 | 57 / 59 | 50 / 50 | 2.1 / 2.3 |
| **Paint** | After its first hit you see for one beat whether the other one becomes a kitten or something bigger | Wet footprints, big ones or none | 58 / 57 | 58 / 57 | 62 / 62 | 3.6 / 3.7 |
| **Film** | At two stars: the first tie it loses is tapped once more | Rewinds with a whirr, both tap again | 56 / 55 | 55 / 55 | 53 / 53 | 3.4 / 2.8 |
| **Fluff** | Its hops do not count towards the two (it still lands as a kitten) | Suddenly it is there, nobody has seen it come | only in a team | only in a team | only in a team | 3.7 / 4.0 |
| **Moon** | The first time it hops out to the bench, one of its stars falls off | Floats home, the star stays up there | only in a team | only in a team | only in a team | 3.3 / 3.8 |

## 4. Teams

A power adds 3.4 to 6.0 points of win chance to its team, a stuff 1.9 to 5.7. So nothing is a mistake and nothing a must. The pairs below add *more* than their two members do alone (1.3 million games, error 0.3 points; one good member is worth about 4.5; the numbers are measured, the "why" is our reading of them).

| Pair | Extra | Why |
|---|---|---|
| **Fluff + moon** (two monsters) | +3.1 | Fluff's free hops leave the two counted ones for moon to go home and lose its star |
| **Echo on an ink body** | +2.0 | Hang the echo, go out, fight on: the last beat strikes twice |
| **Plush + fluff** (two) | +1.8 | Plush holds it, fluff comes in at no cost against a body that can only get bigger |
| **Jelly + moon** (two) | +1.7 | Both make early stars harmless; they share them out |
| **Updraft, float, bolt, echo on a moon body** | +1.3 to +1.6 | Use the power, go home, leave a star behind: moon likes powers that have done their work at once |
| **Bloom on a clay body** | +1.5 | Among small bodies there are many ties, and clay gets the close ones |
| **Slam on a moon or clay body** | +1.1 to +1.2 | Against slam the only defence is the same big body, a tie: clay again |
| **Bolt on a paint body** | +1.1 | Paint shows when to hold it, bolt holds it |
| **Paint + fluff** (two) | +1.1 | Fluff's hop keeps a kitten ready for what the footprints say |

**Counters** (extra points for the first one's team): **foil against updraft +1.8, slam +1.7, bolt +1.6, echo +1.5, black hole and lasso +1.2**; fluff against updraft +1.1 (a kitten is what it is anyway); ink against echo +0.9; lasso against slam +0.8 (the slammer is sent home) and against moon +0.8. In single combat (win chance in %, Great Cup): updraft beats bubble 60, bolt beats copy 60 and echo 61, float beats comet 55, bubble beats comet 56, comet beats bolt 54, lasso beats updraft 58. Nothing goes above 62.

**Power + power, honestly:** no pair of two *powers* came out above +0.8. The machine players look one beat ahead and do not plan a play over two, so this may be too low, or the plays may simply come up too seldom. By the rules these are certain (bubble and foil excepted), and a player can discover them:
1. *Hold and drop:* bolt on a house or hill, next beat the comet hops in with its power. A kitten tickles what cannot move: two stars.
2. *Nowhere to go:* hang up an echo as a horse, next beat updraft hops in. If the other one got past the echo as a house or hill, it must now be small, and the echo has it.
3. *Bring me that one:* lasso (thrown as a house or hill) pulls in the one with two stars, as a kitten. Next beat you are the horse. Out.

**Three teams to try first:** *Bouncers* (bloom in clay, bubble in jelly, bolt in moon), *Fishermen* (lasso in plush, comet in fluff, echo in ink), *Weather* (updraft in moon, slow cloud in fluff, slam in clay).

## 5. Wild ones and champions

**A wild one has bodies by its size:** a wild kitten one, horse two, house three, old hill four. Two stars and it pops one body smaller and its Big flies to you; as a shrunken kitten it sits down after one star, one that was a kitten from the start after two. Old hills: three a body, two as a kitten. A star too much counts for the next body.
**Its character is its stuff**, so a child who knows jelly knows all jelly ones. It must change like everybody; if the habit is impossible it takes any body.

| Stuff | Habit | What helps |
|---|---|---|
| Jelly | *Stairs:* one up, one up, one down, one down | always the next step |
| Foil | *Show-off:* its biggest body, then a kitten, then its biggest | horse after every big one |
| Plush | *Copycat:* takes the body you have just had | be what you can beat next |
| Ink | *Sulker:* after a hit as big as it can, otherwise one smaller | hit it, then kitten |
| Fluff | *Hider:* after a hit a kitten, otherwise one bigger | hit it, then horse |
| Clay | *Careful:* only one size up or down, never a jump | after a hill it is a house |
| Film | *Song:* the same three pictures again and again: biggest, kitten, middle | sing along |
| Paint | *Answerer:* takes what would have beaten your last body | think one step ahead |
| Moon | *Dreamer:* anything, but it yawns before it becomes a kitten | watch its mouth |

**The trick is told** (`NUMBERS.md` 20.9): after the first win *or* loss against a stuff its habit is known: a strip of silhouettes in a thought bubble at the start of each fight, small beside its stars afterwards, and a page of nine tricks in the book.
**Powers in the wild:** kittens never. Horses and houses from the third land on use their family's power once, always announced one beat before (they glow): that is how one learns what a power does, by getting it. **Old hills** use it once in every body, change their habit with every body, and in the last lands pop twice: the first one is a feint.
**Losing** costs nothing: it hops about, happy, and can be asked again at once.
**The heart on the ladder** (`NUMBERS.md` 15.4, changed after measuring): in the wild one of your own silhouettes wears a small heart, the way this family loves to be beaten. **Each time it pops smaller, its Big flies to you; if the hit that popped it came in the body with the heart, a heart flies along.** So a horse has one heart, a house two, an old hill three; a wild kitten has none, and the last hit on what is only a kitten gives none. *What counts for the family* (D165, `NUMBERS.md` 22.35): one heart for the whole meeting, however many flew: a loved pop or the Big given back, the second reason gives a favourite treat. A tie won by the tap counts, so does an echo in that shape. All its hearts: it jumps into your hands by itself. The heart stays where it is for the whole fight. Whoever cannot be that big yet sees it on his biggest body.
The puzzle: the first star can come from anywhere; for the second one stand in another body before, and know what comes. It pops in the shape it is *showing*: a house that stands there as a kitten can be popped by a horse.
**Which favourite for which stuff** (house; R = the reader gets it for nothing, P = only who plans). None is hopeless.

| Favourite | Jelly, clay, paint | Foil, plush, fluff, film | Ink, moon |
|---|---|---|---|
| Kitten (tickled) | P, the hardest | P, the hardest | P, the hardest |
| Horse (leapt over) | P | **R** | half |
| House (bumped) | **R** | P | half |
| Hill (sat on) | half (paint: P) | P | P |

If a family lives mostly in one stuff, give it a favourite that is not R there. For a wild *horse* the habit does not matter: horse is always R, the others are P. In the last land paint's house is only half, plush's horse too.

**Champions** (three a land, rules like people: hidden, opened on the beat, 2.4 s):
1. *The pupil:* one habit for the whole team, no hops, power as soon as it is ready. You learn to read somebody who does not show it.
2. *The master:* one of the pairs of section 4 and plays for it (one can see it coming), a habit for each monster, hops when it has two stars.
3. *The champion of the land:* plays the table `solver/answers.json` (the best mix for every pair of last bodies), uses powers when the table says that the next beat is worth most. Nobody can read it, one can only play well. To stay beatable it takes any body in one beat of five (a guess, to be tuned).

## 6. With friends and against several

- Everybody who walks up sends one monster and answers for himself. Each right answer is a star for the wild one, each wrong one a star for whoever gave it. Powers that hold the other one (bolt, updraft, black hole, lasso, plush, paint, cloud) help all.
- **A friend makes nothing harder** (`NUMBERS.md` 22.2; before that it was one star a body more for each, and with it a new player won an old hill of the third land alone in 21 % of the fights, with one friend in 60 %, with two in 83 %: without it more). A friend whose monster has gone to rest lends light: a slide up on the other one's monster, a loan like every other, and she may take the larger body at once.
- **The last star of a body is the owner's** (`NUMBERS.md` 21.15): what helpers do brings it down to one star short; the pop and the heart are hers.
- *Two powers on the same beat* are one of the twelve duets: both effects, one show, no extra star. It must look like more, not be more; otherwise cups are decided by who has a duet.
- *Two against two (people):* each fights the one opposite; who has nobody opposite any more helps the partner, and then two answers fall on one.
- *One against a pair of wild ones:* they hop in and out by themselves, one at a time, each with its own habit. Never two bodies to answer at once on a phone.

## 7. What was measured

**The base rule** (one against one, both perfect)

| | Ties | Beats with a real choice | Bodies: kitten, horse, house, hill | Tapping better (60:40) is worth |
|---|---|---|---|---|
| Must change always, Small Cup | 70 % | **52 %** | 33, 33, 33 | 63 % |
| **Must change, a tie frees, Small Cup** | 40 % | **100 %** | 33, 34, 33 | 56 % |
| Free choice, Small Cup | 34 % | 100 % | 33, 33, 33 | 56 % |
| Must change always, Great Cup | 41 % | 87 % | 33, 18, 12, 37 | 58 % |
| **Must change, a tie frees, Great Cup** | 31 % | **100 %** | 35, 22, 8, 35 | 56 % |
| Free choice, Great Cup | 33 % | 100 % | 33, 33, **0**, 33 | 56 % |

- *Why a tie must free:* with three bodies and the same last body, both have the same two left and one of them is simply better. Both take it, tie, and so on: from the first tie on the fight is only tapping.
- *Why must-change stays:* with free choice the hill does everything the house does, and better; nobody is ever a house again (1 % with powers in, teams). The last body is also what one can read: "it was a hill, so now it is not". With free choice jelly and fluff are worth nothing and the powers drift apart (1.4 to 6.8 points instead of 3.4 to 6.0).

**Teams** (random teams, players that learned from their own games): 15.6 beats, about 40 s (`NUMBERS.md` 2 says 75 to 100 s for a rival, 20 and 28 s for a wild horse and house; measured 7 and 11 s: either the shows between the beats are longer, or the pay must follow); 1.8 powers and 2.2 hops a side; ties 35 to 38 %; bodies in the Great Cup 44, 26, 6, 23 %, in the Small Cup 42, 34, 24 %. Draws 1.4 %. Two random teams: the better one wins 53 % on average; the most uneven of 40,000 pairings 64 %. So the player decides, not the team.
Unlimited hopping was tried: 28 % of all beats were hops, half of all bodies kittens. No hopping: moon and fluff worthless.

**Wild ones** (model players, all nine habits; win chance, beats)

| | New | Middling | Good |
|---|---|---|---|
| Kitten | 98 %, 3 | 100 % | 100 % |
| Horse, player with 1 Big (one body left to choose) | **57 %** | 99 % | 100 % |
| Horse / house, first land | 88 % / 78 %, 4 / 6 | 100 % | 100 % |
| Horse / house, third land | 80 % / 68 % | 99 % | 100 % |
| Horse / house, last land | 60 % / 43 % | 97 % / 95 % | 100 % |
| Old hill, first land (your biggest body: house) | 49 %, 19 (37 s) | 99 % | 100 %, 12 |
| Old hill, third land | 21 % | 85 %, 20 | 100 %, loses 2 of 9 stars |
| Old hill, last land (feints) | 12 % | 59 % | **87 %**, 20 (38 s), loses 5 of 9 stars |

So a new player wins four of five easy ones, and a good one has to work at the oldest. With 1 Big a horse is a coin toss: the first fight must stay the written one, and until 3 Big only kittens should ask for a fight. If all three friends could fight a wild house one after the other, nobody would ever lose. *House, last land:* jelly's, paint's and ink's habits are the easiest for beginners (47 to 49 %), foil's the hardest (35 %); for middling players it is moon's (87 %) and clay's (91 %).

**Hearts** (`solver/hearts.py`, solved exactly, mean over the nine habits, range over the favourites). Both have good hands. The *reader* answers what he sees, and takes the body with the heart if it wins as well; the *planner* knows the habit and plays for trust, but forgets to plan in one beat of five (old hill, new habit with each body: in every second).

| | Reader: hearts | Planner: hearts, all of them | Win, reader / planner | Beats, reader / planner |
|---|---|---|---|---|
| Horse (1 heart) | 0 to 0.1; horse-lovers 0.9 to 1.0 | 0.7 to 1.0, 65 to 100 % | 100 / 99 % | 3.4 / 3.4 to 4.0 |
| House (2) | 0 to 1.1 | 1.4 to 1.9, 45 to 91 % | 100 / 99 % | 5.3 / 5.9 to 7.2 |
| Old hill, first land (3) | 0.9 to 1.2 | 1.8 to 2.1, 14 to 34 % | 100 / 100 % | 12 / 14 |
| Old hill, third land (3) | 0.7 to 1.3 | 1.9 to 2.4, 20 to 50 % | 96 / 98 % | 15 / 15 |
| Old hill, last land (3) | 0.6 to 0.8 | 1.6 to 2.0, 15 to 27 % | **51 / 92 %** | 17 / 16 |

- *Why not every hit:* then the reader gets 1.3 to 2.2 from a house and up to 2.9 from a hill, the planner 2.4 to 3.0: everybody is full. Two for the last hit, or a heart that moves after each one caught, made it worse.
- *What hearts cost:* against a planner who does not care for them 1 % of the wins and about one beat at a horse or house (kitten-lovers two), at the oldest hill 5 to 7 % and 1.5 beats. At old hills planning pays even without hearts: 98 % instead of 51 %.
- *Powers* (house, no hops): small, because a house is over before most are ready. For kitten-lovers echo gives +0.3 to +0.4 hearts, bolt, black hole and lasso +0.2; the stuff jelly gives house-lovers up to +0.2; everything else is about +0.1 or less. Ready after one beat instead of three adds under 0.1 on average (echo +0.1). Plush takes 0.7 from horse-lovers (it can only get bigger), gives kitten-lovers +0.2. What gives a kitten-lover most is a friend who hops in: 1.4 instead of 1.0.
- *Not measured:* powers at old hills, powers for somebody who does not know the habit, friends.

**Targets:** all twelve powers 56 to 64 % in single combat (wanted 57 to 63; float in the Small Cup and bolt in the Great Cup a hair above, echo and comet in the Small Cup a hair below), stuffs 53 to 59 (wanted 53 to 57; jelly in the Small Cup, paint and foil a little above). Fluff and moon work only with friends on the bench: on purpose, they are the two stuffs for teams.
**Limits:** duels are solved exactly. Team players look one beat ahead with a learned judgement. A power in a wild fight is counted as one hit that did not happen, not played out. Friends' duets, pairs of wild ones and champions were not simulated.

## 8. What only a playtest can answer

1. Do children notice by themselves that the body they have is grey, and that a tie lights everything up again?
2. Is 0.5 s from the clash to the new body enough to understand who has won? The model assumes a new player needs 1.15 s to answer (spread 0.4), knows the right answer three times of four; a middling one 0.85 s, a good one 0.62 s. These are guesses.
3. Does "last tap counts for what and when" feel fair, or do children tap early and lose every tie? If so: a second tap on the beat, in ties only.
4. Copy, float and echo are the three hardest to explain. Can a child of eight say after seeing it once what happened?
5. Hop as a kitten: is it used on purpose by fight 20?
6. The house is used least with all four bodies (6 to 8 % of answers). In the wild it is needed, in the Great Cup it is an expert's body. Is that felt as a hole? Then the weekly rule "no hills" is the first remedy.
7. Is the Small Cup (three bodies, a clean circle) or the Great Cup more fun for grown-up players?
