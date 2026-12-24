--!native
-- Neat hair for a long walk: parted over the crown, drawn to two short tails low behind the ears that spread like brushes.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0xD5BB9A -- the hair it was drawn in
local BAND = 0x5A3A38 -- the elastic, whatever the hair

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x4A2A22, 0.6),
		shade = function(before)
			return Tone.mix(w, OWN, before, 0x8A6650, 0.36)
		end,
		deep = function(before)
			return Tone.mix(w, OWN, before, 0x7A5644, 0.52)
		end,
		glint = Tone.glint(w, OWN, 0xE9D8BE),
	}, { tipMuch = 0, thick = 0.5 })
end

return {
	id = "hallpigtails",
	slot = "hair",
	name = "Hallway Pigtails",
	set = "yellowrooms",
	tier = 1,
	channels = { "hair", "tip" },
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.08, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		Slick.put(w, hair, {
			lift = 0.15,
			line = Slick.COVER,
			knots = { { 114, -10 }, { 246, -10 } },
			both = true,
			lit = Tone.glint(w, OWN, 0xE9D8BE),
			from = {
				{ 66, 26 },
				{ 74, 52 },
				{ 104, 76 },
				{ 170, 72 },
				{ 177, 44 },
				{ 177, 18 },
				{ 177, -8 },
				{ 176, -30 },
				{ 150, -40 },
			},
			partingOf = hair.line,
			parting = function(a, b, z)
				return if z < 0.05 or b < -0.72 then -0.1 else 0.013 - math.abs(a)
			end,
		})
		for s = -1, 1, 2 do
			local knot = V(1.1 * s, -0.2, 0.52)
			local way = V(0.9 * s, -0.12, 0.42).Unit
			local chain = hair:Chain({
				path = {
					head + knot,
					head + knot + V(0.4 * s, -0.2, 0.18),
					head + V(1.52 * s, -1.0, 0.78),
				},
				bones = 2,
				stiff = 0.55,
				damp = 0.35,
				heavy = 0.35,
			})
			-- A plump brush out of one band: broad clumps that lie over each other, each with a point of its own.
			for _, one in
				{
					{ V(1.4, -1.0, 0.74), 0.68, V(1.5, -0.3, 0.7) },
					{ V(1.42, -0.9, 0.98), 0.6, V(1.52, -0.24, 0.94) },
					{ V(1.34, -0.92, 0.46), 0.56, V(1.5, -0.24, 0.46) },
					{ V(1.88, -0.7, 0.76), 0.62, V(1.68, -0.14, 0.72) },
				}
			do
				local tip, size, over = one[1], one[2], one[3]
				local a, b = V(tip.X * s, tip.Y, tip.Z), V(over.X * s, over.Y, over.Z)
				lock(
					"tail",
					{ size * 0.36, size * 0.84, size * 1.1, size * 1.08, size * 0.76, size * 0.36, 0 },
					{
						head + knot - way * 0.06,
						head + knot + way * 0.2 + V(0, 0.03, 0),
						head + b,
						head + b:Lerp(a, 0.56) + V(0.05 * s, 0, 0),
						head + a,
					},
					{
						chain = chain,
						thick = 0.92,
						rings = 11,
						from = head + V(1.4 * s, -0.6, 0.7),
						light = false,
					}
				)
			end
			local put = Small.on(
				w,
				CFrame.fromMatrix(head + knot + way * 0.05, way:Cross(Vector3.zAxis).Unit, way),
				"neck"
			)
			put.name, put.finish, put.line = "band", "matt", 0.026
			w:Put(Small.ring(w, 0.2, 0.085, BAND, { sides = 14, high = 1.3, around = 6 }), put)
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		-- A curtain on either side: from the parting past the eye down to the cheek.
		for s = -1, 1, 2 do
			lock("side", { 0.1, 0.44, 0.56, 0.52, 0.36, 0 }, {
				{ 34 * s, 74, 0.1 },
				{ 56 * s, 46, 0.18 },
				{ 68 * s, 16, 0.2 },
				{ 71 * s, -12, 0.16 },
				head + V(0.86 * s, -0.68, -0.52),
			}, { bones = 1, hold = 0.6, rings = 11, thick = 0.34, fine = 0 })
		end
		Fan.put(w, hair, {
			name = "fringe",
			swing = true,
			crown = true,
			cuts = {
				{ -78, 0.12 },
				{ -23, 0.76 },
				{ 3, 0.36 },
				{ 21, 0.76 },
				{ 78, 0.12 },
			},
			tips = {
				{ -58, 0.02, -4, 1.3 },
				{ -4, 0.04, 0, 1.15 },
				{ 10, 0.2, 0, 1.15 },
				{ 58, 0.02, 4, 1.3 },
			},
			lift = 0.17,
			puff = 0.07,
			step = 0.03,
			hug = 0.4,
			across = 7,
			rows = 8,
			shade = hair.shadeOf,
			dark = 0.18,
			shine = Tone.glint(w, OWN, 0xE9D8BE),
			shineAt = 0.6,
			lines = 0,
		})
	end,
}
