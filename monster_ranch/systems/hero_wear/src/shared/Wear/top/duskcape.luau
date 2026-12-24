--!native
-- Dusk Cape: a short cape with a cream border that opens over the dress, a big scalloped collar of cream and a silver bow.
-- The cape and the collar lie over her arms and go up with them (Build/Drape); below them the bodice and narrow sleeves.
-- All places are read off the sheet (tools/cells.py moonwitch grid 6 0).
local Drape = require(script.Parent.Parent.Parent.Build.Drape)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Ribbon = require(script.Parent.Parent.Parent.Build.Ribbon)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local Puff = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff)
local V = Vector3.new

local INK = 0.034

-- How far the edge of the cape is from the middle, by height; how low its hem hangs, by how far around.
local EDGE = {
	{ 1.5, 1.72, 1.9, 2.1, 2.3, 2.5, 2.8 },
	{ 0.76, 0.59, 0.455, 0.35, 0.275, 0.22, 0.17 },
}
local HEM = {
	{ 0, 0.03, 0.08, 0.16, 0.3, 0.42, 0.6, 0.75, 0.86, 0.94, 1 },
	{ 1.83, 1.745, 1.665, 1.585, 1.51, 1.46, 1.33, 1.19, 1.13, 1.15, 1.23 },
}

