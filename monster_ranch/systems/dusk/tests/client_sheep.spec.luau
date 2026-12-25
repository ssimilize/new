return function(t)
	t.describe("The sheep on a phone", function()
		t.it("comes, wishes, is happy and goes without a mistake, and leaves nothing behind", function()
			require("./Screen")(t).play("sheep")
		end)
	end)
end
