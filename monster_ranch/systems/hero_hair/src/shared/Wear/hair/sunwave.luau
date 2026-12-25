--!native
-- Pale gold, parted in the middle, in long soft waves down to the hip.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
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
		much = 0.28,
		deep = function(before)
			return Tone.mix(w, OWN, before, 0xD08A34, 0.42)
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
	-- Gold dust off the tips.
	live = require(Live.Dust)({
		spot = "gold",
		sprite = "star",
		colour = { 0xFFFFFF, 0xFFD968 },
		rate = 0.35,
		fast = 7,
		awake = 18,
		size = 0.22,
		gravity = 0.35,
		turn = 80,
		life = { 1, 1.9 },
		felt = { "star", "gift", "love" },
		throw = 8,
	}),
	line = { front = 0.78, side = 0.12, shade = 0.1 },
	cap = { back = -0.8, lift = 0.05, cell = 0.22, ink = false, ring = 200 },
	back = function(w, hair)
		-- Where it comes loose: all along the lower edge.
		for i = 0, 6 do
			local a = math.rad(96 + i * 28.0)
			w:Spot("gold", "neck", w.M.head + V(math.sin(a) * 1.5, -2.0, -math.cos(a) * 1.5 + 0.1))
		end
		local lock = start(w, hair)
		local function fall(name: string, turn: number, low: number, size: number, o: any)
			return lock(
				name,
				{ size * 0.5, size * 0.92, size, size * 0.94, size, size * 0.9, size * 0.72, 0 },
				Mane.fall(w, {
					turn = turn,
					low = low,
					lift = o.lift,
					spread = o.spread,
					belly = o.belly,
					out = o.out,
					back = 0.2 + (o.back or 0),
					waves = 0.68 * (1.9 - low), -- the same wave on long and short ones: they lie side by side
					much = o.much or 0.13,
					phase = 0.5,
					swell = o.swell,
					steps = 22,
					flick = 0.14,
				}),
				{
					chain = o.chain,
					bones = o.bones or 3,
					hold = 0.42,
					stiff = 0.32,
					damp = 0.5,
					heavy = 0.5,
					wind = 0.9,
					rise = false, -- power spreads it like water; straight up it would be a pair of antlers
					rings = o.rings or 23,
					dark = o.dark,
					fine = o.fine,
					thick = o.thick or 0.32,
					ink = o.ink,
				}
			)
		end
		-- As on the sheet: one full wavy mass, the same on both sides, that swells at the shoulders. The outer locks reach the
		-- hip, those in the middle end above her sash, so that its bow is seen.
		for _, one in { { 112, -2.2, 1.0 }, { 152, -1.45, 0.95 } } do
			for side = -1, 1, 2 do
				fall("under", 180 + (one[1] - 180) * side, one[2], one[3], {
					lift = 0,
					back = -0.3,
					much = 0.08,
					swell = 0.3,
					belly = 1.3,
					spread = 1.2,
					dark = 0.5,
					fine = 0,
					rings = 12,
					bones = 2,
				})
			end
		end
		-- One over and the one under it swing on the same bones: apart they were a heap of cards in the wind.
		local held: { [number]: any } = {}
		for _, one in
			{ -- turn, low, width, wave across, wave out, belly, end, lift (one over, one under: at one height they cut into each other)
				{ 92, -2.3, 0.94, 0.15, 0.6, 1.5, 1.3, 0.22 },
				{ 115, -2.68, 1.08, 0.2, 0.5, 1.58, 1.34, 0.08 },
				{ 137, -2.55, 1.02, 0.2, 0.5, 1.56, 1.4, 0.23 },
				-- (The middle one first: those beside it swing on its bones. On those of the outer locks they broke in a fall.)
				{ 180, -1.56, 0.8, 0.16, 0.4, 1, 1, 0.26 },
				{ 159, -1.7, 1.0, 0.18, 0.4, 1.2, 1.25, 0.07 },
			}
		do
			for side = if one[1] == 180 then 1 else -1, 1, 2 do
				local over = one[8] > 0.1
				local chain = fall("fall", 180 + (one[1] - 180) * side, one[2], one[3], {
					chain = if over then nil else held[side],
					lift = one[8],
					thick = if one[8] < 0.1 then 0.18 else 0.34,
					-- Where a thin one bends under a thick one its line showed as a black slit.
					ink = if one[8] < 0.1 then 0.012 else nil,
					out = one[8] * 1.2 - 0.1,
					much = one[4], -- all to one side at one height, or they would cut into each other
					swell = one[5],
					belly = one[6],
					spread = one[7],
				})
				held[side] = if over and type(chain) == "table" then chain else nil
				if one[1] == 180 then
					held[-1] = held[1]
				end
			end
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
