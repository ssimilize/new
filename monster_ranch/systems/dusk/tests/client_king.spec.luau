return function(t)
	t.describe("King Pudding on a phone", function()
		t.it("comes, wishes, is happy and goes without a mistake, and leaves nothing behind", function()
			require("./Screen")(t).play("king")
		end)
	end)
end
