-- Nine keepsakes, the middle three: see Keepsakes.luau.
return function(t)
	local Keepsakes = require("./Keepsakes")(t)

	t.describe("Keepsakes", function()
		Keepsakes.shows(4)
	end)
end
