--!native
-- Lavender, down to the hip in big slow waves, wide as a cloud; the ends curl; the fringe parts over the brows.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xCCA9F5 -- the hair it was drawn in

local function start(w: any, hair: any): any
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, w.colours.hair, 0x4A2A8A, 0.6),
		dusk = 0x7A4AC8,
		much = 0.27,
		lines = 1,
		calm = 0.06,
		light = w.Colour.mix(w.colours.hair, 0xFFFFFF, 0.34),
		glint = w.Colour.mix(w.colours.hair, 0xFFFFFF, 0.5),
	}, { stiff = 0.6, tipFrom = 0.45, thick = 0.4 })
end

return {
	id = "moonveil",
	slot = "hair",
	name = "Moonlit Veil",
	set = "moonwitch",
	tier = 2,
	channels = { "hair", "tip" },
	-- Moonlight that stays behind.
	live = require(Live.Dust)({
		spot = "moon",
		sprite = "star",
		colour = { 0xFFFFFF, 0xCFC4FF },
		rate = 0.35,
		fast = 6,
		awake = 16,
		size = 0.2,
		gravity = 0.35,
		turn = 70,
		life = { 1, 1.9 },
		felt = { "star", "gift", "love" },
		throw = 8,
	}),
	line = { front = 0.78, side = 0.12, shade = 0.1 },
	cap = { back = -0.8, lift = 0.12, cell = 0.22, ring = 200 },
	back = function(w, hair)
		-- Where it comes loose: all along the lower edge.
		for i = 0, 6 do
			local a = math.rad(100 + i * 26.7)
			w:Spot("moon", "neck", w.M.head + V(math.sin(a) * 1.25, -1.5, -math.cos(a) * 1.25 + 0.1))
		end
		local lock = start(w, hair)
		local function fall(name: string, turn: number, low: number, size: number, o: any)
			return lock(
				name,
				{
					size * 0.5,
					size * 0.9,
					size,
					size * 0.9,
					size * 1.12,
					size * 0.92,
					size * 1.02,
					size * 0.56,
					0,
				},
				Mane.fall(w, {
					turn = turn,
					low = low,
					lift = o.lift,
					spread = o.spread or 1.34,
					back = o.back or 0.24,
					waves = 2.4,
					much = o.much or 0.25,
					swell = o.swell or 0.95,
					phase = o.phase or -1.9,
					flick = o.flick or -0.12,
					steps = 20,
				}),
				{
					chain = o.chain,
					bones = 3,
					hold = 0.42,
					soft = 0.8,
					along = o.along,
					stiff = 0.32,
					damp = 0.5,
					heavy = 0.5,
					wind = 0.9,
					rise = false, -- power spreads it like water
					rings = o.rings or 28,
					dark = o.dark,
					fine = o.fine,
					light = o.light,
					thick = 0.4,
				}
			)
		end
		for _, t in { 114, 158, 202, 246 } do
			fall("under", t, -2.7, 1.24, {
				lift = 0,
				back = -0.1,
				spread = 1.02,
				light = false,
				much = 0.1,
				swell = 0.3,
				dark = 1,
				fine = 0,
				rings = 11,
			})
		end
		-- Neighbours swing on the same bones: apart they were a heap of cards in the wind.
		local held: { [number]: any } = {}
		for i, t in { 94, 266, 120, 240, 150, 210, 180 } do
			local side = if t > 180 then -1 else 1
			local group = if i > 4 then 0 else side
			local chain = fall(
				"fall",
				t,
				if t == 180 then -3.15 elseif i < 3 then -3.1 else -2.85 + 0.14 * (i % 3),
				if t == 180 then 1.3 else 1.08,
				{
					chain = held[group],
					-- The bones go straight down between those that share them. (Along a wave they lie askew, and the lock
					-- on the other side of the head began to swing at the crown: in a fall it was a sail.)
					along = Mane.fall(w, {
						turn = if group == 0 then 180 else 180 - 73 * side,
						low = -3,
						lift = 0.14,
						spread = 1.2,
						back = 0.24,
					}),
					lift = 0.14,
					-- Both sides wave alike, as in a mirror.
					phase = if t == 180 then -0.4 else -1.9,
					flick = if i < 3 then -0.22 else -0.12,
					much = if side < 0 and i > 2 then -0.25 else 0.25,
					swell = if side < 0 and i > 2 then -0.95 else 0.95,
				}
			)
			held[group] = held[group] or chain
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
