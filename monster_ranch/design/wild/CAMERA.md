# She never looks at nothing (lead, 24 Dec 2026, after the second film from Roblox)

In 54 seconds of the second film the picture was one plain colour for about 20 (`previews/film/faults/bus2_ride.jpg`): under a hill, inside a mouse hole, inside her own fur, or staring at the ground. No headless picture ever showed it, because a scene places its camera by hand. So the camera gets one rule, one guard and one number, for play, films, ring, rides, holding, dreams and photo mode alike.

**The rule.** At every moment one of the things this picture is about is in the picture and at least a third of it can be seen, and nothing that is not meant covers more than half of the picture.

**The guard** is the last step before the camera is set (`core/client`, one place; whoever sets `CurrentCamera.CFrame` himself hands it over instead):
1. Never under the ground: height over `Land.height` (dreams: their own floor) at least 0.35 of the size of whoever it follows, at least 0.6 studs.
2. Never inside a thing: a ray from the subject's head to the camera; what is hit pulls the camera in front of it, softly in play (a quarter of a second), at once in a film. Grass, leaves and flowers do not count: they step aside (transparent) when nearer than the subject.
3. Never inside the subject: nearer than 1.2 times its radius it goes up and back, never through the fur.
4. If the subject is outside the inner 80 % of the picture for longer than half a second in play, turn to it.
5. A film says its subject for each shot (`subject = part or point`), so that the guard can hold on to it. A shot without one is refused by the spec.

**The number.** `blind` = seconds in which the rule is broken, measured four times a second by `labs/play` and the player with eyes, with the name of whoever set the camera and a picture of the first moment. A film from Studio is good with `blind` under 1 in 60. Headless: a spec flies every written shot of every film over the real heights and the solid things of the land and counts the same.

Who: `engine` guard and number; `body` play, `start` minute one, `ring`, `hills`, `dreams`, `wild` (holding), `rides` hand theirs over.
