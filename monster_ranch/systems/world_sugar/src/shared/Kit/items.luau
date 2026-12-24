-- What a flight through the kingdom meets: star, ring, glow ring of the dive, the only vegetable, nest, weather. All face +z.
local Sweet = require(script.Parent.Parent.Sweet)

local TAU = 2 * math.pi
local SPRINKLES = { Sweet.GOLD, Sweet.MINT, 0xFFFFFF, Sweet.BLUE, Sweet.CHERRY }

local function circle(radius: number, count: number): { any }
	local points = {}
	for i = 0, count - 1 do
		local a = i / count * TAU
		points[i + 1] = { math.cos(a) * radius, math.sin(a) * radius, 0 }
	end
	return points
end

return {
	-- 3.6 studs across: a biscuit star with yellow icing.
	["sugar/star"] = function(make)
		local Shape = make.Shape
		local out = Shape.slab(
			Shape.Outline.star(5, 1.85, 1.08, 0.5),
			0.5,
			{ puff = 0.3, rings = 1, colour = 0xC97A34 }
		)
		local icing = Shape.slab(
			Shape.Outline.star(5, 1.6, 0.92, 0.5),
			0.78,
			{ puff = 0.5, rings = 2, colour = 0xFFD75A }
		)
		icing:Paint(function(_, y)
			return Shape.Colour.mix(0xFFA62E, 0xFFEC8A, math.clamp(0.5 + y * 0.4, 0, 1))
		end)
		icing:Calm(0.85)
		local more = Shape.new()
		Sweet.face(Shape, icing, more, {
			size = 0.52,
			apart = 0.4,
			y = 0.16,
			mouth = "smile",
			wide = 0.42,
			low = 0.5,
			iris = 0xC23A6A,
			points = 12,
			cheek = 0xFF8A6A,
		})
		return Sweet.with(make, Sweet.lit(out, { deep = 0.4 }):Add(icing), more)
	end,

	-- The ring one flies through: a doughnut with rose icing. 11 studs across.
	["sugar/ring"] = function(make)
		local Shape = make.Shape
		local ring =
			Shape.tube(circle(4.6, 26), 1.35, { sides = 10, closed = true, smooth = 1, colour = 0xE9A65C })
		for side = -1, 1, 2 do
			ring:Split(function(x, y, z)
				local a = math.atan2(y, x)
				local far = math.sqrt(x * x + y * y)
				return side * z - 0.3 - (if far > 4.6 then 0.22 * math.sin(a * 8 + side) else 0)
			end, function()
				return Sweet.ROSE
			end)
		end
		Sweet.lit(ring, { deep = 0.38, calm = 0.75 })
		local more = Shape.new()
		for i = 0, 11 do
			local a, r = i * 2.4 + 0.3, 4.6 + 0.6 * math.sin(i * 1.7)
			for side = -1, 1, 2 do
				local z = math.sqrt(math.max(0, 1.35 ^ 2 - (r - 4.6) ^ 2)) + 0.02
				more:Add(
					Sweet.sprinkle(Shape, 0.72, 0.24, SPRINKLES[i % 5 + 1]):Turn(0, 0, i * 77),
					math.cos(a) * r,
					math.sin(a) * r,
					side * z
				)
			end
		end
		return Sweet.with(make, ring, more)
	end,

	-- The glow ring of the dive: a necklace of sugar pearls. 9 studs across.
	["sugar/glow"] = function(make)
		local Shape = make.Shape
		local wire =
			Shape.tube(circle(4, 30), 0.2, { sides = 6, closed = true, smooth = 1, colour = 0xFFF3E4 })
		local light = Shape.new()
		for i = 0, 11 do
			local a = i / 12 * TAU
			local pearl = Shape.lathe(
				{ { 0, -0.5 }, { 0.6, -0.44 }, { 0.82, 0 }, { 0.6, 0.44 }, { 0, 0.5 } },
				{
					sides = 10,
					smooth = 1,
					colour = ({ 0xFF9AB8, 0xFFE08A, 0x9FF0CF, 0xA6D8FF })[i % 4 + 1],
				}
			)
			light:Add(pearl:Turn(0, 0, math.deg(a)), math.cos(a) * 4, math.sin(a) * 4, 0)
		end
		return {
			make.Craft.piece(wire:Calm(0.9), "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: the only healthy thing in the kingdom, a floret of broccoli, and it is offended. Radius 3.
	["sugar/broccoli"] = function(make)
		local Shape = make.Shape
		local stalk = Shape.lathe(
			{ { 0, -3 }, { 1.3, -2.9, true }, { 1.1, -1.4 }, { 1.7, 0.4 }, { 0, 0.8 } },
			{ sides = 14, smooth = 1, colour = 0xA6DB6A }
		)
		for side = -1, 1, 2 do
			stalk:Add(
				Shape.tube(
					{ { 0, -1.2, 0 }, { side * 1.5, -0.6, 0 }, { side * 2, 0.6, 0 } },
					0.5,
					{ sides = 8, smooth = 2, colour = 0xA6DB6A }
				)
			)
		end
		Sweet.lit(stalk, { deep = 0.45 })
		local crown = Shape.puff({
			{ 0, 1.2, 0, 1.9 },
			{ -1.9, 0.9, 0.2, 1.25 },
			{ 1.9, 0.9, 0.2, 1.25 },
			{ -1, 2.4, 0, 1.2 },
			{ 1, 2.4, 0, 1.2 },
			{ 0, 1, -1.4, 1.3 },
			{ 0, 2.8, 0.2, 0.9 },
		}, { detail = 6, blend = 0.1, colour = 0x3F9A45 })
		crown:Lumps(0.09, 0.4, 3)
		Sweet.lit(crown, { deep = 0.55, calm = 0.55 })
		local more = Shape.new()
		Sweet.face(Shape, crown, more, {
			size = 1.15,
			apart = 0.8,
			y = 1.1,
			iris = 0xFFC23A,
			mouth = false,
			cheeks = false,
			lift = 0.1,
			points = 16,
		})
		for side = -1, 1, 2 do
			Sweet.on(
				crown,
				Sweet.line(Shape, { { -0.75, -side * 0.34 }, { 0.75, side * 0.34 } }, 0.4, 0x1C4A2C),
				side * 0.82,
				1.95,
				more,
				0.2
			)
		end
		Sweet.on(
			crown,
			Sweet.line(
				Shape,
				{ { -0.5, -0.2 }, { -0.2, 0.08 }, { 0.2, 0.08 }, { 0.5, -0.2 } },
				0.22,
				Sweet.INK
			),
			0,
			0.05,
			more,
			0.14
		)
		return Sweet.with(make, stalk:Add(crown), more)
	end,

	-- A nest: a paper cup with whipped cream in it. 7 studs across, its hollow at 1.2.
	["sugar/nest"] = function(make)
		local Shape = make.Shape
		local cup = Shape.lathe({ { 0, 0 }, { 2.4, 0, true }, { 3.5, 2.2 }, { 3.2, 2.4, true }, { 0, 1 } }, {
			sides = 28,
			colour = Sweet.MINT,
			wave = function(angle, share)
				return 1 + 0.045 * math.cos(angle * 14) * math.clamp(share * 4, 0, 1)
			end,
		})
		local cream = {}
		for i = 0, 17 do
			local a = i / 18 * TAU
			cream[i + 1] = { math.cos(a) * 3.1, 2.4 + 0.22 * math.sin(a * 9), math.sin(a) * 3.1 }
		end
		cup:Add(Shape.tube(cream, 0.72, { sides = 8, closed = true, smooth = 1, colour = Sweet.CREAM }))
		cup:Add(
			Shape.lathe(
				{ { 0, 1.2 }, { 2.4, 1.5 }, { 3, 2.4 } },
				{ sides = 18, colour = 0xFFE9DC, open = true }
			)
		)
		return Sweet.with(make, Sweet.lit(cup, { deep = 0.45 }))
	end,

	-- Weather: hundreds and thousands.
	["sugar/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 8 do
			local a = i / 9 * TAU
			out:Add(
				Sweet.sprinkle(Shape, 2.4, 0.8, SPRINKLES[i % 5 + 1]):Turn(i * 30, i * 50, i * 70),
				math.cos(a) * (3 + i % 3 * 0.5),
				math.sin(a) * (3 + i % 3 * 0.5),
				math.sin(a * 2) * 1.4
			)
		end
		return Sweet.with(make, out)
	end,
}
