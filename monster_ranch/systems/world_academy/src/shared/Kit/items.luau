-- What a flight through the academy meets: star, ring, glow ring of the dive, nest, weather. All face +z. The hazard is the frog (folk).
local Spell = require(script.Parent.Parent.Spell)

local TAU = 2 * math.pi

local function circle(radius: number, count: number): { any }
	local points = {}
	for i = 0, count - 1 do
		local a = i / count * TAU
		points[i + 1] = { math.cos(a) * radius, math.sin(a) * radius, 0 }
	end
	return points
end

return {
	-- 3.7 studs across: a star with a very small hat.
	["academy/star"] = function(make)
		local Shape = make.Shape
		local out = Shape.slab(
			Shape.Outline.star(5, 1.85, 1.1, 0.55),
			0.8,
			{ puff = 0.5, rings = 2, colour = 0xFFD25A }
		)
		out:Paint(function(_, y)
			return Shape.Colour.mix(0xFFA62E, 0xFFEC8A, math.clamp(0.5 + y * 0.4, 0, 1))
		end)
		out:Calm(0.85)
		local more = Shape.new()
		Spell.face(Shape, out, more, {
			size = 0.52,
			apart = 0.4,
			y = 0.1,
			mouth = "smile",
			wide = 0.42,
			low = 0.5,
			iris = 0x7A4FC0,
			points = 12,
			cheek = 0xFF8A6A,
		})
		return Spell.with(make, out, more)
	end,

	-- The ring one flies through: a ring of gold with the moon in all its shapes on it. 11 studs across.
	["academy/ring"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 4.1, -0.45, true },
			{ 5.2, -0.45, true },
			{ 5.2, 0.45, true },
			{ 4.1, 0.45, true },
			{ 4.1, -0.45, true },
		}, {
			sides = 36,
			colour = Spell.DEEP,
			open = true,
		})
			:Outward()
			:Turn(90, 0, 0)
		for _, r in { 4.05, 5.25 } do
			out:Add(
				Shape.tube(circle(r, 32), 0.3, { sides = 5, smooth = 1, closed = true, colour = Spell.GOLD })
			)
		end
		for i = 0, 7 do
			local a = i / 8 * TAU + math.pi / 2
			-- One piece right through the band: it shows on both sides.
			local moon = if i % 2 == 0
				then Spell.star(Shape, 0.62, 1.2, Spell.LIGHT)
				else Shape.slab(Shape.Outline.crescent(0.52, 0.62, 12), 1.2, { colour = Spell.LIGHT })
			out:Add(moon, math.cos(a) * 4.65, math.sin(a) * 4.65, 0)
		end
		return Spell.with(make, Spell.lit(out, { deep = 0.45 }))
	end,

	-- The glow ring of the dive: nine small flames on a hoop. 9 studs across.
	["academy/glow"] = function(make)
		local Shape = make.Shape
		local wire =
			Shape.tube(circle(4, 28), 0.2, { sides = 6, closed = true, smooth = 1, colour = Spell.GOLD })
		local light = Shape.new()
		for i = 0, 8 do
			local a = i / 9 * TAU
			local flame = Shape.lathe(
				{ { 0, -0.6 }, { 0.5, -0.3 }, { 0.54, 0.1 }, { 0.22, 0.8 }, { 0, 1.3 } },
				{ sides = 8, colour = if i % 3 == 0 then 0x9CF4C4 else 0xFFE48A }
			)
			light:Add(flame:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 4.1, math.sin(a) * 4.1, 0)
		end
		return {
			make.Craft.piece(wire:Calm(0.9), "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- A nest: a hat somebody has put down, with straw in it. 7 studs across, its hollow at 1.2.
	["academy/nest"] = function(make)
		local Shape = make.Shape
		local hat = Shape.lathe({
			{ 0, -3.4 },
			{ 0.8, -2.2 },
			{ 1.9, -0.4 },
			{ 2.7, 1.8, true },
			{ 4.6, 2.3 },
			{ 4.7, 2.6 },
			{ 2.9, 2.4, true },
			{ 2.2, 1.2 },
			{ 0, 1 },
		}, {
			sides = 24,
			smooth = 2,
			colour = Spell.DEEP,
			shift = function(share: number)
				return -1.6 * math.max(0, 1 - share * 3) ^ 2, 0
			end,
		})
		hat:Paint(function(x, y, z)
			local far = math.sqrt(x * x + z * z)
			return if y > 1 and far < 2.8
				then 0xF2C96A
				elseif y > 1 and y < 1.8 then Spell.GOLD
				else Spell.DEEP
		end)
		for i = 0, 11 do
			local a = i / 12 * TAU
			hat:Add(Shape.tube({
				{ math.cos(a) * 1.6, 1.3, math.sin(a) * 1.6 },
				{ math.cos(a + 0.5) * 3.1, 2.7, math.sin(a + 0.5) * 3.1 },
			}, 0.15, { sides = 4, colour = 0xFFE08A }))
		end
		return Spell.with(make, Spell.lit(hat, { deep = 0.5 }))
	end,

	-- Weather: dust of stars.
	["academy/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 7 do
			local a = i / 8 * TAU
			out:Add(
				Spell.star(
					Shape,
					0.55 + i % 3 * 0.25,
					0.3,
					({ 0xFFE27A, 0xFFFFFF, 0x9CF4C4, 0xD8B4FF })[i % 4 + 1]
				)
					:Turn(i * 30, i * 50, i * 25),
				math.cos(a) * (3 + i % 3 * 0.5),
				math.sin(a) * (3 + i % 3 * 0.5),
				math.sin(a * 2) * 1.4
			)
		end
		return Spell.with(make, out)
	end,
}
