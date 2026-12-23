# One decision for the owner: may the new pets be uploaded to Roblox?

**Not needed to go on building, and not needed to publish.** Today every new pet comes out of the place itself: the server keeps the shapes, the
player's device builds the body the moment it is about to be seen. Nothing has been uploaded.

| | As it is now | With an upload |
|---|---|---|
| Place file for all 36 pets | about 54 MB (budget 80) | about 4 MB |
| A pet appears | rough copy, then the full one; a second or so (the lab in Studio measures it) | like every other Roblox mesh, kept by the device for the next visit |
| Work on a phone | builds each body itself, 3 ms a frame, and may stutter shortly at the end of each | none |
| The most new bodies that move at once | no limit if a device keeps the bones when it builds (to be seen in the lab); else 8 | no limit |
| Needs the switch "Allow Mesh / Image APIs" and an ID-verified account | yes | not for the pets; still for the worlds and things built in code |
| A pet is changed later | new version of the place | uploaded again, new numbers |
| Risk | none outside this PC | about 1,100 files (31 for each pet) go through Roblox's moderation under the account; they can be archived, not taken back |

**Recommendation:** not yet. Upload once a pet's look is final, line by line, privately, after the lab in Studio and one test on a phone have shown whether
the way it works now is good enough. Then it may never be needed.

**What the owner would have to do:** say yes, and for which account or group the files are; keep that account signed in for the upload. The tool
`tools/pets.py` would then write numbers instead of shapes; `Shapes.make` is the only place in the game that changes.
