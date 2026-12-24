# The ring: exact rules, twelve powers, nine stuffs, measured (24 Dec 2026)

Goes with `DESIGN.md` section 4 and `NUMBERS.md` sections 3 and 11; where they differ, this file is newer. Everything marked % comes from `solver/`. "Star" = a hit one has taken. "Last body" = the body one had in the beat before.

## 1. The rules, in the order of a beat

**The clash.** Hill beats house and horse, house beats horse, horse beats kitten, kitten beats house and hill. Same size: the tap that was closer to the beat wins. The loser gets one star.

**Setting up**
1. Bodies by Big: 0 kitten, 1 horse, 3 house, 8 hill, and never more than this monster can hold. Small Cup: everybody has 3 (three bodies). Great Cup: everybody has 8 (all four). The Big of the ring is not spent, it only opens bodies.
2. Rivals, champions, friends: three monsters a side, one of each in the ring. **A wild kitten, horse or house is alone: your friends may hop in, but the first of yours that is out ends the fight.** (With three times three stars nobody would ever lose, see 7.) An old hill takes on all three until the last one sits.
3. Yours rests at 3 stars until the fight is over. No side has levels, damage or luck.

**One beat**
1. *Choose.* Tap a silhouette. The last tap before the clash counts, for *what* and for *when*. Grey are: bodies you have no Big for, and **the body you have now. You must change.**
2. **After a tie nobody has to change:** same size bounces both apart, all silhouettes are lit again for one beat. (New. Without it the Small Cup is solved after the first tie, see 7.)
3. *Or hop.* Tap a friend's picture instead: the friend hops in **as a kitten**, and that is your answer for this beat. So a kitten after a kitten is possible, if somebody else is the kitten. **Two hops a fight.** Stars and power charge stay with each monster.
4. *Power.* Tap the power button before the clash, together with a body; tap again to take it back. Ready when this monster has fought three beats in the ring (three lights on its collar, they stay lit on the bench). Once a fight for each monster. **Who hops in, or comes in for one that is out, may use a ready power at once**: that is what makes teams.
5. *Open.* Both bodies pop on the beat. Order in the machine:
   a. foil wipes off powers that are aimed at it; b. who has *looked* (cloud, float, paint) turns the look into its answer; if both sides look in the same beat, nobody sees anything and the first tap counts; c. a star left over from a comet lands on a newcomer (never as its third); d. bloom takes its star off; e. the clash is judged, with slam, copy, float, then tie, clay, film; f. stars fall: bubble first, then jelly's or ink's rule, comet doubles; g. a hanging echo strikes; h. what holds for the next beat is set (bolt, updraft, black hole, lasso, plush, paint, tie). Effects of the beat before end here.
6. *Out.* Three stars: it sits down laughing. In the next beat its side picks any friend in any body it can pay (a newcomer has no last body). The winner stays in with its stars and must still change.
7. If a limit leaves no body to change into, the monster stays as it is. Everybody can see that; it is a present.
8. No tap: the monster stays in its body, and loses every tie.
9. **The first fight** (the bridge) keeps every rule above; only its beginning and its patience are special. The big one starts as a house *with one star* (it has bumped its head) and changes house, kitten, horse, kitten: the first hit already pops it. Its beats do not close: they wait for the tap, the hiccup comes again every 2.2 seconds, after 6 seconds the right silhouette swells, after 12 a finger of light taps it once. She takes two stars at most, ties are hers, nobody is "gone" for not tapping.

**The end.** A side with nobody left has lost. Among all measured fights the longest had @LONG@ beats, because every beat gives a star or uses something up. So a draw is needed only for people who are not there: **three beats without a tap from either side, or beat 30: both laugh, friendly draw, both keep what a draw gives.** The guess of "16 beats" would cut off half of all fights of three against three (@BEATS@ beats on average). If both last monsters go out in the same beat (ink, echo): draw as well.

**Time table of a beat** (seconds after the last clash)

| | People, cups, champions | Wild, first land | Wild, third land | Wild, last land | Old hill |
|---|---|---|---|---|---|
| Stars fall, loser wobbles | 0 to 0.5 | 0 to 0.5 | 0 to 0.5 | 0 to 0.5 | 0 to 0.5 |
| Your silhouettes answer | from 0 | from 0 | from 0 | from 0 | from 0 |
| It shows its new body | on the beat | 0.5 | 0.7 | 1.0 | 1.0 / 1.3 / 1.6 by land |
| Length of the beat | 2.4 | its new body decides: hill 2.4, house 2.2, horse 2.0, kitten 1.8 | same | same | same |
| Answers close | 2.4 | at the clash | same | same | same |

