-- All five ways with one start of the game.
--   python tools/shot.py odd/tour --strip 4 --size 568x320 --limit 2700
return require("../tests/Film").tour({
	require("./back.scene"),
	require("./shadow.scene"),
	require("./copy.scene"),
	require("./photo.scene"),
	require("./lamp.scene"),
}, { "home" })
