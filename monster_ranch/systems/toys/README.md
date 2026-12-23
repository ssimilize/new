# Toys: food from the hand, things to throw, hats for pets, trails

What a player does with one thumb between two flights. Nothing here is needed, nothing is lost, nothing costs money.

**The hand.** `Toys:Play("toy" | "food", id)`: the camera goes down to the pets, the nearest four come and sit in a half circle, and the
thing is big before the lens. Whatever of the ranch stands between the lens and the ball is not seen while she plays. Kittens: the lens goes close; horses: it steps back.
- Balls (nine, two more of the seasons) and a disc: touch the grass and it flies there; the nearest runs, two more run after her, she brings it back and the count
  pops up. Jelly bounces, wool rolls, the balloon and the moon float, a snowball, a paint ball and the bomb burst on whoever stands there.
  Now and then a giant leaps over the fence onto the ball, and everything flies.
- A feather on a string, a spot of light: pets creep after the finger and pounce.
- 27 foods: pull it to a pet. Every line loves one for ever (`Decor.Rules.favourite`: the first time brings a heart), refuses some: out it
  comes, and somebody who likes it eats it. A giant gets an apple as big as a car.

**The basket** (`Toys.Basket`): food, toys, hats, trails as they look. A hat is tried on by a pet of your own; one hat fits all pets at every size
and all may wear it at once. Prices are hearts (`content/Toys.luau`, `content/Trails.luau`). The first hat of a world comes with its full page.
Hats and balls of a season (`SeasonHats`, `SeasonToys`) have no price: they are found on the road of `Season` and then lie in the basket like all others.

## Contract
| | |
|---|---|
| `Buy{id}` -> `{hearts}` | toy, hat or trail; asked twice it costs once |
| `Wear{line, hat or "none"}`, `Trail{id or "none"}` | free, as often as one likes |
| Save, version 1 | `toys hats trails = {[id]=true}`, `worn = {[line]=hat}`, `trail = id or false`, `pages = {world number}` |
| Server API | `Toys:Give(player, id, why) -> boolean`, `Has`, `Worn` |
| Client API | `Toys:Open(tab?)`, `Play(kind, id)`, `Buy`, `Wear`, `Trail` |
| Cues | `Playing(on)`, `Threw(id)`, `Fetched(line)`, `Ate(line, food, taste)` |
| Others see | hats in `global.Ranch.plots.p<n>.hats`, the trail through `Flight:RegisterTrail` |

Food is `Decor.Treat` (it needs the hearts). Pets are borrowed from Decor's cast, so she is never in two games; the seesaw gets everybody
back in the same frame.

## Files
`client/World/Hand` camera, finger, thing before the lens; `Ball`, `Lure`, `Meal` what pets do with it; `Crew` who plays along; `Aim` finger to
grass; `Hats`; `Screens/Basket`. Models: `src/shared/Works/<world>.luau`, read when one of them is made (`Kit/index.luau` has only their names: `lune run systems/decor/tools/names`), how they must look `LOOK.md`, looking at them `look.sh`.

A new food, toy or hat is a row in `content/` with two translations in `Text.luau` and a recipe. Without a recipe the laughing ball stands in.

## Seen and proven
`python tools/shot.py toys/toys_play --strip 3 --size 568x320`; specs `toys`: prices, cheats, lost answers, the way of every ball, all
games played through by finger on 568x320, ten rounds without a leak, under 1 ms a frame in the mock.
