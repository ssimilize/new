-- There is one of me, in every frame of the first minute (One).
return function(t)
	t.describe("Hero: there is one of me", function()
		t.it("in every frame of the first minute and at its end", function()
			require("./One")(t, false)
		end)
	end)
end
