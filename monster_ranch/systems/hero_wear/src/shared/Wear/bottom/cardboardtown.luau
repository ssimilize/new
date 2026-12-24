--!native
-- Cardboard Town: baggy fleece trousers of a monster that has already caught a town: a belt of little houses, the light still on.
-- All places are read off the sheet (tools/cells.py tinyterror grid).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local V = Vector3.new

local INK = 0.036

return {
	id = "cardboardtown",
	slot = "bottom",
	name = "Cardboard Town",
	set = "tinyterror",
	tier = 3,
	channels = { "main", "metal", "glow" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local fleece, card, light = c.main, c.metal, c.glow

		-- ── The trousers ──
		local hips = Field.column({
			{ 1.4, 0.4, 0.4, 0.4 },
			{ 1.55, 0.57, 0.52, 0.52 },
			{ 1.75, 0.62, 0.55, 0.54 },
			-- (Slim above: what comes near to her arm goes with it when she lifts it.)
			{ 1.88, 0.52, 0.5, 0.49 },
			{ 1.98, 0.4, 0.42, 0.4 },
		}, 0.1)
		local pillow = Field.column({
			{ 0.53, 0.28, 0.38, 0.38, 0.41 },
			{ 0.6, 0.35, 0.46, 0.46, 0.42 },
			{ 0.7, 0.395, 0.52, 0.52, 0.43 },
			{ 0.85, 0.405, 0.54, 0.54, 0.432 },
			{ 0.98, 0.39, 0.525, 0.53, 0.428 },
			{ 1.1, 0.385, 0.52, 0.52, 0.42 },
			{ 1.22, 0.35, 0.48, 0.48, 0.4 },
			{ 1.4, 0.3, 0.42, 0.42, 0.36 },
			{ 1.75, 0.28, 0.42, 0.42, 0.33 },
		}, 0.05)
		local half = Field.both(0.03, Field.join(0.08, hips, pillow), Field.plane(-1, 0, 0, -0.013)) -- (the ink of both halves fills the gap)
		local shape = w.Skin.over(half, { -0.06, 0.45, -0.68, 0.98, 2.2, 0.68 }, 0.165, { colour = fleece })
		-- The waistband behind the houses is dark: what stands before it reads, and nothing there could be skin.
		Cut.split(shape, function(_, y)
			return y - 1.5
		end, w.ink)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			thin = 1.6,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Shade in soft bows below, under the town, at the inner side and behind: the light lies on each leg as on a cushion.
					local a = math.atan2(x - 0.43, -z)
					local bow = 0.035 * math.cos(a * 3)
					return math.max(0.7 - bow - y, y - 1.08 - bow, 0.09 + 0.6 * math.abs(y - 0.9) ^ 2 - x)
				end,
			},
		})
		w:Put(
			Loft.make(
				{ { 1.36, 0.02, 0.4, 0.4 }, { 1.6, 0.02, 0.52, 0.52 }, { 2.0, 0.02, 0.48, 0.47 } },
				{ sides = 6, top = false, colour = Lay.tone(Lay.tone(fleece)) }
			),
			{ name = "gusset", bind = Torso.bind(w), line = false, tones = false, thin = false }
		)
		w:Cover(Field.grow(Field.join(0.08, hips, Field.pair(pillow)), 0.05))
		w:Cover(Field.both(0, Field.grow(hips, 0.12), Field.plane(0, 1, 0, 2.05)))

		-- ── The town: a strip of cardboard, houses with pointed roofs on it, all of one shape ──
		local WIDE, FRONT, BACK, LOW = 0.815, 0.7, 0.65, 1.2
		local strip = Loft.make({
			{ LOW + 0.015, WIDE - 0.05, FRONT - 0.05, BACK - 0.05 },
			{ LOW + 0.015, WIDE, FRONT, BACK },
			{ 1.56, WIDE + 0.005, FRONT + 0.005, BACK + 0.005 },
			{ 1.56, WIDE - 0.05, FRONT - 0.05, BACK - 0.05 },
		}, {
			sides = if w.far then 14 else 26,
			bottom = false,
			top = false,
			crisp = 40,
			colour = Lay.tone(card),
		})
		-- A belt of card: it tips a little when a thigh comes up, and that lies before it. (All the way up it broke in two.)
		local belt = w.Bind.mix(Skirt.hang(w, 2.1, 0.33), w.Bind.bone(w.Figure.INDEX.root), function()
			return 0.55
		end)
		w:Put(strip, { name = "strip", bind = belt, line = INK, tones = false, thin = false })
		-- degrees around (0 = front), half as wide, top of the walls, top of the roof, windows: { across, up }
		local TOWN = {
			{ 0, 0.2, 1.76, 1.92, { { -0.075, 1.65 }, { 0.075, 1.65 }, { -0.075, 1.5 }, { 0.075, 1.5 } } },
			{ 36, 0.2, 1.6, 1.81, { { -0.078, 1.46 }, { 0.078, 1.46 } } },
			{ 66, 0.13, 1.58, 1.74, { { 0, 1.44 } } },
			{ 92, 0.14, 1.5, 1.62, {} },
			{ 116, 0.14, 1.64, 1.86, { { 0, 1.5 } } },
			{ 140, 0.135, 1.6, 1.79, { { 0, 1.47 } } },
			{ 163, 0.13, 1.62, 1.84, { { 0, 1.47 } } },
		}
		-- Every corner knows its place on its own house: p across, q up, h = twice the number of the house, one more behind.
		local town = w.Shape.new()
		town.p, town.q, town.h = {}, {}, {}
		for n, one in TOWN do
			for s = 1, -1, -2 do
				if s == -1 and one[1] == 0 then
					continue
				end
				local wide, wall, roof = one[2], one[3], one[4]
				local house = Loft.make({
					{ LOW, wide, 0.07, 0.05, 0, 0, 60 },
					{ wall, wide, 0.07, 0.05, 0, 0, 60 },
					{ roof, 0.012, 0.07, 0.05, 0, 0, 60 },
				}, { sides = 8, top = false, crisp = 20, colour = card })
				for k = 1, #house.x do
					table.insert(town.p, house.x[k])
					table.insert(town.q, house.y[k])
					table.insert(town.h, 2 * n + math.clamp((house.z[k] + 0.06) / 0.1, 0, 1))
				end
				local a = math.rad(one[1] * s)
				local deep = if math.cos(a) > 0 then FRONT else BACK
				local at = V(math.sin(a) * WIDE, 0, -math.cos(a) * deep)
				local way = V(math.sin(a) / WIDE, 0, -math.cos(a) / deep)
				town:Add(house, CFrame.lookAt(at, at + way))
			end
		end
		town:Touch()
		-- (the house, whether it is its front)
		local function which(h: number): (any, boolean)
			local n = math.floor(h / 2 + 0.01)
			return TOWN[n], h - 2 * n < 0.03
		end
		local dark = Lay.tone(card)
		Cut.split(town, function(_, _, _, _, _, _, _, q, h)
			local one, front = which(h)
			return if front then q - one[3] else 0.1 -- the gable, the sides
		end, w.Colour.mix(card, dark, 0.55))
		Cut.split(town, function(_, _, _, _, _, _, p, q, h)
			local one, front = which(h)
			local best = -1
			if front then
				for _, pane in one[5] do
					best =
						math.max(best, math.min(0.052 - math.abs(p - pane[1]), 0.055 - math.abs(q - pane[2])))
				end
			end
			return best
		end, light)
		Cut.split(town, function(_, _, _, _, _, _, p, q, h)
			local one, front = which(h)
			if not front then
				return -1
			end
			-- The eaves, and both edges of the wall.
			local wall = math.min(math.abs(p) - one[2] + 0.02, one[3] - q)
			return math.max(0.012 - math.abs(q - one[3]), wall)
		end, w.ink)
		w:Put(town, {
			name = "town",
			bind = belt,
			line = not w.far and INK,
			thin = false,
			tones = false,
			far = true,
		})
	end,
}
