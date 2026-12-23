--!native
-- Lavender, down to the hip in slow waves that curl in at their ends; the fringe parts over the brows.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)

local function start(w: any, hair: any): any
	return Mane.begin(w, hair, {
		line = w.Colour.mix(w.colours.hair, 0x4A2A8A, 0.6),
		dusk = 0x7A4AC8,
		much = 0.36,
		lines = 1,
		calm = 0.06,
	}, { stiff = 0.6, tipFrom = 0.45, thick = 0.4 })
end

return {
	id = "moonveil",
	slot = "hair",
	name = "Moonlit Veil",
	set = "moonwitch",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.78, side = 0.12, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.22, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local function fall(name: string, turn: number, low: number, size: number, o: any)
			lock(
				name,
				{ size * 0.5, size * 0.92, size, size * 0.96, size * 1.04, size, size * 0.86, 0 },
				Mane.fall(w, {
					turn = turn,
					low = low,
					lift = o.lift,
					spread = 1.3,
					back = o.back or 0.24,
					waves = 1.7,
					much = o.much or 0.17,
					swell = o.swell or 0.8,
					phase = 1 + (turn - 180) * 0.006,
					flick = -0.16,
					steps = 16,
				}),
				{
					bones = 3,
					hold = 0.42,
					stiff = 0.32,
					damp = 0.5,
					heavy = 0.5,
					wind = 0.9,
					rings = o.rings or 17,
					dark = o.dark,
					fine = o.fine,
					thick = 0.4,
				}
			)
		end
		for _, t in { 114, 158, 202, 246 } do
			fall(
				"under",
				t,
				-2.1,
				0.98,
				{ lift = 0, back = -0.06, much = 0.08, swell = 0.3, dark = 1, fine = 0, rings = 11 }
			)
		end
		for i, t in { 94, 266, 120, 240, 150, 210, 180 } do
			fall("fall", t, -2.5 + 0.14 * (i % 3), 0.96, { lift = 0.13 })
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			lock("side", { 0.3, 0.44, 0.46, 0.44, 0.46, 0.4, 0.24, 0 }, {
				{ 66 * s, 58, 0.1 },
				{ 76 * s, 32, 0.2 },
				{ 79 * s, 4, 0.2 },
				{ 77 * s, -26, 0.16 },
				head + V(0.86 * s, -1, -0.48),
				head + V(0.98 * s, -1.4, -0.56),
				head + V(0.86 * s, -1.8, -0.62),
				head + V(0.66 * s, -1.98, -0.62),
			}, { bones = 2, hold = 0.46, heavy = 0.4, rings = 14 })
			Mane.flick(lock, w, {
				turn = 86 * s,
				high = -2,
				reach = 0.44,
				up = 0.06,
				size = 0.98,
				root = 46,
				lift = 0.22,
				bones = 0,
			})
		end
		Fan.put(w, hair, {
			cuts = {
				{ -90, 0.1 },
				{ -66, 0.34 },
				{ -31, 0.54 },
				{ -9, 0.64 },
				{ 11, 0.64 },
				{ 33, 0.54 },
				{ 66, 0.34 },
				{ 90, 0.1 },
			},
			tips = {
				{ -76, -0.6, 0, 1.2 },
				{ -54, 0, 0, 0.95 },
				{ -22, 0.22, -2, 1 },
				{ 1, 0.04, 2, 1.05 },
				{ 24, 0.22, 2, 1 },
				{ 54, 0, 0, 0.95 },
				{ 76, -0.6, 0, 1.2 },
			},
			across = 6,
			lift = 0.17,
			puff = 0.07,
			step = 0.03,
			shade = hair.shadeOf,
			dark = 0.28,
			shine = w.Colour.mix(w.colours.hair, 0xFFFFFF, 0.55),
			shineAt = 0.6,
		})
	end,
}
