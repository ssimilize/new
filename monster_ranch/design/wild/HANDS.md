# Hands: which input does which deed

Made by reading the code only. Nothing was run or played. Other sessions are editing these files, so line numbers can drift.

Paths are short: `home/Bar.luau` means `systems/home/src/client/Bar.luau`.

Words used here:
- **Prompt**: the one round button that shows over a thing when you are near. Tap it. Keyboard E. Pad Y. (`hud/World.luau`, `hud/init.luau:805`)
- **Ladder**: the four monster shapes at the bottom right. They are the four sizes.
- **Tray**: the small row of buttons at the bottom middle. A pad picks them with A. B goes back.
- A mouse does what a finger does, unless a row says otherwise.

## 1. What a finger does

### At home

| Deed | Phone | Keyboard | Pad | Code |
|---|---|---|---|---|
| Thing out of the bag onto the ranch | Stand on your ranch. Tap the house button beside the map. Tap a card on the shelf. It lands in front of you. | mouse | A on the buttons | `home/init.luau:394`, `home/Bar.luau:130`, `home/World/Build.luau:450` |
| Choose and move it | Tap a thing. Drag it. | mouse | MISSING | `home/World/Build.luau:876-970` |
| Turn it | Tap the chosen thing again, or the turn button. | mouse | turn button, only for the thing just taken out | `Build.luau:946`, `Bar.luau:303` |
| Put it back in the bag | The "away" button, or drag it to the bottom edge. | mouse | away button | `Bar.luau:275`, `Build.luau:955` |
| Copy it | Hold the finger still on it for half a second. | hold mouse | MISSING | `Build.luau:982` |
| Larger or smaller, while building | Choose it. Tap one of the four size pictures. Workplaces cannot. | mouse | A on a picture | `Bar.luau:173-226` |
| Larger or smaller, otherwise | Finger on the thing, slide up or down. You must be near. | R / F | R2 / L2 | `big/Touch.luau` |
| Make a new piece or workplace | In build mode tap the hammer button. Tap a card. | mouse | A | `Bar.luau:247`, `home/init.luau:358`, `work/init.luau:353-393` |
| Pay the giant's next step | Prompt (house) over his eye. Only when you can pay. | E | Y | `home/World/Place.luau:182-335` |

### Work

| Deed | Phone | Keyboard | Pad | Code |
|---|---|---|---|---|
| Start work (mill, garden, oven) | Ride the worker to the place. Tap the prompt over the place. | E | Y | `work/init.luau:229-272` |
| Set tonight's work | Tap the lantern at home. Drag a worker up or down. Tap the moon to end. | mouse | X opens, B ends. Dragging: MISSING | `work/Evening.luau:62`, `:106`, `:256` |
| Take finished work | No button. Walk near the table. | walk | walk | `work/init.luau:276-295` |

### Your monsters

| Deed | Phone | Keyboard | Pad | Code |
|---|---|---|---|---|
| Change size | Tap a shape on the ladder. | 1-4, mouse wheel | D-pad up / down | `mount/init.luau:1702-1733` |
| Ride another of the three | Tap the first flag, or hold any flag (top left). In the album tap Ride. | T opens the album | D-pad left | `hud/init.luau:655-671`, `hud/init.luau:786`, `friends/Screens/Album.luau:293` |
| Set a friend down | Tap its flag (second or third). | mouse only, no key | no key. Only Roblox's own UI selection (not tried) | `hud/init.luau:662`, `friends/init.luau:113` |
| Whistle it back | Tap the same flag. | mouse only | same | same |
| Get off and walk | Tap your own hero while riding. No button says so. | C | L3 | `hero/Wheel.luau:61-76`, `mount/init.luau:1721` |
| Get on again | Tap your monster, or tap the ladder. | C, or 1-4 | L3, or D-pad | `mount/init.luau:546`, `:1608` |
| Climb on behind a friend | Tap the friend, or the prompt. Jump gets off. | E | Y | `mount/init.luau:526`, `:611`, `:1216` |
| Lend a friend light | Slide up on the friend. | R | R2 | `big/Touch.luau` |
| Feelings (wheel of eight) | Rest a finger on your hero. Or tap your monster while riding. | G | R3, B closes | `hero/Wheel.luau` |

### Fights

