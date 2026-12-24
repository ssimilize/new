--!native
-- Thick red curls full of wind: they roll out from under a hat, swing up at the sides, hang in fat round ends behind.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Shell = require(Build.Shell)
local Tone = require(Build.Tone)

local OWN = 0xC43F33 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x35060C, 0.68),
		shade = Tone.mix(w, OWN, c.hair, 0x7A0E24, 0.48),
		deep = Tone.mix(w, OWN, c.hair, 0x6A0A20, 0.62),
		light = Tone.glint(w, OWN, 0xE8704F),
		lines = 0,
	}, { tipMuch = 0, bones = 0, thick = 0.66, rings = if w.far then 6 else 10 })
end

-- How far the curls stand away from the axis of the head, by height: close at the crown, widest at the cheeks.
local FAR =
	{ { 1.1, 0.62 }, { 0.8, 1.0 }, { 0.45, 1.24 }, { 0, 1.4 }, { -0.5, 1.44 }, { -0.9, 1.3 }, { -1.3, 1.06 } }
local function far(y: number): number
	for i = 1, #FAR - 1 do
		local a, b = FAR[i], FAR[i + 1]
		if y >= b[1] then
			return a[2] + (b[2] - a[2]) * math.clamp((a[1] - y) / (a[1] - b[1]), 0, 1)
		end
	end
	return FAR[#FAR][2]
end

-- { turn, height in studs, studs further out }
local function way(w: any, list: any): any
	local out = {}
	for i, p in list do
		local a, r = math.rad(p[1]), far(p[2]) + (p[3] or 0)
		out[i] = w.M.head + V(math.sin(a) * r, p[2], -math.cos(a) * r)
	end
	return out
end

-- A comma, seen from outside in parts of its size: broad on its way down, around, and a small hook up. { to its side, up }
local COMMA = {
	{ 0, 0.72 },
	{ -0.12, 0.42 },
	{ -0.12, 0.08 },
	{ 0.08, -0.2 },
	{ 0.4, -0.27 },
	{ 0.68, -0.14 },
	{ 0.82, 0.06 },
}
local BROAD = { 0.5, 0.84, 0.94, 0.84, 0.6, 0.32, 0 }

-- turn and height of its middle, size, side = 1: its point turns to the right of who looks at it
local function comma(w: any, lock: any, turn: number, y: number, size: number, side: number, o: any?)
	local list, wide = {}, {}
	for i, p in COMMA do
		local up = y + p[2] * size
		-- Its root lies under the row above, its hook stands off.
		local more = (if i == 1 then -0.2 elseif i == 2 then -0.02 else 0.06 + 0.02 * i)
			+ ((o and o.lift) or 0)
		list[i] = { turn - math.deg(p[1] * size * side / (far(up) + more)), up, more }
		wide[i] = BROAD[i] * size
	end
	local own = o or {}
	own.lit = -side -- the shade lies along its lower edge
	if own.whole then
		own.chain = own.whole(way(w, { { turn, y, 0.1 } })[1]) -- it wobbles as one piece
	end
	lock("curl", wide, way(w, list), own)
end

return {
	id = "saltcurls",
	slot = "hair",
	name = "Salt and Curls",
	set = "crosswind",
	tier = 2,
	channels = { "hair", "tip" },
	-- Still wet from the last wave: in the flight it sprays.
	live = require(Live.Dust)({
		spot = "spray",
		sprite = "drop",
		colour = { 0xF2FDFF, 0x8FD8F0 },
		rate = 0.12,
		fast = 8,
		awake = 16,
		size = 0.22,
		gravity = 1.6,
		turn = 0,
		life = { 0.6, 1.2 },
		felt = { "star", "bump" },
		throw = 10,
	}),
	line = { front = 0.74, side = 0.16, shade = 0.1 },
	cap = { back = -0.6, lift = 0.12, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		-- Where it comes loose: all along the lower edge.
		for i = 0, 7 do
			local a = math.rad(96 + i * 24.0)
			w:Spot("spray", "neck", w.M.head + V(math.sin(a) * 1.3, -0.7, -math.cos(a) * 1.3 + 0.1))
		end
		local lock = start(w, hair)
		local _, whole = Act.heap(w, { quick = 9, much = 1.1 })
		-- The ground under them: hair in the shade, as full as they are, so that no hole opens.
		local near = w.Head.near
		local function form(a: number, b: number, z: number): number
			local full = math.sqrt(a * a + z * z)
				- far(b)
				+ 0.03
				+ 1.1 * math.max(-z - 0.1, 0)
				+ 4 * math.max(b - 0.2, 0)
			return math.min(near(a, b, z) - 0.24, full * 0.85)
		end
		local line = Shell.line({
			{ 0, 0.5 },
			{ 46, 0.4 },
			{ 62, 0.1 },
			{ 74, -0.4 },
			{ 90, -0.8 },
			{ 120, -1.02 },
			{ 180, -1.1 },
		})
		Shell.put(
			w,
			Shell.make(
				w,
				{ form = form, line = line, edge = 0.06, thin = 0.5, step = 14, back = 15, rows = 6 }
			),
			{ name = "under", form = form, colour = hair.shadeOf, tones = false, finish = hair.finish }
		)
		-- The crown: broad round ends that part to both sides.
		Fan.put(w, hair, {
			name = "crown",
			part = { 180, 88 },
			cuts = {
				{ 72, 0.34 },
				{ 100, 0.4 },
				{ 128, 0.44 },
				{ 156, 0.4 },
				{ 196, 0.44 },
				{ 226, 0.44 },
				{ 258, 0.4 },
				{ 288, 0.34 },
			},
			tips = {
				{ 88, 0.12, -4, 0.8 },
				{ 114, 0.14, -8, 0.8 },
				{ 140, 0.12, -10, 0.8 },
				{ 180, 0.02, -8, 0.8 },
				{ 212, 0.12, 8, 0.8 },
				{ 242, 0.14, 8, 0.8 },
				{ 272, 0.12, 4, 0.8 },
			},
			lift = 0.26,
			puff = 0.12,
			step = 0.05,
			crown = true,
			across = 4,
			lines = 0,
			throw = false,
			shade = hair.shadeOf,
			shine = Tone.glint(w, OWN, 0xE8704F),
			shineAt = 0.55,
		})
		-- Roof tiles of curls, the lowest row first and smallest: { turn, height, size, side, further out }.
		for i, one in
			{
				{ 180, -1.0, 0.66, 1, 0 },
				{ 208, -0.94, 0.66, -1, 0 },
				{ 152, -0.94, 0.66, 1, 0 },
				{ 234, -0.88, 0.64, -1, 0 },
				{ 126, -0.88, 0.64, 1, 0 },
				{ 260, -0.8, 0.62, -1, 0.04 },
				{ 100, -0.8, 0.62, 1, 0.04 },
				{ 198, -0.5, 0.74, -1, 0.06 },
				{ 164, -0.54, 0.74, 1, 0.06 },
				{ 228, -0.4, 0.74, -1, 0.06 },
				{ 134, -0.42, 0.74, 1, 0.06 },
				{ 256, -0.24, 0.72, -1, 0.1 },
				{ 104, -0.24, 0.72, 1, 0.1 },
				{ 215, 0.12, 0.8, -1, 0.12 },
				{ 147, 0.1, 0.8, 1, 0.12 },
				{ 244, 0.24, 0.72, -1, 0.12 },
				{ 116, 0.24, 0.72, 1, 0.12 },
				{ 184, 0.08, 0.94, 1, 0.2 },
			}
		do
			comma(w, lock, one[1], one[2], one[3], one[4], {
				dark = if i <= 7 then 0.4 elseif i <= 13 then 0.32 else 0.1,
				light = if i <= 7 then false else nil,
				lift = one[5],
				rings = if i <= 7 then 8 else 9,
				-- The lowest row hangs free, what lies above it wobbles.
				bones = if i <= 7 and not w.far then 1 else 0,
				hold = 0.4,
				whole = if i <= 7 then nil else whole,
			})
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		-- Before the ears three on each side, one below the other: each swings in, out again and ends in a hook.
		local head = w.M.head
		for s = -1, 1, 2 do
			for i, path in
				{
					{
						{ 0.92, -0.34 },
						{ 0.9, -0.62 },
						{ 0.88, -0.88 },
						{ 1.02, -1.1 },
						{ 1.26, -1.1 },
						{ 1.38, -0.92 },
						{ 1.28, -0.8 },
					},
					{
						{ 1.0, 0.16 },
						{ 1.05, -0.14 },
						{ 1.16, -0.42 },
						{ 1.4, -0.56 },
						{ 1.62, -0.44 },
						{ 1.64, -0.24 },
						{ 1.52, -0.16 },
					},
					{
						{ 0.9, 0.66 },
						{ 1.02, 0.38 },
						{ 1.18, 0.12 },
						{ 1.42, 0.02 },
						{ 1.62, 0.14 },
						{ 1.64, 0.34 },
						{ 1.52, 0.4 },
					},
				}
			do
				if i == 3 and w.far then
					break -- from afar the curls behind it stand for the topmost
				end
				local own = {}
				for k, p in path do
					own[k] = head + V(p[1] * s, p[2], -0.36 + 0.03 * k + 0.05 * i)
				end
				lock("side", { 0.22, 0.44, 0.52, 0.5, 0.4, 0.22, 0 }, own, {
					bones = if i < 3 and not w.far then 1 else 0,
					hold = 0.4,
					rings = if w.far then 5 else 9,
					thick = 0.8,
					out = V(0.75 * s, 0.1, -1),
					dark = 0.16,
				})
			end
			lock("cheek", { 0.24, 0.44, 0.5, 0.42, 0.24, 0 }, {
				{ 56 * s, 48, 0.08 },
				{ 66 * s, 24, 0.14 },
				{ 68 * s, 2, 0.14 },
				{ 64 * s, -18, 0.1 },
				{ 51 * s, -25, 0.05 },
			}, { rings = if w.far then 4 else 10 })
		end
		Fan.put(w, hair, {
			name = "fringe",
			part = { -16, 82 },
			cuts = {
				{ -84, 0.1 },
				{ -58, 0.36 },
				{ -30, 0.66 },
				{ -12, 0.76 },
				{ 14, 0.66 },
				{ 40, 0.5 },
				{ 84, 0.1 },
			},
			tips = {
				{ -68, -0.1, -6, 0.9 },
				{ -46, 0.34, -6, 1 },
				{ -20, 0.62, -4, 1 },
				{ 2, 0.5, 6, 1 },
				{ 28, 0.38, 8, 1 },
				{ 66, -0.06, 6, 0.9 },
			},
			lift = 0.15,
			puff = 0.07,
			step = 0.03,
			across = 4,
			rows = 5,
			lines = 0,
			shade = hair.shadeOf,
			dark = 0.3,
		})
		-- The sweep over her right brow, its end thrown up.
		lock("sweep", { 0.34, 0.6, 0.7, 0.66, 0.5, 0.28, 0 }, {
			{ -14, 62, 0.06 },
			{ 8, 50, 0.14 },
			{ 28, 35, 0.19 },
			{ 46, 24, 0.22 },
			{ 60, 20, 0.28 },
			{ 70, 28, 0.38 },
		}, { rings = if w.far then 5 else 11 })
		-- The curl that has fallen on her forehead: it lies on the sweep and turns back between her eyes.
		lock("kiss", { 0.16, 0.42, 0.56, 0.58, 0.48, 0.28, 0 }, {
			{ -30, 52, 0.06 },
			{ -17, 57, 0.14 },
			{ -2, 53, 0.2 },
			{ 8, 40, 0.22 },
			{ 7, 24, 0.18 },
			{ -6, 11, 0.1 },
		}, { rings = if w.far then 5 else 11 })
	end,
}
