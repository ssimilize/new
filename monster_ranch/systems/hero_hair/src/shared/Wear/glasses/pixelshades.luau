--!native
-- Shades out of a very old video game: nothing but blocks.
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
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

local ACTS = {
	{
		"hat",
		Vector3.new(0, -0.1, -1.1),
		Act.nose({
			-- Now and then, and whenever she has done something great, they come down from above, one block after the other.
			drop = function(s)
				local won = Act.felt(s, "gift", "proud", "launch", "cheer", "star")
				local t = if won then won - 0.1 else s.time % 24 - 12
				if t <= 0 or t > 2.2 or s.speed > 20 then
					return CFrame.identity
				end
				return CFrame.new(0, math.ceil((2.2 - t) / 2.2 * 11) * 0.135, 0)
			end,
		}),
	},
}

return {
	id = "pixelshades",
	slot = "glasses",
	name = "Eight-Bit Shades",
	tier = 2,
	channels = { "second" },
	live = require(Live.Glint)({ spot = "lens", every = 6, size = 0.8, colour = "second" }),
	make = function(w)
		Painted(w)
		Act.new(w, ACTS)
		for _, one in { { -0.72, 0.18, -1.36 }, { 0.8, 0.18, -1.34 } } do
			w:Spot("lens", "neck", w.M.head + Vector3.new(one[1], one[2], one[3]))
		end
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
