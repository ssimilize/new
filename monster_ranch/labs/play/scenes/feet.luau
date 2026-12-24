-- On her own feet (HERO.md 7, lane body): off a horse at a trot, a walk with it at her side, she stands and it sits down, a finger on it and she is on
-- again. Then as a house, and as a hill: she runs over its brow, sails over the lake with one thumb, runs on, calls it, and it picks her up.
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 60,
	server = function(stage)
		thumb.start(stage, -445, 300, 0)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		local function foot(on: boolean)
			stage.note(if on then "off" else "on", tostring(my.system("Mount", "Foot", on)))
		end
		my.step("horse")
		my.size(1)
		my.to(-445, 230, 6, 4)
		my.step("off")
		foot(true)
		my.to(-440, 170, 4, 6)
		my.to(-420, 140, 4, 4)
		my.step("sits")
		my.stop(6)
		my.step("on")
		foot(false)
		my.stop(0.8)
		my.to(-430, 40, 8, 4)
		my.step("house")
		my.size(2)
		my.stop(1)
		foot(true)
		my.to(-430, -20, 4, 5)
		my.stop(1)
		foot(false)
		my.stop(1.5)
		my.step("hill")
		my.size(3)
		my.to(-400, 20, 14, 3)
		my.stop(0.4)
		foot(true)
		local began = my.place()
		my.to(-180, 60, 10, 9)
		stage.note("sailed", string.format("%.0f studs", (my.place() - began).Magnitude))
		my.stop(1)
		foot(false)
		my.to(-120, 80, 10, 3)
		my.stop(3)
		my.done()
	end,
}
