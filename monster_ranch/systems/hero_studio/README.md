# Hero studio

Where a player makes, collects and shows their own hero. Looks only: no piece changes weight, height, stars or luck.
Gulp, a hungry wardrobe, eats what one takes off and spits out what one wants.

## What there is

| Part | File |
|---|---|
| Pieces: every `systems/hero*/src/shared/Wear/<slot>/<id>.luau` is one, found by itself; a broken file is left out with a warning | `shared/Rows` |
| Slots, pages, sets | `shared/Slots`, `shared/Sets` |
| The look as data and as a code to share; `Look.dress` makes what `Hero.New` takes | `shared/Look`, `shared/Numbers`, `shared/Colours` |
| Owning, prices, parcels, wishes (pure rules) and their numbers | `shared/Rules`, `shared/Config` |
| Actions, saving, `Give`, `Has`, `Code`; the row of the stage | `server/init`, `server/Show` |
| The place behind the screen and the living wardrobe | `client/Room`, `client/Gulp` |
| Photos of pieces on one's own hero, on clothes lines; on the motion page they move | `client/Portrait`, `client/Photo`, `client/Line` |
| The fashion show and the photo studio, over the same room | `client/Film`, `client/Shoot` |
| Dances, poses and the awakening on the ranch: a strip that a tap on oneself opens | `client/Moves`, action `Move`, event `Moved` |
| Ways to pose, stand, go, fly and dance as rows | `shared/Motions` (their movement: `packages/Wear`) |
| Studio, first visit ("Who are you?"), unpacking a parcel | `client/Screens/` |
| Parcel in the flight, button on the ranch, stage on the plaza | `client/Sky`, `client/Hud`, `client/Show` |

## Two games, one studio

`content/Release.Set` decides; at run time the server asks `ctx:HasSystem("Bag")`, the client `ctx:Get("Bag")`: only the open world has a bag.

| | Old game (`sky`) | Open world (`wild`) |
|---|---|---|
| Where pieces come from | `server/Parcels`: parcels, hearts | `server/Wild` and the table `content/Wardrobe.luau` |
| Way in | a button on the ranch | Gulp at home (`client/Visit`): hops in on the first evening after the story step `place` |
| Dances and poses (`client/Moves`) | a strip at the lower edge | the `tray` of hud, 190 wide, only while it is open; on foot and on a monster. The middle of the wheel of feelings (hero) opens it: `HeroStudio.Moves:Toggle()` |
| Look of the screens | `core/client/UI` | the cloth kit (`client/Cloth`: same names and options, so a screen is written once) |
| First visit | three questions | four: face, hair, clothes, colours; one begins as the person `Look.born(userId)` threw |

**A new piece needs a place**: a word in `content/Wardrobe.luau`. `lune run systems/hero_studio/tools/census` (ten seconds) prints what has none; the
spec `wardrobe` fails on it. `row.way` is the way of the game that runs, `Rows.From[source]` the pieces of a source in their order.

**The tailor** (`client/Screens/Tailor`, opened by `HeroStudio:Tailor(land)`): the next piece of each of his sets on a line, tried on for nothing, sewn for the stuff of
his land. **His shop** (`client/Shop`, drawn by `client/Booth`, things in `shared/Kit/tailor.luau`, `tack.luau`, `pinch.luau`) stands in the street: one walks in and sees oneself on three reels
of thread, each doll with the own face and hair in one of his outfits; inside, `Room` has his shop around her in place of Gulp. A tailor is a row in
`shared/Tailors.luau` (place, things, rig of the folk; `Folk:Body` moves him) and stands there from then on. So far:
Toon has Snip, a bird whose face is a pair of scissors (button and umbrella); Plush has Tack, a hedgehog whose spines are pins (cushion, blanket,
bobble hat); Jelly has Pinch, a crab whose claws are scissors (biscuit, shell, a jellyfish asleep). `tools/place` finds where a shop has room.
Scenes: `hero_studio/wild_shop`, `wild_tailors`; spec `client_shop`.

