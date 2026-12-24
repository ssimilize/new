-- Film one, shot 3 (lane body): one light, one gesture. A kitten in the grass beside the road is a horse, and off she goes: the grass whips
-- past, the camera breathes with the gallop, over a fence and along the curve. One client; film from PlayStep 1 on.
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 30,
	server = function(stage)
		thumb.start(stage, 14, -470, math.pi)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		my.size(0)
		my.stop(1)
		my.step("a kitten looks up")
		my.stop(1.2)
		my.to(14, -455, 3, 3)
		my.step("off")
		my.size(1)
		my.to(15, -400, 9, 5)
		my.to(-120, -375, 12, 6)
		my.to(-250, -350, 12, 6, my.hops({ 0.8 }, 0.35))
		my.stop(2)
		my.done()
	end,
}
