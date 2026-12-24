# Hero effects

Auras, trails, footsteps, entrances and awakenings of the player's hero. Looks only: nothing here changes weight, height, stars or luck.
Every set tells **one idea** in all five of its effects (`design/hero/sets.json`), and every effect is a small story with drawings in it, not coloured light.

## How a piece is played

| Slot | Played with | Notes |
|---|---|---|
| `aura`, `trail`, `steps` | `hero:Effect("aura/surge")`, `effect:Stop()` | runs until it is stopped; follows her on the ground and in the air |
| `entrance` | `hero:Effect("entrance/surge")`, stop it after `piece.seconds` | the piece hides her itself (`hero:Show(0)`) and lets her out when the moment has come; place her first |
| `awakening`, the film (6 to 8 s) | `hero:Awaken("awakening/surge", { film = true, say = NAME })` | camera, dark, sound, name; told in a painted room far beside the world (`Build/Away`), her place stays |
| `awakening` in the flight (1.6 s) | `hero:Awaken(Versions.of(piece, "flight"))` | no camera, no room, nothing in front of her |
| `awakening` of others (about 2 s) | `hero:Awaken(Versions.of(piece, "far"))` | at most 40 particles |
| what stays of an awakening | `piece.aura`, a table made by `Build/Glory` | while she is awake, what stood behind her in the film (wings, moon, hen) stands behind her here too, half as large when she walks, and closes after 22.5 s |
| quality 1 or 2 | `Versions.of(piece, as, quality)` | same idea and drawings, fewer particles |

`Versions` is `systems/hero_fx/src/shared/Versions.luau`; `piece` comes from `hero.Make.piece(path)`.

## Files

- `src/shared/Wear/<slot>/<set>.luau` the pieces; a new file is a new piece everywhere (book, parcels, specs).
- `src/shared/Build/` what they are built from. For everything: `Toon` (drawings: flat cards with a rim, bodies with ink and tones, flip books), `Ease`,
  `Pals` (faces and heads of small somebodies), `Moves` (her extra poses). For films: `Room` (a painted dome with a floor), `Away` (the place far beside the world, cameras,
  the name, where she looks), `Reel` (cuts, sounds and the short versions), `Glory` (what stays with her afterwards), `Pack` (somebody who hops after her). For the way behind a flyer: `Wake`. For the ground behind her feet: `Steps`.
  Things of one set: `Candle` `Kittens` `Umbra` `Paper` `Choir` `Fans` `Fox` `Socks` `Unit` `Chat` `Toys` `Moths` `Witch` `Ship` `Gems` `Nest` `Tin` `Toast` `Cheese`
  `Halls` `Comics` `Marble` `Plush`.
- `src/shared/Text.luau` names and sentences in Spanish and Portuguese.
- `src/shared/Preview.luau` what the scenes in `preview/` share.
- `tools/film.luau` a strip of a scene in seconds, without a browser: `lune run systems/hero_fx/tools/film surge_wish 4 420` writes `build/shots/fx_surge_wish.png`
  (`FX_SKY=day|pale|night`). It shows shapes, timing and sounds; for the real light use `python tools/shot.py hero_fx/surge_wish --strip 4`.
- `tools/table.py` writes the table below from the pieces: run it after a new one.
- `tools/gif.py` a whole awakening as a smooth GIF (15 pictures a second): `python tools/slot.py shot python systems/hero_fx/tools/gif.py comet surge`
  or `all`. It writes `build/gifs/<set>.gif`, and `build/gifs/check/<set>.jpg` with every eighth picture to look it over.
- `tools/weigh.luau` which drawing costs how many triangles: `lune run systems/hero_fx/tools/weigh aura/surge`.
- `tools/measure.luau` the budgets, played: every spec in `tests/` is one line. `FX_ONLY=surge FX_SAY=1 lune run scripts/test -- hero_fx` measures one set and prints the numbers. It also fails when a film's name does not fit the picture, when she is not where her film is, and when nothing stays of a film.
  For the films it also looks whether she is where the pictures are, and whether the name fits and lies clear of her face; `FX_CASE=film` runs only that.

## Budgets (measured by the specs)

