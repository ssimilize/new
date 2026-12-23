# Hero effects

Auras, trails, footsteps, entrances and awakenings of the player's hero. Looks only: nothing here changes weight, height, stars or luck.
Every set tells **one idea** in all of its effects (`design/hero/sets.json`), and every effect is a small story with drawings in it, not coloured light.

## How a piece is played

| Slot | Played with | Notes |
|---|---|---|
| `aura`, `trail`, `steps` | `hero:Effect("aura/surge")`, `effect:Stop()` | runs until it is stopped; follows her on the ground and in the air |
| `entrance` | `hero:Effect("entrance/surge")`, stop it after `piece.seconds` | the piece hides her itself (`hero:Show(0)`) and lets her out when the moment has come; place her first |
| `awakening`, the film (6 to 8 s) | `hero:Awaken("awakening/surge", { film = true, say = NAME })` | camera, dark, sound, name; told in a painted room far above her place (`Build/Away`), her place stays |
| `awakening` in the flight (1.6 s) | `hero:Awaken(Versions.of(piece, "flight"))` | no camera, no room, nothing in front of her |
| `awakening` of others (about 2 s) | `hero:Awaken(Versions.of(piece, "far"))` | at most 40 particles |
| quality 1 or 2 | `Versions.of(piece, as, quality)` | same idea and drawings, fewer particles |

`Versions` is `systems/hero_fx/src/shared/Versions.luau`; `piece` comes from `hero.Make.piece(path)`.

## Files

- `src/shared/Wear/<slot>/<set>.luau` the pieces; a new file is a new piece everywhere (book, parcels, specs).
- `src/shared/Build/` what they are built from. For everything: `Toon` (drawings: flat cards with a rim, bodies with ink and tones, flip books), `Ease`,
  `Pals` (faces and heads of small somebodies), `Moves` (her extra poses). For films: `Room` (a painted dome with a floor), `Away` (the place far above, cameras,
  the name, where she looks), `Pack` (somebody who hops after her). For the way behind a flyer: `Wake`. For the ground behind her feet: `Steps`.
  Things of one set: `Candle` `Kittens` `Umbra` `Paper` `Choir` `Fans` `Fox` `Socks` `Unit` `Chat` `Toys` `Moths` `Witch`.
- `src/shared/Text.luau` names and sentences in Spanish and Portuguese.
- `src/shared/Preview.luau` what the scenes in `preview/` share.
- `tools/film.luau` a strip of a scene in seconds, without a browser: `lune run systems/hero_fx/tools/film surge_wish 4 420` writes `build/shots/fx_surge_wish.png`
  (`FX_SKY=day|pale|night`). It shows shapes, timing and sounds; for the real light use `python tools/shot.py hero_fx/surge_wish --strip 4`.
- `tools/table.py` writes the table below from the pieces: run it after a new one.
- `tools/weigh.luau` which drawing costs how many triangles: `lune run systems/hero_fx/tools/weigh aura/surge`.
- `tools/measure.luau` the budgets, played: every spec in `tests/` is one line. `FX_ONLY=surge FX_SAY=1 lune run scripts/test -- hero_fx` measures one set and prints the numbers.

## Budgets (measured by the specs)

Own hero 150 living particles, others 40; one light without shadow; two trails; one beam; three qualities; at most three flashes in a second; nothing left ten seconds after the end.
Triangles of an effect, own / others: aura 9,000 / 6,000, trail and steps 5,000 / 3,000, entrance 16,000, film 40,000, short awakenings 9,000.

Colours: what is drawn here shines by itself, and the light of the worlds makes pale colours paler. `Toon.fit` takes that back, so one sees what was painted (`preview/swatch`). Paint a cream as a cream.

## The pieces

State: built, judged (by this lane, by day and night), passed (by the lead).

12 aura, 16 entrance, 12 awakening, 15 trail, 10 steps.

