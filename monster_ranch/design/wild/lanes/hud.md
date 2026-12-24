# Lane `hud`: the edge of the screen

**What it must be:** nearly empty, and unmistakably ours. The owner threw a whole engine away because it made "extremly generic game ui". So: no glossy panels, no gradients with white outlines, no rows of round icons, no currency bars, no red dots.

**The idea:** the world is a patchwork, and the screen is sewn from the same cloth. A panel is a patch with a real seam; it is made of the stuff of the land you are in (ink on paper, jelly, clay, plush, foil, wet paint, film, fluff, moon dust). A button is a *button*, sewn on, it sits a little loose and dips when pressed. Progress is a thread that sews. A message is a woven label. The map is the quilt itself, and what you have found is embroidered on it. The book is a cloth book. Everything drawn in code, crisp at every resolution, readable first, charming second.

**Yours:** `systems/hud`; the new kit for all other lanes (`systems/hud/src/client/Kit`, or in `core/client/UI` after a word with `engine`): Patch, Button, Label, Thread, Outline (the real outline of a monster or a thing), Picture (a live critter), Page. Two pages of README with pictures, so that nobody invents a second style.

**First useful result:** the size ladder at the right thumb: four outlines of *your* monster, the lights you have beside it, grey what you cannot, one tap; the team at the top left; one prompt at a time as a picture at the thing itself; the kit with a picture of every part in all nine stuffs.
**Then:** power button over the ladder · ring strip (lower middle) with `ring` · the map with at most three marks · toasts · the photo mode · settings in the new cloth · pages for others: album and book (`wild`), bag and building (`home`), dream doors · pad and keys everywhere, 568 x 320, tablets, notches, large text.

**It is good when** a screenshot without a logo is recognised as ours; when somebody plays the first evening without reading a word; when no thumb covers what matters; when closing is always the same movement.
**Traps:** 250 gui objects, thousand-piece shadows; text over a busy world (own backing, never plain white text with an outline); three languages.
**You meet:** all lanes that need a place on the screen. You decide where it goes and may say no.
