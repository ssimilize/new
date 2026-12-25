-- All but the first way with one start of the game.
--   python tools/shot.py odd/tour --strip 4 --size 568x320 --limit 2400
return require("../tests/Film").tour({
	require("./copy.scene"),
	require("./shadow.scene"),
	require("./photo.scene"),
	require("./lamp.scene"),
}, { "home" })
