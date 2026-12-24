-- What a flight through the room meets: star, ring, glow ring of the dive, the jack one steps on, nest, weather. All face +z.
local Wood = require(script.Parent.Parent.Wood)

local TAU = 2 * math.pi
local RAINBOW = { Wood.RED, Wood.ORANGE, Wood.YELLOW, Wood.GREEN, Wood.TEAL, Wood.BLUE }

local function circle(radius: number, count: number): { any }
	local points = {}
	for i = 0, count - 1 do
		local a = i / count * TAU
		points[i + 1] = { math.cos(a) * radius, math.sin(a) * radius, 0 }
	end
	return points
end

return {
	-- 3.4 studs across: a star one winds up; the key is in its head.
	["toys/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.75, 1, 0.55),
			0.55,
			{ puff = 0.6, rings = 3, colour = Wood.YELLOW }
		)
		star:Paint(function(_, y, _, _, _, nz)
			return Shape.Colour.mix(0xFF9A2E, 0xFFEC82, math.clamp(0.5 + y * 0.35 + math.abs(nz) * 0.2, 0, 1))
		end)
		star:Calm(0.85)
		local more = Shape.new()
		Wood.face(Shape, star, more, {
			size = 0.52,
			apart = 0.42,
			y = 0.18,
			mouth = "smile",
			wide = 0.4,
			low = 0.5,
			iris = 0x1F8C86,
			points = 12,
			cheek = 0xFF8A6A,
		})
		more:Add(Wood.key(Shape, 0.95, Wood.RED):Turn(-90, 0, 0):Move(0, 1.55, 0))
		return Wood.with(make, star, more)
	end,

	-- The ring one flies through: the largest one of the stacking tower, all its colours at once, small bells on it. 8 studs across.
	["toys/ring"] = function(make)
		local Shape = make.Shape
		local ring =
			Shape.tube(circle(4.4, 36), 0.95, { sides = 10, closed = true, smooth = 1, colour = Wood.RED })
		for i = 1, 5 do
			ring:Split(function(x, y)
				local a = math.atan2(y, x) / TAU * 12 % 6
				return 0.5 - math.abs(a - i - 0.5)
			end, function()
				return RAINBOW[i + 1]
			end)
		end
		Wood.lit(ring, { deep = 0.42, calm = 0.75 })
		local more = Shape.new()
		for i = 0, 5 do
			local a = (i + 0.5) / 6 * TAU
			more:Add(
				Shape.ball(1.15, 2):Paint(if i % 2 == 0 then Wood.YELLOW else Wood.CREAM),
				math.cos(a) * 5.6,
				math.sin(a) * 5.6,
				0
			)
		end
		return Wood.with(make, ring, Wood.lit(more, { deep = 0.3 }))
	end,

	-- The glow ring of the dive: a string of small lamps that somebody has tied to a ring. 9 studs across.
	["toys/glow"] = function(make)
		local Shape = make.Shape
		local wire =
			Shape.tube(circle(4, 30), 0.22, { sides = 6, closed = true, smooth = 1, colour = 0x1F7A72 })
		local light = Shape.new()
		for i = 0, 9 do
			local a = i / 10 * TAU
			local lamp = Shape.lathe({ { 0, 0 }, { 0.42, 0.2 }, { 0.62, 0.9 }, { 0.4, 1.6 }, { 0, 1.8 } }, {
				sides = 9,
				smooth = 1,
				colour = ({ 0xFFD75A, 0xFF8A5A, 0x7FE6B8, 0xFFB0C0, 0x8AD0FF })[i % 5 + 1],
			})
			light:Add(lamp:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 4.1, math.sin(a) * 4.1, 0)
		end
		return {
			make.Craft.piece(wire:Calm(0.9), "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a jack, the thing on the carpet that everybody steps on at night. It is sorry for nothing. Radius 3.
	["toys/jack"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, way in
			{
				{ 0, 0, 0 },
				{ 180, 0, 0 },
				{ 0, 0, 90 },
				{ 0, 0, -90 },
				{ -90, 0, 0 },
			}
		do
			local arm = Shape.lathe(
				{ { 0.8, 0.6 }, { 0.5, 1.8 }, { 0.42, 2.4 }, { 0, 2.6 } },
				{ sides = 9, colour = Wood.TIN, open = true }
			):Outward()
			arm:Add(Shape.ball(1.35, 3):Paint(Wood.RED), 0, 2.7, 0)
			out:Add(arm:Turn(way[1], way[2], way[3]))
		end
		local ball = Shape.ball(3.6, 5):Paint(0x8FB0C4)
		Wood.lit(out, { deep = 0.5 })
		Wood.lit(ball, { deep = 0.45 })
		local more = Shape.new()
		Wood.face(Shape, ball, more, {
			size = 1.05,
			apart = 0.72,
			y = 0.25,
			iris = 0xFFB02E,
			mouth = false,
			cheeks = false,
			lift = 0.08,
		})
		for side = -1, 1, 2 do
			Wood.on(
				ball,
				Wood.line(Shape, { { -0.7, -side * 0.3 }, { 0.7, side * 0.3 } }, 0.38, Wood.INK),
				side * 0.72,
				1.05,
				more,
				0.2
			)
		end
		Wood.on(
			ball,
			Wood.line(Shape, { { -0.5, -0.2 }, { -0.2, 0.08 }, { 0.2, 0.08 }, { 0.5, -0.2 } }, 0.22, Wood.INK),
			0,
			-0.8,
			more,
			0.1
		)
		return Wood.with(make, out:Add(ball), more)
	end,

	-- A nest: a wooden bowl with a patchwork blanket in it. 7 studs across, its hollow at 1.2.
	["toys/nest"] = function(make)
		local Shape = make.Shape
		local bowl = Shape.lathe({
			{ 0, 0 },
			{ 2.2, 0, true },
			{ 3.3, 1.6 },
			{ 3.5, 2.4, true },
			{ 3.1, 2.4, true },
			{ 2.6, 1.2 },
			{ 0, 1 },
		}, {
			sides = 20,
			colour = Wood.WOOD,
		})
		local cloth = Shape.lathe(
			{ { 0, 1.1 }, { 2.5, 1.4 }, { 3.2, 2.5 }, { 3.9, 2.6 }, { 4.1, 1.9 }, { 3.6, 1.7 }, { 3.4, 2.1 } },
			{
				sides = 24,
				colour = Wood.TEAL,
				wave = function(angle, share)
					return 1 + 0.05 * math.cos(angle * 7) * share
				end,
			}
		)
		cloth:Paint(function(x, y, z)
			local a = math.floor((math.atan2(z, x) / TAU + 0.5) * 12)
			return RAINBOW[(a * 5 + math.floor(y * 1.3)) % 6 + 1]
		end)
		return Wood.with(make, Wood.lit(bowl:Add(cloth), { deep = 0.45 }))
	end,

	-- Weather: marbles that have got loose.
	["toys/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 5 do
			local a = i / 6 * TAU
			local size = 1.3 + (i * 7 % 4) * 0.25
			local marble = Shape.ball(size, 3):Paint(RAINBOW[i + 1])
			marble:Paint(function(x, y, _, _, _, _, old)
				return Shape.Colour.mix(old, 0xFFFFFF, if math.abs(x + y * 0.6) < size * 0.14 then 0.7 else 0)
			end)
			out:Add(marble, math.cos(a) * 3.4, math.sin(a) * 3.4, math.sin(a * 2))
		end
		return Wood.with(make, Wood.lit(out, { deep = 0.35 }))
	end,
}
