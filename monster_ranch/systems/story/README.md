# Story

The first minute, nine footprints, the hearts of the lands, Baron Most.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section story. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`. Every place, time and number: `src/shared/Config.luau`.

## What the player sees

- **Minute one** (`client/Minute`): she rides a friend as tall as a hill and steers from the third second; what is in the way flies aside. A
  thief
  with a vacuum cleaner on his back sucks the hill small in three pops. A kitten sneezes in her hands. One light, and she has a horse.
  The way of the ride is `shared/Ride`, pure and tested; who does nothing gets there as well, who knows it already holds Skip. The eye
  (`Minute/Flight`) begins in front of her face and ends in the ring of drums behind her ears, the only free place on her; he sits on the tip
  of her crown, so one sees him from both sides. The finger of light on the glass and the four silhouettes are the hud's.
- **What his bag loses** (`client/Trail`, `client/Hop`): gold in two rows to the bridge. The short one goes over a bale that throws a horse
  over by itself, and whoever taps while she rises (`shared/Over`) goes through a ring; the long one goes through a puddle.
- **The bridge**: somebody large sits on it. A written fight that cannot be lost, then it comes along, whatever the ring or the hands answer.
- **The beginning is said in words, one line at a time** (`shared/First`, `client/Path`, 27 Dec 2026): tap the horse, catch your first monster, tap
  it and it gets your light, go to your hideout, build something, catch one more. What is done gets a tick. Until then nothing else calls: no Hill, no
  cloud, no cap, no pins. The hideout lies in sight of the bridge; there a card with one button gives her the first thing, for nothing.
- **After that nobody is told where to go.** When she stands for ten seconds the gold light on her shoulder flies a little way ahead and comes back
  (`client/Spark`). Where to is `shared/Pull`: the beginning first, then the awake hill, then the next thing of the evening, then whatever is near. It
  holds on to that one goal (`shared/Lead`) until she is there, stands over it, shows the body or the spot with a finger, and dances
  round her when it is done. What she has stood before for more than a minute does not call again today. When nothing has been new for
  a minute it goes where something is: a game she has never played, a family she does not have, an empty page of her book (`page`), here
  first and then in the other lands (`server/Ahead`). One new family a day as long as the land lacks a heart; after that every one is welcome.
- **Who has something to settle with her sees her first** (`server/Greet`): it turns, hops, and the match begins when she walks up to it.
- **All her light into the first friend** (`server/Pour`, `client/Pour`): Mama lands on its head as a kitten. A tap on a size is a size
  and nothing else; Mama takes her up again once nobody has tapped for a while.
- **Hearts are flowers**: ten beds in ten colours on the back of the sleeping dog (`client/Bloom`), so one counts them from anywhere.
- **What the Baron did to a land**, one story each, and her own: the same mill is still small for the player beside her.
  - *Toon* (`server/Toon`, `client/Washing`): the biggest underpants of the world. Three ropes and one wind, then the lights back to the mill.
    Afterwards it strikes every third hour.
  - *Fluff* (`server/Fluff`, `client/Lambs`): twelve sheep as small as snowflakes in the fur of the cat. They have to be counted, and that is
    how everybody falls asleep. They jump again every evening at seven.
  - *Painted* (`server/Painted`, `client/Lion`): a lion who is still a pencil drawing. She is the brush: wet from the orange pan, his mane as a
    house, his whiskers as a horse, his eyes as a kitten. (The page says paws and tail; in the land there is only his head.)
  - *Plush* (`server/Plush`, `client/Seam`): a cat with a ball as large as a hill. She brings it with the thread in her hand, a kitten under
    each clap of the paw, sews a star around the hole and pulls it shut. From then on the cat chases a ball as small as a kitten.
  - *Jelly* (`server/Jelly`, `client/Bay`): the sea is in a bathtub, and what made it large is in a bath duck as tall as a hill. A cherry
    for the plug hole, three cushions up to the hat of the duck (`shared/Hops`), the tub on her back without galloping, and the sea
    unfolds. In any order; with an open hole it runs out and is back in its tub.
  A land that is still folded up (`Lands.open`) has no story yet.
- **What stays for ever** once it is put right, for her alone; whoever has not done it sees the land as it was:
  - *Toon*: noon again in the street, the sunflowers stand up in a wave, and a rope hangs where the pants were.
  - *Plush*: the needle stands in the patch and holds a rope. A loop of the thread opens the patch: one hops in and is in the lining
    (`Plush:Under`). A picture of the friend who led her is sewn in (`done.keep_<line>`).
  - *Jelly*: the bay is full and bounces (`Place.bay`). The whale swims round in it, where the clock says (`shared/Belly`), so friends meet the
    same one; one rides in at her mouth, past twelve ribs that light up and sing, and out at the back (`client/Whale`).
  - The ropes are one thing (`shared/Swing`, `client/Swing`, `server/Swings`): bite, swing, jump to let go. For a kitten or a horse.
- **The first footprint** (`client/Print`): with eight hearts the lake is as smooth as glass, and somebody is in it who is not on the shore.
- **The other footprints** (`client/Treads`, one show each): three places that want three bodies at once, and then one sees whom it belongs
  to.
  Jelly's pond dances (`Pond`), Plush plays hide-and-seek (`Pool`), Foil has itself measured (`Tub`), Clay looks at itself (`Puddle`),
  Painted dips a finger (`Plate`), Fluff cannot sleep because of a pea (`Pea`).
  In each of them somebody enormous gives a little of its Big away, and nobody says to whom.
- **The first photo** is a memory of the whole team (cue `Hud.Photo`).
- **The eye** (`client/Eye`): the hill opens its eyes, looks at her, then at the light on her shoulder, is glad, and goes one step west.

## Decided here

- The story gives nothing itself. It counts what other systems tell it, and `Seen` is only for films.
- A land's story is a module with `Do`, `Step` and `Gone`, and one action `Do { id }` that goes to the land she stands in.
- A wrong body gets no answer: no red, no text. The prompt simply asks for the right one and changes her with the same tap.
- Full hands empty themselves before a great moment (`server/Purse:Take`): the light in the story's things comes back to her first.
- What she carries is known on both sides, also over a border: the thread and the tub slip out of her hand, and she hears it.
- Nothing can be lost. Lambs she carries away are in the fur again; whoever gives up as the wind has its lights back.
- A film that takes her hands away lasts 6 seconds at most; that is only the eye.

## Checks

- Rules alone, some seconds: `story`, `toon`, `fluff`, `painted`, `plush`, `jelly`, `prints`, `ride`, `over`, `hops`, `pull`.
- The first minute on the real client with a phone's screen: `film_*`. `film_cover` starts under the cover of the game, `film_frames`
  looks whether what a cut is about is in its picture. The rest of the evening in the same way: `phone_*`.
- Pictures: `preview/*.scene.luau`; `first` is the whole first minute, `models` what the story builds, near.
- Behind the light only: `lune run scripts/evening -- --follow --minutes 45 --days 2`. Every goal has to end in something she sees; what
  does not is listed with its reason.
- The whole evening with the bot's diary: `lune run scripts/evening`. It keeps the player after every step, so a fault is tried again
  alone: `-- --from pocket --to place`.