| Deed | Phone | Keyboard | Pad | Code |
|---|---|---|---|---|
| Start a wild fight | Wait for a wild one to bow to you. Then tap the prompt (ring). You cannot start it first. | E | Y | `wild/init.luau:346`, `ring/Doors.luau:67` |
| Answer (four bodies) | Tap a ladder shape. | 1-4 | D-pad up / down | `ring/init.luau:64` |
| Nose to nose | Tap anywhere. | any key | any button | `ring/init.luau:81-92`, `:408` |
| Hop to another monster | Tap a felt picture, bottom middle. Only with two or more. | MISSING (mouse only) | MISSING | `ring/Bar.luau:89-153`, `hud/init.luau:765` |
| Use its power | The power button. | Q | X | `ring/Bar.luau:44`, `powers/init.luau:253` |
| Run away | Pull the ribbon, top left. | mouse only | B twice | `ring/Bar.luau:70`, `ring/init.luau:400` |
| Hold the wild one | Rub or hold on its body. It also helps itself after 9 seconds. | Space, arrows | A, left stick | `hold/init.luau:60-135`, `hold/shared/Touch.luau:289` |
| Let go early | MISSING. It ends by itself within 20 seconds. | - | - | `hold/shared/Touch.luau:23` |
| Give it a treat | A food picture between the two answers. Only the first time, and only its favourite. | arrows, Enter | pick, A | `hold/Choice.luau:202-269` |
| Keep its Big, or give it back | Tap the hand, or the heart. | arrows, Enter, Backspace | pick, A, B | `hold/Choice.luau:202-269` |
| Join a stranger's fight | Prompt (two friends) over the fight. | E | Y | `ring/Doors.luau:101` |

### Out in the world

| Deed | Phone | Keyboard | Pad | Code |
|---|---|---|---|---|
| Use a power | Power button above the ladder. It goes where you look. | Q | X | `powers/init.luau:253-352` |
| Into a mouse hole | As a kitten, tap the prompt (paw) over the hole. | E | Y | `tasks/Kinds/Hole.luau:277`, `tasks/init.luau:144` |
| Out of a mouse hole | Pull the ribbon, upper right. | Backspace twice | B twice | `hud/init.luau:329` |
| Into and out of the Hollow | No button. Walk in as a kitten or cat. Walk to the end to leave. | walk | walk | `hills/Cave.luau:178`, `:304` |
| Pull at a Hill | While it laughs, hold a finger anywhere. | hold E | hold X or R2 | `hills/init.luau:105-159`, `:335` |
| Call a Hill (three notes) | No button. Stand a different size on each of the three stones before the first goes out. | walk | walk | `hills/Chord.luau:68-137` |
| Take a cloud | As the largest size: hold a finger on it, or the prompt. | hold mouse, E | Y | `clouds/Touch.luau`, `clouds/init.luau:223` |
| Let it drink | No button. Carry it over water or colour. | walk | walk | `clouds/server/init.luau:248` |
| Wring it | Tap it, or the prompt, or jump. | E, Space | Y, A | `clouds/init.luau:181`, `:415` |
| Go to bed and dream | Stand still 4 seconds with two or more monsters. Tap the moon prompt. | E | Y | `dreams/Bed.luau:127-162` |
| Jump into a friend's dream | Prompt on the dream bubble. | E | Y | `dreams/Bed.luau:108` |
| Wake up | The house button, upper right. | Backspace twice | B twice | `dreams/init.luau:214` |
| Ring the Suction Night bell | Prompt (moon) at the bell of your ranch. Only once nights are open. | E | Y | `night/init.luau:129-185` |
| Pull light at night | Drag from a glowing thing to another. | R / F | R2 / L2 | `night/Pull.luau` |

### Eggs

| Deed | Phone | Keyboard | Pad | Code |
|---|---|---|---|---|
| Pick up an egg / put it back | Prompt on the egg / on an empty cradle. | E | Y | `nests/World/Nest.luau:202`, `:253` |
| Put it in a bed, pour a jar on it | Prompt on a basket or a jar. | E | Y | `nests/World/Nest.luau:267-320` |
| Open an egg | Prompt (heart). Then tap to crack it. | E, then Space | Y, then A | `nests/World/Nest.luau:195`, `nests/init.luau:301`, `nests/World/Hatch.luau:341` |
| Let two friends have an egg | Heart prompt at an empty cradle. The game picks the two. | E | Y | `nests/World/Nest.luau:242`, `nests/init.luau:178-216` |

### Other people