return {
	id = "duskcape",
	slot = "top",
	name = "Dusk Cape",
	set = "moonwitch",
	tier = 4,
	channels = { "main", "second", "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local cream = c.second
		local deep = Lay.tone(cloth)
		local half = Field.curve(EDGE[1], EDGE[2])

		-- ── The bodice of the dress: it goes over into the skirt without a seam ──
		local BODY = {
			{ 1.98, 0.5, 0.445, 0.4 },
			{ 2.1, 0.462, 0.415, 0.365 },
			{ 2.3, 0.43, 0.395, 0.345 },
			{ 2.55, 0.42, 0.385, 0.34 },
			{ 2.76, 0.405, 0.35, 0.325 },
			{ 2.92, 0.33, 0.305, 0.3 },
			{ 3.03, 0.27, 0.28, 0.28 },
		}
		local body = Loft.make(BODY, {
			sides = if w.far then 12 else 22,
			bottom = false,
			top = false,
			colour = cloth,
		})
		-- Her neck in the opening of the collar.
		Cut.split(body, function(_, y, z)
			return if z < 0.1 then y - 2.86 else -0.3
		end, Cut.skin(c.skin))
		w:Put(body, {
			name = "bodice",
			bind = Torso.bind(w),
			line = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- What the collar, the bow and the edges of the cape throw.
					local cape = math.abs(x) - half(y) + 0.045
					return if y > 2.86 then -1 elseif z > 0 then 0.1 else math.max(y - 2.42, cape)
				end,
			},
		})
		-- (The shirt of the kit is wider at her hips.)
		local under = Field.column(BODY, 0.04)
		w:Cover(function(x, y, z)
			return math.max(under(x, y, z) - 0.08 - 0.12 * math.clamp((2.7 - y) / 0.3, 0, 1), y - 3.08)
		end)

		-- ── Narrow sleeves, a cuff of cream: one sees them when she lifts her arms ──
		local wrist = -w.M.upper - w.M.fore
		local sleeve = Loft.make({
			{ wrist + 0.12, 0.13, 0.13, 0.13 },
			{ wrist - 0.02, 0.17, 0.175, 0.175 },
			{ wrist - 0.02, 0.2, 0.205, 0.205 },
			{ wrist + 0.012, 0.201, 0.206, 0.206 },
			{ wrist + 0.09, 0.2, 0.205, 0.205 },
			{ wrist + 0.1, 0.182, 0.186, 0.186 },
			{ -0.6, 0.19, 0.2, 0.2 },
			{ -0.24, 0.19, 0.195, 0.195 },
			{ -0.06, 0.15, 0.17, 0.17 },
			{ 0.04, 0.06, 0.08, 0.08 },
		}, {
			sides = if w.far then 10 else 14,
			bottom = false,
			crisp = 60,
			colour = { deep, w.ink, w.ink, cream, cream, cloth, cloth, cloth, cloth, cloth },
		})
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y)
					return math.max(-x - 0.08, 0.02 - math.abs(y - wrist - 0.13))
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, wrist + 0.02, 0 }, 0.31, 0.22),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The cape ──
		local drape = Drape.new(w, {})
		local hem = Field.curve(HEM[1], HEM[2])
		local cape, form = drape.make({
			rows = {
				{ 2.78, 0.68, 0.41, 0.37 },
				{ 2.5, 0.78, 0.455, 0.42 },
				{ 2.3, 0.87, 0.475, 0.48 },
				{ 2.1, 0.965, 0.49, 0.55 },
				{ 1.9, 1.06, 0.5, 0.63 },
				{ 1.7, 1.15, 0.51, 0.71 },
				{ 1.5, 1.2, 0.51, 0.78 },
				{ 1.1, 1.2, 0.51, 0.87 },
			},
			half = half,
			top = function()
				return 2.78
			end,
			hem = hem,
			cells = if w.far
				then { 0, 0.08, 0.25, 0.42, 0.6, 0.8, 1 }
				else {
					0,
					0.02,
					0.05,
					0.1,
					0.16,
					0.24,
					0.33,
					0.42,
					0.51,
					0.6,
					0.68,
					0.75,
					0.81,
					0.86,
					0.9,
					0.95,
					1,
				},
			steps = if w.far then { 0, 0.5, 1 } else { 0, 0.25, 0.46, 0.63, 0.77, 0.89, 1 },
			inner = if w.far then { 0.5 } else { 0.4, 0.7 },
			colour = cloth,
			inside = deep,
		})
		Cut.split(cape, function(x, y, z, a, _, k)
			return if form.inside(x, z, a, k) then -0.3 else 0.112 - form.far(x, y, z)
		end, cream)
		w:Put(cape, {
			name = "cape",
			thin = if w.far then false else nil, -- so few already: thinned again the border would tear
			bind = drape.bind,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if form.inside(x, z, a, k) then
						return -1
					end
					local round, p, q = form.at(x, y, z)
					-- Under the collar, one soft fold on each side, two behind.
					local fold = 0.045 * math.clamp((2.3 - q) / 0.7, 0, 1.2)
						- 0.9 * math.abs(round - (if p > 0 then 0.4 else 0.3) - 0.05 * (2 - q))
					local tail = 0.05 * math.clamp((2.2 - q) / 0.8, 0, 1.2) - 0.9 * math.abs(round - 0.8)
					return math.max(q - 2.43, fold, tail)
				end,
			},
		})

		-- ── The collar: cream, its edge in scallops ──
		local MANY = if w.far then 0 else 14
		local function scallop(round: number): number
			-- 0 in the middle of a scallop, 1 where two meet.
			return if MANY == 0 then 0.3 else 1 - math.abs(math.sin(math.pi * MANY / 2 * round))
		end
		local collar, lap = drape.make({
			rows = {
				{ 3.15, 0.31, 0.325, 0.33 },
				{ 3.06, 0.39, 0.35, 0.36 },
				{ 2.96, 0.56, 0.4, 0.385 },
				{ 2.85, 0.7, 0.46, 0.425 },
				{ 2.74, 0.785, 0.51, 0.455 },
				{ 2.62, 0.83, 0.545, 0.475 },
				{ 2.45, 0.845, 0.565, 0.485 },
			},
			top = function(round)
				-- A small slit at the throat.
				return 3.13 - 0.17 * math.max(1 - round * 7, 0)
			end,
			hem = function(round)
				return 2.475 + 0.02 * math.sin(math.rad(180 * round)) + 0.07 * scallop(round)
			end,
			cells = if w.far then 8 else 28,
			steps = if w.far then { 0, 0.5, 1 } else { 0, 0.2, 0.46, 0.75, 1 },
			inner = if w.far then { 0.5 } else { 0.6 },
			colour = cream,
			inside = Lay.tone(cream),
		})
		-- Its upper edge, where it lies on her neck.
		Cut.split(collar, function(x, y, z, a, _, k)
			local round, _, q = lap.at(x, y, z)
			return if round > 0.3 or lap.inside(x, z, a, k)
				then -0.3
				else (q - 3.13 + 0.17 * math.max(1 - round * 7, 0)) * 0.7 + INK
		end, w.ink)
		w:Put(collar, {
			name = "collar",
			thin = if w.far then false else nil,
			bind = drape.bind,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if lap.inside(x, z, a, k) then
						return -1
					end
					local round, p, q = lap.at(x, y, z)
					-- Under her chin; a soft bow along the scallops of the side away from the light.
					local low = if p < -0.2 then 0.075 - lap.far(x, y, z) - 0.3 * math.max(0, 0.5 + p) else -1
					return math.max(q - 3.05 + 0.1 * round, low)
				end,
			},
		})

		-- ── The bow ──
		local silver = c.metal
		local dark = Lay.tone(silver)
		local lean = CFrame.new(0, 2.8, -0.52)
			* CFrame.Angles(math.rad(13), 0, 0)
			* CFrame.Angles(0, math.pi, 0)
		if not w.far then
			-- A third end between the two, of cream, as the sheet has it.
			local function tail(
				x: number,
				way: number,
				wide: number,
				colour: number,
				out: number,
				slant: number
			)
				local ribbon = Ribbon.make(w, {
					path = {
						V(x * 0.4, 2.8, -0.585 - out),
						V(x * 0.6, 2.62, -0.61 - out),
						V(x, 2.42, -0.605 - out),
						V(x + way, 2.18, -0.6 - out),
					},
					wide = wide,
					out = V(0, 0.1, -1),
					slant = slant,
					rings = 6,
					colour = colour,
					shade = Lay.tone(colour),
					fold = -0.5,
				})
				w:Put(ribbon, { name = "ribbon", bind = "waist", line = 0.028, tones = false })
			end
			tail(0, 0, 0.17, cream, 0, 0.03)
			tail(0.105, 0.05, 0.125, silver, 0.03, -0.06)
			tail(-0.105, -0.05, 0.125, silver, 0.03, 0.06)
		end
		local LOOP = {
			{ 0.02, 0.06 },
			{ 0.12, 0.075 },
			{ 0.23, 0.045 },
			{ 0.335, -0.04 },
			{ 0.375, -0.14 },
			{ 0.33, -0.235 },
			{ 0.22, -0.26 },
			{ 0.13, -0.19 },
			{ 0.05, -0.07 },
		}
		local hole = Cut.strokes({
			{ { V(0.07, -0.005, 0), V(0.15, -0.06, 0), V(0.23, -0.14, 0) }, { 0.006, 0.045, 0.03 }, true },
		})
		for _, side in { 1, -1 } do
			local line = {}
			for i, p in LOOP do
				line[if side > 0 then #LOOP + 1 - i else i] = { p[1] * side, p[2] }
			end
			local loop = Puff.make({
				line = if w.far then line else w.Shape.Outline.smooth(line, 2),
				middle = { 0.21 * side, -0.09 },
				deep = 0.13,
				rim = 0.35,
				steps = { 0.6 },
				colour = silver,
			})
			if not w.far then
				local function field(x: number, y: number, z: number): number
					return if z < 0 then -0.3 else hole(math.abs(x), y, 0)
				end
				Cut.split(loop, function(x, y, z)
					return field(x, y, z) + 0.02
				end, w.ink)
				Cut.split(loop, field, dark)
			end
			w:Put(loop, {
				name = "bow",
				on = "waist",
				at = w.Figure.bind("waist"):Inverse() * lean,
				bind = "waist",
				line = 0.03,
				far = true,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number): number
						return 2.6 - y + 0.12 * math.abs(math.abs(x) - 0.2)
					end,
				},
			})
		end
		local knot = Puff.make({
			line = w.Shape.Outline.rect(0.15, 0.2, 0.05, 2),
			deep = 0.16,
			rim = 0.6,
			steps = { 0.7 },
			colour = silver,
		})
		w:Put(knot, {
			name = "knot",
			on = "waist",
			at = w.Figure.bind("waist"):Inverse() * lean * CFrame.new(0, 0.015, 0.075),
			bind = "waist",
			line = 0.03,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return math.max(-0.035 - x, 2.755 - y)
				end,
			},
		})
		done()
	end,
}
