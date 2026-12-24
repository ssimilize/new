--!native
-- A short mop that has seen no comb since the start: choppy over the brow, soft curls that lie across each other behind.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0x4A2A38 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x140812, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x260F22, 0.34),
		deep = Tone.mix(w, OWN, c.hair, 0x220D1E, 0.5),
		light = Tone.glint(w, OWN, 0x84504E),
		lines = 0,
	}, { tipMuch = 0, bones = 0, thick = 0.56, rings = 9 })
end

-- How far the hair stands away from the axis of the head, by height.
local FAR =
	{ { 1.3, 0.3 }, { 1.1, 0.66 }, { 0.8, 0.96 }, { 0.4, 1.12 }, { 0, 1.18 }, { -0.4, 1.12 }, { -0.8, 0.88 } }
local function far(y: number): number
	for i = 1, #FAR - 1 do
		local a, b = FAR[i], FAR[i + 1]
		if y >= b[1] then
			return a[2] + (b[2] - a[2]) * math.clamp((a[1] - y) / (a[1] - b[1]), 0, 1)
		end
	end
	return FAR[#FAR][2]
end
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
	id = "cratermop",
	slot = "hair",
	name = "Crater Mop",
	set = "firstcheese",
	tier = 1,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.6, lift = 0.12, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local _, whole = Act.heap(w, { quick = 10, much = 0.8 })
		-- The mass below: short round points around the neck.
		local cuts, tips = {}, {}
		for i = 0, 9 do
			cuts[i + 1] = { 80 + 200 * i / 9, -0.46 - 0.12 * math.sin(math.pi * i / 9) }
			if i < 9 then
				local t = 80 + 200 * (i + 0.5) / 9
				tips[i + 1] = {
					t,
					-0.66 - 0.16 * math.sin(math.pi * (i + 0.5) / 9) - 0.05 * (i % 2),
					if t < 180 then -4 else 4,
					0.85,
				}
			end
		end
		Fan.put(w, hair, {
			name = "over",
			part = { 180, 88 },
			cuts = cuts,
			tips = tips,
			lift = 0.26,
			puff = 0.08,
			step = 0.04,
			crown = true,
			throw = false,
			lines = 0,
			shade = hair.shadeOf,
			dark = 0.3,
			shine = Tone.glint(w, OWN, 0x74464A),
			shineAt = 0.6,
		})
		-- Curls that lie across each other: { turn, height, size, side }, the lowest first.
		for i, one in
			{
				{ 196, -0.5, 0.62, -1 },
				{ 166, -0.52, 0.62, 1 },
				{ 226, -0.46, 0.6, -1 },
				{ 136, -0.46, 0.6, 1 },
				{ 254, -0.4, 0.58, -1 },
				{ 106, -0.4, 0.58, 1 },
				{ 180, 0.02, 0.76, -1 },
				{ 214, 0.06, 0.7, -1 },
				{ 146, 0.04, 0.72, 1 },
				{ 246, 0.12, 0.66, -1 },
				{ 114, 0.12, 0.66, 1 },
				{ 166, 0.56, 0.78, 1 },
				{ 202, 0.6, 0.7, -1 },
				{ 128, 0.58, 0.66, 1 },
				{ 236, 0.58, 0.66, -1 },
			}
		do
			comma(w, lock, one[1], one[2], one[3], one[4], {
				dark = 0.2,
				light = if i > 6 then nil else false,
				lift = if i > 6 then 0.03 else -0.02,
				bones = if i > 6 or w.far then 0 else 1,
				hold = 0.4,
				whole = if i > 6 then whole else nil,
			})
		end
		-- Two on the crown that fall apart.
		lock("tuft", { 0.2, 0.44, 0.52, 0.42, 0.22, 0 }, {
			{ 150, 74, 0.1 },
			{ 60, 82, 0.18 },
			{ 34, 70, 0.24 },
			{ 36, 58, 0.24 },
			{ 44, 48, 0.24 },
		})
		lock("tuft", { 0.2, 0.44, 0.54, 0.44, 0.24, 0 }, {
			{ 200, 74, 0.1 },
			{ 290, 80, 0.18 },
			{ 312, 66, 0.24 },
			{ 304, 52, 0.26 },
			{ 296, 40, 0.26 },
		})
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		for s = -1, 1, 2 do
			-- Before the ears, short and ragged.
			lock("side", { 0.3, 0.52, 0.56, 0.46, 0.26, 0 }, {
				{ 58 * s, 52, 0.08 },
				{ 68 * s, 28, 0.2 },
				{ 71 * s, 6, 0.2 },
				{ 70 * s, -14, 0.15 },
				{ 66 * s, -30, 0.08 },
			})
			-- Beside them two that turn out: the bumps of the outline.
			for i, path in
				{
					{
						{ 0.9, 0.62 },
						{ 1.06, 0.36 },
						{ 1.16, 0.06 },
						{ 1.2, -0.2 },
						{ 1.32, -0.34 },
						{ 1.42, -0.28 },
					},
					{
						{ 0.78, 0.94 },
						{ 1.0, 0.76 },
						{ 1.16, 0.5 },
						{ 1.24, 0.26 },
						{ 1.36, 0.16 },
						{ 1.44, 0.26 },
					},
				}
			do
				local own = {}
				for k, p in path do
					own[k] = w.M.head + V(p[1] * s, p[2], -0.3 + 0.05 * k + 0.05 * i)
				end
				lock("side", { 0.3, 0.52, 0.58, 0.46, 0.24, 0 }, own, {
					bones = if w.far then 0 else 1,
					hold = 0.4,
					thick = 0.8,
					out = V(0.5 * s, 0.1, -1),
					light = if i == 2 then nil else false,
				})
			end
		end
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 86 },
			cuts = {
				{ -80, 0.1 },
				{ -51, 0.4 },
				{ -29, 0.5 },
				{ -14, 0.66 },
				{ 14, 0.44 },
				{ 27, 0.5 },
				{ 50, 0.4 },
				{ 80, 0.1 },
			},
			tips = {
				{ -64, 0.0, -3, 1.1 },
				{ -40, 0.2, 3, 1.05 },
				{ -22, 0.26, 5, 1.1 },
				{ 2, 0.1, -5, 0.95 },
				{ 20, 0.3, -4, 1 },
				{ 37, 0.18, -4, 1.05 },
				{ 64, 0.0, 3, 1.1 },
			},
			across = 6,
			lift = 0.2,
			puff = 0.09,
			step = 0.05,
			lines = 0,
			shade = hair.shadeOf,
			dark = 0.28,
			shine = Tone.glint(w, OWN, 0x84504E),
			shineAt = 0.55,
			stroke = true,
		})
	end,
}
