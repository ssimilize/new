--!native
-- Two hearts to look through: thick cherry frames, glass that goes from deep rose to a blush, one broad glint.
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Specs = require(Build.Specs)

-- A heart around its own middle: two round shoulders, a point below.
local function heart(size: number): any
	local out = {}
	for i = 0, 25 do
		local a = math.pi * 2 * i / 26
		local x = 16 * math.sin(a) ^ 3
		local y = 13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)
		if i == 0 then
			y += 2.2 -- a hollow, not a slit
		end
		out[i + 1] = { x / 16 * size, (y + 2.5) / 16 * size }
	end
	return out
end

local ACTS = { { "hat", Vector3.new(0, -0.1, -1.1), Act.nose() } }

return {
	id = "heartshades",
	slot = "glasses",
	name = "Heart Shades",
	tier = 2,
	channels = { "accent" },
	live = require(Live.Dust)({
		spot = "lens",
		sprite = "heart",
		colour = { 0xFFB8D2, 0xFF4A86 },
		glow = 0.12, -- a heart is a drawing: light added to light would leave white blobs
		speed = { 0.7, 2 },
		rate = 0.45,
		fast = 7,
		awake = 16,
		size = 0.36,
		gravity = -0.9,
		turn = 20,
		felt = { "love", "pet", "kiss", "gift", "star" },
		throw = 10,
	}),
	make = function(w)
		Painted(w)
		Act.new(w, ACTS)
		for _, one in { { 0.48, 0.1, -1.4 }, { -0.48, 0.1, -1.4 } } do
			w:Spot("lens", "neck", w.M.head + Vector3.new(one[1], one[2], one[3]))
		end
		local mix = w.Colour.mix
		local red = w.colours.accent
		local deep, blush = mix(red, 0x5A0A4A, 0.42), mix(red, 0xFFD3E4, 0.72)
		Specs.make(w, {
			outline = heart(0.43),
			at = { 0.48, -0.13 },
			wide = 0.085,
			deep = 0.12,
			lift = 0.14,
			rings = 2,
			frame = red,
			side = mix(red, 0x7A0A3C, 0.5),
			gloss = { 112, 150 },
			glass = function(_, v)
				return mix(blush, deep, math.clamp((v + 0.32) / 0.62, 0, 1))
			end,
			shapes = {
				{
					field = Specs.bars({ { -0.12, 0.05 }, { 0.02, 0.018 } }),
					colour = mix(blush, 0xFFFFFF, 0.8),
				},
			},
			bridge = { v = 0.08, wide = 0.05 },
			arms = { v = 0.12, wide = 0.05 },
		})
	end,
}
