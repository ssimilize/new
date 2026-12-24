--!native
-- Pale gold, parted in the middle, in long soft waves down to the hip.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xFCDC9A -- the hair it was drawn in

local function start(w: any, hair: any): any
	return Mane.begin(w, hair, {
		own = OWN,
		glint = w.Colour.mix(w.colours.hair, 0xFFFFFF, 0.55),
		line = Tone.line(w, OWN, w.colours.hair, 0x9A5A1E, 0.62),
		dusk = 0xDC9A44,
		much = 0.34,
		deep = function(before)
			return Tone.mix(w, OWN, before, 0xD08A34, 0.46)
		end,
		lines = 2,
		calm = 0.06,
	}, { stiff = 0.6, tipFrom = 0.45, thick = 0.4 })
end

return {
	id = "sunwave",
	slot = "hair",
	name = "Sunlit Waves",
	set = "sixwings",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.78, side = 0.12, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.22, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local function fall(name: string, turn: number, low: number, size: number, o: any)
			lock(
				name,
				{ size * 0.5, size * 0.92, size, size * 0.94, size, size * 0.9, size * 0.72, 0 },
				Mane.fall(w, {
					turn = turn,
					low = low,
					lift = o.lift,
					spread = 1.46,
					back = 0.2 + (o.back or 0),
					waves = 2.6,
					much = o.much or 0.13,
					phase = o.phase,
					swell = o.swell,
					steps = 18,
					flick = 0.1,
				}),
				{
					bones = 3,
					hold = 0.42,
					stiff = 0.32,
					damp = 0.5,
					heavy = 0.5,
					wind = 0.9,
					rings = o.rings or 21,
					dark = o.dark,
					fine = o.fine,
					thick = 0.32,
				}
			)
		end
		for _, t in { 114, 158, 202, 246 } do
			fall("under", t, -2.3, 0.96, {
				lift = 0,
				back = -0.34,
				much = 0.08,
				swell = 0.3,
				dark = 1,
				fine = 0,
				phase = 0.5,
				rings = 12,
			})
		end
		for i, t in { 94, 266, 118, 242, 146, 214, 180 } do
			fall("fall", t, -2.75 + 0.12 * (i % 3), 0.88, {
				lift = 0.13,
				phase = 0.5 + (t - 180) * 0.008,
				much = 0.24,
				swell = if i < 3 then 1.05 else 0.7,
			})
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			-- Down before the shoulders, the ends turn out.
			lock("side", { 0.3, 0.46, 0.46, 0.42, 0.42, 0.36, 0.2, 0 }, {
				{ 62 * s, 62, 0.12 },
				{ 74 * s, 34, 0.2 },
				{ 78 * s, 4, 0.2 },
				{ 76 * s, -26, 0.14 },
				head + V(0.8 * s, -1, -0.5),
				head + V(0.86 * s, -1.36, -0.6),
				head + V(1.02 * s, -1.62, -0.6),
				head + V(1.24 * s, -1.6, -0.52),
			}, { bones = 2, hold = 0.46, heavy = 0.4, rings = 13 })
			-- One that flicks out over the temple.
			Mane.flick(lock, w, {
				turn = 86 * s,
				high = 2,
				reach = 0.4,
				up = 0.2,
				size = 0.9,
				root = 52,
				lift = 0.24,
				bones = 0,
			})
		end
		Fan.put(w, hair, {
			cuts = { { -90, 0.1 }, { -66, 0.36 }, { -11, 0.64 }, { 8, 0.64 }, { 64, 0.36 }, { 90, 0.1 } },
			tips = {
				{ -76, -0.6, 0, 1.2 },
				{ -52, 0, 0, 0.9 },
				{ -2, 0.12, 3, 1.05 },
				{ 50, 0, 0, 0.9 },
				{ 76, -0.6, 0, 1.2 },
			},
			across = 8,
			lift = 0.17,
			puff = 0.06,
			step = 0.02,
			shade = hair.shadeOf,
			dark = 0.26,
			lines = 2,
			shine = w.Colour.mix(w.colours.hair, 0xFFFFFF, 0.6),
			shineAt = 0.6,
		})
	end,
}
