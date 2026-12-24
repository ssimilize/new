-- A tour, one start of the game: the first evening's places in Toon.
-- python tools/shot.py tasks/tour_first --strip 4 --size 568x320 --limit 1500
return require("../tests/Film").tour({
	require("./pudding.scene"),
	require("./keyhole.scene"),
	require("./hole.scene"),
	require("./herd.scene"),
	require("./bridge.scene"),
	require("./rival.scene"),
})
