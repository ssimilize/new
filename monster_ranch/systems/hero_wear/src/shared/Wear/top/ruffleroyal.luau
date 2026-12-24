--!native
--[[
	Ruffle Royal: a short bell of a gown in magenta: a heart-shaped bodice, a sash with a cut stone, little sleeves off the
	shoulder and three rows of big ruffles. Where her hands hang the ruffles give way, as real ones do; as soon as she
	spreads her arms or flies (her fan opens then) the bell is round again.
	All places are read off the sheet (tools/cells.py gemqueen grid 3.4 0).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Ruffle = require(Build.Ruffle)
local Skirt = require(Build.Skirt)
local Gem = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Gem)
local V = Vector3.new

local INK = 0.034
local abs, max, min, clamp, deg, atan2 = math.abs, math.max, math.min, math.clamp, math.deg, math.atan2

-- Where her hands lie the skirt is as near to her as `body` says, and what stands out of that keeps only a fifth.
local KEEP, GIVE = 0.2, 0.76

local ROWS = {
	{
		rows = {
			{ 1.985, 0.54, 0.55, 0.42 },
			{ 1.93, 0.74, 0.63, 0.61 },
			{ 1.86, 0.98, 0.71, 0.81 },
			{ 1.775, 1.17, 0.98, 0.95 },
			{ 1.71, 1.15, 0.97, 0.94 },
			{ 1.635, 1.04, 0.89, 0.86 },
		},
		tuck = { { 1.68, 0.96, 0.82, 0.79 }, { 1.69, 0.84, 0.72, 0.7 } },
		lobes = 10,
		round = 0.75,
		up = 0.09,
		pull = 0.06,
		per = 5,
		from = 1,
	},
	{
		rows = {
			{ 1.75, 0.84, 0.72, 0.7 },
			{ 1.595, 0.98, 0.84, 0.82 },
			{ 1.47, 1.36, 1.12, 1.1 },
			{ 1.38, 1.33, 1.1, 1.08 },
			{ 1.215, 1.17, 0.98, 0.96 },
		},
		tuck = { { 1.27, 1.08, 0.91, 0.89 }, { 1.27, 0.95, 0.8, 0.78 } },
		lobes = 12,
		round = 0.75,
		up = 0.09,
		pull = 0.06,
		per = 5,
		from = 2,
	},
	{
		rows = {
			{ 1.34, 0.92, 0.78, 0.77 },
			{ 1.17, 1.06, 0.89, 0.88 },
			{ 1.02, 1.41, 1.17, 1.16 },
			{ 0.92, 1.37, 1.14, 1.13 },
			{ 0.7, 1.15, 0.97, 0.96 },
		},
		tuck = { { 0.78, 1.08, 0.9, 0.89 }, { 0.98, 1.0, 0.84, 0.83 } },
		lobes = 8,
		half = true,
		round = 0.55,
		up = 0.13,
		pull = 0.075,
		per = 6,
		from = 2,
	},
}

return {
	id = "ruffleroyal",
	slot = "top",
	name = "Ruffle Royal",
	set = "gemqueen",
	tier = 4,
	channels = { "main", "metal" },
	make = function(w)
		local Field, Loft = w.Field, w.Loft
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local deep = Lay.tone(cloth)
		local inside = Lay.tone(deep)
		local function tint(colour: number): number
			return if colour == c.skin then w.Cut.skin(colour) else Lay.tone(colour)
		end

		-- ── The ruffles ──
		local function side(q: number, h: number): number
			-- All of it in front and beside her; from a little behind the middle on none.
			return 1 - w.Bind.soft(90, 112, abs(deg(atan2(h, q))))
		end
		local function body(z: number): number
			return 0.38 + 0.14 * w.Bind.soft(-0.62, -0.25, z)
		end
		local function given(x: number, y: number, z: number, q: number, h: number): number
			-- How far the cloth moves in there: down to her hands, hardly below.
			return max(abs(x) - body(z), 0) * (1 - KEEP) * side(q, h) * w.Bind.soft(0.95, 1.2, y)
		end
		local function push(x: number, y: number, z: number, q: number, h: number): (number, number, number)
			return x - math.sign(x) * given(x, y, z, q, h), y, z
		end
		local dents = {}
		for s = 1, -1, -2 do
			dents[s] = w:Chain({
				name = "bell",
				kind = "own",
				side = s,
				above = "root",
				points = { V(0.9 * s, 1.5, -0.1), V(1.4 * s, 1.5, -0.1) },
				from = { 0 },
				move = function(_, m: any): CFrame
					local free = max(m.flat, w.Bind.soft(0.45, 0.95, m.open))
					return CFrame.new(m.side * GIVE * w.Move.spring(m.own, 1, free, 12, 0.6, m.dt), 0, 0)
				end,
			})
		end
		-- How wide and how deep in front a row is at a height.
		local function wall(rows: any, y: number): (number, number)
			if y >= rows[1][1] then
				return rows[1][2], rows[1][3]
			end
			for i = 2, #rows do
				local a, b = rows[i - 1], rows[i]
				if y >= b[1] or i == #rows then
					local t = clamp((a[1] - y) / (a[1] - b[1]), 0, 1)
					return a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t
				end
			end
			return rows[1][2], rows[1][3]
		end
		-- (Tried with Skirt.hang: so wide and long, its front goes up to her hips when she runs and tears when she sits.)
		local hang = Skirt.bind(w, 1.98, 0.7, 0.62)
		local function hung(rows: any): any
			return function(x: number, y: number, z: number, out: { number }): number
				-- The rest place is already pushed in. How far: its depth still says where on the round it was.
				local many = hang(x, y, z, out)
				local a, wide, deep = abs(x), wall(rows, y)
				local much = wide * math.sqrt(1 - clamp(-z / deep, -1, 1) ^ 2) * 0.97 - a - 0.03
				-- What lies farther inside than the wall does was pushed less: that much.
				local less = (a - body(z)) * (1 - KEEP) / KEEP * w.Bind.soft(0.95, 1.2, y)
				if less < much - 0.17 then
					much = less
				end
				if much <= 0 or z > 0.45 then
					return many
				end
				local share = clamp(much / GIVE, 0, 1)
				for n = 2, many * 2, 2 do
					out[n] *= 1 - share
				end
				out[many * 2 + 1], out[many * 2 + 2] = dents[if x > 0 then 1 else -1].bones[1], share
				return many + 1
			end
		end
		local above: any = nil
		for i, o in ROWS do
			local own = table.clone(o) :: any
			own.colour, own.inside, own.push = cloth, inside, push
			local row = Ruffle.new(w, own)
			local over, low, top = above, o.rows[#o.rows][1], o.rows[1][1]
			local lobes = o.lobes
			w.Cut.split(row.shape, function(_, y, _, _, _, _, p, q, h): number
				if p < 0.1 then
					return -1
				end
				local off, which = row.notch(q, h)
				-- What rolls in below.
				local lip = low + (if i == 3 then 0.13 else 0.1) - p + 0.02 * math.cos(off * 9)
				-- Folds from the notches up, every other one longer; they lean a little.
				local t = clamp((p - low) / (top - low), 0, 1)
				local lean = off + (if which < lobes / 2 then 0.1 else -0.1) * t
				local reach = if which % 2 == 0 then 1 else 0.55
				local fold = 0.036 * (1 - 0.35 * t) - abs(lean) - max(t - reach, 0) * 0.5
				-- What the row above throws on it.
				local thrown = if over then y - over.hem(q, h) + 0.085 else y - 1.91
				return max(lip, fold, thrown)
			end, deep)
			w:Put(row.shape, {
				name = "ruffle",
				thin = 2.6,
				line = INK,
				far = true,
				bind = hung(o.rows),
				tones = false, -- (painted above: only those rules know where on the way around they are)
			})
			above = row
		end
		-- Inside, up to the bloomers: no look into black from below.
		local LINING = {
			{ 1.72, 0.44, 0.35, 0.35 },
			{ 1.45, 0.62, 0.55, 0.55 },
			{ 1.19, 0.83, 0.71, 0.7 },
			{ 0.93, 1.04, 0.875, 0.865 },
		}
		local lining = Loft.make({ LINING[1], LINING[2], LINING[3], LINING[4] }, {
			sides = if w.far then 8 else 16,
			bottom = false,
			top = false,
			colour = inside,
		})
		for i = 1, #lining.x do
			local x, y, z = lining.x[i], lining.y[i], lining.z[i]
			lining.x[i] = push(x, y, z, -z / 0.55, x / 0.62)
		end
		lining:Touch()
		w:Put(lining, { name = "lining", line = false, tones = false, bind = hung(LINING) })

		-- ── Her shoulders: her own skin, without the shirt everybody has ──
		local chest = Field.column({
			{ 2.25, 0.5, 0.48, 0.36 },
			{ 2.5, 0.53, 0.52, 0.385 },
			{ 2.65, 0.51, 0.47, 0.375 },
			{ 2.8, 0.43, 0.38, 0.33 },
			{ 2.92, 0.32, 0.3, 0.295 },
			{ 3.02, 0.265, 0.262, 0.265 },
			{ 3.2, 0.262, 0.26, 0.262 },
		}, 0.03)
		if w.far then
			-- Few corners: her chest must not come through the bodice.
			chest =
				Field.both(0, chest, Field.join(0.05, Field.grow(chest, -0.05), Field.plane(0, -1, 0, -2.56)))
		end
		local ELBOW = 0.7
		local right =
			Field.put(Field.rod({ 0, 0, 0 }, { 0, -ELBOW, 0 }, 0.207, 0.194), w.Figure.bind("rightshoulder"))
		local bare = Field.join(0.07, chest, right, Field.flip(right))
		local function kept(x: number, y: number): boolean
			return y > 2.42 or abs(x) > 0.56
		end
		local skin = w.Skin.over(
			bare,
			{ -1.15, 2.1, -0.6, 1.15, 3.2, 0.5 },
			0.21,
			{ colour = c.skin, keep = kept }
		)
		w:Put(skin, {
			name = "shoulders",
			thin = 1.8,
			finish = "skin",
			line = INK,
			far = true,
			tones = {
				tint = w.Cut.skin,
				drawn = function(x: number, y: number, z: number): number
					-- Under her chin and the stones; the arm below the sleeve, its inner side.
					local throat = min(y - 2.9 - 0.1 * z, 0.42 - abs(x))
					local arm = max(abs(x) - 0.5, 0)
					local under = if abs(x) > 0.6 then 2.52 - 0.36 * arm - y else -1
					return max(throat, under)
				end,
			},
		})

		-- ── Bodice and sash ──
		local function neckline(degrees: number): number
			local a = abs((degrees + 180) % 360 - 180)
			return if a < 24
				then 2.465 + 0.1 * (a / 24) ^ 0.8
				else 2.565 + 0.015 * math.sin(math.rad(clamp((a - 24) * 1.5, 0, 90)))
		end
		local BODICE = {
			{ 1.93, 0.55, 0.56, 0.415 },
			{ 2.12, 0.55, 0.565, 0.41 },
			{ 2.3, 0.595, 0.625, 0.425 },
			{ 2.42, 0.605, 0.64, 0.43 },
			{ 2.5, 0.59, 0.625, 0.425 },
			{ 2.5, 0.55, 0.575, 0.39 },
			{ 2.4, 0.5, 0.48, 0.35 },
		}
		if w.far then
			for _, row in BODICE do
				row[2], row[3], row[4] = row[2] + 0.035, row[3] + 0.045, row[4] + 0.03
			end
		end
		local bodice = Loft.make(BODICE, {
			sides = if w.far then 14 else 24,
			bottom = false,
			top = false,
			crisp = 70,
			colour = cloth,
			lift = function(degrees, i)
				local share = if i < 4 then 0 elseif i == 4 then 0.5 elseif i == 7 then 0.3 else 1
				return (neckline(degrees) - 2.5) * share
			end,
		})
		-- The sash between two lines, a little higher at her sides.
		local function rise(x: number): number
			return 0.09 * min(abs(x) / 0.55, 1) ^ 2
		end
		local function belt(x: number, y: number): number
			return 0.093 - abs(y - 2.085 - rise(x))
		end
		if not w.far then
			w.Cut.line(bodice, belt, INK, w.ink)
		end
		w:Put(bodice, {
			name = "bodice",
			thin = 1.6,
			line = INK,
			far = true,
			bind = Skirt.close(w),
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					if belt(x, y) > 0 then
						-- The sash lies in folds; the stone throws its shade.
						return max(
							abs(x) - 0.36,
							if z < 0 then 0.03 - abs(abs(x) - 0.26) else -1,
							2.02 + rise(x) - y
						)
					end
					-- The lower half of the bodice.
					return 2.35 + 0.05 * math.cos(x * 5.5) - y
				end,
			},
		})
		Gem.put(w, {
			wide = 0.225,
			up = 0.235,
			down = 0.245,
			deep = 0.09,
			spark = true,
			at = CFrame.new(0, 2.09, -0.735)
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.Angles(math.rad(-15), 0, 0),
		}, { bind = Skirt.close(w), far = true, line = INK })

		-- ── The little sleeves ──
		local SLEEVE = {
			{ -0.325, 0.165, 0.165, 0.165 },
			{ -0.35, 0.235, 0.25, 0.245 },
			{ -0.29, 0.283, 0.31, 0.3 },
			{ -0.2, 0.278, 0.305, 0.295 },
			{ -0.14, 0.23, 0.25, 0.24 },
			{ -0.165, 0.165, 0.165, 0.165 },
		}
		local sleeve = Loft.make(SLEEVE, {
			sides = if w.far then 7 else 12,
			bottom = false,
			top = false,
			crisp = 70,
			colour = cloth,
			wave = function(degrees, i)
				return if i > 1 and i < 6 then 1 + 0.03 * math.cos(math.rad(degrees * 6)) else 1
			end,
		})
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			tones = {
				tint = tint,
				drawn = Lay.own(w, "arm", function(x, y, z)
					-- Gathers from both edges, and its lower half.
					local a = atan2(x, -z) * 6 / (2 * math.pi)
					local off = abs((a % 1) - 0.5) * 0.26
					local gather = 0.024 - off - 0.35 * max(0.07 - abs(y + 0.245), 0)
					return max(-0.275 - y, gather)
				end),
			},
		})

		-- What everybody wears below.
		w:Cover(
			Field.both(0, Field.grow(bare, 0.06), Field.plane(0, 1, 0, 3.06), Field.plane(0, -1, 0, -2.3))
		)
		w:Cover(
			Field.both(
				0,
				Field.column(
					{ { 1.5, 0.7, 0.6, 0.6 }, { 1.95, 0.7, 0.6, 0.55 }, { 2.5, 0.62, 0.6, 0.5 } },
					0.02
				),
				Field.plane(0, 1, 0, 2.5)
			)
		)
		w:Cover(
			Field.pair(
				Field.put(Field.rod({ 0, 0, 0 }, { 0, -0.62, 0 }, 0.3, 0.27), w.Figure.bind("rightshoulder"))
			)
		)
		done()
	end,
}
