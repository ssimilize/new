--!native
-- Two round buns high at the back, rolled like sweets, a thin strand that springs from each, a ragged fringe.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Curl = require(Build.Curl)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0xF573BE -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x6A0A5A, 0.66),
		shade = Tone.mix(w, OWN, c.hair, 0xA0148C, 0.36),
		deep = Tone.mix(w, OWN, c.hair, 0x8A1080, 0.52),
		light = Tone.glint(w, OWN),
		glint = Tone.glint(w, OWN),
	}, { tipMuch = 0 })
end

return {
	id = "twinbuns",
	slot = "hair",
	name = "Candy Buns",
	tier = 1,
	channels = { "hair", "tip" },
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.08, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local c = w.colours
		Slick.put(w, hair, {
			lift = 0.14,
			line = Slick.COVER,
			knots = { { 122, 42 }, { 238, 42 } },
			both = true,
			lit = Tone.glint(w, OWN),
			from = {
				{ 72, -6 },
				{ 92, -20 },
				{ 112, -30 },
				{ 136, -38 },
				{ 158, -40 },
				{ 176, -36 },
				{ 177, -4 },
				{ 177, 30 },
				{ 60, 40 },
			},
			partingOf = hair.line,
			parting = function(a, b, z)
				return if z < 0.05 or b < -0.5 then -0.1 else 0.012 * math.min(1, (b + 0.5) * 2) - math.abs(a)
			end,
		})
		for s = -1, 1, 2 do
			local at = V(0.96 * s, 1.1, 0.42)
			local r = 0.62
			local ball = Small.ball(w, r, c.hair, { sides = 24, rows = 15 })
			-- Rolled: a spiral that winds up from the head, a crescent of shade, a stroke of light.
			local line, dark = hair.line, Tone.mix(w, OWN, c.hair, 0xA0148C, 0.36)
			local function light(x: number, y: number, z: number): number
				return (0.46 * x * s * 0.6 + 0.79 * y - 0.4 * z) / r
			end
			ball.rules = {
				{
					field = function(x, y, z)
						return (-0.12 - light(x, y, z)) * r
					end,
					inside = dark,
				},
				{
					field = function(x, y, z)
						return (light(x, y, z) - 0.9) * r * 1.6
					end,
					inside = Tone.glint(w, OWN),
				},
				{
					field = function(x, y, z)
						local e = math.asin(math.clamp(y / r, -1, 1)) / math.pi + 0.5
						local turn = math.atan2(z, x) / (math.pi * 2)
						local f = (e * 3.4 + turn) % 1
						return 0.02 - math.min(f, 1 - f) * r * math.pi / 3.4
					end,
					inside = line,
				},
			}
			local place = CFrame.new(w.M.head + at) * CFrame.Angles(math.rad(-30), 0, math.rad(-28 * s))
			local put = Small.on(w, place, "neck")
			put.name, put.finish, put.tones = "bun", hair.finish, false
			put.thin = if w.far then false else nil -- thinned again it is a crumpled bag
			w:Put(ball, put)
			-- The strand that springs away from it.
			Curl.put(hair, {
				name = "strand",
				path = {
					w.M.head + at + V(0.3 * s, 0.12, 0.2),
					w.M.head + V(1.6 * s, 1.24, 0.72),
					w.M.head + V(2.02 * s, 0.86, 0.76),
					w.M.head + V(2.16 * s, 0.24, 0.72),
					w.M.head + V(2.06 * s, -0.3, 0.68),
				},
				wide = { 0.06, 0.075, 0.075, 0.06, 0.02 },
				sides = 5,
				rings = 12,
				bones = 2,
				stiff = 0.5,
				damp = 0.25,
				heavy = 0.2,
				lines = {},
				tipMuch = 0,
				rise = false,
			})
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		Fan.put(w, hair, {
			name = "fringe",
			cuts = {
				{ -74, 0.12 },
				{ -40, 0.5 },
				{ -20, 0.6 },
				{ 2, 0.64 },
				{ 18, 0.58 },
				{ 42, 0.46 },
				{ 74, 0.12 },
			},
			tips = {
				{ -62, -0.12, -6, 0.95 },
				{ -32, 0.2, -6, 1.05 },
				{ -8, 0.28, 6, 1.05 },
				{ 10, 0.16, 5, 1.05 },
				{ 30, 0.24, 5, 1.05 },
				{ 60, -0.14, 6, 0.95 },
			},
			lift = 0.18,
			puff = 0.08,
			step = 0.03,
			hug = 0.4,
			across = 6,
			rows = 6,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.6,
			shade = hair.shadeOf,
			dark = 0.26,
		})
		-- Beside the cheeks, locks that swing out and in again.
		for s = -1, 1, 2 do
			for _, one in
				{
					{ 62, -1.02, 0.46, 0.16, -0.12 },
					{ 78, -0.6, 0.44, 0.34, 0.16 },
					{ 92, -0.98, 0.4, 0.2, -0.04 },
				}
			do
				local a = math.rad(one[1])
				local x, z = math.sin(a) * s, -math.cos(a)
				lock("side", { 0.04, one[3], one[3] * 1.05, one[3] * 0.7, 0 }, {
					{ (one[1] - 10) * s, 58, 0.04 },
					{ one[1] * s, 24, 0.2 },
					{ one[1] * s, -4, 0.24 },
					w.M.head + V(x * (1.06 + one[4] * 0.5), (one[2] - 0.2) * 0.62, z * 1.04),
					w.M.head + V(x * (1.06 + one[4] + one[5]), one[2], z * 1.04 - 0.02),
				}, { bones = 1, hold = 0.5, rings = 10, thick = 0.5, rise = false })
			end
		end
	end,
}