Server: closing time by its own clock with 150 ms grace; tap time comes from the device, is held to 0 to 0.5 s from the beat and is only used in a tie. Taps equal to the hundredth: the side with more stars wins it. In the first ten fights of a player the beat waits up to one second for the tap. Music follows the wild one's body: smaller is quicker.

## 2. The twelve powers

"Duel" = win chance of a monster with this power against the same one without, both perfect, Small Cup / Great Cup. "Child" = two simple players against each other who read the other's body in 70 % / 40 % of the beats and use the power as soon as it is ready. "Team" = points of win chance it adds to a team of three in which everybody else has a power too, Small / Great. Aimed = foil wipes it off.

| Power | The rule (one line, exact) | What one sees | When it is good | Duel % | Child % | Team |
|---|---|---|---|---|---|---|
| **Bolt** (aimed) | Next beat the other one must stay in the body it has now and cannot hop. | It stands there, stiff and sparkling, hair on end | After you lost or tied: then you hold the answer. After you won you often have to change away from it | @bolt@ |
| **Updraft** (aimed) | For the next two beats the other one can only be kitten or horse. In the second of them everybody knows which one | It whirls up and lands small, twice | You can still be a house or horse | @updraft@ |
| **Copy** | Your last body stays standing beside you for this beat. If it beats the other one, a lost clash becomes a tap and a tie becomes your hit | Two of yours in the ring, the old one see-through | Old and new body cover each other: kitten + hill, horse + house | @copy@ |
| **Comet** | If you hit in this beat, two stars fall. What is too much falls on the next one that hops in | A shadow on the ground, then the bang on the loser. If you lose it goes up in smoke | When you are nearly sure: it is stuck, small, or in the fog | @comet@ |
| **Bubble** | Nothing can hit you in this beat | A bubble, the hit boings off | At two stars; against comet and echo | @bubble@ |
| **Float** | You answer last: you hang in the air until the other one has opened, then land one size up or one size down. Same size: you win | A feather, slow as if the music held its breath | As a horse or a house (two ways to land). As a hill or a kitten there is only one | @float@ |
| **Black hole** (aimed) | Its loose lights are sucked away: next beat it cannot be bigger than it is now | Its circling lights vanish into the hole, big silhouettes go out | The smaller it is now. A kitten then has to stay a kitten | @hole@ |
| **Slam** (aimed) | In this beat your bigger body wins against everything smaller, kittens too | The ground jumps, the tickler flies up | As the biggest body you have, when a kitten is likely | @slam@ |
| **Lasso** (aimed) | If the other one is not bigger than you in this beat: next beat the friend of it that you point at stands there, as a kitten. Alone, it is itself the kitten | Rope, a pull, somebody else lands on its bottom | Pull out the one with two stars; send home the one whose power is ready. Too small, and the rope slips | @lasso@ |
| **Slow cloud** (aimed) | Fog: before you answer you see whether a kitten is in it (nothing to see) or something bigger (a shadow). You get 0.8 s more for it | Fog, and a shadow or none | Any time, best with three bodies to choose from | @cloud@ |
| **Bloom** | Answer as a kitten or horse, only they fit into the flower: one of your stars falls off | A flower closes over it, a star becomes a petal | With one or two stars. The other one knows you will be small | @bloom@ |
| **Echo** (aimed) | Your body of this beat stays hanging in the ring as an echo, from the next beat on. The first one that comes in the same body or in one it beats gets a star from it (on top of the clash); then it is gone. Only what beats the echo gets past | A still-shaking outline of your body | Early. As a hill only a kitten gets past it, as a kitten only a horse: then you know what comes | @echo@ |

In the wild "shows itself first" already gives away the body. There cloud and float give *time*: cloud stretches this and the next beat to double length, float lets the clash wait until you have landed. All others work unchanged.

## 3. The nine stuffs

