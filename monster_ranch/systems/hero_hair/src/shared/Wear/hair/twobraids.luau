--!native
-- Parted in the middle, swept over the temples in big soft locks; two thick braids over the shoulders with bows.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Braid = require(Build.Braid)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0x7A3A1E -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x20080A, 0.68),
		shade = Tone.mix(w, OWN, c.hair, 0x38100C, 0.46),
		deep = Tone.mix(w, OWN, c.hair, 0x300C0A, 0.62),
		light = Tone.glint(w, OWN),
		glint = Tone.glint(w, OWN),
	}, { tipMuch = 0 })
end

-- A bow: two cushions and a knot.
local function bow(w: any, colour: number): any
	local whole = w.Shape.new()
	for s = -1, 1, 2 do
		local wing = Small.plate(
			w,
			Small.smooth(
				{ { 0.02, 0 }, { 0.12, 0.12 }, { 0.26, 0.15 }, { 0.29, 0 }, { 0.26, -0.15 }, { 0.12, -0.12 } },
				2
			),
			{ rings = 2, thick = 0.09, colour = colour }
		)
		whole:Add(wing, CFrame.new(0.03 * s, 0, 0) * CFrame.Angles(0, if s < 0 then math.pi else 0, 0))
	end
	whole:Add(
		Small.bead(w, 0.09, Tone.mix(w, OWN, colour, 0x8A1030, 0.25), { sides = 7, rows = 4 }),
		CFrame.new(0, 0, -0.06)
	)
	return whole
end

return {
	id = "twobraids",
	slot = "hair",
	name = "Shoulder Braids",
	tier = 1,
	channels = { "hair", "tip", "accent" },
	line = { front = 0.8, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.1, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local c, head = w.colours, w.M.head
		-- Drawn from the parting down and to both sides.
		Fan.put(w, hair, {
			name = "over",
			swing = { from = 0, many = 5, stiff = 0.66, wind = 0.5 },
			part = { 180, 88 },
			cuts = {
				{ 78, -0.6 },
				{ 104, -0.78 },
				{ 130, -0.88 },
				{ 155, -0.92 },
				{ 180, -0.84 },
				{ 205, -0.92 },
				{ 230, -0.88 },
				{ 256, -0.78 },
				{ 282, -0.6 },
			},
			tips = {
				{ 92, -0.82, -6, 0.7 },
				{ 117, -0.96, -6, 0.7 },
				{ 142, -1.04, -6, 0.7 },
				{ 167, -1.02, -5, 0.7 },
				{ 193, -1.02, 5, 0.7 },
				{ 218, -1.04, 6, 0.7 },
				{ 243, -0.96, 6, 0.7 },
				{ 268, -0.82, 6, 0.7 },
			},
			crown = true,
			lift = 0.26,
			puff = 0.07,
			step = 0.01,
			rows = 8,
			across = 4,
			shade = hair.shadeOf,
			dark = 0.26,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.66,
			throw = false,
		})
		for s = -1, 1, 2 do
			local spine = {
				head + V(1.0 * s, -0.5, 0.06),
				head + V(1.06 * s, -0.86, -0.22),
				head + V(1.0 * s, -1.32, -0.56),
				head + V(0.94 * s, -1.8, -0.72),
				head + V(0.92 * s, -2.24, -0.72),
			}
			local chain = hair:Chain({
				name = "braid",
				path = spine,
				bones = 3,
				stiff = 0.42,
				damp = 0.42,
				heavy = 0.55,
				wind = 0.7,
			})
			chain.kind = "tail"
			local shape = Braid.make(w, {
				path = spine,
				wide = { 0.46, 0.62, 0.62, 0.56, 0.4 },
				links = 4,
				colour = c.hair,
				shade = hair.shadeOf,
				lit = Tone.glint(w, OWN),
				out = V(0.5 * s, 0, -1),
				rings = 5,
			})
			w:Put(shape, {
				name = "braid",
				bind = chain,
				home = "neck",
				finish = hair.finish,
				line = 0.026,
				tones = false,
				far = true,
			})
			-- What is left below the bow.
			for k = -1, 1 do
				hair:Lock({
					name = "end",
					path = {
						head + V(0.92 * s, -2.2, -0.72),
						head + V((0.92 + 0.1 * k) * s, -2.46, -0.76),
						head + V((0.92 + 0.05 * k) * s, -2.78 + 0.05 * math.abs(k), -0.72),
					},
					wide = { 0.14, 0.26, 0 },
					thick = 0.6,
					rings = 7,
					chain = chain,
					lines = {},
				})
			end
			local put = Small.on(
				w,
				CFrame.new(head + V(0.94 * s, -2.22, -0.92)) * CFrame.Angles(0, math.rad(-14 * s), 0),
				w.Hair.pin(chain, 3)
			)
			put.name, put.finish, put.line = "bow", "matt", 0.022
			w:Put(bow(w, c.accent), put)
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		-- Two curtains from the parting, open in the middle.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 88 },
			crown = true,
			cuts = {
				{ -86, 0.0 },
				{ -52, 0.24 },
				{ -28, 0.44 },
				{ 0, 0.76 },
				{ 28, 0.44 },
				{ 52, 0.24 },
				{ 86, 0.0 },
			},
			tips = {
				{ -72, -0.5, -4, 0.9 },
				{ -44, -0.02, -8, 1 },
				{ -23, 0.3, -7, 1.1 },
				{ 23, 0.3, 7, 1.1 },
				{ 44, -0.02, 8, 1 },
				{ 72, -0.5, 4, 0.9 },
			},
			lift = 0.18,
			puff = 0.09,
			step = 0.02,
			hug = 0.4,
			close = 0.12,
			across = 8,
			rows = 8,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.6,
			shade = hair.shadeOf,
			dark = 0.24,
		})
		-- Over them the two that swing out at the temples.
		for s = -1, 1, 2 do
			lock("sweep", { 0.06, 0.48, 0.7, 0.76, 0.6, 0 }, {
				{ 6 * s, 80, 0.2 },
				{ 30 * s, 60, 0.27 },
				{ 52 * s, 36, 0.32 },
				{ 70 * s, 10, 0.38 },
				w.M.head + V(1.32 * s, -0.24, -0.42),
				w.M.head + V(1.7 * s, -0.42, -0.44),
			}, { bones = 1, hold = 0.7, rings = 14, thick = 0.5, rise = false })
		end
	end,
}
