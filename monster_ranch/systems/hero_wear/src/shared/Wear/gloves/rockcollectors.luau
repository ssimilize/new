--!native
-- Rock Collectors: big orange mittens with a thick white roll at the wrist, for whatever lies about on a moon.
local Mitt = require(script.Parent.Parent.Parent.Build.Mitt)

return {
	id = "rockcollectors",
	slot = "gloves",
	name = "Rock Collectors",
	set = "firstcheese",
	tier = 2,
	channels = { "accent", "main" },
	make = function(w, look)
		Mitt.put(w, look, { colour = w.colours.accent, roll = w.colours.main })
	end,
}
