-- There is one of me, also when the first minute is skipped (One).
return function(t)
	t.describe("Hero: there is one of me", function()
		t.it("when the first minute is skipped", function()
			require("./One")(t, true)
		end)
	end)
end