| Set | Slot | Id | Name | Tier | In one sentence | State |
|---|---|---|---|---|---|---|
| surge | aura | surge | Little Lights | 2 | Five candles hop after you and light each other again. | passed |
| surge | entrance | surge | Lit | 2 | A fat candle drops in, burns down in a second, and there you are. | passed |
| surge | awakening | surge | Make a Wish | 4 | It goes dark, giant eyes open, and then it is your birthday. | passed |
| shadowking | aura | shadowking | Nap Court | 3 | Three shadow cats live in your shadow and nap at your feet. | passed |
| shadowking | entrance | shadowking | Put Down Gently | 3 | A great paw comes out of a shadow and puts you down by the scruff. | passed |
| shadowking | awakening | shadowking | The King Wakes | 5 | You tiptoe past a cat as big as a house. His bubble pops. | passed |
| paperwind | aura | paperwind | Folding Itself | 2 | Paper folds itself into cranes, flies around you and lands again. | passed |
| paperwind | entrance | paperwind | Cut Out | 2 | A chain of paper dolls unfolds, and the one in the middle is you. | passed |
| paperwind | awakening | paperwind | Thousand Folds | 4 | An empty page folds itself into a whole land, and a crane as big as a house. | passed |
| encore | aura | encore | Fan Club | 3 | Seven round fans jump to the beat at your feet, until one faints. | passed |
| encore | entrance | encore | Stage Lift | 3 | Two spotlights look for you, the floor opens and the stage lifts you up. | passed |
| encore | awakening | encore | One More Song | 5 | The whole hall counts for you with its lights: three, two, one. | passed |
| foxlantern | aura | foxlantern | Nobody Looked | 3 | Five fox masks hang around you and change their faces when they turn. | passed |
| foxlantern | entrance | foxlantern | Leaf Trick | 2 | A leaf, a puff, a tea kettle with fox ears. It was you all along. | passed |
| foxlantern | awakening | foxlantern | Road of Gates | 5 | The lanterns light up one by one, and at the end of the road two eyes open. | passed |
| dragonlord | aura | dragonlord | The Hoard | 3 | Odd socks with wings go round you and snap at each other's heels. | passed |
| dragonlord | entrance | dragonlord | Laundry Day | 3 | A washing machine lands, shakes, foams and spits you out. | passed |
| dragonlord | awakening | dragonlord | The Other Sock | 5 | Two eyes open in a mountain of socks. He has kept the second one for you. | passed |
| sixwings | aura | sixwings | One Too Many | 3 | Halos pile up over your head. The top one always falls, dances and jumps back. | passed |
| sixwings | entrance | sixwings | Going Down | 3 | A golden lift comes down on a cloud. Ding. Your floor. | passed |
| sixwings | awakening | sixwings | Choir Practice | 5 | Lift your hand. Three chords, six wings, and the sun gets up. | passed |
| cometunit | aura | cometunit | Pit Crew | 3 | Three round helpers polish, weld and tighten. One always loses its own screw. | judged |
| cometunit | entrance | cometunit | Some Assembly Required | 3 | Delivered in a box, with a plan. There is always one screw left over. | judged |
| cometunit | awakening | cometunit | All Systems Purr | 5 | Four lamps are green, one is cross. Knock on it, and something enormous wakes up. | judged |
| streamcat | aura | streamcat | The Chat | 3 | Two speech bubbles argue until they blush and turn into hearts. | judged |
| streamcat | entrance | streamcat | Now Loading | 3 | First you are four blocks. Then a pointer brings the corner that is missing. | judged |
| streamcat | awakening | streamcat | Raid | 5 | Three look on, one of them is asleep. Then all the cats of the world arrive at once. | judged |
| tinyterror | aura | tinyterror | Tiny City | 3 | Cardboard houses round your feet. When you run, they run too. | judged |
| tinyterror | entrance | tinyterror | Stomp | 3 | A giant foot comes down on the town. Somebody looks out of it. | judged |
| tinyterror | awakening | tinyterror | Giant for a Moment | 5 | A city trembles, until somebody makes light. But your shadow has got claws. | judged |
| lanternmoth | aura | lanternmoth | House of Moths | 3 | Paper moths circle your lantern. One of them likes your hair. | judged |
| lanternmoth | entrance | lanternmoth | Unfolded | 4 | A lantern opens like a flower, and its petals fly away. | judged |
| lanternmoth | awakening | lanternmoth | One Cut | 5 | Silence. One line through the night. It was only painted on paper. | judged |
| moonwitch | aura | moonwitch | Reads Along | 4 | Your book reads itself aloud, and what it says sails round your knees. | judged |
| moonwitch | entrance | moonwitch | Wrong Page | 4 | Your book opens. A frog. It turns the page. | judged |
| moonwitch | awakening | moonwitch | Moon on a String | 5 | You fish on a roof. What bites is the moon, and it sulks. | judged |
| - | entrance | anvil | Look Out | 3 | Something very heavy falls from the sky. It is made of foam. | judged |
| - | entrance | cannon | Dramatic Pause | 4 | Three, two, one, pff. Wait for it. | judged |
| - | entrance | letter | Special Delivery | 3 | Sent by air, stamped too hard, and you were inside. | judged |
| - | entrance | saucer | Lost Property | 4 | They bring back a cow. Then they look at the list again. | judged |
| - | trail | ants | Picnic Thieves | 3 | They have the cake, and they are leaving by air. | judged |
| - | trail | bean | Growth Spurt | 4 | One bean, one second, and no gardener. | judged |
| - | trail | coat | Fresh Coat | 4 | Three colours, one stroke. Please do not sit on the sky. | judged |
| - | trail | ghosts | Day Trip | 4 | Hold on to the rope, everybody. Everybody! Who has the wrong side in front? | judged |
| - | trail | koi | Upstream | 4 | A brook runs after you, and two fish have an opinion about it. | judged |
| - | trail | pencil | Pencil and Rubber | 3 | One draws on the sky behind you. The other one tidies up. | judged |
| - | trail | penguins | Belly First | 4 | You left a slide of ice. Of course there is a queue. | judged |
| - | trail | shoes | Forty Sneakers | 3 | A caterpillar runs after you. Its last feet did not vote for this. | judged |
| - | trail | stitches | Mended | 3 | The sky had a tear. You had a needle. | judged |
| - | trail | train | Last Train | 4 | It runs on rails that are not there yet, and it is late. | judged |
| - | trail | tune | Catchy Tune | 3 | It is stuck in the sky now. Sorry about that. | judged |
| - | trail | washing | Washing Day | 3 | You flew through a garden. The garden noticed. | judged |
| - | trail | wool | Almost Got It | 3 | A ball of wool rolls off with you. Somebody wants it back. | judged |
| - | trail | words | Sound Effects | 3 | Everybody can read how fast you are. | judged |
| - | trail | zip | Unzipped | 4 | The sky was only a jacket. You left it open. | judged |
| - | steps | bloom | Bless You | 2 | Flowers grow where you walk. They are allergic to each other. | judged |
| - | steps | boing | Boing | 1 | Mushrooms, freshly sprung. | judged |
| - | steps | ducks | Duck Weather | 2 | Puddles where you walk. The ducks came with them. | judged |
| - | steps | ice | Thin Ice | 3 | Somebody had just got warm under there. | judged |
| - | steps | mole | Upstairs Neighbour | 3 | Somebody lives down there. Somebody works nights. | judged |
| - | steps | piano | Pavement Piano | 3 | You walk, it plays. Nobody said it plays well. | judged |
| - | steps | pillow | Five More Minutes | 2 | Soft underfoot. Please do not wake it properly. | judged |
| - | steps | sand | Building Permit | 3 | One foot, one castle, one very short king. | judged |
| - | steps | toast | Breakfast Is Up | 2 | Step, clack, toast. It lands on the good side. | judged |
| - | steps | town | Small Town | 4 | The houses duck when you come. Afterwards they have a word with you. | judged |
