--!native
-- Two enormous tails from golden rings that swing down to the shins and roll in at the end, lavender that runs into mint.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tail = require(Build.Tail)
local Tone = require(Build.Tone)

local OWN = 0xC9C6F4 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x2A2468, 0.55),
		shade = function(before)
			return Tone.mix(w, OWN, before, 0x5A50C0, 0.3)
		end,
		deep = function(before)
			return Tone.mix(w, OWN, before, 0x4A40A8, 0.45)
		end,
		light = w.Colour.mix(c.hair, 0xFFFFFF, 0.6),
		glint = 0xFFFFFF,
	}, { tipMuch = 0 })
end

return {
	id = "moontails",
	slot = "hair",
	name = "Moon Tails",
	tier = 4,
	channels = { "hair", "tip", "metal" },
	-- Dust of the moon falls out of the tails.
	live = require(Live.Dust)({
		spot = "tail",
		sprite = "star",
		colour = { 0xFFFFFF, 0xBFF5E0 },
		rate = 0.7,
		fast = 9,
		awake = 20,
		size = 0.24,
		gravity = 0.5,
		turn = 90,
		felt = { "star", "gift", "love" },
		throw = 8,
	}),
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.08, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local c = w.colours
		Slick.put(w, hair, {
			lift = 0.14,
			line = Slick.COVER,
			knots = { { 100, 46 }, { 260, 46 } },
			both = true,
			lit = w.Colour.mix(c.hair, 0xFFFFFF, 0.6),
			from = {
				{ 74, -8 },
				{ 96, -20 },
				{ 122, -32 },
				{ 148, -38 },
				{ 170, -40 },
				{ 176, 8 },
				{ 176, 44 },
				{ 40, 60 },
			},
			partingOf = hair.line,
			parting = function(a, b, z)
				return if z < 0.05 or b < -0.2 then -0.1 else 0.011 * math.min(1, (b + 0.2) * 2) - math.abs(a)
			end,
		})
		-- Points in the neck.
		Fan.put(w, hair, {
			name = "nape",
			part = { 180, 40 },
			top = 4,
			cuts = {
				{ 108, -0.5 },
				{ 134, -0.78 },
				{ 160, -0.86 },
				{ 200, -0.86 },
				{ 226, -0.78 },
				{ 252, -0.5 },
			},
			tips = { { 118, -0.86 }, { 146, -1.06 }, { 180, -1.22 }, { 214, -1.06 }, { 242, -0.86 } },
			lift = 0.17,
			puff = 0.04,
			rows = 3,
			fade = 8,
			shade = hair.shadeOf,
			dark = 0.3,
			lines = 0,
			throw = false,
		})
		for s = -1, 1, 2 do
			local knot = V(0.94 * s, 0.94, 0.42)
			local way = V(0.84 * s, 0.48, 0.26).Unit
			local put =
				Small.on(w, CFrame.fromMatrix(w.M.head + knot, way:Cross(Vector3.zAxis).Unit, way), "neck")
			put.name, put.finish, put.line = "ring", "gold", 0.028
			w:Put(Small.ring(w, 0.4, 0.12, c.metal, { sides = 18, high = 1.3, around = 6 }), put)
			local chain = Tail.put(w, hair, {
				mirror = s < 0,
				path = {
					V(0.7, 0.8, 0.34),
					V(1.0, 0.98, 0.46),
					V(1.42, 1.12, 0.74),
					V(1.76, 0.82, 1.02),
					V(1.86, 0.3, 1.14),
					V(1.66, -0.4, 1.04),
					V(1.42, -1.02, 0.84),
					V(1.5, -1.62, 0.78),
					V(1.82, -2.16, 0.92),
					V(1.96, -2.6, 1.02),
					V(1.76, -2.9, 0.98),
					V(1.52, -2.78, 0.9),
				},
				wide = { 0.32, 0.38, 0.52, 0.62, 0.64, 0.52, 0.38, 0.36, 0.38, 0.28, 0.14, 0.01 },
				up = V(0, 0, 1),
				rings = 28,
				bones = 5,
				tipFrom = 0.46,
				lit = w.Colour.mix(c.hair, 0xFFFFFF, 0.55),
				locks = {
					{ 0.16, 0.7, 0.9, 0.3, 0.34 },
					{ 0.34, 0.86, -0.9, 0.26, 0.32 },
				},
			})
			for _, one in { { 1.86, 0.3, 1.14, 2 }, { 1.42, -1.02, 0.84, 4 }, { 1.9, -2.6, 1.02, 5 } } do
				w:Spot("tail", chain, w.M.head + V(one[1] * s, one[2], one[3]), one[4])
			end
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		Fan.put(w, hair, {
			name = "fringe",
			cuts = {
				{ -72, 0.1 },
				{ -47, 0.42 },
				{ -28, 0.55 },
				{ -9, 0.6 },
				{ 9, 0.6 },
				{ 28, 0.55 },
				{ 47, 0.42 },
				{ 72, 0.1 },
			},
			tips = {
				{ -58, -0.1, 0, 0.95 },
				{ -38, 0.2, 0, 1 },
				{ -19, 0.24, 0, 1 },
				{ 0, 0.2, 0, 1 },
				{ 19, 0.24, 0, 1 },
				{ 38, 0.2, 0, 1 },
				{ 58, -0.1, 0, 0.95 },
			},
			lift = 0.18,
			puff = 0.07,
			step = 0.03,
			hug = 0.4,
			across = 7,
			rows = 6,
			lines = 1,
			shine = 0xFFFFFF,
			shineAt = 0.6,
			shade = hair.shadeOf,
			dark = 0.26,
		})
		-- Two long strands before the ears.
		for s = -1, 1, 2 do
			lock("strand", { 0.04, 0.42, 0.4, 0.3, 0.18, 0 }, {
				{ 56 * s, 54, 0.04 },
				{ 68 * s, 16, 0.2 },
				{ 70 * s, -16, 0.2 },
				w.M.head + V(0.94 * s, -0.95, -0.42),
				w.M.head + V(0.9 * s, -1.5, -0.46),
				w.M.head + V(0.98 * s, -2.02, -0.42),
			}, {
				bones = 3,
				hold = 0.4,
				rings = 11,
				stiff = 0.4,
				tipFrom = 0.62,
				tipMuch = 0.9,
				thick = 0.4,
				rise = false,
			})
		end
	end,
}
