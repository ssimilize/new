-- A wild one, from the first look to its first step towards her (wish of the lead for the first gate): three of a family graze on the meadow, she
-- comes up to them slowly as a kitten, stands still, and one of them comes. One client; film from PlayStep 1 on, 30 seconds.
local thumb = require(script.Parent.thumb) :: any

local X, Z = 300, 300

return {
	seconds = 55,
	server = function(stage)
		thumb.start(stage, X, Z + 46, 0)
		for index, one in { { "mochibun", 1, 0, 0 }, { "mochibun", 0, -9, 6 }, { "mochibun", 0, 8, 4 } } do
			local answer = stage.call("system", {
				system = "Wild",
				method = "Spawn",
				args = { { line = one[1], stuff = "ink", size = one[2], x = X + one[3], z = Z + one[4] } },
			})
			workspace:SetAttribute("PlayWild" .. index, answer and answer[1])
		end
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		my.size(0)
		my.stop(1)
		my.step("she sees them")
		my.stop(2.5)
		my.step("slowly nearer")
		my.to(X, Z + 24, 3, 8)
		my.stop(5)
		my.step("still nearer")
		my.to(X, Z + 13, 2, 5)
		my.step("she stands still, and it comes")
		my.stop(11)
		my.step("over")
		my.stop(10) -- a film that is still running is lost when the play ends
		my.done()
	end,
}
