return function(t)
	t.describe("The kitten on a phone", function()
		t.it("comes, wishes, is happy and goes without a mistake, and leaves nothing behind", function()
			require("./Screen")(t).play("kitten")
		end)
	end)
end
