--!native
-- Day Savers: the mittens of somebody who has caught three cats, a kite and one small moon today.
local Mitt = require(script.Parent.Parent.Parent.Build.Mitt)

return {
	id = "daysavers",
	slot = "gloves",
	name = "Day Savers",
	set = "comet",
	tier = 2,
	channels = { "second" },
	make = function(w, look)
		Mitt.put(w, look, { colour = w.colours.second, wide = 0.94 })
	end,
}
