-- A tour, one start of the game: whoever rests or hides on the meadow.
-- python tools/shot.py tasks/tour_toon --strip 4 --size 568x320 --limit 1500
return require("../tests/Film").tour({
	require("./seek.scene"),
	require("./cork.scene"),
	require("./hat.scene"),
	require("./sumo.scene"),
	require("./rope.scene"),
	require("./boats.scene"),
})
