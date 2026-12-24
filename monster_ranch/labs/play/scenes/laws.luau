-- The nine laws of the stuffs, each once, around the drawing boards behind the ink bath (lane body): off the ramp and on over the air as
-- ink, bouncing as jelly, up a boulder as high as a hill as plush, off its top as foil, over the brook in one jump as moon, flat between
-- two things as clay, round and round on one's own trail as paint, off an edge and back in time as film, through the geese as fluff.
-- One client. Headless: lune run labs/body/route laws
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 80,
	server = function(stage)
		thumb.start(stage, -300, 341, -math.pi / 2)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		local function slide(recipe: string, x: number, z: number, size: number)
			local Things = require(game:GetService("ReplicatedStorage").Systems.Land.Things) :: any
			local row, near = nil, 40
			for _, one in Things.of("toon") do
				local far = math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2)
				if one.recipe == recipe and one.key and far < near then
					row, near = one, far
				end
			end
			if row then
				my.system("Big", "Wish", row.key, size, row.natural)
			else
				stage.note("not there", recipe)
			end
		end
		-- The button is held from one second of the way to another.
		local function held(from: number, long: number): (number) -> ()
			return function(t)
				if t >= from and t < from + long then
					my.hop(0.1)
				end
			end
		end
		my.step("ink")
		my.size(1)
		my.law("ink")
		my.to(-124, 341, 8, 6)
		my.stop(1)
		my.step("jelly")
		my.law("jelly")
		my.to(-40, 400, 8, 7, held(0.4, 9))
		my.stop(1.5)
		my.step("plush")
		slide("toon/boulder", -92, 366, 3)
		my.stop(0.6)
		my.law("plush")
		my.to(-92, 366, 4, 9)
		my.stop(1)
		my.step("foil")
		my.law("foil")
		my.to(40, 420, 8, 6, held(0.3, 9))
		my.step("moon")
		slide("toon/boulder", -92, 366, 1)
		my.law("moon")
		my.to(-40, 345, 8, 6, held(0.4, 0.5))
		my.step("paint")
		my.law("paint")
		for turn = 0, 23 do -- three rounds: from the second on she slides
			local a = turn * math.pi / 4
			my.to(-20 + 26 * math.cos(a), 400 + 26 * math.sin(a), 8, 2)
		end
		my.step("film")
		my.law("film")
		my.stop(0.4)
		my.to(30, 440, 8, 4)
		my.hop(0.3)
		my.stop(0.5)
		my.hop(0.1) -- once more in the air: backwards
		my.stop(2)
		stage.note("film: back at", tostring(my.place()))
		my.step("fluff")
		my.law("fluff")
		my.size(0)
		my.to(-150, 417, 5, 10)
		my.stop(2)
		my.done()
	end,
}
