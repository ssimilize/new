--!native
-- Curls as if cut from marble: full and round, each with its spiral, one that stands up on top and says no to every comb.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Puff = require(Build.Puff)
local Slick = require(Build.Slick)
local Tone = require(Build.Tone)
local Tube = require(Build.Tube)

local OWN = 0xF5F8FC -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x1E2C66, 0.8),
		shade = Tone.mix(w, OWN, c.hair, 0x8FB2EC, 0.66),
		deep = Tone.mix(w, OWN, c.hair, 0x7C9FE0, 0.8),
		lines = 0,
	}, { tipMuch = 0, bones = 0, thick = 0.7, rings = 12 })
end

-- How far the curls stand away from the axis of the head, by height.
local FAR =
	{ { 1.4, 0.3 }, { 1.2, 0.62 }, { 0.9, 1.0 }, { 0.4, 1.24 }, { 0, 1.3 }, { -0.4, 1.24 }, { -0.8, 0.96 } }
local function far(y: number): number
	for i = 1, #FAR - 1 do
		local a, b = FAR[i], FAR[i + 1]
		if y >= b[1] then
			return a[2] + (b[2] - a[2]) * math.clamp((a[1] - y) / (a[1] - b[1]), 0, 1)
		end
	end
	return FAR[#FAR][2]
end
-- The curls behind: { turn, height, radius }
local HEAP = {
	{ 134, 1.24, 0.56 },
	{ 222, 1.28, 0.44 },
	{ 176, 1.02, 0.6 },
	{ 100, 0.94, 0.42 },
	{ 138, 0.76, 0.42 },
	{ 214, 0.76, 0.58 },
	{ 256, 0.98, 0.42 },
	{ 90, 0.42, 0.44 },
	{ 116, 0.36, 0.56 },
	{ 158, 0.46, 0.4 },
	{ 184, 0.38, 0.42 },
	{ 243, 0.3, 0.5 },
	{ 270, 0.4, 0.44 },
	{ 150, 0.02, 0.55 },
	{ 190, -0.04, 0.4 },
	{ 214, 0.06, 0.46 },
	{ 100, -0.12, 0.42 },
	{ 260, -0.12, 0.46 },
	{ 126, -0.3, 0.38 },
	{ 176, -0.42, 0.5 },
	{ 232, -0.36, 0.5 },
	{ 108, -0.58, 0.34 },
	{ 140, -0.62, 0.42 },
	{ 206, -0.76, 0.34 },
	{ 250, -0.68, 0.32 },
}

-- One curl: it comes in from the side, goes around its middle and ends in it. Painted as one draws it: light from above for who
-- stands before it, a line where one turn of it lies on the other.
-- { x, y, z, r, from (degrees: where on its edge it begins, 0 = to the right as one looks at it), hand (1 = against the clock), turns, lead, rings }, look = where it looks, whole = how it wobbles (Act.heap)
local function coil(w: any, hair: any, whole: any, o: any, look: Vector3?)
	local head = w.M.head
	local middle, r = head + V(o[1], o[2], o[3]), o[4]
	local from, hand, turns, lead = math.rad(o[5] or 90), o[6] or 1, o[7] or 1.1, o[8] or 0.5
	local out = (look or V(o[1], o[2] * 0.7, o[3])).Unit
	local x = (if math.abs(out.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis):Cross(out).Unit
	local y = out:Cross(x)
	local path = {}
	local function at(a: number, wide: number, high: number): Vector3
		return middle + (x * math.cos(a) + y * math.sin(a)) * (r * wide) + out * (r * high)
	end
	local first = at(from, 0.56, 0)
	local along = (-x * math.sin(from) + y * math.cos(from)) * hand
	path[1] = first - along * (r * lead * 1.6) - out * (r * 0.6) + (first - middle) * 0.1
	path[2] = first - along * (r * lead * 0.8) - out * (r * 0.2)
	for i = 0, 10 do
		local t = i / 10
		path[#path + 1] = at(from + hand * math.pi * 2 * turns * t, 0.56 * (1 - t) ^ 0.8 + 0.03, 0.26 * t)
	end
	local wide = { r * 0.24, r * 0.46, r * 0.5, r * 0.47, r * 0.4, r * 0.31, r * 0.21, r * 0.07 }
	local base, rings = w.colours.hair, o[9] or 16
	local shape = Tube.make(
		w,
		{ path = path, wide = wide, flat = 0.86, up = out, sides = 6, rings = rings, colour = base }
	)
	if not w.far then
		local light = (y * 0.78 - x * 0.36 + out * 0.5).Unit
		local lx, ly, lz = light.X, light.Y, light.Z
		local many = 18
		local spine, thick = w.Lock.along(w.Lock.soft(path, 10), many + 1), {}
		for i = 0, many do
			thick[i + 1] = w.Lock.pick(wide, i / many)
		end
		shape.rules = {
			{
				field = function(_, _, _, nx, ny, nz, p)
					return (0.1 - nx * lx - ny * ly - nz * lz) * w.Lock.pick(wide, math.clamp(p, 0, 1)) * 0.9
				end,
				inside = hair.shadeOf,
			},
			{
				field = function(a, b, c, _, _, _, p)
					local best = 9
					for i, q in spine do
						if math.abs((i - 1) / many - p) > 0.24 then
							best = math.min(
								best,
								math.sqrt((a - q.X) ^ 2 + (b - q.Y) ^ 2 + (c - q.Z) ^ 2) - thick[i]
							)
						end
					end
					return 0.022 - best
				end,
				inside = hair.line,
			},
		}
	end
	w:Put(shape, { name = "curl", finish = hair.finish, bind = whole(middle), home = "neck", tones = false })
end

return {
	id = "marblecurls",
	slot = "hair",
	name = "Marble Curls",
	set = "laurel",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.12, shade = 0.1 },
	cap = { back = -0.6, lift = 0.12, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		local c = w.colours
		-- As a sculptor sees curls: round ones side by side, each with its spiral, large and small ones side by side, as they grow.
		local balls = { { 0.04, 1.3, -0.16, 0.5 } }
		for i, one in HEAP do
			local a, r = math.rad(one[1]), far(one[2]) - 0.06
			table.insert(
				balls,
				{ math.sin(a) * r, one[2], -math.cos(a) * r, one[3] * (1 + 0.09 * math.sin(i * 2.4)) }
			)
		end
		local near = w.Head.near
		Puff.head(w, hair, {
			name = "curls",
			balls = balls,
			form = function(a: number, b: number, z: number): number
				return near(a, b, z) - 0.24 - 0.08 * math.max(b, 0)
			end,
			middle = V(0, 0.25, 0.1),
			line = Slick.LINE,
			edge = 0.06,
			step = 14,
			back = 16,
			rows = 6,
			domes = 12,
			fine = 4,
			cloud = -0.35,
			round = 0.42,
			lit = c.hair,
			colour = Tone.mix(w, OWN, c.hair, 0xA9C4F2, 0.62),
			deep = Tone.mix(w, OWN, c.hair, 0x7C9FE0, 0.8),
			swirl = hair.line,
			bind = Act.heap(w, { quick = 9, much = 1 }),
		})
		-- The one that stands up.
		lock("feather", { 0.26, 0.42, 0.44, 0.34, 0.18, 0 }, {
			head + V(-0.12, 1.36, -0.02),
			head + V(-0.36, 1.72, 0),
			head + V(-0.4, 2.02, 0),
			head + V(-0.18, 2.24, 0),
			head + V(0.12, 2.16, 0),
		}, { out = V(0, 0, -1), flat = true, bones = 1, hold = 0.3, stiff = 0.7 })
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local _, whole = Act.heap(w, { quick = 9, much = 1 })
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 80 },
			cuts = {
				{ -92, 0.1 },
				{ -56, 0.36 },
				{ -30, 0.6 },
				{ 0, 0.66 },
				{ 30, 0.6 },
				{ 56, 0.36 },
				{ 92, 0.1 },
			},
			tips = {
				{ -74, -0.1, -4, 0.8 },
				{ -42, 0.38, -4, 0.8 },
				{ -14, 0.54, -4, 0.8 },
				{ 14, 0.54, 4, 0.8 },
				{ 42, 0.38, 4, 0.8 },
				{ 74, -0.1, 4, 0.8 },
			},
			lift = 0.14,
			puff = 0.07,
			step = 0.02,
			across = 4,
			rows = 4,
			lines = 0,
			shade = hair.shadeOf,
			dark = 0.18,
		})
		-- The large one on her forehead: a point below, a spiral in it.
		lock("point", { 0.3, 0.52, 0.56, 0.4, 0.2, 0 }, {
			{ 16, 64, 0.2 },
			{ 17, 52, 0.3 },
			{ 14, 38, 0.28 },
			{ 7, 26, 0.2 },
			{ -3, 18, 0.1 },
		})
		coil(w, hair, whole, { 0.02, 0.98, -0.98, 0.52, 200, -1, 1.3, 0.2 }, V(0, 0.4, -1))
		for s = -1, 1, 2 do
			coil(
				w,
				hair,
				whole,
				{ 0.66 * s, 0.82, -0.76, 0.42, 90 + 40 * s, s, 1.2, 0.5, 10 },
				V(0.45 * s, 0.4, -1)
			)
			coil(
				w,
				hair,
				whole,
				{ 1.12 * s, 0.46, -0.42, 0.52, 90 + 30 * s, -s, 1.2, 0.4, 13 },
				V(0.7 * s, 0.1, -1)
			)
			-- A small hook before the ear.
			lock("hook", { 0.16, 0.3, 0.32, 0.22, 0 }, {
				{ 74 * s, 16, 0.08 },
				{ 74 * s, 2, 0.14 },
				{ 70 * s, -12, 0.13 },
				{ 60 * s, -16, 0.07 },
			}, { rings = 7 })
		end
	end,
}
