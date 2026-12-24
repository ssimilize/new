--!native
-- A big ponytail high on the back of the head that swings out in one great S, a soft white band, the fringe swept to one side.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tail = require(Build.Tail)
local Tone = require(Build.Tone)

local OWN = 0x0E5A6E -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN),
		line = Tone.line(w, OWN, c.hair, 0x04142A, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x061A3A, 0.42),
		deep = Tone.mix(w, OWN, c.hair, 0x061A3A, 0.6),
	}, { tipMuch = 0.5 })
end

return {
	id = "highpony",
	slot = "hair",
	name = "Sky Ponytail",
	tier = 1,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local c = w.colours
		local knot = V(0.26, 1.0, 0.72)
		Slick.put(w, hair, {
			lift = 0.13,
			knots = { { 168, 52 } },
			lit = Tone.glint(w, OWN),
			from = {
				{ 60, 24 },
				{ 78, 4 },
				{ 104, -4 },
				{ 122, -22 },
				{ 146, -34 },
				{ 180, -40 },
				{ 208, -36 },
				{ 234, -24 },
				{ 256, -4 },
				{ 282, 4 },
				{ 300, 24 },
				{ 20, 60 },
				{ 340, 60 },
			},
		})
		local way = V(0.24, 0.72, 0.62).Unit
		local put = Small.on(
			w,
			CFrame.fromMatrix(w.M.head + knot + way * 0.08, way:Cross(Vector3.zAxis).Unit, way),
			"neck"
		)
		put.name, put.finish, put.line = "band", "matt", 0.026
		w:Put(Small.ring(w, 0.27, 0.13, 0xF6F2FF, { sides = 14, high = 1.25, around = 6 }), put)
		Tail.put(w, hair, {
			path = {
				knot - way * 0.1,
				knot + way * 0.3,
				V(0.62, 1.62, 1.34),
				V(1.02, 1.6, 1.78),
				V(1.36, 1.06, 2.06),
				V(1.44, 0.36, 2.1),
				V(1.24, -0.36, 1.9),
				V(1.06, -1.0, 1.72),
				V(1.14, -1.6, 1.74),
				V(1.16, -2.08, 1.84),
				V(0.92, -2.42, 1.84),
			},
			wide = { 0.24, 0.32, 0.46, 0.56, 0.6, 0.58, 0.46, 0.4, 0.4, 0.27, 0.01 },
			up = V(1, 0, -0.6),
			sides = 16,
			rings = 44,
			lit = c.tip,
			tipFrom = 0.6,
			tipMuch = 0.35,
			locks = {
				{ 0.2, 0.74, 0.9, 0.22, 0.32 },
				{ 0.36, 0.97, -0.9, 0.2, 0.3 },
			},
		})
	end,
	front = function(w, hair)
		start(w, hair)
		-- Swept from a parting over her left eye to the right.
		Fan.put(w, hair, {
			name = "fringe",
			part = { -30, 72 },
			cuts = { { -82, 0.04 }, { -34, 0.62 }, { -10, 0.54 }, { 16, 0.46 }, { 84, 0.06 } },
			tips = {
				{ -72, -0.22, 0, 0.9 },
				{ -20, 0.4, 6, 1.1 },
				{ 6, 0.24, 10, 1.05 },
				{ 68, -0.4, 6, 1.0 },
			},
			lift = 0.18,
			puff = 0.08,
			step = 0.03,
			hug = 0.4,
			sweep = 6,
			close = 0.3,
			across = 9,
			rows = 8,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.6,
			shade = hair.shadeOf,
			dark = 0.24,
		})
	end,
}
