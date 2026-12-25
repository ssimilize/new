# What people may do to each other (D166, lead, 25 Dec 2026, 01:25Z)

From `previews/reports/roblox_rules.md` (two tables: A what Roblox asks, B what one child can do to another). The rule behind all rules here:

> **Whoever does not want somebody has one press for it, the server keeps it, and it stays so.**

## 1. Hiding is one wall, and it stands on the server

`Hud:Hidden(a, b)` (both ways, blocked on Roblox counts too) is asked in the SERVER function of every action that names another player. A refusal is the
ordinary "not now": nobody learns that she is hidden. One topic `Hud.Hid { by, who, on }` goes out when somebody hides or shows; whoever holds something
between the two ends it at once:

| Who | What ends when she is hidden | What is refused from then on |
|---|---|---|
| **home** | her invitation (with the last ten minutes undone, as un-inviting does), her light at my gate, her blanket, her picture on my wall is taken down (it comes back with "show") | letterbox, light, blanket, coming in |
| **body** (mount) | the ride: she slides down gently | climbing up |
| **folk** | a running swap, a question that waits | swap, play fight, ride |
| **ring** | nothing in the middle of a fight; no second one | joining my fight |
| **night** | an invitation for tonight | the knock, the call; a hidden one never uses up somebody's quiet time |
| **hud** | cards, faces, the way to me | "come", appearing beside me; "show" brings back ONE face from a row of faces, not all |

## 2. "Who may ask: nobody" means nobody

It holds on the server and it holds for coming as well: nobody climbs up, joins my fight, appears beside me or knocks. Default: friends come without
asking, everybody else asks. After three no to the same person: quiet from her for this day.

## 3. Out is out

Whoever was put out of a home stays out until the next real day or until invited again (**home**). A rider gets down when I turn into a kitten, when I hide
her, and when I press her face and choose "down" (**body** with **hud**): she slides down a tail and laughs, nobody is thrown.

## 4. Words

- A monster's given name is only ever seen by its owner; everybody else reads the family's name. When it is swapped or given it loses that name
  (**wild**, **folk**). So no child's text reaches another child.
- Naming: one saved clock of 60 seconds for all monsters together, counted on the server. The filter runs when it is given and when it is loaded; if it fails, the
  family's name stands there.
- Cards between friends carry no "!" or "." at the end in any language, one clock of ten seconds for all of them (**hud**).
- "JACKPOT!" is called "GUM STORM!" and has a sound of its own, not coins (**home**, decor).

## 5. What stays of somebody in my save

Ids, never display names; each with a day on which it goes (letterbox 30 days, blanket until taken off, pictures of nights and Hills: for as long as neither
of the two hides the other). Boards keep ids only and four weeks (**dreams**). The frog's tune comes back to its own after five minutes, and nobody replaces a
new one for 60 seconds (**jelly**).

## 6. Before anybody outside plays

Engine: one line in the console at the start when a mesh or a picture cannot be made (the switch "Mesh / Image APIs" is off by default in a published game);
everything finished is baked (`CreateDataModelContentAsync`) and its editable twin destroyed: count the editable ones alive at any moment, goal six at most.
The account's steps are on the owner's list. The first hundred players have to be 16 or older: the first evening must be worth something to them as well.
