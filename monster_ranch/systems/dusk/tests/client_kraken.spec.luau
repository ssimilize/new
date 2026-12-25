return function(t)
	t.describe("The kraken on a phone", function()
		t.it("comes, wishes, is happy and goes without a mistake, and leaves nothing behind", function()
			require("./Screen")(t).play("kraken")
		end)
	end)
end