**Decided here**
- Saved outfits are short codes. `Look` keeps one reader per version of the format for ever (`READ`); a new format is a new
  VERSION with its own reader. `look.spec` keeps codes of 24 Dec 2026 as text. Outfit places are filled on joining.
- A piece lane wear has not sewn yet may have its place already: `Wardrobe.COMING`. It is shown nowhere, and the spec says when it has to leave that list.
- The tailors sew one piece a day for a player, all of them together, the shop sells one a week (NUMBERS.md 20); the first is there at once, up to three wait, counted from the first visit (`Rules.hands`). Everything may be tried on at any time; the hands on his sign show how many he sews.
- Others hear of a new look at most once a second, the last one wins.
- What the game must know of all 550 pieces (name, set, tier, ...) stands in `shared/Index.luau`, written by `lune run systems/hero_studio/tools/index`; a piece itself is loaded when somebody wears it. After a new or changed piece: run it (spec `index`). A file that is not in it yet is read as before, only slower.
- What a champion wears she can win from him: the first time the very piece he has on (Toon, Jelly, Plush), under the turned rule of a week his second one. The first win at a camp fire is the scarf "One More" (source `camp`).
- Trying on costs nothing, also not her own hat: under a borrowed piece the studio remembers what she wore there of her own, and that goes to the hanger (`shared/Hers`). Of a set that is partly borrowed only the pieces she owns stay on; her other colours and her fabric stay. A friend's code is meant: its colours stay, borrowed pieces do not.
- A piece she wins is a card of the hud with one button (`Hud:Gift`, `client/Won`). Bought ones have none: she sees herself in them. Unworn ones sparkle in the wardrobe also on another day (`fresh` in the save).
- The mirror sells only what lies in the window of the shop today. A wish is offered only for what is made at a place that stays (tailors): it puts a mark there (`client/Wished`). For all else the card says who has it, and has no button.
- Chester's shop shows its six pieces on her in pictures on the hooks, not on dolls: six more heroes would cost too much (`Tailors.ById.shop`).
- Who one is costs nothing: skins, colours, plain faces and all natural hair are free.
- The first friend of a family teaches a face; each of the 27 Hills gives one thing for the back; a dream gives a piece for every three floors *done*.
- Aura, entrance and awakening of a set come by themselves when the rest is there.
- The dolls keep her own hair and face: she is to recognise herself. They are only on her screen.
- Until the shops of the folk stand, the mirror sells what they will have (1000 stars a look). A tailor sews only in his land.
- No picture, film or stage says the name of the account: under her stands the set she wears, or the rarest piece (`Shoot.title`).

## How pieces are found in the old game

- Parcels in flights 2, 5, 10, 17 and 26, then two a day; up to six wait for somebody who was away. Never by chance, never
  a duplicate: the wish first, then the set nearest to whole. The piece that makes a set whole waits for ten parcels if
  others can fly (`Config.WHOLE`).
- Hearts of the ranch, a finished set, every tenth piece found (a pose; what everybody has from the start does not count), and `HeroStudio:Give(player, path, why)`.
- Everything can be tried on. What is only borrowed is not saved.

## A new piece

1. Put the file into `Wear/<slot>/`. It is in the studio, the book and the parcels.
2. `lune run systems/hero_studio/tools/numbers` gives it a number, so that codes stay short. Without one it still works.
3. `lune run systems/hero_studio/tools/words` prints names without Spanish or Portuguese; they go into `shared/Text`.
4. `client_pages`, `client_pages2` and `client_pages3` tap every piece in the studio.

## Trying on is play

