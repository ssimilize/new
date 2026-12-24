--!native
-- A ball dress for the head: great rolls piled up behind a tiara, a fringe swept over her brow, one long curl on her shoulder.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Curl = require(Build.Curl)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0xFB9E96 -- the hair it was drawn in
local LIGHT = V(0.42, 0.83, -0.36).Unit
local TURN = math.pi * 2

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x5A1238, 0.72),
		shade = Tone.mix(w, OWN, c.hair, 0xC23E5C, 0.6),
		deep = Tone.mix(w, OWN, c.hair, 0xB0304E, 0.74),
		light = Tone.glint(w, OWN, 0xFFCDBB),
	}, { tipMuch = 0, bones = 0, thick = 0.6, rings = 12 })
end

-- One roll: a ball that is wound up. Its winding is a drawn line, in the shade on one side of it and with a light on the other.
-- { at = Vector3, out = Vector3 (where the spiral looks), r, long, flat, turns, hand, from }
local function roll(w: any, hair: any, whole: any, o: any)
	local at, out = w.M.head + o.at, o.out.Unit
	local x = (if math.abs(out.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis):Cross(out).Unit
	local place = CFrame.fromMatrix(at, x, out)
	local r, flat, turns, hand = o.r, o.flat or 0.86, o.turns or 3.2, o.hand or 1
	local ball = Small.ball(w, r, w.colours.hair, { sides = o.sides or 18, rows = o.rows or 11, flat = flat })
	local light = place:VectorToObjectSpace(LIGHT)
	local function lit(a: number, b: number, c: number): number
		return (a * light.X + b / flat * light.Y + c * light.Z) / r
	end
	-- How far out in its winding a place is, 0 to 1.
	local function wind(a: number, b: number, c: number): number
		local e = math.acos(math.clamp(b / flat / r, -1, 1)) / math.pi
		return (e * turns + hand * math.atan2(c, a) / TURN + (o.from or 0)) % 1
	end
	local wide = r * math.pi / turns
	if not w.far then
		ball.rules = {
			{
				field = function(a, b, c)
					local f = wind(a, b, c)
					return math.max(
						(-0.34 - lit(a, b, c)) * r,
						math.min((0.3 - f) * wide, (0.62 - lit(a, b, c)) * r)
					)
				end,
				inside = hair.shadeOf,
			},
			{
				field = function(a, b, c)
					return math.min(
						0.055 - math.abs(wind(a, b, c) - 0.62) * wide,
						(lit(a, b, c) - 0.42) * r * 0.6
					)
				end,
				inside = Tone.glint(w, OWN, 0xFFCDBB),
			},
			{
				field = function(a, b, c)
					local f = wind(a, b, c)
					return 0.021 - math.min(f, 1 - f) * wide
				end,
				inside = hair.line,
			},
		}
	end
	local put = Small.on(w, place, whole(at))
	put.name, put.finish, put.tones, put.far = "roll", hair.finish, false, true
	put.thin = false -- from afar it is coarse already: thinned once more it broke into shards with holes
	w:Put(ball, put)
end

return {
	id = "rosecoil",
	slot = "hair",
	name = "Rose Coiffure",
	set = "gemqueen",
	tier = 3,
	channels = { "hair", "tip" },
	-- A light runs over the rolls, from one ear to the other.
	live = require(Live.Glint)({ spot = "roll", every = 4.2, size = 0.8, run = true, colour = "hair" }),
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.6, lift = 0.08, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local _, whole = Act.heap(w, { quick = 7, much = 0.8 })
		for _, at in
			{ V(1.62, 1.5, 0), V(1, 2.2, -0.35), V(0, 2.62, -0.4), V(-1, 2.2, -0.35), V(-1.62, 1.5, 0) }
		do
			w:Spot("roll", "neck", w.M.head + at)
		end
		-- Combed up from the neck to the rolls.
		Slick.put(w, hair, {
			lift = 0.09,
			step = 11,
			back = 13,
			line = Slick.COVER,
			knots = { { 180, 50 }, { 120, 60 }, { 240, 60 } },
			both = true,
			lit = Tone.glint(w, OWN, 0xFFCDBB),
			from = {
				{ 84, -20 },
				{ 104, -30 },
				{ 124, -36 },
				{ 146, -40 },
				{ 168, -41 },
			},
		})
		-- Two broad waves that go up behind the ears.
		for s = -1, 1, 2 do
			lock("sweep", { 0.1, 0.5, 0.78, 0.84, 0.66, 0.3 }, {
				{ 180 - s * 14, -38, 0.12 },
				{ 180 - s * 30, -26, 0.26 },
				{ 180 - s * 50, -4, 0.34 },
				{ 180 - s * 62, 24, 0.34 },
				{ 180 - s * 60, 48, 0.24 },
			})
		end
		roll(
			w,
			hair,
			whole,
			{ at = V(0, 1.98, 0.36), out = V(0, 0.32, -1), r = 0.84, flat = 0.92, turns = 2.6, from = 0.2 }
		)
		roll(
			w,
			hair,
			whole,
			{ at = V(0, 1.24, 1.0), out = V(0, 0.16, 1), r = 0.78, turns = 4.4, hand = -1, from = 0.1 }
		)
		for s = -1, 1, 2 do
			roll(w, hair, whole, {
				at = V(0.98 * s, 1.44, 0.3),
				out = V(s, 0.12, -0.3),
				r = 0.72,
				turns = 4.4,
				hand = s,
				from = if s > 0 then 0.1 else 0.6,
			})
			roll(w, hair, whole, {
				at = V(1.06 * s, 0.78, 0.82),
				out = V(s, 0, 0.8),
				r = 0.56,
				turns = 2.6,
				hand = -s,
				from = 0.3,
				sides = 14,
				rows = 9,
			})
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		-- The hair on her forehead, parted on her left.
		Fan.put(w, hair, {
			name = "fringe",
			part = { -24, 78 },
			cuts = {
				{ -92, 0.0 },
				{ -54, 0.34 },
				{ -24, 0.8 },
				{ 10, 0.66 },
				{ 44, 0.5 },
				{ 92, 0.0 },
			},
			tips = {
				{ -72, -0.36, -4, 0.9 },
				{ -39, 0.54, 0, 1 },
				{ -6, 0.62, 6, 1 },
				{ 26, 0.5, 8, 1 },
				{ 74, -0.3, 4, 0.9 },
			},
			lift = 0.17,
			puff = 0.05,
			hug = 0.5,
			step = 0.02,
			lines = 0,
			shade = hair.shadeOf,
			dark = 0.24,
		})
		-- Thin points before the ears.
		lock("side", { 0.24, 0.4, 0.42, 0.34, 0.2, 0 }, {
			{ 56, 40, 0.06 },
			{ 64, 18, 0.12 },
			{ 66, -8, 0.14 },
			{ 64, -30, 0.1 },
			head + V(0.86, -0.86, -0.42),
			head + V(0.7, -1.06, -0.56),
		}, { bones = 1, hold = 0.5 })
		-- The point between her eyes.
		lock("point", { 0.2, 0.36, 0.38, 0.28, 0.14, 0 }, {
			{ -26, 60, 0.06 },
			{ -12, 53, 0.14 },
			{ 2, 42, 0.2 },
			{ 9, 28, 0.16 },
			{ 7, 12, 0.08 },
		})
		-- The great sweep: from the parting over her brow, around the ear and in again.
		lock("sweep", { 0.2, 0.56, 0.74, 0.82, 0.84, 0.76, 0.6, 0.36, 0 }, {
			{ -32, 66, 0.05 },
			{ -6, 59, 0.12 },
			{ 22, 45, 0.17 },
			{ 48, 32, 0.26 },
			{ 74, 20, 0.34 },
			{ 100, 5, 0.36 },
			{ 113, -16, 0.3 },
			{ 105, -33, 0.22 },
			{ 90, -36, 0.14 },
		}, { rings = 14, thick = 0.36 })
		-- Her left side: down over the ear, tucked in.
		lock("sweep", { 0.2, 0.5, 0.66, 0.7, 0.62, 0.4, 0 }, {
			{ -34, 64, 0.05 },
			{ -50, 48, 0.14 },
			{ -76, 30, 0.28 },
			{ -96, 8, 0.3 },
			{ -106, -14, 0.26 },
			{ -98, -34, 0.18 },
			{ -84, -38, 0.12 },
		}, { rings = 13, thick = 0.4, fine = 0 })
		-- The long curl: it swings in and out over her shoulder and rolls up at its end; in both bends sits a small one.
		local way = {
			head + V(-0.9, 0.24, -0.5),
			head + V(-0.97, -0.3, -0.48),
			head + V(-0.88, -0.74, -0.58),
			head + V(-0.74, -1.04, -0.68),
			head + V(-0.9, -1.32, -0.76),
			head + V(-1.24, -1.46, -0.76),
			head + V(-1.3, -1.74, -0.76),
			head + V(-1.02, -1.94, -0.78),
			head + V(-0.86, -2.18, -0.8),
			head + V(-1.0, -2.42, -0.78),
			head + V(-1.26, -2.36, -0.78),
			head + V(-1.28, -2.14, -0.8),
			head + V(-1.14, -2.1, -0.84),
		}
		local chain =
			hair:Chain({ name = "ringlet", path = way, bones = 3, stiff = 0.55, damp = 0.5, heavy = 0.4 })
		local function strand(path: any, wide: any, rings: number)
			Curl.put(hair, {
				name = "ringlet",
				path = path,
				wide = wide,
				sides = if rings > 12 then 6 else 5,
				rings = rings,
				chain = chain,
				up = V(0, 0, 1),
				lines = {},
				deep = -0.1,
				glow = Tone.glint(w, OWN, 0xFFCDBB),
				tipMuch = 0,
			})
		end
		strand(way, { 0.1, 0.15, 0.17, 0.2, 0.23, 0.23, 0.22, 0.2, 0.17, 0.12, 0.04 }, 22)
		for _, one in { { -1.02, -1.02, 0.17, 1 }, { -0.94, -1.68, 0.15, -1 } } do
			local path = {}
			for i = 0, 8 do
				local a = math.rad(if one[4] > 0 then 200 - 46 * i else -20 + 46 * i)
				local r = one[3] * (1 - i / 9.5)
				path[i + 1] = head + V(one[1] - math.cos(a) * r, one[2] + math.sin(a) * r, -0.8 - 0.012 * i)
			end
			strand(path, { 0.06, 0.1, 0.09, 0.07, 0.03 }, 8)
		end
	end,
}
