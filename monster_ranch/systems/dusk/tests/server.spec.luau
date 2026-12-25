-- The king on a server: with one, two and twenty, and when somebody leaves in the middle.
return function(t)
	t.describe("King Pudding on the server", function()
		require("./Evening")(t).all("king")
	end)
end
