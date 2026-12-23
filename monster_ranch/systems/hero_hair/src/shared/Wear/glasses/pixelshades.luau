--!native
-- Shades out of a very old video game: nothing but blocks.
local Build = script.Parent.Parent.Parent.Build
local Painted = require(Build.Painted)
local Specs = require(Build.Specs)

-- One glass, step by step.
local BLOCKS = {
	{ -0.419, 0.310 },
	{ 0.526, 0.310 },
	{ 0.526, 0.041 },
	{ 0.392, 0.041 },
	{ 0.392, -0.095 },
	{ 0.257, -0.095 },
	{ 0.257, -0.230 },
	{ -0.149, -0.230 },
	{ -0.149, -0.095 },
	{ -0.284, -0.095 },
	{ -0.284, 0.041 },
	{ -0.419, 0.041 },
}

return {
	id = "pixelshades",
	slot = "glasses",
	name = "Eight-Bit Shades",
	tier = 2,
	channels = { "second" },
	make = function(w)
		Painted(w)
		local black = 0x15131F
		local function blocks(list: any): (number, number, number) -> number
			return function(u, v, side)
				local best = -1
				for _, one in list do
					best =
						math.max(best, 0.0675 - math.max(math.abs(u * side - one[1]), math.abs(v - one[2])))
				end
				return best
			end
		end
		Specs.make(w, {
			outline = BLOCKS,
			at = { 0.45, -0.14 },
			wide = 0.03,
			deep = 0.16,
			lift = 0.16,
			bend = 0.35,
			frame = black,
			side = 0x34304A,
			glass = black,
			shapes = {
				{ field = blocks({ { -0.216, 0.108 }, { -0.081, -0.027 } }), colour = 0xFFFFFF },
				{ field = blocks({ { 0.054, 0.108 }, { 0.189, -0.027 } }), colour = 0x8C88A8 },
			},
			bridge = { v = 0.2, u = -0.4, wide = 0.11, rise = 0, colour = black },
			arms = { v = 0.2, wide = 0.06, colour = black },
		})
	end,
}
