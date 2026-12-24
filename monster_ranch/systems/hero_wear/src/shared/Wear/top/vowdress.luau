--!native
--[[
	First Vow: a fitted bodice of dark raspberry with cream seams and a heart-shaped edge over a cream yoke, puffed short sleeves, a
	peach band round the waist and a big satin bow on the chest that is held by a plain golden star with a happy face. The bow nods when she lands.
	All places come from the shape sketch (build/tailor/ribbonvow/SKETCH.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Skirt = require(Build.Skirt)
local Wings = game:GetService("ReplicatedStorage").Systems.HeroWings.Build
local Bow = require(Wings.Bow)
local Puff = require(Wings.Puff)
local Star = require(Wings.Star)

local V = Vector3.new
local INK = 0.034
local MIDDLE = V(0, 2.52, -0.68) -- of the bow

return {
	id = "vowdress",
	slot = "top",
	name = "First Vow",
	set = "ribbonvow",
	tier = 4,
	channels = { "accent", "second", "main", "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local abs, max, min, clamp, soft = math.abs, math.max, math.min, math.clamp, w.Bind.soft
		local c = w.colours
		local berry, done = Lay.night(w, c.main)
		-- (Raspberry and no peach: beside her skin that was a bare midriff. A little deeper than the bow, which lies on it.)
		local bodied, cream = w.Colour.mix(berry, w.ink, 0.26), c.second
		local satin = Bow.satin(w, berry)
		local trunk = Skirt.close(w)

		-- From afar only these rows of a form; `of` gives the number a row has near.
		local function few(rows: { any }, keep: { number }): ({ any }, (number) -> number)
			if not w.far then
				return rows, function(i)
					return i
				end
			end
			local out = {}
			for n, i in keep do
				out[n] = rows[i]
			end
			return out, function(n)
				return keep[n]
			end
		end

		-- ── The yoke: thin cream cloth up to the neck ──
		local YOKE = {
			{ 2.52, 0.49, 0.49, 0.37 },
			{ 2.7, 0.475, 0.465, 0.375 },
			{ 2.82, 0.45, 0.41, 0.36 },
			{ 2.93, 0.385, 0.335, 0.335 },
			{ 3.0, 0.3, 0.285, 0.3 },
			{ 3.045, 0.262, 0.255, 0.27 },
		}
		local yoke = Loft.make((few(YOKE, { 2, 4, 6 })), {
			sides = if w.far then 10 else 22,
			bottom = false,
			top = false,
			crisp = 80,
			colour = cream,
		})
		w:Put(yoke, {
			name = "yoke",
			thin = if w.far then false else 1.3,
			line = INK,
			bind = trunk,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Under her chin.
					return min(y - 2.93 - 0.12 * z, 0.4 - abs(x))
				end,
			},
		})

		-- ── The bodice ──
		-- A heart in front, straight behind.
		local function edge(degrees: number): number
			local a = abs((degrees + 180) % 360 - 180)
			if a < 30 then
				return 2.69 + 0.135 * math.sin(math.rad(a / 30 * 90)) ^ 0.75
			end
			return 2.825 - 0.095 * soft(30, 75, a)
		end
		local BODICE = {
			{ 2.0, 0.49, 0.455, 0.375 },
			{ 1.955, 0.56, 0.53, 0.45 },
			{ 2.06, 0.55, 0.52, 0.44 },
			{ 2.062, 0.518, 0.488, 0.408 },
			{ 2.18, 0.515, 0.5, 0.4 },
			{ 2.34, 0.54, 0.55, 0.41 },
			{ 2.5, 0.565, 0.585, 0.425 },
			{ 2.64, 0.55, 0.555, 0.42 },
			{ 2.75, 0.525, 0.505, 0.405 },
			{ 2.75, 0.49, 0.465, 0.37 },
			{ 2.64, 0.46, 0.43, 0.34 },
		}
		if w.far then
			for _, row in BODICE do
				row[2], row[3], row[4] = row[2] + 0.015, row[3] + 0.02, row[4] + 0.015
			end
		end
		local SHARE = { [8] = 0.45, [9] = 1, [10] = 1, [11] = 0.5 }
		local bodiceRows, bodiceOf = few(BODICE, { 2, 3, 5, 7, 9, 11 })
		local bodice = Loft.make(bodiceRows, {
			sides = if w.far then 14 else 32,
			bottom = false,
			top = false,
			crisp = 65,
			colour = function(row)
				local i = bodiceOf(row)
				return if i <= 2 then c.accent elseif i == 3 and not w.far then w.ink else bodied
			end,
			lift = function(degrees, i)
				return (edge(degrees) - 2.75) * (SHARE[bodiceOf(i)] or 0)
			end,
		})
		-- Two slanting seams, from the shoulders to the waist, before and behind.
		local function seam(x: number, y: number): number
			return abs(abs(x) - 0.31 - 0.15 * clamp((y - 2.06) / 0.7, 0, 1)) * 0.95
		end
		if not w.far then
			Cut.split(bodice, function(x, y)
				return if y < 2.075 then -0.3 else 0.021 - seam(x, y)
			end, cream)
			Cut.split(bodice, function(_, y)
				return 0.013 - abs(y - 2.07)
			end, w.ink)
			-- The heart-shaped edge is bound in cream too.
			Cut.split(bodice, function(x, y, z)
				local a = math.deg(math.atan2(x, -z))
				return y - edge(a) + 0.055
			end, cream)
			Cut.split(bodice, function(x, y, z)
				return 0.0095 - abs(y - edge(math.deg(math.atan2(x, -z))) + 0.055)
			end, w.ink)
			-- Behind three golden buttons.
			Cut.split(
				bodice,
				Lay.dots({ { 0, 2.2, 0.4, 0.034 }, { 0, 2.38, 0.41, 0.034 }, { 0, 2.56, 0.42, 0.034 } }),
				c.metal
			)
		end
		w:Put(bodice, {
			name = "bodice",
			thin = if w.far then false else 1.4,
			line = INK,
			far = true,
			bind = trunk,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if y < 2.06 then
						return 1.99 - y
					end
					-- What the bow throws in front; the side away from the light; the waist drawn in.
					local bow = if z < 0
						then min(2.31 + 0.03 * math.cos(x * 9) - y, 0.36 - abs(x), y - 2.2 + 0.2 * abs(x))
						else -1
					return max(bow, -0.44 - x + 0.1 * (y - 2.3), 2.115 - y)
				end,
			},
		})

		-- ── The sleeves: balls of cream, gathered into a band with one point ──
		local function point(degrees: number): number
			return 0.055 * max(0, 1 - abs(degrees - 90) / 42)
		end
		local SLEEVE = {
			-- (Down to here: the sleeve of the T-shirt she wears below ends just above.)
			{ -0.33, 0.19 },
			{ -0.395, 0.224 },
			{ -0.315, 0.23 },
			{ -0.305, 0.214 },
			{ -0.225, 0.272 },
			{ -0.13, 0.322 },
			{ -0.02, 0.325 },
			{ 0.09, 0.285 },
			{ 0.17, 0.2 },
			{ 0.205, 0.09 },
		}
		local sleeveRows, sleeveOf = few(SLEEVE, { 1, 2, 3, 5, 7, 9, 10 })
		local sleeve = Loft.make(sleeveRows, {
			sides = if w.far then 8 else 24,
			bottom = false,
			crisp = 60,
			wave = function(degrees, n)
				local i = sleeveOf(n)
				local much = if i < 4 then 0 elseif i == 4 then 0.3 elseif i > 8 then 0.4 else 1
				return 1 + 0.045 * much * math.cos(math.rad(degrees * 6))
			end,
			lift = function(degrees, i)
				i = sleeveOf(i)
				return if i == 3 or i == 4 then point(degrees) elseif i == 5 then 0.4 * point(degrees) else 0
			end,
			colour = function(row)
				local i = sleeveOf(row)
				return if i <= 2 then berry elseif i == 3 and not w.far then w.ink else cream
			end,
		})
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			thin = if w.far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					if y < -0.305 then
						return -0.372 - y
					end
					-- Six soft folds that rise from the band, and its lower inner side.
					local a = math.atan2(x, -z) * 6 / (2 * math.pi) + 0.5
					local off = abs(a % 1 - 0.5) * 0.31
					local up = clamp((y + 0.26) / 0.3, 0, 1)
					return max(0.036 * (1 - up) ^ 0.8 - off, -0.22 - y - 0.4 * x, -x - 0.24)
				end),
			},
		})

		-- ── The bow ──
		local chain = w:Chain({
			name = "vow",
			kind = "own",
			above = "waist",
			points = { MIDDLE + V(0, 0.02, 0.12), MIDDLE + V(0, 0.5, 0) },
			from = { 0 },
			move = function(_, s: any): CFrame
				local Move = w.Move
				local nod = Move.spring(s.own, 1, math.clamp(-s.jolt.Y * 0.06, -6, 12), 14, 0.2, s.dt)
				return Move.turn(-nod, 0, 1.2 * math.sin(s.time * 1.7))
			end,
		})
		local onBow = w.Bind.bone(chain.bones[1])
		local function put(shape: any, name: string, more: any?)
			local o: any = {
				name = name,
				finish = "satin",
				pair = true,
				far = true,
				bind = onBow,
				thin = if w.far then false else nil,
				line = if w.far then 0.018 else INK,
				tones = false,
			}
			for key, value in more or {} do
				o[key] = value
			end
			w:Put(shape, o)
		end
		put(
			Bow.tail(w, {
				path = {
					MIDDLE + V(0.05, -0.06, 0.06),
					MIDDLE + V(0.13, -0.27, 0.03),
					MIDDLE + V(0.215, -0.49, 0.05),
				},
				wide = { 0.045, 0.08, 0.1, 0.105 },
				across = V(1, 0.3, 0.12),
				notch = 0.09,
				satin = satin,
				band = { 0.66, 0.035 },
				steps = 5,
				top = 0.13,
				thick = 0.03,
				crease = false,
			}),
			"bowend"
		)
		put(
			Bow.loop(w, {
				path = {
					MIDDLE + V(0.07, 0.0, 0.02),
					MIDDLE + V(0.24, 0.02, -0.02),
					MIDDLE + V(0.4, 0.035, 0.05),
					MIDDLE + V(0.53, 0.04, 0.14),
				},
				wide = { 0.075, 0.13, 0.2, 0.245, 0.255, 0.22 },
				deep = { 0.06, 0.09, 0.105, 0.105, 0.09, 0.07 },
				out = V(0, 0, -1),
				satin = satin,
				folds = { { 0.12, 0.7, 0.026 } },
				band = { 0.64, 0.042 },
				low = -0.62,
				sunk = 0.12,
				sides = if w.far then 8 else 15,
				rings = if w.far then 4 else 9,
			}),
			"bow"
		)
		put(
			Puff.at(
				Star.make(w, { r = 0.165, deep = 0.12, gold = c.metal, face = true, steps = 2 }),
				CFrame.new(MIDDLE + V(0, 0, -0.1)) * CFrame.Angles(math.rad(-4), 0, 0)
			),
			"star",
			{ pair = false, finish = "gold", line = if w.far then 0.018 else 0.032 }
		)

		-- What everybody wears below.
		w:Cover(function(x, y, z)
			if y > 3.03 or y < 1.86 then
				return 1
			end
			local wide, front, back = 0.7, 0.62, 0.52
			return (math.sqrt((x / wide) ^ 2 + (z / (if z < 0 then front else back)) ^ 2) - 1) * 0.5
		end)
		w:Cover(
			Field.pair(
				Field.put(
					Field.both(
						0,
						Field.rod({ 0, 0.05, 0 }, { 0, -0.5, 0 }, 0.42, 0.4),
						Field.plane(0, -1, 0, 0.36)
					),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		done()
	end,
}
