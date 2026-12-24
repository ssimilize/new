--!native
--[[
	Permanent Wave: a short head of hair in seven waves that lie on it like water, black in every trough, silver on every crest. Before
	each ear a curl like a comma, and one on the brow. In no wind of the world does a hair of it move. Page: design/hero/lands/film.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Mane = require(Build.Mane)
local Shell = require(Build.Shell)
local Slick = require(Build.Slick)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, cos, abs, atan2, sqrt, max, floor =
	math.rad, math.sin, math.cos, math.abs, math.atan2, math.sqrt, math.max, math.floor

local OWN = 0x26262E -- the hair it was drawn in
local EVERY = 0.262 -- from crest to crest, studs
local PART = -0.42 -- the parting lies over her left eye

-- Down to the lobe of the ear, a point forward on the cheek, and close in the neck.
local EDGE = Shell.line({
	{ -180, -0.84 },
	{ -120, -0.8 },
	{ -92, -0.72 },
	{ -72, -0.6 },
	{ -60, -0.2 },
	{ -46, 0.3 },
	{ -26, 0.66 },
	{ 0, 0.5 },
	{ 26, 0.34 },
	{ 46, 0.12 },
	{ 58, -0.18 },
	{ 70, -0.6 },
	{ 92, -0.72 },
	{ 120, -0.8 },
	{ 180, -0.84 },
}, true)

-- Which wave a place lies in: 0 and 1 are crests, 0.5 is a trough. The waves run around her and swing up and down on their way.
local function wave(a: number, b: number, c: number): (number, number)
	local turn = atan2(a, -c)
	local from = sqrt((a - PART) ^ 2 + max(b, 0) ^ 2 * 0.2) -- over the crown they follow the parting
	local s = (0.9 - b + 0.075 * sin(turn * 3 + 0.6) + 0.12 * max(b - 0.55, 0) * from) / EVERY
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

return {
	id = "permanentwave",
	slot = "hair",
	name = "Permanent Wave",
	set = "taketwo",
	tier = 4,
	channels = { "hair", "tip" },
	line = { front = 0.74, side = 0.2, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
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
		-- Broad grey on the upper side of a crest, black under it, and on its back a white light that comes and goes around her.
		paint(function(a, b, z)
			local s = wave(a, b, z)
			return (0.27 - abs(s - 0.5)) * EVERY
		end, deep)
		paint(function(a, b, z)
			local s = wave(a, b, z)
			s = if s > 0.5 then s - 1 else s
			return (0.17 - abs(s + 0.02)) * EVERY - (if hairs(a, b, z) < 0.1 then 0.02 else 0)
		end, grey)
		if not far then
			paint(function(a, b, z)
				local s, n = wave(a, b, z)
				s = if s > 0.5 then s - 1 else s
				local turn = atan2(a, -z)
				local lamp = 0.5 + 0.5 * cos((turn - 0.75 - 0.35 * (n % 2)) * 2)
				return (0.13 * lamp - 0.02 - abs(s + 0.01)) * EVERY
					- (if hairs(a, b, z) < 0.13 then 0.03 else 0)
			end, white)
			-- In the deepest place of each trough the ink.
			paint(function(a, b, z)
				local s = wave(a, b, z)
				return 0.011 - abs(s - 0.52 - 0.02 * sin(atan2(a, -z) * 9)) * EVERY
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
				return 0.062 * cos(s * 2 * math.pi) * math.clamp((1.0 - b) * 2.2, 0, 1)
			end,
			drawn = drawn,
			rows = 17,
			step = 7,
			back = 9,
			edge = 0.06,
			thin = 0.5,
			soft = 0.25,
		})
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		-- The commas: flat on her cheeks and on her brow, wound inwards.
		for _, one in
			{
				-- turn, height of its middle, how large, which way round, root
				{ 57, -0.43, 0.165, 1, { 74, -0.08 } },
				{ -57, -0.43, 0.165, -1, { -74, -0.08 } },
				{ -12, 0.42, 0.14, 1, { -34, 0.74 } },
			}
		do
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
	end,
}
