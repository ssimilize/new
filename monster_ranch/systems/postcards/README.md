# Postcards

Photo mode. More > Photo: up to six pets run to the player, the small ones in front, the giants behind, and all look into
the camera. The page has one job, a picture worth keeping, so everything that is touched lies at its edges and is gone in it.

| Touch | What happens |
| --- | --- |
| paw | eight poses: look, wave, cheer, sit, proud, dance, hop, sleep |
| book | the papers of the nine worlds; one that was never flown to has a lock; one with a stamp shows it |
| star | sixteen stickers; a finger carries one, a tap changes its size, off the card it is gone; at most eight |
| plus | nearer, further, everybody (two fingers do the same) |
| a finger on the picture | the camera goes around the group |
| camera | the controls leave, the stamp falls onto the card, the picture is taken, the flash |

Then: keep it (Roblox asks once more and puts it into the gallery of the device), once more, or close. A picture never leaves
the game by itself, and a device that cannot take one still gets its stamp.

## Rules
- The server keeps one thing: which stamps a ranch has. A paper can be used once its world is open (`Worlds:Highest`).
- A stamp gives nothing but itself and the medal `photos` (Milestones listens to `Postcards.Taken`).
- The first look is from the side where nothing stands in front of the group (`Group:Free`), with the tower behind them.
- It ends by itself when a flight begins or the character is gone. Every pet goes back to its day, however it ends.

## Where
`Config` poses, stickers, times. `Papers` one row for each world. `Rules` who stands where, which sticker is under a finger.
Client: `Group` pets, `Paper` edge, stamp and greeting, `Shutter` CaptureService, `Screens/Photo` the page.
`client Postcards:OpenMore()`, `:Stamp(place)`; server `Postcards:Stamps(player)`; topic `Taken { place, places }`.

## Checked
Rules 3, server 4 (a cheat asks for all nine), client 7 through the page at 568x320 (poses, papers, stickers, the shot, the
character gone in the middle, three languages, ten pictures without a leak). Scene `postcards_photo` in four rounds.

Only Studio can show: the captured picture itself, the question before it is kept, the raycasts for the first look, sounds.
