-- The change of size alone (wish of the lead for the first gate): beside a mushroom cottage of Toon Meadows, whose size everybody knows, she is a
-- kitten, a horse, a house, a hill, and goes the same way back. One client; film from PlayRide1 on.
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 55,
	server = function(stage)
		local spot = workspace:GetAttribute("PlaySpot") or Vector3.new(-421, 4.71, -272) -- x, yaw, z: another one may be set in Edit
		-- in the grass at the edge of Buttonbury: the last cottage before her on the left, the village behind it, no water, no dog
		thumb.start(stage, spot.X, spot.Z, spot.Y)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		my.size(0)
		my.stop(7) -- until the camera of the bus runs
		for index, size in { 0, 1, 2, 3, 2, 1, 0 } do
			my.step(
				({ "kitten", "horse", "house", "hill" })[size + 1] .. (if index > 4 then " again" else "")
			)
			my.size(size)
			my.stop(1.5)
			my.hop(0.25) -- each size hops its own way: a dart, a bound, a thump that shakes the plates
			my.stop(if size == 3 then 5 else 1.7) -- the hill long enough to sit down behind the hero on her head
		end
		my.step("over")
		my.stop(10) -- a film that is still running is lost when the play ends
		my.done()
	end,
}