- A tapped piece flies from its photo to her (`fling` in `Screens/Studio`), what she had on flies into Gulp; then `Room:Try` picks the scene for its slot. Four and five stars: `Room:Moment`, once a visit to the game.
- `Room:Poke(point)` says what a finger touched and lets her answer; `Room:Turn` counts the rounds.
- **Colours of its own**: `look.paint = { [slot] = { main, second, accent } }` for clothes and the back, at most eight. It stands behind the end of the list in the code, so old codes read as before. `Look.dress` turns it into `paints`, `Wear` uses them while it sews this piece. Another piece in the slot: the colours of all again.
- **Fabrics** (`shared/Fabrics`, painted by `packages/Wear/Stuff`): the slot `fabric` is for all her clothes, `look.paint[slot].fabric` for one piece with colours of its own. In the code the second kind stands behind a second end of the list. `client/Swatch` paints the cushions in the paint panel, all in one picture. A new fabric: a rule in `Stuff`, a line in `Fabrics`, then `tools/numbers`.
- **The colours of a photo** are the paint as it is (`Fill.exact`, `Make.get` without `live`): in the world a baked picture is painted darker and yellower, because the sun there is stronger than white. In a photo that looked like dust. The lamp of a photo is full white for the same reason.
- **A cone of light never lies before her** (`Show`, `Room:Moment`): it bleaches skin and white cloth. On the plaza its foot moves with the eye of whoever looks, and it is out while she awakens.
- **She is never behind the buttons**: what sticks out has a view of its own in `Room` (`back`, `hand`, `friend`), with `side` = studs she makes room.
- **Same figure, sewn once**: `Look.shape(look)` is the code without effects and movement; looks with the same one share `hero.shape`, and `Hero.Make` makes them once.
- `Room:Alone(true)`: Gulp goes down through its stage, for a picture without it.
- **The frames** (`Shoot`, `FRAME` and `LOWER`): the camera stands lower while a table covers the lower end of the picture, and for the paper of a frame; a second tap on the round button of a table puts it away and shows the whole picture.
- **A director** (`room:Direct(film or shoot)`) says where she stands and what the camera sees; nil gives the room back. The sky is borrowed with `Stage.Light:Which()` and given back.
- **What she holds and who is with her** (slots `hand` and `friend`, built by lane hero, design/HERO.md 5e and 5f): a tapped one has a scene of its own (`tryhand`, `tryfriend`); a finger on it lets her use it (`Room:Poke` says "hand" or "friend"), with the `sound` of its row. Both have a view of their own (`hand`, `friend` in `Room` and `Portrait`): she moves aside, so that the thing hangs clear of buttons and card. On the ranch it comes first in the strip (`client/Moves`): never "on" like a dance, as often as one likes, and everybody sees it (`Move` with `hand/..` or `friend/..`).
- New pieces wear a spark until they were tried on (`HeroStudio.Fresh`); the star button goes round: all, mine, near, new.

## Proofs

`lune run systems/hero_studio/tools/pace -- hour` and `-- week` play the real servers.

**The stage on the plaza.** Who stands up there is filmed from close and low in a slow half circle; on the screen are only "Step down" and the
hearts. A heart flies from the hand that gave it (`stage.from`). The awakening comes by itself, at the start and with a heart. The button or five
studs of walking end it, and the camera, the HUD and the character come back.

**Photos.** Until one is drawn its card shows a head in the shade. `Portrait` keeps the last 40; `Portrait.ahead(list)` makes what will be asked next
(the first visit does so for every answer one may give, and `HeroStudio:Ready()` for its first question). She always wears a top and trousers.

Specs: `look server show sets wardrobe wild client_wild client_wildpages client_wildwords client_tailor client_visit client_shop client_won hers index` (`sets` compares names and ideas with design/hero/sets.json and anime-sets.json), and `client_first wear play moves hangers pages pages2 pages3 parcel photos fit sky show rounds words story`.
Scenes of the open world: `hero_studio/wild_studio`, `hero_studio/wild_first`. Of the old game: `python tools/shot.py hero_studio/studio_tour --size 568x320 --strip 2` (also `_first _unpack _show _hair _sets _try _motion _film _photo _friends _fabric _hand _friend`); in a scene `play.slot(id)` finds a kind behind the arrow and `Gallery.wear(server, player, save, { set, first, more })` dresses her: show her in a set, not in the clothes of the first day.

## Not done

- A portrait costs about 0.35 s of work on this PC, nearly all of it her hair, and half of that is one piece (`Wear.dress`) that lets no frame pass.
  Painting it smaller saves nothing (128 instead of 256 pixels: the same). So the portraits are made ahead, not smaller.
- The shutter, the frame time of twelve dancing heroes and of the moving photos are not measured on a phone yet.
