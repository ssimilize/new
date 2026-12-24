return function(t)
	local Config, Whole = t.Shared("Hills", "Config"), require("./Whole")(t)
	local row = Config.ByKey.g_jelly_1
	t.describe("A Hill on the screen", function()
		t.it(
			row.name .. " goes from the gong to its bed without a mistake, and leaves nothing behind",
			function()
				Whole.play(row)
			end
		)
	end)
end
