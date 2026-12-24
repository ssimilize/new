--!native
-- Detention Coat: the long, stiff coat of a school that is open at night only. A high collar with plum inside, three large square
-- brass buttons down a slanting closing line, a skirt that stands out like a bell and is open in front and slit behind, plum cuffs.
-- Behind a plum half belt with two buttons. On the chest a badge: a sickle moon that sleeps, in its nightcap.
-- All places come from the shape sketch (build/tailor/nightschool/SKETCH.md).
local Hem = require(script.Parent.Parent.Parent.Build.Hem)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Square = require(script.Parent.Parent.Parent.Build.Square)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local V = Vector3.new

local INK = 0.034
local WAIST = 1.97

return {
	id = "detention",
	slot = "top",
	name = "Detention Coat",
	set = "nightschool",
	tier = 4,
	channels = { "main", "second", "metal" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local abs, min, max, sqrt, atan2 = math.abs, math.min, math.max, math.sqrt, math.atan2
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local plum, brass = c.second, c.metal
		local lining = Lay.tone(plum)
		local pale = mix(brass, 0xFFFFFF, 0.6)
		local paper = mix(brass, 0xFFFFFF, 0.62)
		local groove = mix(brass, w.ink, 0.6)
		local seam = mix(cloth, w.ink, 0.7)

		-- ── The trunk: narrow at the waist ──
		local BODY = {
			{ WAIST, 0.575, 0.485, 0.455 },
			{ 2.07, 0.556, 0.475, 0.436 },
			{ 2.25, 0.553, 0.478, 0.43 },
			{ 2.5, 0.556, 0.478, 0.43 },
			{ 2.7, 0.54, 0.455, 0.42 },
			{ 2.85, 0.485, 0.42, 0.395 },
			{ 2.94, 0.42, 0.385, 0.365 },
			{ 3.02, 0.35, 0.34, 0.33 },
		}
		local body = Loft.make(BODY, {
			sides = if w.far then 14 else 28,
			bottom = false,
			top = false,
			crisp = 80,
			colour = cloth,
		})
		local form = Field.column(BODY, 0.02)
		-- Studs from the closing line, above 0 on the half that lies on top (her right one).
		local function closing(x: number, y: number): number
			return (x + 0.03 + 0.335 * (y - WAIST)) * 0.948
		end
		local function front(rule: any): any
			return function(x, y, z)
				return if z < 0 then rule(x, y) else -0.3
			end
		end
		-- What lies on her chest: how far out it is there.
		local function chest(x: number, y: number): Vector3
			local a, b = -0.9, 0
			for _ = 1, 18 do
				local m = (a + b) / 2
				if form(x, y, m) > 0 then
					a = m
				else
					b = m
				end
			end
			return V(x, y, (a + b) / 2)
		end
		local buttons = {}
		for i, y in { 2.7, 2.41, 2.12 } do
			local x = -0.03 - 0.335 * (y - WAIST) + 0.15
			buttons[i] =
				{ at = chest(x, y), out = V(x * 1.3, 0.04, -0.5), half = 0.088, high = 0.05, turn = 0 }
		end
		local studs = {}
		for i, x in { 0.31, -0.31 } do
			local deep = 0.43 * sqrt(1 - (x / 0.553) ^ 2)
			studs[i] =
				{ at = V(x, 2.075, deep), out = V(x * 0.6, 0, deep), half = 0.05, high = 0.036, turn = 0 }
		end
		local BADGE = chest(0.31, 2.6)
		local LOOK = V(0.6, 0.08, -1).Unit
		-- The plum border along the closing line, then its edge.
		Cut.split(
			body,
			front(function(x, y)
				return min(closing(x, y), 0.055 - closing(x, y))
			end),
			plum
		)
		local ARM = {
			{ -1.0, 0.2, 0.245, 0.245 },
			{ -0.62, 0.196, 0.238, 0.238 },
			{ -0.3, 0.19, 0.228, 0.23 },
			{ -0.08, 0.188, 0.215, 0.222 },
			{ 0.08, 0.165, 0.185, 0.19 },
			{ 0.17, 0.08, 0.1, 0.1 },
		}
		if not w.far then
			Cut.split(
				body,
				front(function(x, y)
					local d = closing(x, y)
					return max(0.014 - abs(d), 0.009 - abs(d - 0.06))
				end),
				w.ink
			)
			-- Seams that shape it: behind in the middle, and one bow down from each arm.
			Cut.split(body, function(x, y, z)
				if z < 0 then
					return -0.3
				end
				local bow = 0.25 + 0.2 * math.clamp((y - 2.3) / 0.45, 0, 1) ^ 2
				return max(0.009 - abs(x), min(0.007 - abs(abs(x) - bow), 2.75 - y))
			end, seam)
			Cut.split(body, Square.ring(buttons, 0.03), w.ink)
			Cut.split(body, function(x, y, z)
				return 0.222 - (V(x, y, z) - BADGE).Magnitude
			end, w.ink)
			-- The half belt behind; in front no seam crosses her: the line of the buttons runs on into the opening.
			Lay.on(w, body, function(x, y, z)
				return if z < 0 then -0.3 else min(0.06 - abs(y - 2.075), 0.41 - abs(x))
			end, plum, 0.022)
			Cut.split(body, function(_, y, z)
				return if z < 0 then -0.3 else WAIST + 0.007 - y
			end, seam)
			Cut.split(body, Square.ring(studs, 0.024), w.ink)
		end
		w:Put(body, {
			name = "coat",
			bind = Torso.bind(w),
			line = function(_, y)
				return INK * math.clamp((2.98 - y) / 0.05, 0, 1)
			end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local pit = abs(x) - 0.45 - 0.09 * max(2.65 - y, -0.2)
					-- What the half on top throws on the other one.
					local thrown = if z < 0 then min(-closing(x, y), closing(x, y) + 0.05) else -1
					local collar = 2.885 + (if z < 0 then 0.0 else 0.02) - y
					local low = if z > 0 then -1 else -x - 0.34 - 0.4 * (y - 2.0)
					return max(pit, thrown, -collar, low)
				end,
			},
		})
		w:Cover(function(x, y, z)
			return max(Field.column(BODY, 0.04)(x, y, z) - 0.06, y - 3.05)
		end)

		-- ── The skirt of the coat: a stiff bell, open in front, slit behind ──
		local LOW = 0.84
		local ROWS = {
			{ WAIST, 0.575, 0.485, 0.455 },
			{ 1.86, 0.625, 0.525, 0.505 },
			{ 1.68, 0.695, 0.58, 0.6 },
			{ 1.46, 0.765, 0.635, 0.69 },
			{ 1.24, 0.825, 0.685, 0.76 },
			{ 1.03, 0.875, 0.73, 0.805 },
			{ LOW, 0.914, 0.764, 0.854 },
		}
		if not w.far then
			-- Twice nearly the same: or the ink of the edge turns in under it and is gone at her sides.
			table.insert(ROWS, #ROWS, { LOW + 0.016, 0.914, 0.764, 0.854 })
		end
		local OPEN = {
			{ WAIST, 0.03 },
			{ 1.8, 0.035 },
			{ 1.6, 0.05 },
			{ 1.4, 0.075 },
			{ 1.2, 0.105 },
			{ 1.0, 0.145 },
			{ LOW, 0.185 },
		}
		local function half(y: number): number
			for i = 2, #OPEN do
				local p, q = OPEN[i - 1], OPEN[i]
				if y >= q[1] then
					return p[2] + (q[2] - p[2]) * math.clamp((p[1] - y) / (p[1] - q[1]), 0, 1)
				end
			end
			return OPEN[#OPEN][2]
		end
		local FROM = 13
		local SIDES = if w.far then 28 else 40
		local PART = (360 - 2 * FROM) / SIDES -- (the corners of the slit lie on columns of the net)
		local TOP = 1.24
		local size = { wide = 0.9, deep = 0.8 }
		local hem = Hem.new({
			{ -180, TOP },
			{ PART - 180, 0.83 },
			{ -90, 0.86 },
			{ 0, 0.84 },
			{ 90, 0.86 },
			{ 180 - PART, 0.83 },
		}, size)
		local plain = Hem.new({ { -180, 0.825 }, { -90, 0.86 }, { 0, 0.84 }, { 90, 0.86 } }, size)
		local skirt = Skirt.make(w, {
			rows = ROWS,
			inner = { 3, 5, #ROWS },
			sides = SIDES,
			from = FROM,
			to = 360 - FROM,
			colour = cloth,
			inside = lining,
			-- (From afar the walls are thinned hard: closer together or with fewer sides, the ink of the inner one comes through.)
			thick = if w.far then 0.06 else 0.03,
			hem = hem,
			front = function(y)
				-- (Skirt counts with a round front; this one is an egg, and x shall be exact.)
				local k = 2
				while k < #ROWS and ROWS[k][1] > y do
					k += 1
				end
				local wide, deep = ROWS[k][2], ROWS[k][3]
				local cot = deep * sqrt(max(1 / half(y) ^ 2 - 1 / wide ^ 2, 0))
				return deep / sqrt(1 + cot * cot)
			end,
		})
		local inside = Skirt.inside
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if inside(x, z, a, k) then -0.4 else rule(x, y, z)
			end
		end
		-- Studs from the slit, from the front edge.
		local SIDE = 0.86 * math.sin(math.rad(PART))
		local LONG = sqrt(SIDE ^ 2 + (TOP - 0.83) ^ 2)
		local function slit(x: number, y: number, z: number): number
			if z < 0 then
				return 0.6
			elseif y > TOP then
				return sqrt(x * x + (y - TOP) ^ 2)
			end
			return (abs(x) * (TOP - 0.83) - (TOP - y) * SIDE) / LONG
		end
		local function edge(x: number, y: number, z: number): number
			return if z < 0 then (abs(x) - half(y)) * 0.94 else 0.6
		end
		local function border(x: number, y: number, z: number): number
			return min(plain.far(x, y, z), slit(x, y, z), edge(x, y, z))
		end
		Lay.on(
			w,
			skirt,
			outer(function(x, y, z)
				return 0.06 - border(x, y, z)
			end),
			plum,
			0.022
		)
		-- Folds: from the waist down, broader to the hem.
		local folds = {}
		for _, at in { 0.4, 0.74 } do
			local s, k = math.sin(at), math.cos(at)
			table.insert(folds, {
				{ V(0.52 * s, 1.9, 0.48 * k), V(0.74 * s, 1.4, 0.68 * k), V(0.87 * s, 0.95, 0.83 * k) },
				{ 0.004, 0.03, 0.055 },
			})
		end
		table.insert(folds, {
			{ V(0.36, 1.9, -0.42), V(0.5, 1.45, -0.47), V(0.62, 0.95, -0.55) },
			{ 0.004, 0.025, 0.05 },
		})
		local bell = {}
		for i = #ROWS, 1, -1 do
			table.insert(bell, ROWS[i])
		end
		local fold = Cut.strokes(folds, Field.column(bell, 0.02))
		-- Pockets with a flap, a little askew.
		local function flap(x: number, y: number, z: number): number
			local u = atan2(abs(x) / 0.68, -z / 0.57) * 0.62 - 0.5
			local v = y - 1.62 + 0.12 * u
			return min(0.125 - abs(u), 0.05 - abs(v) - 0.1 * abs(u))
		end
		if not w.far then
			Lay.on(w, skirt, outer(flap), cloth, 0.022)
			Cut.split(
				skirt,
				outer(function(x, y, z)
					return if z < 0
						then -0.3
						else max(if y > TOP - 0.01 then 0.009 - abs(x) else -0.3, y - WAIST + 0.007)
				end),
				seam
			)
		end
		-- In front it lies on her thighs. Behind it stays with her hips as far down as the seat of the trousers: it would sink into
		-- them when she sits or crouches; only from there on it goes with her legs.
		local soft = w.Bind.soft
		local back = w.Bind.mix(Skirt.hang(w, nil, 0.3), Torso.bind(w), function(_, y, z)
			return soft(0, 0.3, z) * (1 - soft(1.7, 1.1, y))
		end)
		local index = w.Figure.INDEX
		-- (It is open in front: there each half belongs to its own leg, or the knee would come through between them.)
		local function hang(x: number, y: number, z: number, out: { number }): number
			local count = back(x, y, z, out)
			local own = soft(0.1, 0.35, -z) * soft(1.95, 1.6, y)
			local mine, other =
				if x > 0 then index.righthip else index.lefthip,
				if x > 0 then index.lefthip else index.righthip
			local here, there
			for i = 1, count * 2, 2 do
				if out[i] == mine then
					here = i + 1
				elseif out[i] == other then
					there = i + 1
				end
			end
			if own > 0 and here and there then
				local move = out[there] * own
				out[here] += move
				out[there] -= move
			end
			return count
		end
		w:Put(skirt, {
			name = "coatskirt",
			bind = hang,
			line = INK,
			thin = if w.far then 0.5 else 1,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if inside(x, z, a, k) then
						return 0.2
					end
					local under = flap(x, y + 0.03, z)
					local own = flap(x, y, z)
					local belt = y - 1.9 - 0.02 * math.sin(x * 9)
					local arm = min(0.2 - abs(z + 0.04) - 0.35 * (1.7 - y), y - 1.25, abs(x) - 0.3)
					local left = -x - 0.7 - 0.2 * (1.4 - y)
					return max(fold(abs(x), y, z), if own > 0 then -1 else under, belt, arm, left)
				end,
			},
		})

		-- ── Buttons and badge ──
		if not w.far then
			w:Put(Square.make(w, studs, { colour = brass, light = pale }), {
				name = "beltbutton",
				bind = Torso.bind(w),
				line = 0.024,
				far = false,
				thin = false,
				tones = false,
			})
		end
		w:Put(Square.make(w, buttons, { colour = brass, line = groove, light = pale }), {
			name = "button",
			bind = Torso.bind(w),
			line = 0.03,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					local best = -0.3
					for _, one in buttons do
						local u, v = x - one.at.X, y - one.at.Y
						if abs(v) < 0.14 then
							best = max(best, -0.05 - v, -0.055 - u)
						end
					end
					return best
				end,
			},
		})
		local R = 0.2
		local up = LOOK
		local across = V(0, 1, 0):Cross(up).Unit
		local AT = CFrame.fromMatrix(BADGE, across, up, across:Cross(up))
		local badge = Loft.make({
			{ -0.03, R - 0.004 },
			{ 0.028, R },
			{ 0.045, R - 0.022 },
		}, { sides = if w.far then 8 else 16, bottom = false, crisp = 100, colour = brass })
		local function sickle(u: number, v: number): number
			return min(0.142 - sqrt(u * u + (v + 0.008) ^ 2), sqrt((u - 0.075) ^ 2 + (v - 0.022) ^ 2) - 0.112)
		end
		if not w.far then
			-- Local: X to her left as one sees it from the front (to the right), Z down.
			local function on(rule: (number, number) -> number): any
				return function(x, y, z)
					return if y < 0.02 then -0.3 else rule(x, -z)
				end
			end
			local night = mix(cloth, w.ink, 0.35)
			Lay.on(
				w,
				badge,
				on(function(u, v)
					return R - 0.034 - sqrt(u * u + v * v)
				end),
				night,
				0.012
			)
			-- A sickle, its nightcap hangs over the upper horn, a round tassel at the end of it; one eye, shut.
			Lay.on(w, badge, on(sickle), paper, 0.012)
			local cap = Cut.poly({
				{ -0.118, 0.03 },
				{ -0.095, 0.105 },
				{ -0.02, 0.15 },
				{ 0.06, 0.135 },
				{ 0.118, 0.05 },
				{ 0.045, 0.082 },
				{ 0.02, 0.072 },
				{ -0.045, 0.062 },
			})
			Lay.on(w, badge, on(cap), c.accent, 0.012)
			Lay.on(
				w,
				badge,
				on(function(u, v)
					return 0.027 - sqrt((u - 0.115) ^ 2 + (v - 0.035) ^ 2)
				end),
				paper,
				0.01
			)
			local eye = Cut.strokes({ Lay.arc(-0.078, -0.03, 0.04, 0.024, 0.011) })
			Cut.split(
				badge,
				on(function(u, v)
					return eye(u, v, 0)
				end),
				w.ink
			)
		else
			Cut.split(badge, function(x, y, z)
				return if y < 0.02 then -0.3 else sickle(x, -z)
			end, paper)
			Cut.split(badge, function(x, y, z)
				return if y < 0.02 then -0.3 else min(R - 0.05 - sqrt(x * x + z * z), 0.012 - sickle(x, -z))
			end, cloth)
		end
		w:Put(badge, {
			name = "badge",
			on = "waist",
			at = w.Figure.bind("waist"):Inverse() * AT,
			bind = Torso.bind(w),
			line = 0.03,
			far = true,
			thin = false,
			tones = false,
		})

		-- ── The collar: it stands high and stiff, open in front, plum inside and along its edge ──
		local GAP = 15
		local function dip(degrees: number): number
			return -0.075 * max(math.cos(math.rad(degrees)), 0) ^ 1.5
		end
		local collar = Loft.make({
			{ 2.885, 0.462, 0.42, 0.395 },
			{ 2.96, 0.475, 0.432, 0.405 },
			{ 3.12, 0.535, 0.478, 0.445 },
			{ 3.285, 0.605, 0.53, 0.495 },
			{ 3.3, 0.575, 0.502, 0.468 },
			{ 2.98, 0.41, 0.375, 0.35 },
		}, {
			sides = if w.far then 14 else 26,
			from = GAP,
			to = 360 - GAP,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { cloth, cloth, cloth, plum, plum },
			lift = function(degrees, row)
				return if row >= 3 and row <= 5 then dip(degrees) * (if row == 3 then 0.5 else 1) else 0
			end,
		})
		-- In front its two ends meet below and part above: a narrow V.
		for i = 1, #collar.x do
			local x, y, z = collar.x[i], collar.y[i], collar.z[i]
			if z < 0 then
				local near = math.clamp((60 - math.deg(atan2(abs(x), -z))) / 45, 0, 1)
				local up_ = math.clamp((y - 2.9) / 0.32, 0, 1)
				collar.x[i] = x + math.sign(x) * near * (-0.1 + 0.125 * up_)
			end
		end
		collar:Touch()
		Lay.on(w, collar, function(x, y, z, a, _, k)
			if inside(x, z, a, k) then
				return -0.4
			end
			return y - 3.225 - dip(math.deg(atan2(x / 0.6, -z / 0.52)))
		end, plum, 0.022)
		w:Put(collar, {
			name = "collar",
			bind = "waist",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if inside(x, z, a, k) then
						return 3.2 - y
					end
					return max(-x - 0.36, 2.925 - y)
				end,
			},
		})

		-- ── The sleeves: straight and a little wide, plum cuffs turned back ──
		local wrist = -w.M.upper - w.M.fore
		local CUFF = 0.19
		local rows = {
			{ wrist + 0.17, 0.15, 0.18, 0.18 },
			{ wrist - 0.02, 0.218, 0.268, 0.268 },
			{ wrist - 0.03, 0.245, 0.298, 0.298 },
			{ wrist - 0.01, 0.258, 0.312, 0.312 },
			{ wrist + CUFF - 0.02, 0.252, 0.302, 0.302 },
			{ wrist + CUFF, 0.236, 0.286, 0.286 },
			{ wrist + CUFF - 0.006, 0.204, 0.25, 0.25 },
		}
		for _, row in ARM do
			table.insert(rows, row)
		end
		local sleeve = Loft.make(rows, {
			sides = if w.far then 11 else 20,
			bottom = false,
			crisp = 60,
			colour = { Lay.tone(lining), plum, plum, plum, plum, w.ink, cloth },
		})
		local OUT = V(0.88, 0, -0.42)
		local knob = { { at = V(0.232, wrist + 0.082, -0.118), out = OUT, half = 0.05, high = 0.034 } }
		if not w.far then
			Cut.split(sleeve, Square.ring(knob, 0.024), w.ink)
		end
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y)
					local top = wrist + CUFF
					local under = min(top + 0.05 - y, y - top + 0.03)
					local bend = 0.026 - abs(y + 0.66 + 0.35 * x) - 0.12 * max(0, x + 0.1)
					return max(
						under,
						-x - 0.075 + 0.04 * (y + 1),
						bend,
						if y < top then wrist + 0.03 - y else -1
					)
				end),
			},
		})
		if not w.far then
			w:Put(Square.make(w, knob, { colour = brass, light = pale }), {
				name = "cuffbutton",
				on = "arm",
				bind = "limb",
				line = 0.024,
				far = false,
				thin = false,
				tones = false,
			})
		end
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, wrist + 0.02, 0 }, 0.31, 0.22),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		done()
	end,
}