Own hero 150 living particles, others 40; one light without shadow; two trails; one beam; three qualities; at most three flashes in a second; nothing left ten seconds after the end.
Triangles of an effect, own / others: aura 9,000 / 6,000, trail and steps 5,000 / 3,000, entrance 16,000, film 40,000, short awakenings 9,000, an aura with what stays of the film 15,000 / 9,000.

Colours: what is drawn here shines by itself and is seen darker than it was painted. `Toon.fit` takes that back, so one sees what was painted (measured in Studio with `labs/pitch/board.luau`). Paint a cream as a cream.

## The pieces

State: built, judged (by this lane, by day and night), passed (by the lead).

31 aura, 35 entrance, 31 awakening, 33 trail, 26 steps.

| Set | Slot | Id | Name | Tier | In one sentence | State |
|---|---|---|---|---|---|---|
| surge | aura | surge | Little Lights | 2 | Five candles hop after you and light each other again. | passed |
| surge | entrance | surge | Lit | 2 | A fat candle drops in, burns down in a second, and there you are. | passed |
| surge | awakening | surge | Make a Wish | 4 | It goes dark, giant eyes open, and then it is your birthday. | passed |
| surge | trail | wishes | Blow It Out | 4 | A birthday cake without an end. The wind gets the candles; the wishes count all the same. | judged |
| surge | steps | cake | Make A Wish | 3 | You blew out the candle. The candle disagrees. | judged |
| shadowking | aura | shadowking | Nap Court | 3 | Three shadow cats live in your shadow and nap at your feet. | passed |
| shadowking | entrance | shadowking | Put Down Gently | 3 | A great paw comes out of a shadow and puts you down by the scruff. | passed |
| shadowking | awakening | shadowking | The King Wakes | 5 | You tiptoe past a cat as big as a house. His bubble pops. | passed |
| shadowking | trail | paws | It Was Not Me | 3 | Somebody has walked through the paint. Nobody has seen anything, says the cat. | judged |
| shadowking | steps | pillow | Five More Minutes | 2 | Soft underfoot. Please do not wake it properly. | judged |
| paperwind | aura | paperwind | Folding Itself | 2 | Paper folds itself into cranes, flies around you and lands again. | passed |
| paperwind | entrance | paperwind | Cut Out | 2 | A chain of paper dolls unfolds, and the one in the middle is you. | passed |
| paperwind | awakening | paperwind | Thousand Folds | 4 | An empty page folds itself into a whole land, and a crane as big as a house. | passed |
| paperwind | trail | pencil | Pencil and Rubber | 3 | One draws on the sky behind you. The other one tidies up. | judged |
| paperwind | steps | book | Once Upon A Step | 4 | A castle, a ship, a dragon with two folds. To be continued. | judged |
| encore | aura | encore | Fan Club | 3 | Seven round fans jump to the beat at your feet, until one faints. | passed |
| encore | entrance | encore | Stage Lift | 3 | Two spotlights look for you, the floor opens and the stage lifts you up. | passed |
| encore | awakening | encore | One More Song | 5 | The whole hall counts for you with its lights: three, two, one. | passed |
| encore | trail | tune | Catchy Tune | 3 | It is stuck in the sky now. Sorry about that. | judged |
| encore | steps | piano | Pavement Piano | 3 | You walk, it plays. Nobody said it plays well. | judged |
| foxlantern | aura | foxlantern | Nobody Looked | 3 | Five fox masks hang around you and change their faces when they turn. | passed |
| foxlantern | entrance | foxlantern | Leaf Trick | 2 | A leaf, a puff, a tea kettle with fox ears. It was you all along. | passed |
| foxlantern | awakening | foxlantern | Road of Gates | 5 | The lanterns light up one by one, and at the end of the road two eyes open. | passed |
| foxlantern | trail | koi | Upstream | 4 | A brook runs after you, and two fish have an opinion about it. | judged |
| foxlantern | steps | lily | Stepping Stones | 3 | Every leaf had somebody asleep on it. Had. | judged |
| dragonlord | aura | dragonlord | The Hoard | 3 | Odd socks with wings go round you and snap at each other's heels. | passed |
| dragonlord | entrance | dragonlord | Laundry Day | 3 | A washing machine lands, shakes, foams and spits you out. | passed |
| dragonlord | awakening | dragonlord | The Other Sock | 5 | Two eyes open in a mountain of socks. He has kept the second one for you. | passed |
| dragonlord | trail | socks | Going South | 4 | Every sock you ever lost. They are fine. They have wings now. | judged |
| dragonlord | steps | camp | Small Camp Fire | 3 | White, golden, golden, golden, oh no. | judged |
| sixwings | aura | sixwings | One Too Many | 3 | Halos pile up over your head. The top one always falls, dances and jumps back. | passed |
| sixwings | entrance | sixwings | Going Down | 3 | A golden lift comes down on a cloud. Ding. Your floor. | passed |
| sixwings | awakening | sixwings | Choir Practice | 5 | Lift your hand. Three chords, six wings, and the sun gets up. | passed |
| sixwings | trail | washing | Washing Day | 3 | You flew through a garden. The garden noticed. | judged |
| sixwings | steps | bloom | Bless You | 2 | Flowers grow where you walk. They are allergic to each other. | judged |
| cometunit | aura | cometunit | Pit Crew | 3 | Three round helpers polish, weld and tighten. One always loses its own screw. | passed |
| cometunit | entrance | cometunit | Some Assembly Required | 3 | Delivered in a box, with a plan. There is always one screw left over. | passed |
| cometunit | awakening | cometunit | All Systems Purr | 5 | Four lamps are green, one is cross. Knock on it, and something enormous wakes up. | passed |
| cometunit | trail | hoover | Somebody Has To | 4 | You throw confetti at the sky. This is who cleans up after you. | judged |
| cometunit | steps | snowman | Some Assembly | 3 | Heap, ball, ball, head. The head is always the last to know. | judged |
| streamcat | aura | streamcat | The Chat | 3 | Two speech bubbles argue until they blush and turn into hearts. | passed |
| streamcat | entrance | streamcat | Now Loading | 3 | First you are four blocks. Then a pointer brings the corner that is missing. | passed |
| streamcat | awakening | streamcat | Raid | 5 | Three look on, one of them is asleep. Then all the cats of the world arrive at once. | passed |
| streamcat | trail | reel | Director's Cut | 4 | A film about a cat. It has a banana in it, and no happy end. | judged |
| streamcat | steps | popcorn | Hot Pan | 2 | Angry, angry, angry, pop, happy. | judged |
| tinyterror | aura | tinyterror | Tiny City | 3 | Cardboard houses round your feet. When you run, they run too. | passed |
| tinyterror | entrance | tinyterror | Stomp | 3 | A giant foot comes down on the town. Somebody looks out of it. | passed |
| tinyterror | awakening | tinyterror | Giant for a Moment | 5 | A city trembles, until somebody makes light. But your shadow has got claws. | passed |
| tinyterror | trail | train | Last Train | 4 | It runs on rails that are not there yet, and it is late. | judged |
| tinyterror | steps | town | Small Town | 4 | The houses duck when you come. Afterwards they have a word with you. | judged |
| lanternmoth | aura | lanternmoth | House of Moths | 3 | Paper moths circle your lantern. One of them likes your hair. | passed |
| lanternmoth | entrance | lanternmoth | Unfolded | 4 | A lantern opens like a flower, and its petals fly away. | passed |
| lanternmoth | awakening | lanternmoth | One Cut | 5 | Silence. One line through the night. It was only painted on paper. | passed |
| lanternmoth | trail | lights | Garden Party | 3 | The lamps are lit one by one. The moth would like to be introduced. | judged |
| lanternmoth | steps | mole | Upstairs Neighbour | 3 | Somebody lives down there. Somebody works nights. | judged |
| moonwitch | aura | moonwitch | Reads Along | 4 | Your book reads itself aloud, and what it says sails round your knees. | passed |
| moonwitch | entrance | moonwitch | Wrong Page | 4 | Your book opens. A frog. It turns the page. | passed |
| moonwitch | awakening | moonwitch | Moon on a String | 5 | You fish on a roof. What bites is the moon, and it sulks. | passed |
| moonwitch | trail | stars | Made-Up Constellations | 5 | The Teapot, the Whale, and the Cat Who Would Not Move. | judged |
| moonwitch | steps | jelly | Do Not Shake | 2 | It will stop in a minute. The cherry does not believe that. | judged |
| crosswind | aura | crosswind | Tiny Fleet | 3 | Three small ships sail around you. They are at war about a biscuit. | judged |
| crosswind | entrance | crosswind | X Marks You | 3 | A spade digs up a boot, a duck and a treasure. You are the treasure. | judged |
| crosswind | awakening | crosswind | You Dropped This | 5 | You drop the anchor. The one it fell on brings it back. | judged |
| crosswind | trail | map | X Marks the Sky | 4 | The treasure is at the end of the map. The map is behind you and gets longer. | judged |
| crosswind | steps | octopus | Lost And Found | 4 | It has your boot, your umbrella, and a fish. Is this your fish? | judged |
| gemqueen | aura | gemqueen | Yes, Still You | 3 | A mirror cannot stop looking at you. Two small gems catch it when it faints. | judged |
| gemqueen | entrance | gemqueen | One Spray | 3 | It only takes one spray of perfume. The bottle did not get that note. | judged |
| gemqueen | awakening | gemqueen | Who Else | 5 | You ask the mirror who is the fairest. It has to look it up. | judged |
| gemqueen | trail | carpet | Red Carpet | 4 | For you. The duck has not been told. | judged |
| gemqueen | steps | press | Look This Way | 4 | Somebody with a camera has been waiting for exactly this foot. | judged |
| hatched | aura | hatched | Not Yet | 3 | Three eggs follow you. One looks out, sees the world, and closes the lid again. | judged |
| hatched | entrance | hatched | First Steps | 3 | The legs hatched first. Nobody had told the eyes. | judged |
| hatched | awakening | hatched | Knock Knock | 4 | Somebody has sat on you for three weeks. They would like to meet you now. | judged |
| hatched | trail | balloons | Nearly a Giraffe | 3 | Somebody learned to twist balloons this morning. The last one is a snake. | judged |
| hatched | steps | ducks | Duck Weather | 2 | Puddles where you walk. The ducks came with them. | judged |
| windup | aura | windup | Toy Parade | 3 | A tin band marches round you until its spring runs down. A mouse has the key. | judged |
| windup | entrance | windup | Third Time Lucky | 3 | A claw machine wants a toy. It misses twice, then it wins you. | judged |
| windup | awakening | windup | Wound Up | 5 | A mouse finds the key in your back. One turn would have been enough. | judged |
| windup | trail | domino | Chain Reaction | 3 | It took the snail a week to set them up. It took you one second. | judged |
| windup | steps | jack | Surprise Every Time | 3 | In every box somebody has waited all day for your foot. He is so pleased. | judged |
| toasted | aura | toasted | Full Breakfast | 3 | Toast, egg and butter come along. The butter is in love with the toast, and it melts. | judged |
| toasted | entrance | toasted | Ping | 3 | The toaster is very sure of itself. Out comes a slice of bread. Then you. | judged |
| toasted | awakening | toasted | Golden Brown | 5 | It is lovely and warm in the toaster. Then the butter finds the dial. | judged |
| toasted | trail | tea | Tea Time | 3 | You knocked over the cup. The sugar has been waiting for this all week. | judged |
| toasted | steps | toast | Breakfast Is Up | 2 | Step, clack, toast. It lands on the good side. | judged |
| firstcheese | aura | firstcheese | Orbit | 3 | Three mice in space suits circle you. One of them never knows which way is up. | judged |
| firstcheese | entrance | firstcheese | Soft Landing | 3 | A perfect landing. Then the parachute lands too, on top of you. | judged |
| firstcheese | awakening | firstcheese | One Small Bite | 5 | You take a bite of the moon. Behind the horizon, two ears go up. | judged |
| firstcheese | trail | milk | The Milky Way | 5 | It is milk. The mice have waited for this a long time, and have brought biscuits. | judged |
| firstcheese | steps | flags | One Small Step | 4 | You were here first. You were also there first, and over there. | judged |
| yellowrooms | aura | yellowrooms | Someone Else's Door | 3 | Three doors follow you. A duck opens them, one after the other. Sorry, wrong door. | judged |
| yellowrooms | entrance | yellowrooms | The Other Door | 3 | Behind the first door is a duck. Behind the second door is the duck. You fall out of the third. | judged |
| yellowrooms | awakening | yellowrooms | This Way Out | 5 | The lamps go out, one after the other. Something with horns comes round the corner. It squeaks. | judged |
| yellowrooms | trail | zip | Unzipped | 4 | The sky was only a jacket. You left it open. | judged |
| yellowrooms | steps | doors | Occupied | 4 | Every step is a door, and somebody lives behind it. They were in the bath. | judged |
| comet | aura | comet | Sidekicks | 3 | Three small ones in masks follow you and practise the landing. One of them needs more practice. | judged |
| comet | entrance | comet | Good for the Pose | 3 | One knee, one fist, one crater. Bad for the knee, worse for the pavement. A mouse has plasters. | judged |
| comet | awakening | comet | Page One | 5 | A meteor falls on the city. You hold up one finger. It is not a meteor, it is somebody's child. | judged |
| comet | trail | words | Sound Effects | 3 | Everybody can read how fast you are. | judged |
| comet | steps | roadworks | Road Works | 4 | You tread as heroes do. Somebody has to mend that, and he has a broom. | judged |
| laurel | aura | laurel | Old Friends | 3 | Three pigeons have sat on you for two thousand years. They see no reason to stop now. | judged |
| laurel | entrance | laurel | Chip, Chip | 3 | A mouse with a beret finds a duck in a block of marble. Then it finds you in the duck. | judged |
| laurel | awakening | laurel | After Closing Time | 5 | When the guard has gone by, the statues put their hats on. Then he comes back. Do not sneeze now. | judged |
| laurel | trail | pigeons | No Bread | 3 | You dropped one crumb. They have told the others. | judged |
| laurel | steps | ruins | Two Thousand Years | 4 | A column grows under every step, and is a ruin before you have put down the other foot. | judged |
| stitches | aura | stitches | Where Is My Eye | 3 | A button rolls round you and a rag bunny runs after it. It is the bunny's eye. | judged |
| stitches | entrance | stitches | Sewn On | 3 | A needle, some cloth, and rather too much cotton. Then the needle wants to look closer. | judged |
| stitches | awakening | stitches | Needs a Hug | 5 | There is something under the bed. It is large, it has teeth, and it is afraid of you. | judged |
| stitches | trail | stitches | Mended | 3 | The sky had a tear. You had a needle. | judged |
| stitches | steps | cactus | Free Hugs | 3 | It has practised all week. Nobody has said yes so far. | judged |
| byhand | aura | byhand | Work in Progress | 3 | Three lumps are kneaded into animals by nobody. Each one bows, and is a lump again. | judged |
| dontletgo | aura | dontletgo | Static | 3 | Lost balloons drift by, get a shock and stick to you until you shake them off. | built |
| fallsup | aura | fallsup | Falls Up | 3 | Crumbs leave the ground around you and rise. A very small moon lives on them. | built |
| nearlydone | aura | nearlydone | Touching Up | 3 | Three brushes paint flowers around you. Two of them cannot agree on a colour. | built |
| readyornot | aura | readyornot | Sewn Into the Air | 3 | A needle nobody holds sews a rabbit, a star and a cloud. A real rabbit would love to see them, but does not dare to look. | judged |
| stillwet | aura | stillwet | It Won't Stay Put | 3 | Somebody climbs out of the puddle, runs once round you and jumps back in. | judged |
| taketwo | aura | taketwo | Old Stock | 3 | Scratches, dust, and a light that is always late. A cat has noticed the light. | built |
| tumbledry | aura | tumbledry | Cling | 3 | Four balls of lint get a shock from you, cling together, and sneeze apart. | built |
| wobble | aura | wobble | Hold Still | 3 | Five cubes of jelly try to stand in a row for a photograph. One of them has hiccups. | judged |
| - | entrance | anvil | Look Out | 3 | Something very heavy falls from the sky. It is made of foam. | judged |
| byhand | entrance | byhand | Made to Order | 3 | Two very large thumbs press you into shape. They are quite pleased with it. | judged |
| - | entrance | cannon | Dramatic Pause | 4 | Three, two, one, pff. Wait for it. | judged |
| dontletgo | entrance | dontletgo | Some Air, Please | 3 | A dog pumps you up. An arm, a leg, the head, and then a little too much. | built |
| fallsup | entrance | fallsup | Soft Landing, Twice | 3 | A shadow, for a long time. Then you, and after you bounce, everything that was lying there. | built |
| - | entrance | letter | Special Delivery | 3 | Sent by air, stamped too hard, and you were inside. | judged |
| nearlydone | entrance | nearlydone | Hold Still, Please | 3 | Somebody paints you, sighs, and turns the picture round. You do not have a moustache. | built |
| readyornot | entrance | readyornot | Found You | 3 | There is a lump under the blanket. It giggles. Its two pigs look out at the bottom. | judged |
| - | entrance | saucer | Lost Property | 4 | They bring back a cow. Then they look at the list again. | judged |
| stillwet | entrance | stillwet | Splat | 3 | A blot. By accident it looks like you. Then it gets up. | judged |
| taketwo | entrance | taketwo | Three, Two, One | 3 | Old films count down before they begin. You do not wait for the zero. | built |
| tumbledry | entrance | tumbledry | Cycle Complete | 3 | A dryer opens in the air. Ping. First the socks fall out, then you do, warm. | built |
| wobble | entrance | wobble | Turned Out | 3 | Upside down on a plate, one knock with the spoon, and hope that all of you comes out. | judged |
| byhand | awakening | byhand | Mended with Gold | 5 | You crack a little in the oven. The Big Hands mend you, and they do not use glue. | judged |
| dontletgo | awakening | dontletgo | Loose Ends | 5 | Both knots come undone. You grow as large as a hill, and then you whizz off. | built |
| fallsup | awakening | fallsup | Total Eclipse | 5 | Day goes out. Everything rises. You take a bite of the moon, and the light comes back on the other side. | built |
| nearlydone | awakening | nearlydone | By Numbers | 5 | The tree is blue, the sun is violet. One stroke across the whole sky, and it opens an eye. | built |
| readyornot | awakening | readyornot | Ready or Not | 5 | You count to three with your eyes shut. Then you look. The ground giggles. | judged |
| stillwet | awakening | stillwet | Coloured In | 5 | An empty page, and you are only a line. Then somebody dips the pen. | judged |
| taketwo | awakening | taketwo | Take Two | 5 | A house, a piano, a pie, a train. The film runs back, and you do it again, all at once, dancing. | built |
| tumbledry | awakening | tumbledry | High Voltage | 5 | You rub your feet, and every lost sock comes flying. Some find their other one. | built |
| wobble | awakening | wobble | Second Helping | 5 | Somebody knocks on the plate. The third time you come down, somebody is under you. | judged |
| - | trail | ants | Picnic Thieves | 3 | They have the cake, and they are leaving by air. | judged |
| - | trail | bean | Growth Spurt | 4 | One bean, one second, and no gardener. | judged |
| - | trail | bubbles | Handle With Care | 4 | Five passengers, very thin walls, and one of them is a hedgehog. | judged |
| - | trail | coat | Fresh Coat | 4 | Three colours, one stroke. Please do not sit on the sky. | judged |
| - | trail | ghosts | Day Trip | 4 | Hold on to the rope, everybody. Everybody! Who has the wrong side in front? | judged |
| - | trail | paste | Say Aah | 3 | Three minutes, twice a day, and once around the sky. | judged |
| - | trail | penguins | Belly First | 4 | You left a slide of ice. Of course there is a queue. | judged |
| - | trail | shoes | Forty Sneakers | 3 | A caterpillar runs after you. Its last feet did not vote for this. | judged |
| - | trail | sushi | Next Please | 4 | The belt never stops. Neither does the cat at the end of it. | judged |
| - | trail | wool | Almost Got It | 3 | A ball of wool rolls off with you. Somebody wants it back. | judged |
| - | trail | wrap | Just One More | 3 | Bubble wrap, a mile of it. Two friends have cancelled everything else. | judged |
| - | steps | boing | Boing | 1 | Mushrooms, freshly sprung. | judged |
| - | steps | ice | Thin Ice | 3 | Somebody had just got warm under there. | judged |
| - | steps | sand | Building Permit | 3 | One foot, one castle, one very short king. | judged |
| - | steps | whale | Deep Puddle | 4 | It looked like a puddle. The whale thought so too. | judged |