| Stuff | The rule | What one sees | Duel % (Small / Great) | With powers % | Child % | Team |
|---|---|---|---|---|---|---|
| **Ink** | When it goes out it fights on for one more beat and can still give a star | It runs over the edge and has not noticed yet | @ink@ |
| **Jelly** | After the first hit it takes, it may come back in the same body | Boing | @jelly@ |
| **Clay** | A close call is clay's: if both taps in a tie are less than 0.05 s apart, clay wins (about every fifth tie) | Squeezes flat and pushes the other one off | @clay@ |
| **Plush** | After its first hit the other one is stuck to it for the next beat: no hop, and it can only get bigger (the biggest stays as it is) | A tuft sticks to it, it pulls and pulls | @plush@ |
| **Foil** | Powers aimed at it slide off. Always | Ping, and a flash | @foil@ |
| **Paint** | After its first hit you see for one beat whether the other one becomes a kitten or something bigger | Wet footprints, big ones or none | @paint@ |
| **Film** | At two stars: the first tie it loses is tapped once more | Rewinds with a whirr, both tap again | @film@ |
| **Fluff** | Its hops do not count towards the two (it still lands as a kitten) | Suddenly it is there, nobody has seen it come | @fluff@ |
| **Moon** | The first time it hops out to the bench, one of its stars falls off | Floats home, the star stays up there | @moon@ |

## 4. Teams

@TEAMS@

## 5. Wild ones and champions

**A wild one has bodies by its size:** a wild kitten one, horse two, house three, old hill four. Two stars and it pops one body smaller and its Big flies to you; as a shrunken kitten it sits down after one star. Old hills: three a body, two as a kitten. A star too much counts for the next body.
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

**Powers in the wild:** kittens never. Horses and houses from the third land on use their family's power once, always announced one beat before (they glow): that is how one learns what a power does, by getting it. **Old hills** use it once in every body, change their habit with every body, and in the last lands pop twice: the first one is a feint.
**Losing** costs nothing: it hops about, happy, and can be asked again at once.

**Champions** (three a land, rules like people: hidden, opened on the beat, 2.4 s):
1. *The pupil:* one habit for the whole team, no hops, power as soon as it is ready. You learn to read somebody who does not show it.
2. *The master:* one of the pairs of section 4 and plays for it (one can see it coming), a habit for each monster, hops when it has two stars.
3. *The champion of the land:* plays the table `solver/answers.json` (the best mix for every pair of last bodies), uses powers when the table says that the next beat is worth most. Nobody can read it, one can only play well. To stay beatable it takes any body in one beat of five (a guess, to be tuned).

## 6. With friends and against several

- Everybody who walks up sends one monster and answers for himself. Each right answer is a star for the wild one, each wrong one a star for whoever gave it. Powers that hold the other one (bolt, updraft, black hole, lasso, plush, paint, cloud) help all.
- **One star a body more for each friend.** So it goes quicker and safer together: a new player wins an old hill of the third land alone in 21 % of the fights, with one friend in 60 %, with two in 83 %. A friend whose monster has gone to rest can still pour Big: the one who gets it may take one body more for a beat.
- *Two powers on the same beat* are one of the twelve duets: both effects, one show, no extra star. It must look like more, not be more; otherwise cups are decided by who has a duet.
- *Two against two (people):* each fights the one opposite; who has nobody opposite any more helps the partner, and then two answers fall on one.
- *One against a pair of wild ones:* they hop in and out by themselves, one at a time, each with its own habit. Never two bodies to answer at once on a phone.

## 7. What was measured

@NUMBERS@

## 8. What only a playtest can answer

1. Do children notice by themselves that the body they have is grey, and that a tie lights everything up again?
2. Is 0.5 s from the clash to the new body enough to understand who has won? The model assumes a new player needs 1.15 s to answer (spread 0.4), knows the right answer three times of four; a middling one 0.85 s, a good one 0.62 s. These are guesses.
3. Does "last tap counts for what and when" feel fair, or do children tap early and lose every tie? If so: a second tap on the beat, in ties only.
4. Copy, float and echo are the three hardest to explain. Can a child of eight say after seeing it once what happened?
5. Hop as a kitten: is it used on purpose by fight 20?
6. The house is used least with all four bodies (@HOUSE@ of answers). In the wild it is needed, in the Great Cup it is an expert's body. Is that felt as a hole? Then the weekly rule "no hills" is the first remedy.
7. Is the Small Cup (three bodies, a clean circle) or the Great Cup more fun for grown-up players?
