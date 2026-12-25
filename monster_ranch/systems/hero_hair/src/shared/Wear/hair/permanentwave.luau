--!native
--[[
	Permanent Wave: a short head of hair in five long waves that swing around it like water, with silver lights that break off here and there
	(closed rings were a stack of tyres). Before each ear a curl like a comma, one on the brow, and a row of them in the neck. In no wind
	of the world does a hair of it move. Page: design/hero/lands/film.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Mane = require(Build.Mane)
local Shell = require(Build.Shell)
local Slick = require(Build.Slick)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, cos, abs, atan2, sqrt, max, min, floor =
	math.rad, math.sin, math.cos, math.abs, math.atan2, math.sqrt, math.max, math.min, math.floor

local OWN = 0x26262E -- the hair it was drawn in
local EVERY = 0.345 -- from crest to crest, studs
local PART = -0.42 -- the parting lies over her left eye

-- Down to the lobe of the ear, behind her eye (from the side one sees it), and short in the neck.
local EDGE = Shell.line({
	{ -180, -0.62 },
	{ -140, -0.62 },
	{ -108, -0.64 },
	{ -86, -0.66 },
	{ -74, -0.3 },
	{ -60, 0.2 },
	{ -36, 0.6 },
	{ -14, 0.6 },
	{ 8, 0.46 },
	{ 34, 0.34 },
	{ 56, 0.14 },
	{ 73, -0.28 },
	{ 86, -0.66 },
	{ 108, -0.64 },
	{ 140, -0.62 },
	{ 180, -0.62 },
}, true)

-- Which wave a place lies in: 0 and 1 are crests, 0.5 is a trough. The waves run around her and swing up and down on their way.
local function wave(a: number, b: number, c: number): (number, number)
	local turn = atan2(a, -c)
	local from = sqrt((a - PART) ^ 2 + max(b, 0) ^ 2 * 0.2) -- over the crown they follow the parting
	local s = (0.9 - b + 0.17 * sin(turn * 3 + 0.6) + 0.12 * max(b - 0.55, 0) * from) / EVERY
	local n = floor(s)
	return s - n, n
end

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN, c.tip),
		line = Tone.line(w, OWN, c.hair, 0x050508, 0.75),
		shade = Tone.mix(w, OWN, c.hair, 0x050508, 0.55),
		deep = Tone.mix(w, OWN, c.hair, 0x050508, 0.75),
	}, { tipMuch = 0 })
end

-- Curls like commas, flat on the skin, wound inwards: { turn, height of the middle, how large, which way round, root }
local function curls(w: any, lock: any, list: { any })
	for _, one in list do
		local turn, high, r, round = one[1], one[2], one[3], one[4]
		local function on(u: number, v: number, lift: number): Vector3
			-- u to her right, v up, from the middle of the curl; laid onto the head.
			local t = rad(turn) + u
			local y = high + v
			local way = V(sin(t), 0, -cos(t))
			local far = 0.6
			for _ = 1, 26 do
				if w.Head.near(way.X * far, y, way.Z * far) > lift then
					break
				end
				far += 0.025
			end
			return w.M.head + V(way.X * far, y, way.Z * far)
		end
		local root = one[5]
		local path = { on(rad(root[1] - turn), root[2] - high, 0.12) }
		for i = 0, 6 do
			local a = rad(70 - 62 * i)
			local own = r * (1 - i * 0.105)
			table.insert(path, on(cos(a) * own * round, sin(a) * own, 0.075))
		end
		lock("curl", { 0.13, 0.15, 0.15, 0.12, 0.07, 0.01 }, path, {
			bones = 0,
			thick = 0.45,
			rings = 16,
			lines = {},
			tipFrom = 0.2,
			tipMuch = 0.35,
		})
	end
end

