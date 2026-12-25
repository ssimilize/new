-- The change of size alone (wish of the lead for the first gate): before a mushroom cottage of Toon Meadows, whose size everybody knows, she is a
-- kitten, a horse, a house, a hill, and goes the same way back. One client; film from PlayStep 1 on, 24 seconds.
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 50,
	server = function(stage)
		thumb.start(stage, -25, 236, 0)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		my.size(0)
		my.stop(1.5)
		for index, size in { 0, 1, 2, 3, 2, 1, 0 } do
			my.step(
				({ "kitten", "horse", "house", "hill" })[size + 1] .. (if index > 4 then " again" else "")
			)
			my.size(size)
			my.stop(if size == 3 then 4 else 2.8)
		end
		my.to(-25, 214, 4, 5)
		my.stop(1)
		my.step("over")
		my.stop(10) -- a film that is still running is lost when the play ends
		my.done()
	end,
}
