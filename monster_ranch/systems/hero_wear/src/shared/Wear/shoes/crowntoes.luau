--!native
-- Crown Toes: heavy boots; each cap of silver is a crown that lies on its side, and one is printed under the sole.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

return {
	id = "crowntoes",
	slot = "shoes",
	name = "Crown Toes",
	set = "shadowking",
	tier = 3,
	channels = { "main", "metal", "second" },
	make = function(w)
		local Field, Loft, Cut = w.Field, w.Loft, w.Cut
		local c = w.colours
		local g = -1.8
		local cloth = w.Colour.mix(c.main, 0x9A94C0, 0.08)
		local boot = Field.both(
			0.03,
			Field.join(
				0.1,
				Field.rod({ 0.01, g + 0.6, 0.02 }, { 0.01, g + 0.28, 0.04 }, 0.235, 0.255),
				Field.egg(0.01, g + 0.26, 0.06, 0.275, 0.23, 0.3),
				Field.egg(0.02, g + 0.25, -0.28, 0.305, 0.245, 0.36)
			),
			Field.plane(0, -1, 0, -(g + 0.12))
		)
		local upper = w.Skin.over(
			boot,
			{ -0.38, g + 0.08, -0.7, 0.4, g + 0.75, 0.42 },
			0.115,
			{ colour = cloth, net = if w.far then nil else 1 }
		)
		-- The cap: its edge has the three points of a crown.
		local function cap(x: number, y: number, z: number): number
			local a = math.atan2(x - 0.02, y - g - 0.16) -- around the toe: 0 above
			local point = math.abs(((a * 0.955 + 0.5) % 1) - 0.5) * 2 -- 0 at a point, 1 between two
			return -z - 0.45 + 0.17 * (1 - point)
		end
		Lay.on(w, upper, cap, c.metal)
		local shine = Cut.strokes({
			{ { V(-0.09, g + 0.42, -0.49), V(-0.13, g + 0.36, -0.56) }, { 0.028, 0.02 } },
		})
		Cut.split(upper, shine, 0xFFFFFF)
		w:Put(upper, {
			name = "boot",
			on = "leg",
			bind = "limb",
			tones = {
				tint = Lay.tinted(w),
				drawn = Lay.own(w, "leg", function(x: number, y: number, z: number): number
					return math.max(-x - 0.17 - 0.25 * math.max(0, -z - 0.25), g + 0.19 - y)
				end),
			},
		})
		w:Cover(Field.pair(Field.put(boot, w.Figure.bind("righthip"))))
		local sole = Loft.make({
			{ g, 0.27, 0.59, 0.33, 0.01, 0, 2.5 },
			{ g + 0.03, 0.315, 0.66, 0.375, 0.01, 0, 2.5 },
			{ g + 0.13, 0.32, 0.67, 0.38, 0.01, 0, 2.5 },
			{ g + 0.165, 0.29, 0.63, 0.35, 0.01, 0, 2.5 },
		}, {
			sides = 28,
			top = false,
			colour = cloth,
			lift = function(degrees, row)
				return if row == 1 then 0.045 * math.max(0, math.cos(math.rad(degrees))) ^ 4 else 0
			end,
		})
		Lay.trim(w, sole, function(_, y)
			return g + 0.165 - y
		end, 0.04, c.metal, 0.02)
		local crown = Cut.poly({
			{ -0.13, -0.1 },
			{ 0.13, -0.1 },
			{ 0.17, 0.13 },
			{ 0.075, 0.03 },
			{ 0, 0.17 },
			{ -0.075, 0.03 },
			{ -0.17, 0.13 },
		})
		Cut.split(sole, function(x: number, y: number, z: number): number
			return if y > g + 0.045 then -1 else crown(x - 0.01, -z - 0.1)
		end, c.metal)
		Cut.split(sole, function(x: number, y: number, z: number): number
			return if y > g + 0.045 then -1 else 0.06 - math.sqrt((x - 0.01) ^ 2 + ((z - 0.16) * 0.8) ^ 2)
		end, c.second)
		w:Put(sole, { name = "sole", on = "leg", bind = "limb", tones = { tint = Lay.tinted(w) } })
	end,
}
