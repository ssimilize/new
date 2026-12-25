--!native
--[[
	Black Tie, White Lie: a tail coat of black satin, cut away in front; two tails behind her that move in pictures, twelve a second.
	The bow tie is white, by the way, and it turns once around whenever she is very pleased. The shirt has one button too many.
	Out of the breast pocket looks a bit of film. Page: design/hero/lands/film.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Film = require(Build.Film)
local Skirt = require(Build.Skirt)
local Torso = require(Build.Torso)
local V = Vector3.new
local rad, sin, abs, max, min, sqrt, clamp =
	math.rad, math.sin, math.abs, math.max, math.min, math.sqrt, math.clamp

local ROWS = {
	{ 1.95, 0.52, 0.45, 0.46 },
	{ 2.08, 0.525, 0.465, 0.46 },
	{ 2.4, 0.555, 0.49, 0.475 },
	{ 2.7, 0.555, 0.47, 0.465 },
	{ 2.86, 0.485, 0.41, 0.42 },
	{ 2.97, 0.385, 0.35, 0.36 },
	{ 3.05, 0.335, 0.31, 0.32 },
}
local CLOSED = 2.27 -- here the two halves of the coat meet
-- The coat is open so far to both sides of the middle, at each height.
local function open(y: number): number
	return if y > CLOSED then 0.035 + (y - CLOSED) * 0.36 else 0.035 + (CLOSED - y) * 1.15
end
-- The hem of the tails: { degrees from the middle of her back, height }.
local HEM = { { 0, 1.9 }, { 5, 1.72 }, { 13, 0.98 }, { 25, 0.86 }, { 44, 1.0 }, { 78, 1.52 }, { 118, 1.93 } }
local function hem(degrees: number): number
	local d = abs(((degrees % 360) + 360) % 360 - 180)
	for i = 2, #HEM do
		local a, b = HEM[i - 1], HEM[i]
		if d <= b[1] then
			return a[2] + (b[2] - a[2]) * (d - a[1]) / (b[1] - a[1])
		end
	end
	return HEM[#HEM][2]
end

local HAPPY = { star = 1.1, cheer = 1.6, gift = 1.3, laugh = 1.2, love = 1.3, use = 1 }

return {
	id = "blacktie",
	slot = "top",
	name = "Black Tie, White Lie",
	set = "taketwo",
	tier = 4,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local c, Loft, Cut, Move, mix = w.colours, w.Loft, w.Cut, w.Move, w.Colour.mix
		local far = w.far
		local home = w.Figure.bind("waist"):Inverse()
		local tones = { tint = Film.tone }

		-- ── The coat, and what it is open for ──
		local trunk = Loft.make(
			ROWS,
			{ sides = if far then 11 else 28, crisp = 180, colour = c.main, bottom = false, top = false }
		)
		Film.satin(w, trunk, c.main)
		local function front(field: (number, number) -> number): any
			return function(x: number, y: number, z: number): number
				return if z > 0 then -0.2 else field(x, y)
			end
		end
		-- Lapels of grey silk, with a notch; then the shirt.
		local function lapel(grow: number): any
			return front(function(x, y)
				if y < CLOSED then
					return -0.2
				end
				local broad = 0.05 + 0.16 * min((y - CLOSED) / 0.34, 1) - 0.2 * max(y - 2.72, 0)
				local notch = max(abs(y - 2.66) - 0.05 * clamp((abs(x) - open(y)) / 0.12, 0, 1), 0) - 0.004
				return min(open(y) + broad + grow - abs(x), notch * 4 + 0.012)
			end)
		end
		Cut.split(trunk, lapel(0.017), w.ink)
		Cut.split(trunk, lapel(0), c.accent)
		if not far then
			Cut.split(trunk, function(x, y, z)
				return min(lapel(-0.03)(x, y, z), 0.022 - abs(abs(x) - open(y) - 0.06 - (y - CLOSED) * 0.08))
			end, mix(c.accent, 0xFFFFFF, 0.75))
		end
		Cut.split(
			trunk,
			front(function(x, y)
				return open(y) + 0.017 - abs(x)
			end),
			w.ink
		)
		Cut.split(
			trunk,
			front(function(x, y)
				return open(y) - abs(x)
			end),
			c.second
		)
		if not far then
			-- The shade of the coat on the shirt, two pleats, four buttons in a row, and one more.
			Cut.split(
				trunk,
				front(function(x, y)
					return min(open(y) - abs(x) - 0.004, abs(x) - open(y) + 0.03, x + 0.02)
				end),
				Film.tone(c.second)
			)
			Cut.split(
				trunk,
				front(function(x, y)
					return min(0.0065 - abs(abs(x) - 0.075), y - CLOSED - 0.14)
				end),
				mix(c.second, w.ink, 0.55)
			)
			local BUTTONS = { { 0, 2.76 }, { 0, 2.6 }, { 0, 2.44 }, { 0, 2.16 }, { 0.085, 2.05 } }
			Cut.split(
				trunk,
				front(function(x, y)
					local best = -0.2
					for _, one in BUTTONS do
						best = max(best, 0.03 - sqrt((x - one[1]) ^ 2 + (y - one[2]) ^ 2))
					end
					return best
				end),
				w.ink
			)
			Cut.split(
				trunk,
				front(function(x, y)
					local best = -0.2
					for _, one in BUTTONS do
						best = max(best, 0.009 - sqrt((x - one[1] - 0.009) ^ 2 + (y - one[2] - 0.01) ^ 2))
					end
					return best
				end),
				0xFFFFFF
			)
			-- Behind: the seam down her back and the two that bend to it, thin and white as a scratch.
			Cut.split(trunk, function(x, y, z)
				if z < 0 then
					return -0.2
				end
				return 0.0075 - min(abs(x), abs(abs(x) - 0.13 - 0.55 * max(y - 2.2, 0) ^ 1.7))
			end, mix(c.main, c.accent, 0.85))
		end
		w:Put(trunk, {
			name = "coat",
			bind = Torso.bind(w),
			line = 0.034,
			thin = false,
			far = true,
			finish = "satin",
			tones = tones,
		})
		w:Cover(w.Field.column({
			{ 1.9, 0.55, 0.48, 0.49 },
			{ 2.6, 0.59, 0.52, 0.51 },
			{ 2.94, 0.6, 0.47, 0.47 },
			{ 3.1, 0.47, 0.41, 0.41 },
		}, 0.03))

		-- ── The tails: they hang from the waist and move in pictures ──
		local rows = {
			{ 2.1, 0.545, 0.48, 0.49 },
			{ 1.86, 0.59, 0.56, 0.58 },
			{ 1.5, 0.64, 0.6, 0.67 },
			{ 1.2, 0.65, 0.6, 0.73 },
			{ 0.9, 0.62, 0.58, 0.77 },
		}
		local tails = Skirt.make(w, {
			rows = rows,
			from = 62,
			to = 298,
			sides = if far then 14 else 34,
			thick = 0.04,
			-- (Each row goes with the hem as far as it must, never above the one before it.)
			lift = function(degrees: number, i: number): number
				local y, low = rows[i][1], hem(degrees)
				return rows[1][1] + (y - rows[1][1]) * (rows[1][1] - low) / (rows[1][1] - 0.9) - y
			end,
			inside = c.accent,
			colour = c.main,
		})
		-- (Only a narrow light, at the side: with the light behind they were a silver apron.)
		Film.satin(w, tails, c.main, { at = 118, wide = 0.05 })
		if not far then
			Cut.split(tails, function(x, y, z, a, _, d)
				if Skirt.inside(x, z, a, d) then
					return -0.2
				end
				local turn = math.deg(math.atan2(x, -z))
				return 0.014 - abs(y - hem(turn) - 0.055)
			end, c.accent)
			for side = 1, -1, -2 do
				Cut.split(tails, function(x, y, z, a, _, d)
					if z < 0 or Skirt.inside(x, z, a, d) then
						return -0.2
					end
					return 0.034 - sqrt((x - 0.14 * side) ^ 2 + (y - 1.99) ^ 2)
				end, c.metal)
			end
		end
		local chain = w:Chain({
			name = "tails",
			kind = "own",
			above = "root",
			points = { V(0.24, 1.78, 0.56), V(-0.24, 1.78, 0.56), V(-0.24, 1.2, 0.7) },
			from = { 0, 0, 2 },
			move = function(i, s)
				local own, dt = s.own, s.dt
				local walk = clamp(s.speed / 12, 0, 1.2) * (1 - s.flat)
				local side = if i == 1 then 1 else -1
				local x = clamp(s.air.Z * 1.1 + s.jolt.Z * 0.06 - s.jolt.Y * 0.06, -4, 58)
					+ 9 * walk * (1 + sin(s.time * 13.5 + side))
				x = Move.spring(own, "x", x + 5 * s.flat * sin(s.time * 6 + side * 1.4), 9, 0.2, dt)
				local z = Move.spring(own, "z", clamp(s.turn * 0.1 - s.jolt.X * 0.06, -20, 20), 8, 0.18, dt)
				-- As the pictures come.
				return Move.turn(
					-max(Film.held(own, "xx", x, s), -3),
					0,
					Film.held(own, "zz", z, s) + side * (3 + 4 * s.flat)
				)
			end,
		})
		local close, bones = Skirt.close(w, 0.32), chain.bones
		w:Put(tails, {
			name = "tails",
			bind = w.Bind.mix(
				close,
				w.Bind.mix(w.Bind.bone(bones[1]), w.Bind.bone(bones[2]), function(x)
					return if x < 0 then 1 else 0
				end),
				function(_, y, z)
					return w.Bind.soft(1.86, 1.52, y) * w.Bind.soft(0.12, 0.34, z)
				end
			),
			line = 0.034,
			thin = false,
			far = true,
			finish = "satin",
			tones = tones,
		})

		-- ── Sleeves, and the cuffs of the shirt with a silver button ──
		local sleeve = Loft.make({
			{ -0.9, 0.17 },
			{ -0.89, 0.222 },
			{ -0.7, 0.232 },
			{ -0.42, 0.24 },
			{ -0.14, 0.265 },
			{ 0.02, 0.26 },
			{ 0.13, 0.17 },
			{ 0.18, 0.04 },
		}, { sides = if far then 7 else 15, crisp = 180, colour = c.main, bottom = false, top = false })
		Film.satin(w, sleeve, c.main, { wide = 0.13 })
		local function limb(shape: any, name: string, more: any?)
			local own = {
				name = name,
				on = "arm",
				bind = "limb",
				line = 0.034,
				thin = false,
				far = true,
				finish = "satin",
				tones = tones,
			}
			for k, v in more or {} do
				(own :: any)[k] = v
			end
			w:Put(shape, own)
		end
		limb(sleeve, "sleeve")
		local cuff = Loft.make({
			{ -1.02, 0.17 },
			{ -1.015, 0.232 },
			{ -0.88, 0.25 },
			{ -0.85, 0.2 },
		}, { sides = if far then 7 else 14, crisp = 60, colour = c.second, bottom = false, top = false })
		if not far then
			Cut.split(cuff, function(x, y, z)
				return 0.042 - sqrt((y + 0.95) ^ 2 + z * z + min(x, 0) ^ 2 * 9)
			end, w.ink)
			Cut.split(cuff, function(x, y, z)
				return 0.028 - sqrt((y + 0.95) ^ 2 + z * z + min(x, 0) ^ 2 * 9)
			end, c.metal)
		end
		limb(cuff, "cuff", { finish = "matt", line = 0.03 })
		local back = w.Figure.bind("rightshoulder"):Inverse()
		w:Cover(function(x, y, z)
			local p = back * V(abs(x), y, z)
			return max(sqrt(p.X * p.X + p.Z * p.Z) - 0.235, -0.93 - p.Y, p.Y - 0.15)
		end)

		-- ── The collar with its two corners, and the bow ──
		local collar = Loft.make({
			{ 2.95, 0.38, 0.355, 0.355 },
			{ 2.965, 0.4, 0.38, 0.37 },
			{ 3.1, 0.36, 0.345, 0.345 },
			{ 3.13, 0.34, 0.325, 0.325 },
			{ 3.11, 0.31, 0.295, 0.3 },
		}, { sides = if far then 8 else 18, crisp = 60, colour = c.second, bottom = false, top = false })
		w:Put(collar, { name = "collar", bind = Torso.bind(w), line = 0.028, thin = false, far = true })
		local KNOT = V(0, 2.95, -0.49)
		local knot = w:Chain({
			name = "bow",
			kind = "own",
			above = "waist",
			points = { KNOT, KNOT + V(0, 0, -0.2) },
			move = function(_, s)
				local own, t = s.own, s.time
				local joy = HAPPY[s.event]
				local spin = 0
				if joy and s.since < joy then
					local left = 1 - s.since / joy
					spin = 720 * (1 - left * left)
				end
				-- Else it only checks from time to time whether it is straight. It is not.
				local calm = if (t * 0.21) % 1 > 0.86 then 13 else -4
				local own2 = Move.spring(
					own,
					"z",
					calm + clamp(s.jolt.X * 0.1 - s.turn * 0.06, -16, 16),
					16,
					0.12,
					s.dt
				)
				return CFrame.Angles(0, 0, rad(Film.held(own, "zz", own2 + spin, s)))
			end,
		})
		w:Put(Film.bow(w, { size = 1.02, colour = c.second }), {
			name = "bow",
			on = "waist",
			at = home * CFrame.new(KNOT),
			bind = w.Hair.pin(knot, 1),
			line = 0.032,
			thin = false,
			far = true,
		})

		-- ── Out of her pocket: a bit that was cut out of the film ──
		if not far then
			w:Put(
				Film.strip(w, {
					path = {
						V(-0.33, 2.53, -0.43),
						V(-0.335, 2.66, -0.455),
						V(-0.35, 2.77, -0.47),
						V(-0.375, 2.84, -0.52),
					},
					up = V(-0.45, 0.1, -1).Unit,
					wide = 0.17,
					rows = 4,
					first = 5,
				}),
				{
					name = "pocket",
					on = "waist",
					at = home,
					bind = Torso.bind(w),
					line = 0.02,
					thin = false,
					tones = false,
				}
			)
		end
	end,
}
