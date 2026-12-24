# Together: what two to four friends on one server can really do (2026-12-24)

Verdict: **FAIL** for "nobody plays alone side by side" (no ladder gate). Much co-op exists, but the first evening is two solo games and friends can lose each other.
Read from code and specs, HEAD b5a73644 (about 18:03) plus the working tree; nothing run, no two-player Studio play, other sessions were committing meanwhile.
`x/server:N` = systems/x/src/server/init.luau; `x/server/F:N` = that folder; `x/spec` = systems/x/tests.

| What | Exists | Proof | What is missing | Lane |
|---|---|---|---|---|
| Ride on a friend's monster | yes | mount/server:413; mount/spec/mount.spec:170, :699 | friend's body must be house+; the carrier is not asked | body |
| Lend light (Big) | yes | big/server:698 (8 at most, 90 s); big/client:282; big/spec/big.spec:96 | nothing asks for it, thanks, or teaches the slide on a friend | body |
| Hop into a friend's fight | yes | ring/server:984, :1062; Roblox friends walk in, others at the paw; ring/spec/server.spec "her friends hop in" | the story fight is closed (story/server:246); RING.md's "a resting friend still pours Big" has no action | ring |
| Pull at the gong | yes | hills/server:167; hills/shared/Event:68 (spots by people who act); spec: 3 and 20 players | nothing; the best co-op in the game | hills |
| One sucks the other small | no | not in code or design text; only the story film, and Shrink in a night | a game between two | - |
| Tug of war | partly | plush/server:407 (pull together against sheep); moles' rope, tasks/shared/Kinds/Rope | only in two places; rope asleep until woken, needs 3 lights | games |
| Seesaw | yes | leap/server:136 (friend within 6 s flies as far); leap/spec:241 | nothing tells two children to try it | games |
| Hat bridge / parcel throw | partly | tasks/shared/Kinds/Hat ("or two do it"); Bridge, Parcel | bridge and parcel are one player with village folk; no friend's role | games |
| Games made for two (zip, mould) | yes, late | content/Firsts (pool 4, friends 2); tasks/spec/pair.spec:62 | none in Toon; hidden from newcomers (tasks/server:280) | games |
| Noses kiss; powers meet; duet | yes | mount/server/Noses:76; powers/spec/meetings.spec | nothing shows a child they exist | body |
| Play fight; swap or give a monster | yes, not day 1 | ring/server:913; folk/server/Swaps; asks refused on the first day, folk/server/Asks:65 | first evening | folk |
| Lend or send a monster | partly | swap back within a day (Swaps:376); exchange student is to wild ones | no lending to a friend, nothing to an absent one except a letterbox thing | folk |
| Visit a ranch | yes | home/server:1254; hud/client/Screens/Map:257; gate all/friends/nobody, home/server:334, :1486 | only the home, not where the friend is | home |
| What a guest may do / harm | partly safe | uninvited: look, wish. Invited: moves, turns, resizes, pockets (into owner's bag, home/server:821) | uninvite does not undo (TOGETHER.md 7) | home |
| Build at a friend's | yes | home/client/Invite:45 (hammer asks the owner); home/spec/server.spec:186 | the guest must be standing there | home |
| Help a friend (work, tuck in, birds, light left) | mostly no | only a visitor's wish (home/server:1508); hook RegisterLights (:298) has no user | work help, paper birds, blanket, burning light, raise a roof, pointing spark | home, work |
| See a friend far off, get there fast | no | lantern over head (home/client/World/Beacons:62 needs her character); map shows ranches only | streaming (1024, less on phones) should drop the lantern (inference); no go-to-friend | hud |
| Sign a friend is on the server | partly | ranches side by side (home/server:215, :231), gold face on map | no arrival cue | hud, home |
| Newcomer with a 200-hour player | partly | counts at the gong; lent 8 makes a hill; cup fights are equal | otherwise a newcomer's ring body is capped by her lights (ring/server:231); a helper raises the foe's stars where `more` (ring/server/Bout:106) | ring |
| Yes / come / thanks without chat | partly | eight signs hero/shared/Feelings:13; yes/no on asks (folk/client/World/Beside) | no "come" or "yes" sign; signs reach only those near | hero |
| Friend leaves in the middle | yes | fight passes on (Bout:675); riders set down (mount/server:588); loans go home (big/server:883); gong prize kept | owner leaving ends her night | - |
| Stranger who wants to spoil | partly | hide both ways, asks mute, gate, block (hud/server:36) | **night: anyone who rides within 64 studs joins and may shrink the owner's things** (night/server:143, :718; shared/Light:103); no report | dreams |
| Dreams, Suction Night together | yes, late | dreams/server:1035 (4); night/server:124 (6 lights a guest) | night from day 14 | dreams |
| Six ways made by several (yawn, twin egg...) | not live at HEAD | systems/chords committed c7a0195a, but content/Release lists it only in an uncommitted edit | ship the list; they open at 16+ friends or 7+ hours | wild |

## The eight most valuable missing things (by how much two ten-year-olds on two phones would notice)
1. **Find my friend.** Draw each friend's face on the map where she is now (the server knows `Mount:Where`); a tap puts you beside her with `Mount:Put`, as visiting already does, only on ground open to both. Point the lantern at that server position, not at a character that may not be streamed. Nothing is moved but yourself. hud/client/Screens/Map + home/client/World/Beacons. **half a day**
2. **Together on day one.** Let Roblox friends ask each other (play fight, swap) on the first day, and let a friend who stands at the bridge walk in as a kitten beside yours; the fight stays yours and she gets the same stars she would elsewhere. folk/server/Asks:65, story/server:246, ring/server:1062. **half a day**
3. **"Come!", "yes" and "she is here".** The wave already has a "call" movement: for Roblox friends anywhere on the server it flashes the caller's face and lantern on the other's screen; a tap goes there (1); "cheer" back is yes. When a friend joins, show her face once over her new ranch (`greets` already knows). hero/server Feel + hud. **small** (after 1)
4. **Two pairs of hands on one thing.** A Roblox friend may add lights to what you are filling instead of "Somebody else is busy with it" (big/server:519); sizes follow the sum; each loan stays on its owner's account and flies home on the usual clock or when she leaves. This is raise-a-roof. big/server. **a day**
5. **The night's door (safety; fix first).** `riders()` asks `Home:Open` before it joins anyone and lets go as soon as it turns false; only the owner and her friends may Shrink or displace another's light. Today closing the gate or walking her out puts a guest 80 studs from the middle (home/server:352, gate 46 + 34), inside the 84 at which a night lets go. night/server:143. **small**
6. **Leave something at a friend's home.** A guest taps the gatepost and one free light stays burning there with her face; the owner finds it, may use it that evening, and it flies home in the morning (hook `Home:RegisterLights` exists). The same tap on a thing shows both a spark. An uninvite sets back the last ten minutes of moves. home/server + home/client. **half a day**
7. **A game for two in the first hour.** A second, easy pair place in Toon (the zip, asking 2 lights each), and the moles' rope awake whenever two friends stand at it, both on a map pin when a friend is here. tasks/shared/Config:415, tasks/server/Sleep, content/Firsts. **small**
8. **The one who rests still helps.** When a helper's monster sits down, a slide on a friend's monster lends Big into that fight (a normal loan, `Big:Lend`), and the screen says so to both. It is RING.md's own rule. ring/server + ring/client. **half a day**

## The best ten minutes two new friends can have today (read from code; timings from the one-player bot, previews/reports/evening.md; children are slower)
- 0:00 Both join: ranches side by side, a lantern over the friend while near. Each watches her own Big Mama film.
- 1:00 Each fights the bridge fight alone; the friend beside it cannot get in.
- 2:00 They wave, dance, sit. A play fight or swap is refused all day (first day).
- 3:00 Each wins a first new friend: 3 lights. This is the first moment that matters.
- 4:00 A makes Big Mama a house (she holds it for good); B taps her, takes the saddle and rides on top. Best moment.
- 5:00 B gets off; their monsters face each other: nose kiss, one more light each for 90 s (once a day). Sliding up on a friend lends light: nobody told them.
- 6:00 A meets a wild one that is not the story's; B walks in, both act, both are paid.
- 7:00 If the moles' rope is near: one wakes it as a house, both pull (distance from the ranches not measured).
- 8:00 If the gong strikes (every 20 minutes of server time; the bot met it at minute 9 or later): both pull, both win a cub.
- 9:00 A walks onto B's ranch (gate open); B's screen offers the hammer over her; they may then arrange B's few things together (home pieces start about minute 10).
- 10:00 If one rides off past sight, only the map's ranch face remains; there is no way to find her but to ride and look, or wait at home.

## Not checked
No test or picture run of mine (queue full). Last queued mount/noses run (build/line/body/175323): 30 pass, 11 fail; the noses failure read is a load warning (deep/kelp made twice), not the kiss. Not checked in play: the lantern under streaming, the night hole, whether films hide the friend, whether the wheel is open in minute two, two phones on one screen size. RING.md's 21/60/83 % win chances not re-simulated.