| Deed | Phone | Keyboard | Pad | Code |
|---|---|---|---|---|
| Ask for a swap | Prompt (gift) over a player within 18 studs. | E | Y | `folk/init.luau:269-303` |
| Accept it | The other one taps the same prompt. | E | Y | `folk/init.luau:288` |
| Wave it off | The cross in the tray, or just do not answer. | Backspace | B | `folk/World/Blanket.luau:135-243` |
| Ask for a duel | MISSING. The only way: both tap the same lantern on a land's square, from its date on. | E | Y | `folk/init.luau:195-214` |
| Accept or wave off a duel | Written (ring prompt) but it can never show, as nobody can ask. | - | - | `ring/Doors.luau:140` |
| Join a friend's giant walk | No button. Stand on their ranch when he gets up. No way on was found once he walks. | - | - | `walk/init.luau:57-70`, `design/wild/home/TOGETHER.md:168` |
| Choose where your giant walks | Stand one second on a cushion beside your gate. | walk | walk | `walk/Pads.luau:56-94` |
| Visit a player's ranch | No button. Walk there. The map's house only takes you home. | walk | walk | `hud/Screens/Map.luau:168` |
| Leave a present | MISSING. Only a one-sided swap, with both there. | - | - | `folk/World/Blanket.luau` |
| Hide or block a player | MISSING in the game. Only Roblox's own menu. | - | - | `hero/shared/Feelings.luau:10-22` |

### Shops and menus

| Deed | Phone | Keyboard | Pad | Code |
|---|---|---|---|---|
| Open the bag | MISSING. There is no bag page (on purpose). | - | - | `bag/init.luau:2` |
| Wardrobe at home | Prompt (hanger) beside Gulp. He comes after the first thing stands. | E | Y | `hero_studio/Visit.luau:48-75` |
| Wish something from the tailor | In the wardrobe, the eye button on a piece. | mouse | A | `hero_studio/Screens/Studio.luau:1353` |
| Buy from a tailor or the star shop | Prompt at the shop door. Tap a picture. Tap the sew button. | E, mouse | Y, A | `hero_studio/Shop.luau:96`, `hero_studio/Screens/Tailor.luau:95` |
| Put it on | Happens by itself after sewing. Later: tap it in the wardrobe. | mouse | A | `Tailor.luau:112` |
| Buy for Robux | Switched off on purpose. | - | - | `content/Release.luau` (CLOSED) |
| Open the map | Map button, top right. | M | D-pad right | `hud/init.luau:779` |
| Book, photo, settings | Buttons beside the map. | mouse | A (not tried) | `hud/Screens/Map.luau:245` |
| Take a photo | The shutter button. | Enter | A | `hud/Screens/Photo.luau:233`, `:295` |

Not listed: press stones and sew at the hem. Both are known to be unbuilt.

## 2. What nobody can do yet

The 31 folders have 113 actions.

Actions that no input reaches:
- `friends.Dress`: nobody can put a coat or a hat on a monster. **friends** (the album).
- `work.Rest`: nobody can take a monster off a workplace. **work**.
- `ring.Duel`: `Ring:Ask` exists and nothing calls it. So nobody can ask a player for a duel, and `ring.Accept` is dead too. **ring** (a prompt over a player, as swap has).
- `night.Shrink`: `Night:Shrink` exists and nothing calls it. Pulling the light to yourself does the same, so nothing is lost. **night**.

Half reached:
- `hold.Treat` with a monster's id: nobody can give their own monster a treat from the basket. **hold** or **friends**.
- `home.Visit`: the phone only ever asks to go to your own ranch. **home** or **hud**.

Deeds that are MISSING:
- Open the bag. **bag** / **hud** (or the design must stop saying "bag").
- Let go of a held wild one early. **hold**.
- Ask for a duel. **ring**.
- Leave a present for somebody who is away. **home**.
- Hide or block a player. The design puts "Hide" on the feelings wheel (`design/wild/NUMBERS.md:301`). The wheel has no such sign. **hero**.
- Also promised there and not found: a "help!" sign on the wheel (**hero**), and a setting for who may ask you (**settings**).
- Get onto a friend's giant once he walks. **walk**. (Least sure: a high jump or a flight might do it.)

Missing only without a finger:
- Pad: choose, move or copy a thing in build mode. **home**.
- Pad: drag a worker at the lantern. **work**.
- Pad and keyboard: hop to another monster in a fight. **ring**.
- Pad and keyboard: set a friend down and whistle it back. **hud**.

## 3. One tap, two meanings

