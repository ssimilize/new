-- Way 17, 9, 16 and 14 with one start of the game.
--   python tools/shot.py odd/back --strip 3 --size 568x320 --limit 1500
local Film = require("../tests/Film")
Film.short = true -- the lamps only from above

return Film.tour({
	require("./onback.scene"),
	require("./shadow.scene"),
	require("./copy.scene"),
	require("./lamp.scene"),
}, { "home" })
