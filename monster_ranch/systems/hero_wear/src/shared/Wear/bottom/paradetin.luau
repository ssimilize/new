--!native
-- Parade Trousers: white, straight and stiff, pressed from tin: a flap with two golden buttons at the outer side of each leg.
-- All places are read off the sheet (tools/cells.py windup grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Mech = require(script.Parent.Parent.Parent.Build.Mech)
local Stud = require(script.Parent.Parent.Parent.Build.Stud)
local V = Vector3.new

local INK = 0.034

return {
	id = "paradetin",
	slot = "bottom",
	name = "Parade Trousers",
	set = "windup",
	tier = 2,
	seat = "own", -- pockets higher than those the kit draws: under the hem of the jacket they do not peep out
	channels = { "second", "metal", "glow" },
	make = function(w)
		local Field, Cut, mix = w.Field, w.Cut, w.Colour.mix
		local c = w.colours
		local cloth, gold = c.second, mix(c.metal, c.glow, 0.5)
		local X = 0.317
		local hips = Field.column({
			{ 1.36, 0.2, 0.2, 0.2 },
			{ 1.5, 0.42, 0.335, 0.345 },
			{ 1.66, 0.455, 0.36, 0.37 },
			{ 1.85, 0.455, 0.36, 0.375 },
			{ 2.0, 0.45, 0.35, 0.365 },
			{ 2.1, 0.42, 0.33, 0.35 },
		}, 0.1)
		local leg = Field.column({
			{ 0.63, 0.283, 0.318, 0.325, X },
			{ 0.7, 0.3, 0.335, 0.342, X },
			{ 0.8, 0.306, 0.34, 0.348, X },
			{ 1.1, 0.306, 0.352, 0.36, X },
			{ 1.36, 0.265, 0.355, 0.36, 0.276 },
			{ 1.5, 0.23, 0.345, 0.345, 0.241 },
			{ 1.7, 0.215, 0.33, 0.335, 0.226 },
		}, 0.03)
		local half = Field.both(0.03, Field.join(0.05, hips, leg), Field.plane(-1, 0, 0, -0.013))
		local shape = w.Skin.over(half, { -0.02, 0.58, -0.55, 0.85, 2.22, 0.6 }, 0.12, { colour = cloth })
		-- The flap: u runs around the leg from its outer side to the front.
		local flap = Mech.box(0, 1.035, 0.195, 0.29, 0.1)
		local function round(x: number, z: number): number
			return math.atan2(-z, x - X) * 0.33
		end
		local function side(x: number, y: number, z: number): number
			return if x < X or y > 1.45 then -0.3 else flap(round(x, z), y)
		end
		if not w.far then
			Cut.line(shape, side, 0.022, w.ink)
			Cut.split(shape, function(x, y, z)
				return if x < X or y > 1.4
					then -0.3
					else 0.07 - math.sqrt((z + 0.015) ^ 2 + (math.abs(y - 1.0325) - 0.1675) ^ 2)
			end, w.ink)
		end
		-- Back pockets, a seam above them.
		local function pocket(x: number, y: number, z: number): number
			if z < 0.1 then
				return -1
			end
			local off = math.abs(x - 0.26)
			return math.min(0.14 - off, 1.76 - y, y - 1.5 - 0.3 * off)
		end
		Cut.split(shape, pocket, Lay.tone(cloth))
		Cut.line(shape, pocket, if w.far then 0.04 else 0.026, w.ink)
		Cut.split(shape, function(_, y, z)
			return if z < 0 then -0.3 else 0.013 - math.abs(y - 1.84)
		end, w.ink)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			-- Thinner in the hollow of the knee: a bent leg would show it as a black splinter.
			line = if w.far
				then INK
				else function(_: number, y: number, z: number): number
					local knee = math.clamp((0.17 - math.abs(y - 1.04)) / 0.05, 0, 1)
						* math.clamp((z - 0.12) / 0.1, 0, 1)
					return INK * (1 - 0.65 * knee)
				end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- What the jacket throws, the inner side, the lower edge; the flap on its lower left.
					local low = 0.715 - y
					local on = side(x, y, z)
					local lap = if on > 0 then -side(x - 0.02, y - 0.02, z) else -1
					return math.max(y - 1.42 - 0.05 * math.cos(math.atan2(x, -z)), 0.085 - x, low, lap)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.14))
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.03)))
		if not w.far then
			local list = {}
			for _, y in { 1.2, 0.865 } do
				table.insert(list, { at = V(X + 0.301, y, -0.015), out = V(1, 0, -0.03), r = 0.045 })
			end
			w:Put(Stud.make(w, list, { colour = gold, sides = 8 }), {
				name = "button",
				pair = true,
				bind = "half",
				line = 0.024,
				tones = { tint = Lay.tone },
				far = false,
				thin = false,
			})
		end
	end,
}