| Where | The two meanings | What wins |
|---|---|---|
| On you and your monster, riding | On the hero: get off. On the monster: feelings wheel. | Where the finger is nearer. The hero has a thumb's extra width. A thing in front beats both. (`hero/Wheel.luau:61-133`) |
| Your monster | Riding: feelings wheel. On foot: get on. | Whether you ride. |
| Key E | The prompt, and the nearest touchable thing (lantern, mood post). | Both happen. Only the power uses `Touch.Keep`, and only for pad X. (`core/client/UI/Touch.luau:452-470`, `hud/init.luau:805`) |
| Pad X | Power, and the nearest touchable thing. | Power when ready. Else the thing. (`powers/init.luau:344-352`) |
| Near a laughing Hill | E, X and R2 pull. They are also prompt, power and grow. | Only pulling. (`hills/init.luau:118-136`) |
| Any finger while a Hill laughs | Pull, and also walking or looking. A tap on an itch spot also scratches. | Both happen. (`hills/init.luau:346-355`) |
| Fight, nose to nose | A shove, and whatever you tapped. | Shove. (`ring/init.luau:64-92`) |
| Two things in reach | Only one prompt is shown. | Highest rank, then nearest. Swap ranks low (12), so a villager (28), a camp (27), a cup lantern (24) or an egg hides it. (`hud/World.luau`) |
| Build mode, on a thing | Tap: turn. Hold: copy. Drag: move. Drag to the bottom: back to the bag. | How long and how far the finger went. (`home/World/Build.luau:934-994`) |
| A cloud | Tap: bat, or wring if you carry it. Hold: take or let go. | Time (a third of a second). (`clouds/Touch.luau`) |
| A friend | Slide up: lend light. Tap: climb on. | Slide or tap. |
| A flag, top left | First flag: album. Others: set down or whistle. Hold: album. | Which flag, and how long. |
| At night, on a glowing thing | Pull light, or slide it larger. | The night. (`night/init.luau:468-476`) |

## 4. Decided (lead, 24 Dec, 20:30Z)

Rule for all: a deed that a finger can do has a key and a pad button too, and the tray at the bottom middle is where pictures to choose from appear. Never a page for one choice.

| Gap | From now on | Who |
|---|---|---|
| Let a held wild one go early | The ribbon of the fight stays while it sits in the hands: pull it = it hops off, no hard feelings, half a treat's stars | ring |
| Hop to another monster in a fight | Keyboard Z and C, pad LB and RB; the felt pictures show the letter | ring |
| Set a friend down, whistle it back | Keyboard F2 and F3 (the flags show them), pad LB and RB outside a fight | hud |
| Everything one does with another player | **One** prompt over a player: her own face. A tap opens the tray with at most four pictures: gift (swap), ring (a play fight, `Ring:Ask`), saddle (come up behind me), ear (hide). It ranks above egg and lantern, below a villager with a wish. The other one gets the same picture and taps it | folk builds the prompt and the tray, ring the answer to a play fight, hero the ear |
| Take a worker off | The prompt over a workplace that has a worker shows the worker's face: tap = it hops down and comes along. A different one ridden there swaps with it | games (`work.Rest`) |
| Coat and hat on a monster | In the album under Ride: a hanger; the tray shows the coats and hats she has, tap = on, tap again = off. At the washing line: tap a nightcap = it sits on the lead's head | wild (`friends.Dress`), home |
| Own monster a treat | In the album the bowl beside the hanger, the tray shows the three treats it likes best of those in the basket. Sharing by hand from the ground stays | wild (`hold.Treat`) |
| Go and see somebody's ranch | On the map every ranch has the face of its owner; tap = `home.Visit`. Friends of Roblox first | hud |
| A present for somebody who is away | The letterbox at the gate (step 7): prompt, the tray shows the last six small things she has; one a day for each ranch | home |
| Up to a giant who already walks | His tail trails on the ground: touch it, and it lifts her onto his back | hills |
| Pad in build mode | Left stick walks, right stick moves the thing in front of her on the grid, A sets it down, X turns, Y copies, B puts it back into the bag, LB and RB choose the thing next to it | home |
| Pad at the lantern of the evening | Left and right choose the worker, up and down drag it, A lets go | games |
| Help! | One of the eight signs: the paw held up (`NUMBERS.md` 21.18), key 6 of the wheel; by itself when a fight has lasted longer than a minute | hero |

Meant like this: no bag page (things lie on the shelf, in the album, in the wardrobe, where one uses them), no button for walking on and off a giant at home, none for calling a Hill, a wild one always bows first.
