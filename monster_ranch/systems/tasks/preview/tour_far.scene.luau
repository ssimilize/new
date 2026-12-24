-- A tour, one start of the game: the places only Plush and Jelly have.
-- python tools/shot.py tasks/tour_far --strip 4 --size 568x320 --limit 1500
return require("../tests/Film").tour({
	require("./bell.scene"),
	require("./pair.scene"),
	require("./night.scene"),
	require("./parcel.scene"),
	require("./bubble.scene"),
	require("./pair_mould.scene"),
})
