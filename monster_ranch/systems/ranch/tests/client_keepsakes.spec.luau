-- Nine keepsakes, the first three: each does its thing for ten seconds, pets join in, and nothing is left behind.
return function(t)
	local Keepsakes = require("./Keepsakes")(t)

	t.describe("Keepsakes", function()
		Keepsakes.shows(1)
	end)
end
