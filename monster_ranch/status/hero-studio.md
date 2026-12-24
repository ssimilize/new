# Lane hero-studio: running note

Newest last. A session that takes this lane over reads the tail first.

- 2026-12-23T13:44:19Z doing: hero-studio: reads the pages, then draws the hero screen, builds systems/hero_studio
- 2026-12-23T15:40:00Z built and committed: rows from files, look and share code, server, eight outfits, first visit, parcels in the
  sky and their unpacking, book, sets, HUD button, stage on the plaza with Gulp, three languages. How it works: systems/hero_studio/README.md.
  Proven: five parcels in the first hour, first whole set on day 4, six sets in a week (tools/pace); 16 spec files green one by one.
  Open, not in this lane: the flight still shows the doll (systems/flight has to take core Hero.Flyer); aura, trail and steps while
  walking and flying (lane hero); the opening does not call HeroStudio:First yet (lane start). Open here: finish and pattern of a piece
  (packages/Wear has no such choice), share codes are 25 letters in the middle for a full dice look (16 for a first hero; goal was 12-20),
  Studio on a real phone never tried.
- 2026-12-23T16:10:00Z the lead's seven points are built and seen at 568x320: stage filmed from close with a cone of light, only "Step down" on the
  screen, hearts that fly from the giver; a head in the shade until a portrait is drawn, portraits of the next question made ahead; parcel
  card, shelves and the row of kinds whole (client_fit); Gulp's face in the picture while the parcel jumps; the last 40 photos kept.
  Also mended: the studio made every card again in each frame of its opening; poses were given away by starting pieces (book counts what is found).
  The player's own hero flies now (lane glue). `HeroStudio:Ready()` for the opening (lane start). 18 spec files green one by one.
  Open: Wear.dress is one slice of about 0.15 s on this PC without a pause (lane hero); names of the newest hair and of the fox lantern
  come with their lanes; a real phone never tried.
- 2026-12-23T17:25:53Z What is worn on the back is seen whole, from head to foot (view "back"; the parcel has "behind", closer). HUD (core): a side
  column goes round the thumb and hidden parts keep no place, so Bubble tag lies on Jump no more (438a716c). A code keeps every feature of
  the face, first = true on a row leads its slot (61b4559b). New pictures with the new head. 18 spec files green one by one.
- 2026-12-23T18:10:57Z All pictures drawn again with the hands of 267c5ba0, from a copy of the committed state. A parcel and the stage wait until the hero is
  made (757a9353): heroes are made in slices now, and she was missing for seconds. Open: with lane hero's uncommitted light change
  (Fill.lit, Live) the small portraits go white; they know. When it is committed, look at studio_hair and draw again.
- 2026-12-24T05:57:13Z Trying on is play: what one taps flies to her, the old piece into Gulp; rare pieces have a moment; she can be tickled and turned dizzy;
  a pot for all or for one piece; seventeen fabrics on a line beside the scarves and as cushions in the paint. The show (`client/Film`, 16 s to the beat) and the photo
  studio (`client/Shoot`: poses, dances, faces, skies of the worlds reached, four frames). On a postcard with her pets she poses with them (systems/postcards).
  Codes may be 140 letters long now (8 pieces with colours and fabrics of their own); old codes read as before.
  New kinds: things for her hand and companions; a finger on them and she plays with them, on the ranch from the strip as well.
  Specs new: client_play, client_moves. Scenes new: try, motion, film, photo, friends, fabric, hand, friend. Open: seen in Studio, the shutter on a real phone.
- 2026-12-24T10:20:00Z Colours of the photos are the paint itself in full white light (`Fill.exact`), things in her hand, companions and wings have views in
  which no button lies over them, the cone on the plaza stands behind her instead of bleaching her, preview scenes wear whole sets.
  Open: white cloth and skin once more when the lead's new light (Stage/Measure, Hero/Live) is committed.
- 2026-12-24T11:35:00Z The eight anime sets of hero-wings are sets here (names, ideas, three languages; sets.spec reads anime-sets.json too). Pieces get a number in
  `Numbers.luau` only once they are committed: run tools/numbers again when hero-wings has committed the rest. Photos in white light, wings clear of the buttons,
  the cone of light behind her. The card of a borrowed piece says where it hangs with the sign of its card and the place ("Toon Meadows"), on one line in
  every language (client_fit measures it). All pictures drawn again. Open: the shutter, twelve dancing heroes and moving photos on a real phone.
- 2026-12-24T11:46:00Z STOPPED on the lead's word (weekly usage; on again from 23:00Z). Everything is committed, no job runs, Studio was never taken. All eight anime sets
  have texts and numbers. EXACT NEXT STEPS: 1) seven pictures are older than the newest client file, draw them one after another:
  `for s in back film friends gulp motion show unpack; do python tools/shot.py hero_studio/studio_$s --size 568x320 --strip 2; done` (in the background, about 25 minutes);
  2) look at each strip with tools/look.py; 3) `yard preview --system hero_studio` and commit preview/*.png with preview.json; 4) the report to the lead
  (25 lines, strips film, photo, back). Do not edit src/client or src/server before 3, or all fifteen are old again.