return {
	id = "permanentwave",
	slot = "hair",
	name = "Permanent Wave",
	set = "taketwo",
	tier = 4,
	channels = { "hair", "tip" },
	line = { front = 0.74, side = 0.2, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.24, ink = false, ring = 200, ears = false },
	back = function(w, hair)
		local lock = start(w, hair)
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local deep = Tone.mix(w, OWN, c.hair, 0x050508, 0.72)
		local grey, white = mix(c.hair, c.tip, 0.55), mix(c.tip, 0xFFFFFF, 0.55)
		-- Fine hairs that run across the waves, as a comb leaves them.
		local function hairs(a: number, b: number, z: number): number
			local s = wave(a, b, z)
			local t = (atan2(a, -z) + 0.16 * sin(s * 2 * math.pi)) * 13
			return abs(t - floor(t) - 0.5)
		end
		local drawn = {}
		local function paint(field: any, colour: any)
			table.insert(drawn, { field = field, colour = colour })
		end
		-- Three lights lie on every wave, pointed at both ends, and those of the next wave lie between them.
		local function lamp(a: number, z: number, n: number, share: number): number
			return max(cos(atan2(a, -z) * 3 + n * 2.3) - share, 0) / (1 - share)
		end
		paint(function(a, b, z)
			local s, n = wave(a, b, z)
			return (0.06 + 0.17 * lamp(a, z, n + 0.5, -0.5) - abs(s - 0.52)) * EVERY
		end, deep)
		paint(function(a, b, z)
			local s, n = wave(a, b, z)
			s, n = if s > 0.5 then s - 1 else s, if s > 0.5 then n + 1 else n
			local much = lamp(a, z, n, -0.25)
			return (0.21 * sqrt(much) - 0.02 - abs(s + 0.02)) * EVERY
				- (if hairs(a, b, z) < 0.1 then 0.025 else 0)
		end, grey)
		if not far then
			paint(function(a, b, z)
				local s, n = wave(a, b, z)
				s, n = if s > 0.5 then s - 1 else s, if s > 0.5 then n + 1 else n
				local much = lamp(a, z, n, 0.35)
				return (0.12 * sqrt(much) - 0.02 - abs(s - 0.01)) * EVERY
					- (if hairs(a, b, z) < 0.13 then 0.03 else 0)
			end, white)
			-- In the deepest place of each trough the ink; it breaks off too.
			paint(function(a, b, z)
				local s, n = wave(a, b, z)
				return 0.012 * min(lamp(a, z, n + 0.5, -0.7) * 3, 1)
					- 0.002
					- abs(s - 0.52 - 0.02 * sin(atan2(a, -z) * 9)) * EVERY
			end, Tone.line(w, OWN, c.hair, 0x050508, 0.9))
		end
		Slick.put(w, hair, {
			lift = 0.13,
			line = EDGE,
			ears = false,
			knots = { { -25, 80 } },
			from = {},
			more = function(a, b, z)
				local s = wave(a, b, z)
				-- In the neck it lies close.
				return 0.07 * cos(s * 2 * math.pi) * math.clamp((1.0 - b) * 2.2, 0, 1)
					- 0.07 * math.clamp((-b - 0.2) * 2.4, 0, 1)
			end,
			drawn = drawn,
			rows = 17,
			step = 7,
			back = 9,
			edge = 0.06,
			thin = 0.5,
			soft = 0.25,
		})
		-- In the neck a row of commas, half of them wound to the right, half to the left.
		if not far then
			local row = {}
			for _, turn in { 112, 137, 162 } do
				for side = 1, -1, -2 do
					table.insert(row, { turn * side, -0.7, 0.115, -side, { (turn - 12) * side, -0.42 } })
				end
			end
			curls(w, lock, row)
		end
	end,
	front = function(w, hair)
		curls(w, start(w, hair), {
			{ 66, -0.43, 0.165, 1, { 84, -0.08 } },
			{ -66, -0.43, 0.165, -1, { -84, -0.08 } },
			{ -12, 0.42, 0.14, 1, { -34, 0.74 } },
		})
	end,
}
