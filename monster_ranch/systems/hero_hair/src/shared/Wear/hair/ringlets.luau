--!native
-- A heap of big fat curls, each one rolled up like a snail, the largest right over the forehead.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Shell = require(Build.Shell)
local Slick = require(Build.Slick)
local Snail = require(Build.Snail)
local Tone = require(Build.Tone)

local OWN = 0xC43C1A -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x3A0A0A, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x6E140C, 0.42),
		deep = Tone.mix(w, OWN, c.hair, 0x5E100A, 0.58),
	}, { tipMuch = 0 })
end

-- { x, y, z, r, long, lean, turns }
local function heap(w: any, hair: any, list: any, rows_: number?)
	local rows = {}
	local _, whole = Act.heap(w, { quick = 10, much = 1.2 })
	for i, one in list do
		local hand = if i % 2 == 0 then 1 else -1
		local spiral = (one[7] or 0) > 0
		local at = w.M.head + V(one[1], one[2], one[3])
		rows[i] = {
			at = at,
			bind = whole(at),
			r = one[4],
			long = one[5] or 1.2,
			lean = one[6] or 0,
			turns = if spiral then one[7] else 1.3,
			eye = if spiral then nil else { 0.42 * hand, -0.06 },
			hand = hand,
			out = one[8],
			sides = if one[4] > 0.5 then 13 elseif rows_ then 10 else 11,
			rows = rows_,
		}
	end
	local bodies = Snail.bodies(w, rows)
	for _, row in rows do
		(row :: any).near, (row :: any).lit = bodies, Tone.glint(w, OWN)
		Snail.put(w, hair, row)
	end
end

return {
	id = "ringlets",
	slot = "hair",
	name = "Ginger Snails",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.6, lift = 0.2, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		-- What is seen between them: hair in the shade.
		local near = w.Head.near
		local function form(a: number, b: number, z: number): number
			return near(a, b, z) - 0.3
		end
		Shell.put(
			w,
			Shell.make(
				w,
				{ form = form, line = Slick.COVER, edge = 0.06, thin = 0.4, step = 16, back = 18, rows = 5 }
			),
			{
				name = "under",
				form = form,
				colour = Tone.mix(w, OWN, w.colours.hair, 0x5E100A, 0.58),
				tones = false,
				finish = hair.finish,
			}
		)
		-- Large and small, near and far: { a, b, c, r, long, lean, turns }.
		heap(w, hair, {
			{ 0.04, 1.66, 0.2, 0.52, 1.2, 0 },
			{ 0.76, 1.26, 0.08, 0.54, 1.2, -34 },
			{ -0.74, 1.24, 0.1, 0.52, 1.2, 34 },
			{ 0.68, 1.12, 0.84, 0.5, 1.25, -40 },
			{ -0.66, 1.2, 0.8, 0.54, 1.2, 30 },
			{ 0.02, 0.92, 1.24, 0.6, 1.1, 0, 2.3 },
			{ 1.26, 0.62, 0.3, 0.54, 1.25, -30 },
			{ -1.24, 0.64, 0.28, 0.54, 1.25, 30 },
			{ 0.92, 0.36, 1.12, 0.6, 1.2, 18, 2.2 },
			{ -1.0, 0.4, 0.98, 0.5, 1.25, -24 },
			{ -0.34, 0.16, 1.42, 0.5, 1.25, 30 },
			{ 1.56, 0.0, 0.16, 0.46, 1.25, -14 },
			{ -1.56, 0.02, 0.16, 0.46, 1.25, 14 },
			{ 1.46, -0.26, 0.72, 0.48, 1.25, 10 },
			{ -1.42, -0.16, 0.74, 0.54, 1.2, -10, 2.1 },
			{ 0.34, -0.3, 1.36, 0.54, 1.2, -12 },
			{ -0.6, -0.42, 1.3, 0.6, 1.12, 0, 2.3 },
			{ 1.0, -0.56, 1.0, 0.46, 1.2, 20 },
			{ 1.24, -0.66, 0.3, 0.44, 1.2, 12 },
			{ -1.24, -0.66, 0.3, 0.44, 1.2, -12 },
		})
	end,
	front = function(w, hair)
		start(w, hair)
		-- Under the curls smooth hair to both sides.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 80 },
			cuts = {
				{ -80, 0.0 },
				{ -50, 0.3 },
				{ -24, 0.52 },
				{ 0, 0.6 },
				{ 24, 0.52 },
				{ 50, 0.3 },
				{ 80, 0.0 },
			},
			tips = {
				{ -66, -0.24, -4, 1 },
				{ -38, 0.2, -6, 1 },
				{ -13, 0.4, -4, 1 },
				{ 13, 0.4, 4, 1 },
				{ 38, 0.2, 6, 1 },
				{ 66, -0.24, 4, 1 },
			},
			lift = 0.14,
			puff = 0.06,
			step = 0.02,
			hug = 0.4,
			across = 5,
			rows = 5,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.5,
			shade = hair.shadeOf,
			dark = 0.26,
		})
		heap(w, hair, {
			{ 0.06, 1.0, -0.94, 0.48, 1.08, 0, 2.2, V(0.1, 0.35, -1) },
			{ 0, 1.42, -0.36, 0.46, 1.2, 0 },
			{ 0.66, 0.98, -0.52, 0.42, 1.2, -30 },
			{ -0.62, 1.02, -0.52, 0.42, 1.2, 30 },
			{ 1.0, 0.54, -0.4, 0.38, 1.25, -40 },
			{ -1.0, 0.56, -0.4, 0.38, 1.25, 40 },
			{ 1.24, -0.5, -0.36, 0.46, 1.12, 10, 2.1, V(0.7, 0, -1) },
			{ -1.24, -0.5, -0.36, 0.46, 1.12, -10, 2.1, V(-0.7, 0, -1) },
			{ 1.3, 0.06, -0.2, 0.4, 1.2, -10 },
			{ -1.3, 0.06, -0.2, 0.4, 1.2, 10 },
		}, 4)
		-- One small curl that has escaped onto the forehead.
		for i = -1, 1, 2 do
			Snail.put(w, hair, {
				lit = Tone.glint(w, OWN),
				name = "kiss",
				at = w.Hair.at(-3 + 5 * i, 27 + 1.5 * i, 0.05),
				r = 0.12,
				long = 1.25,
				lean = 52 * i,
				turns = 1.1,
				hand = i,
				flat = 0.7,
				sides = 9,
				rows = 4,
				round = 100,
				stroke = 0.012,
			})
		end
	end,
}
