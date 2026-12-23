--!native
-- Catnap Coat: a king's short coat, worn open. Silver edges and buttons outside; its lining is a violet night full of stars,
-- and in the flight, from below, that is what one sees.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local V = Vector3.new

return {
	id = "catnapcoat",
	slot = "top",
	name = "Catnap Coat",
	set = "shadowking",
	tier = 4,
	channels = { "main", "second", "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local cloth, lining, silver = c.main, c.second, c.metal
		local shirt = w.Colour.mix(cloth, 0x8C86B0, 0.28)
		local seam = w.Colour.mix(cloth, 0xA79CD8, 0.32) -- on dark cloth a seam is lighter
		local tint = Lay.tinted(w)
		local bind = w.Figure.bind
		local arm = bind("rightshoulder"):Inverse()
		local function down(x: number, y: number, z: number): number
			return if math.abs(x) > 0.5 then -(arm * V(math.abs(x), y, z)).Y else -1
		end

		-- What she wears under it.
		local under = Field.column({
			{ 1.86, 0.52, 0.4, 0.43 },
			{ 2.1, 0.5, 0.39, 0.4 },
			{ 2.45, 0.51, 0.4, 0.39 },
			{ 2.7, 0.5, 0.385, 0.385 },
			{ 2.88, 0.42, 0.34, 0.35 },
			{ 3.04, 0.33, 0.3, 0.31 },
		}, 0.1)
		local trunk = Field.column({
			{ 1.86, 0.625, 0.49, 0.515 },
			{ 2.1, 0.6, 0.475, 0.485 },
			{ 2.42, 0.61, 0.48, 0.47 },
			{ 2.68, 0.58, 0.455, 0.455 },
			{ 2.88, 0.47, 0.39, 0.4 },
			{ 3.04, 0.37, 0.34, 0.35 },
		}, 0.1)
		local right =
			Field.put(Field.rod({ 0, 0.02, 0 }, { 0, -0.98, 0 }, 0.245, 0.25), bind("rightshoulder"))
		local coat = Field.join(0.1, trunk, right, Field.flip(right))
		-- Open in front, a little wider below. Above 0 on the coat, below 0 where the shirt is.
		local function open(x: number, y: number, z: number): number
			return if z < 0 then math.abs(x) - 0.215 + 0.075 * (y - 1.9) else 0.4
		end
		local form = Field.cut(
			0.03,
			coat,
			Field.both(0.02, open, function(x, y, z)
				return -under(x, y, z)
			end)
		)
		local body = w.Skin.over(form, { -1.45, 1.88, -0.62, 1.45, 3.16, 0.62 }, 0.13, { colour = cloth })
		-- The seam where the sleeve is set in, and one down the back.
		Cut.line(body, function(x, y, z)
			return if math.abs(x) < 0.5 then 1 else down(x, y, z) - 0.12
		end, 0.014, seam)
		Cut.line(body, function(x, y, z)
			return if z > 0 and y < 2.7 then x else 1
		end, 0.014, seam)
		Lay.on(w, body, function(x, y, z)
			return -open(x, y, z)
		end, shirt, 0)
		-- Its small collar: two points.
		Cut.line(body, function(x, y, z)
			return if z < 0 and y > 2.66 and open(x, y, z) < 0 then math.abs(x) - (y - 2.68) * 0.5 else 1
		end, 0.02, w.ink)
		Lay.trim(w, body, open, 0.058, silver)
		local dots = {}
		for i = 0, 2 do
			table.insert(dots, { 0.4 + 0.004 * i, 2.62 - 0.25 * i, -0.4 + 0.01 * i, 0.062 })
		end
		for _, o in dots do
			local p = w.Patch.onto(coat, V(o[1], o[2], o[3]))
			o[1], o[2], o[3] = p.X, p.Y, p.Z
		end
		local buttons = Lay.dots(dots, true)
		Lay.on(w, body, buttons, silver)
		local folds = Cut.strokes({
			{ { V(-0.64, 2.56, 0), V(-0.68, 2.3, 0), V(-0.62, 1.95, 0) }, { 0.05, 0.16, 0.16 }, true },
			{ { V(0.64, 2.56, 0), V(0.68, 2.36, 0), V(0.62, 2.1, 0) }, { 0.04, 0.07, 0.03 }, true },
		}, coat)
		local shade = Lay.shade(buttons, folds)
		w:Put(body, {
			name = "coat",
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					-- The coat throws its shade on the shirt, the collar on both.
					local slit = open(x, y, z)
					local on = if slit < 0 then math.max(0.05 + slit, y - 2.84) else -1
					return math.max(shade(x, y, z), on, math.min(y - 2.93, 0.45 - math.abs(x)))
				end,
			},
		})
		w:Cover(coat)

		-- The tails, to the hip: open in front, the stars inside.
		local FROM = 20
		local HEM = 1.42
		local tails, over = Skirt.make(w, {
			rows = {
				{ 2.02, 0.612, 0.485, 0.505 },
				{ 1.8, 0.66, 0.53, 0.555 },
				{ 1.6, 0.71, 0.585, 0.61 },
				{ HEM, 0.75, 0.63, 0.66 },
			},
			sides = 40,
			from = FROM,
			to = 360 - FROM,
			folds = { 5, 0.018 },
			colour = cloth,
			inside = lining,
			thick = 0.045,
			lift = function(degrees, i)
				return if i == 4 then -0.05 * (0.5 - 0.5 * math.cos(math.rad(degrees))) else 0
			end,
		})
		local inside = Skirt.inside
		local function edge(x: number, y: number, z: number): number
			local r = math.sqrt(x * x + z * z)
			local degrees = math.deg(math.atan2(math.abs(x), -z * 1.22)) -- it is wider than deep
			local hem = HEM - 0.05 * (0.5 - 0.5 * math.cos(math.rad(degrees)))
			return math.min((degrees - FROM) * 0.0175 * r + 0.012, y - hem)
		end
		-- One corner is turned back: the lining looks out, with one large star.
		local function corner(x: number, y: number, z: number, a: number?, _: number?, k: number?): number
			if z > 0 or x > 0 or inside(x, z, a, k) then
				return -0.4
			end
			return math.min(edge(x, y, z), (0.62 - -x * 0.72 - (y - HEM) * 0.82 - 0.17) * 0.92)
		end
		Lay.on(w, tails, corner, lining)
		local star = Cut.poly(Cut.star(0.085, 0.34, 4))
		Cut.split(tails, function(x, y, z, a, _, k)
			return if z < 0 and x < 0 and not inside(x, z, a, k) then star(-x - 0.385, y - HEM - 0.15) else -1
		end, 0xFFFFFF)
		Lay.trim(w, tails, function(x, y, z, a, _, k)
			return if inside(x, z, a, k) then -0.4 else edge(x, y, z)
		end, 0.058, silver)
		-- The stars of the lining: large and small, thrown by hand.
		local sky = {}
		for i = 0, 21 do
			local turn = (i * 137.5 + 24) % 360
			local high = HEM + 0.06 + ((i * 0.618) % 1) * 0.42
			sky[i + 1] =
				{ math.rad(turn), high, if i % 4 == 0 then 0.05 elseif i % 2 == 0 then 0.03 else 0.018 }
		end
		local spark = Cut.poly(Cut.star(1, 0.34, 4))
		Cut.split(tails, function(x, y, z, a, _, k)
			if not inside(x, z, a, k) then
				return -1
			end
			local turn, r, best = math.atan2(x, -z) % (2 * math.pi), math.sqrt(x * x + z * z), -1
			for _, o in sky do
				local u, v = (turn - o[1]) * r, y - o[2]
				if math.abs(u) < 0.06 and math.abs(v) < 0.06 then
					best = math.max(best, spark(u / o[3], v / o[3]) * o[3])
				end
			end
			return best
		end, 0xFFFFFF)
		local pleat = Cut.strokes({
			{ { V(-0.5, 1.4, -0.4), V(-0.46, 1.62, -0.38), V(-0.42, 1.84, -0.36) }, { 0.05, 0.03, 0 } },
			{ { V(0.62, 1.4, 0.3), V(0.57, 1.6, 0.27), V(0.53, 1.8, 0.24) }, { 0.05, 0.03, 0 } },
			{ { V(-0.4, 1.4, 0.54), V(-0.37, 1.62, 0.5), V(-0.34, 1.84, 0.46) }, { 0.06, 0.035, 0 } },
			{ { V(0.16, 1.4, 0.66), V(0.15, 1.6, 0.6), V(0.14, 1.76, 0.56) }, { 0.045, 0.03, 0 } },
		}, over)
		Cut.line(tails, function(x, y, z, a, _, k)
			return if z > 0 and y < 1.9 and not inside(x, z, a, k) then x else 1
		end, 0.018, w.ink)
		w:Put(tails, {
			name = "tails",
			bind = Skirt.bind(w, 1.98, HEM),
			line = function(_, y)
				return if y > 1.97 then 0 else 0.026
			end,
			tones = {
				tint = tint,
				drawn = function(x, y, z, a, _, k): number
					if inside(x, z, a, k) then
						return y - 1.7
					end
					return math.max(pleat(x, y, z), if x < -0.3 then -x - 0.6 else -1)
				end,
			},
		})

		-- The high collar, open in front, violet inside.
		local collar = Loft.make({
			{ 2.92, 0.375, 0.345, 0.355 },
			{ 3.08, 0.45, 0.42, 0.42 },
			{ 3.22, 0.5, 0.47, 0.47 },
			{ 3.235, 0.465, 0.435, 0.435 },
			{ 3.05, 0.375, 0.345, 0.35 },
		}, {
			sides = 24,
			from = 24,
			to = 336,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { cloth, cloth, lining, lining },
			lift = function(degrees, row)
				return if row >= 2 then 0.03 * (1 - math.cos(math.rad(degrees))) - 0.03 else 0
			end,
		})
		Lay.trim(w, collar, function(x, y, z, a, _, k)
			if inside(x, z, a, k) then
				return -0.4
			end
			local degrees = math.deg(math.atan2(math.abs(x), -z))
			return math.min(3.23 - 0.03 * (math.cos(math.rad(degrees))) - y, (degrees - 24) * 0.0085)
		end, 0.05, silver)
		w:Put(collar, { name = "collar", bind = "waist", tones = { tint = tint } })

		-- Wide cuffs, turned up: silver at both edges and a button.
		local wrist = -w.M.upper - w.M.fore
		local cuff = Loft.make({
			{ wrist + 0.07, 0.2 },
			{ wrist + 0.07, 0.27 },
			{ wrist + 0.09, 0.292 },
			{ wrist + 0.38, 0.312 },
			{ wrist + 0.4, 0.295 },
			{ wrist + 0.39, 0.235 },
		}, { sides = 22, bottom = false, top = false, crisp = 50, colour = cloth })
		Lay.trim(w, cuff, function(_, y)
			return wrist + 0.395 - y
		end, 0.055, silver)
		Lay.trim(w, cuff, function(_, y)
			return y - wrist - 0.075
		end, 0.05, silver)
		local stud = Lay.dots({ { 0.16, wrist + 0.235, -0.256, 0.1 } })
		Lay.on(w, cuff, stud, silver)
		w:Put(cuff, {
			name = "cuff",
			on = "arm",
			bind = "limb",
			tones = {
				tint = tint,
				drawn = Lay.own(
					w,
					"arm",
					Lay.shade(stud, function(x)
						return -x - 0.17
					end)
				),
			},
		})
	end,
}
