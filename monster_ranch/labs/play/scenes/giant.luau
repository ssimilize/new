-- Film one, shot 10 (lane body): you are a hill. Through the village, which is a toy under your paws, along the road to the west, and at the
-- seam one looks over the crest into the next land. One client; film from PlayStep 1 on.
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 45,
	server = function(stage)
		thumb.start(stage, -150, -420, 2.14)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		my.size(1)
		my.stop(1)
		my.step("grows")
		my.size(3)
		my.stop(1.6)
		my.step("village")
		my.to(-290, -330, 20, 9)
		my.to(-375, -310, 20, 9)
		my.step("road")
		my.to(-440, -100, 25, 12)
		my.step("seam")
		my.to(-600, 0, 25, 12)
		my.stop(4)
		my.done()
	end,
}
