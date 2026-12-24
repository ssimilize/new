-- What a flight through the hangar meets: star, ring, glow ring of the dive, a mine in a bad mood, nest, weather. All face +z.
local Metal = require(script.Parent.Parent.Metal)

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
	-- 3.6 studs across: a star of gold armour, every ray with a ridge.
	["mecha/star"] = function(make)
		local Shape = make.Shape
		local out = Shape.slab(
			Shape.Outline.star(5, 1.85, 0.98, 0.3),
			0.5,
			{ puff = 0.42, rings = 1, colour = 0xFFC93A, soft = 10 }
		)
		out:Paint(function(_, _, z, nx, ny)
			local light = nx * -0.5 + ny * 0.8
			return Shape.Colour.mix(
				Shape.Colour.mix(0xFFC22E, 0xF08A1E, math.clamp(-light, 0, 1)),
				0xFFF3A8,
				math.clamp(light * 1.2 + z * 0.1, 0, 1)
			)
		end)
		out:Calm(0.9)
		local more = Shape.new()
		local plate = Shape.lathe({
			{ 0, 0.6 },
			{ 0.94, 0.52, true },
			{ 1.06, 0.3 },
			{ 1.06, -0.3 },
			{ 0.94, -0.52, true },
			{ 0, -0.6 },
		}, { sides = 18, colour = 0xFFE27A }):Turn(90, 0, 0)
		plate:Calm(0.9)
		Metal.face(Shape, plate, more, {
			size = 0.6,
			apart = 0.42,
			y = 0.12,
			mouth = "smile",
			wide = 0.46,
			low = 0.5,
			iris = 0x12879A,
			points = 12,
			lift = 0.05,
		})
		return Metal.with(make, out:Add(plate), more)
	end,

	-- The ring one flies through: a ring of armour, white and petrol, stripes on four joints. 11 studs across.
	["mecha/ring"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 7 do
			local plate = Shape.slab(
				{ { -1.78, 3.9 }, { 1.78, 3.9 }, { 2.1, 4.7 }, { 1.6, 5.4 }, { -1.6, 5.4 }, { -2.1, 4.7 } },
				1.5,
				{
					round = 0.26,
					steps = 1,
					colour = if i % 2 == 0 then Metal.WHITE else Metal.TEAL,
					soft = 16,
				}
			)
			out:Add(Metal.lit(plate:Turn(0, 0, i * 45)))
			local joint = Metal.loft(
				Shape,
				{ { 3.8, Metal.section(1.05, 2, 0.24) }, { 5.7, Metal.section(1.05, 2, 0.24) } },
				Metal.GOLD
			)
			Metal.lit(joint, { deep = 0.4 })
			for turn = 0, 180, 180 do
				joint:Add(
					Metal.warn(Shape, 1.8, 0.6, 0.3):Turn(0, 0, 90):Move(0, 4.75, 1.03):Turn(0, turn, 0)
				)
			end
			out:Add(joint:Turn(0, 0, i * 45 + 22.5))
		end
		local light = Shape.new()
		light:Add(
			Shape.tube(circle(3.86, 26), 0.14, { sides = 5, closed = true, smooth = 1, colour = 0x9CFFEA })
		)
		return {
			make.Craft.piece(out, "Plaster", { tile = false }),
			make.Craft.piece(light:Calm(1), "Neon", { light = true }),
		}
	end,

	-- The glow ring of the dive: the light of a thruster. 9 studs across.
	["mecha/glow"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 5 do
			local claw = Metal.loft(
				Shape,
				{ { 4.3, Metal.section(1.2, 1.2, 0.3) }, { 5.1, Metal.section(0.8, 0.8, 0.2) } },
				Metal.GOLD
			)
			out:Add(Metal.lit(claw, { deep = 0.4 }):Turn(0, 0, i * 60))
		end
		local light =
			Shape.tube(circle(4, 30), 0.42, { sides = 7, closed = true, smooth = 1, colour = 0x7CF6FF })
		light:Paint(function(_, _, _, _, _, nz)
			return Shape.Colour.mix(0x38C8F0, 0xF0FFFF, math.abs(nz))
		end)
		return {
			make.Craft.piece(out, "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a mine, round, with horns, and it got up on the wrong side. Radius 3.
	["mecha/mine"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(4.6, 6):Paint(0x7A3FA8)
		Metal.band(ball, function(_, y)
			return y
		end, -0.95, -0.55, Metal.INK)
		Metal.lit(ball, { deep = 0.5 })
		local out = Shape.new()
		for _, p in
			{
				{ 0, 1, 0 },
				{ 0, -1, 0 },
				{ 1, 0, 0 },
				{ -1, 0, 0 },
				{ 0, 0, -1 },
				{ 0.7, 0.7, 0 },
				{ -0.7, 0.7, 0 },
				{ 0.7, -0.7, 0 },
				{ -0.7, -0.7, 0 },
			}
		do
			out:Add(
				Shape.tube(
					{ { p[1] * 2.1, p[2] * 2.1, p[3] * 2.1 }, { p[1] * 2.8, p[2] * 2.8, p[3] * 2.8 } },
					0.34,
					{ sides = 7, colour = Metal.DARK }
				):Calm(0.6)
			)
			out:Add(
				Metal.lit(Shape.ball(0.95, 1):Paint(Metal.CORAL), { deep = 0.4 }),
				p[1] * 2.95,
				p[2] * 2.95,
				p[3] * 2.95
			)
		end
		local more = Shape.new()
		Metal.face(Shape, ball, more, {
			size = 1.3,
			apart = 0.86,
			y = 0.35,
			iris = 0xFFC02E,
			mouth = false,
			cheeks = false,
			points = 16,
			lift = 0.06,
		})
		for side = -1, 1, 2 do
			Metal.on(
				ball,
				Metal.line(Shape, { { -0.8, -side * 0.34 }, { 0.8, side * 0.34 } }, 0.36, Metal.INK),
				side * 0.86,
				1.2,
				more,
				0.16
			)
		end
		Metal.on(
			ball,
			Metal.line(
				Shape,
				{ { -0.6, -0.22 }, { -0.2, 0.12 }, { 0.2, 0.12 }, { 0.6, -0.22 } },
				0.24,
				0xFFE8D0
			),
			0,
			-1.35,
			more,
			0.12
		)
		return Metal.with(make, ball:Add(out), more)
	end,

	-- A nest: a pilot's helmet upside down, with straw. 7 studs across, its hollow at 1.2.
	["mecha/nest"] = function(make)
		local Shape = make.Shape
		local cup = Shape.lathe({
			{ 0, -0.4 },
			{ 1.8, 0 },
			{ 3.1, 1.2 },
			{ 3.5, 2.5, true },
			{ 3.1, 2.6, true },
			{ 2.4, 1.4 },
			{ 0, 1 },
		}, { sides = 26, smooth = 1, colour = Metal.CORAL })
		Metal.band(cup, function(x)
			return x
		end, -0.5, 0.5, Metal.WHITE)
		Metal.lit(cup, { deep = 0.5 })
		for i = 0, 15 do
			local a = i / 16 * TAU
			local b = a + 0.7
			cup:Add(Shape.tube({
				{ math.cos(a) * 3, 2.5, math.sin(a) * 3 },
				{ math.cos(b) * 3.2, 2.9 + 0.4 * math.sin(i * 5), math.sin(b) * 3.2 },
			}, 0.17, { sides = 5, colour = if i % 3 == 0 then 0xE0A030 else Metal.STRAW }):Calm(0.7))
		end
		return Metal.with(make, cup)
	end,

	-- Weather: nuts and small feathers.
	["mecha/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 5 do
			local a = i / 6 * TAU
			local one
			if i % 2 == 0 then
				one = Shape.tube(circle(0.7, 6), 0.32, {
					sides = 4,
					closed = true,
					colour = if i == 0 then Metal.GOLD else Metal.GREY,
					soft = 20,
				})
			else
				one = Shape.slab(Shape.Outline.leaf(2.6, 0.9, 6), 0.14, { colour = 0xFFE88A })
			end
			out:Add(
				one:Turn(i * 40, i * 60, i * 80),
				math.cos(a) * 3.2,
				math.sin(a) * 3.2,
				math.sin(a * 2) * 1.4
			)
		end
		return Metal.with(make, Metal.lit(out, { deep = 0.4 }))
	end,
}
