-- What a flight past the castles meets: star, ring, glow ring of the dive, the iron ball in the way, nest, weather. All face +z.
local Stone = require(script.Parent.Parent.Stone)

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
	-- 3.4 studs across: a star of gold that wears a crown.
	["castle/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.75, 1, 0.55),
			0.55,
			{ puff = 0.6, rings = 3, colour = Stone.GOLD }
		)
		star:Paint(function(_, y, _, _, _, nz)
			return Shape.Colour.mix(0xFF9A2E, 0xFFEC82, math.clamp(0.5 + y * 0.35 + math.abs(nz) * 0.2, 0, 1))
		end)
		star:Calm(0.85)
		local more = Shape.new()
		Stone.face(Shape, star, more, {
			size = 0.52,
			apart = 0.42,
			y = 0.18,
			mouth = "smile",
			wide = 0.4,
			low = 0.5,
			iris = 0x7A2A6A,
			points = 12,
			cheek = 0xFF7A6A,
		})
		local crown = Shape.slab({
			{ -0.62, 0 },
			{ 0.62, 0 },
			{ 0.78, 0.72 },
			{ 0.34, 0.4 },
			{ 0, 0.86 },
			{ -0.34, 0.4 },
			{ -0.78, 0.72 },
		}, 0.5, { colour = Stone.RED })
		crown:Add(Shape.ball(0.26, 2):Paint(Stone.CREAM), 0, 0.88, 0)
		more:Add(crown, 0, 1.22, 0)
		return Stone.with(make, star, more)
	end,

	-- The ring one flies through: a crown of gold seen from above, a jewel under every tip. 8 studs across.
	["castle/ring"] = function(make)
		local Shape = make.Shape
		local ring =
			Shape.tube(circle(3.8, 24), 0.5, { sides = 7, closed = true, smooth = 1, colour = Stone.GOLD })
		local more = Shape.new()
		for i = 0, 9 do
			local a = i / 10 * TAU
			local spike = Shape.slab(
				{ { -0.8, 0 }, { 0.8, 0 }, { 0, 1.9 } },
				0.55,
				{ colour = if i % 2 == 0 then Stone.GOLD else 0xFFDC78 }
			)
			ring:Add(spike:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 4, math.sin(a) * 4, 0)
			ring:Add(Shape.ball(0.62, 2):Paint(Stone.CREAM), math.cos(a) * 6, math.sin(a) * 6, 0)
			more:Add(
				Shape.ball(1.05, 2):Paint(if i % 2 == 0 then 0xFF4A6E else 0x2FB8F0),
				math.cos(a) * 3.85,
				math.sin(a) * 3.85,
				0.42
			)
		end
		return Stone.with(make, Stone.lit(ring, { deep = 0.45 }), Stone.lit(more, { deep = 0.3 }))
	end,

	-- The glow ring of the dive: a ring of fire, its tongues all blow one way. 9 studs across.
	["castle/glow"] = function(make)
		local Shape = make.Shape
		local light =
			Shape.tube(circle(3.7, 28), 0.36, { sides = 8, closed = true, smooth = 1, colour = 0xFFE27A })
		local tongues = Shape.new()
		for i = 0, 11 do
			local a = i / 12 * TAU
			local tongue = Shape.slab(
				Shape.Outline.smooth({
					{ -0.8, 0 },
					{ 0.8, 0 },
					{ 1, 1 },
					{ 1.3, if i % 2 == 0 then 2.6 else 1.9 },
					{ -0.4, 1.2 },
				}, 2),
				0.5,
				{ colour = 0xFF7A2E }
			)
			tongue:Paint(function(_, y)
				return Shape.Colour.mix(0xFFB83A, 0xF5483A, math.clamp(y / 2.2, 0, 1))
			end)
			tongues:Add(tongue:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 3.9, math.sin(a) * 3.9, 0)
		end
		return {
			make.Craft.piece(tongues:Calm(0.9), "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: an iron ball with spikes that got out of bed on the wrong side. Radius 3.
	["castle/ball"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(4.7, 5):Paint(0x4A3FA0)
		local spikes = Shape.new()
		for i = 0, 13 do
			-- Evenly over the ball, none before the face.
			local y = 1 - (i + 0.5) / 14 * 2
			local r, a = math.sqrt(1 - y * y), i * 2.399963
			local x, z = math.cos(a) * r, math.sin(a) * r
			if z < 0.62 then
				local spike = Shape.lathe(
					{ { 0.75, 0 }, { 0.1, 1.5 }, { 0, 1.55 } },
					{ sides = 7, colour = 0xCFC8FF }
				)
				local away = Vector3.new(x, y, z)
				local side = away:Cross(Vector3.new(0.3, 0.1, 1)).Unit
				spikes:Add(spike, CFrame.fromMatrix(away * 2.2, side, away, side:Cross(away)))
			end
		end
		Stone.lit(ball, { deep = 0.45 })
		Stone.lit(spikes, { deep = 0.45 })
		local more = Shape.new()
		Stone.face(Shape, ball, more, {
			size = 1.35,
			apart = 0.92,
			y = 0.3,
			iris = 0xFFB02E,
			mouth = false,
			cheeks = false,
			lift = 0.08,
		})
		for side = -1, 1, 2 do
			Stone.on(
				ball,
				Stone.line(Shape, { { -0.85, -side * 0.36 }, { 0.85, side * 0.36 } }, 0.44, 0xFFC23A),
				side * 0.95,
				1.3,
				more,
				0.24
			)
		end
		Stone.on(
			ball,
			Stone.line(
				Shape,
				{ { -0.7, -0.25 }, { -0.25, 0.12 }, { 0.25, 0.12 }, { 0.7, -0.25 } },
				0.28,
				0xFFC23A
			),
			0,
			-1.05,
			more,
			0.1
		)
		return Stone.with(make, ball:Add(spikes), more)
	end,

	-- A nest: a cushion fit for a king in a bowl of gold. 7 studs across, its hollow at 1.2.
	["castle/nest"] = function(make)
		local Shape = make.Shape
		local bowl = Shape.lathe({
			{ 0, 0 },
			{ 1.8, 0, true },
			{ 1.5, 0.5 },
			{ 2.9, 1.2 },
			{ 3.5, 2.1, true },
			{ 3, 2.3, true },
			{ 0, 1.4 },
		}, { sides = 20, smooth = 1, colour = Stone.GOLD })
		local more = Shape.lathe({ { 0, 1.15 }, { 1.5, 1.3 }, { 2.4, 2.4 }, { 2.9, 2.5 }, { 3.1, 1.9 } }, {
			sides = 20,
			smooth = 1,
			open = true,
			colour = Stone.RED,
			wave = function(angle)
				return 1 + 0.04 * math.cos(angle * 8)
			end,
		})
		for i = 0, 7 do
			local a = i / 8 * TAU
			bowl:Add(
				Shape.ball(0.8, 2):Paint(if i % 2 == 0 then 0x2FB8F0 else Stone.CREAM),
				math.cos(a) * 3.25,
				1.75,
				math.sin(a) * 3.25
			)
		end
		return Stone.with(make, Stone.lit(bowl, { deep = 0.45 }), Stone.lit(more, { deep = 0.4 }))
	end,

	-- The weather beside the way, before eggs dresses it: small flames that go round. Radius 5.
	["castle/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 4 do
			local a = i / 5 * TAU
			local fire = Shape.puff(
				{ { 0, 0, 0, 0.9 }, { 0.2, 1, 0, 0.6 }, { 0, 1.8, 0, 0.3 } },
				{ detail = 3, blend = 0.05, colour = 0xFFFFFF }
			)
			fire:Paint(function(_, y)
				return Shape.Colour.mix(0xFFE27A, 0xFF5A2E, math.clamp((y + 0.4) / 2, 0, 1))
			end)
			out:Add(fire:Turn(0, 0, -20 + i * 11), math.cos(a) * 3.4, math.sin(a) * 3.4, math.sin(a * 2))
		end
		return Stone.with(make, out:Calm(0.9))
	end,
}
