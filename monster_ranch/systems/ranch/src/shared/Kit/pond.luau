-- The pond and who lives there.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local function dress(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.26 })
end

return {
	-- 19 across with its stones; the water, at 0.5, has a radius of 8.
	["toon/pond"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local pond = Shape.new()
			for i = 0, 14 do
				local a = i / 15 * 2 * math.pi
				local r = 8.5 + 0.35 * math.sin(i * 2.7)
				local size = 3.2 + 0.9 * math.sin(i * 1.9)
				pond:Add(
					Shape.lathe(
						{ { 0, 1.1 }, { size * 0.34, 0.95 }, { size * 0.5, 0.3 }, { size * 0.5, -0.2 } },
						{
							sides = 6,
							colour = if i % 4 == 0 then 0xFFB9A0 elseif i % 2 == 0 then 0xFFF3DC else 0xD9CFE8,
							wave = function(b)
								return 1 + 0.1 * math.sin(b * 2 + i)
							end,
						}
					),
					math.cos(a) * r,
					0,
					math.sin(a) * r
				)
			end
			-- A reed that leans, two brown heads.
			for i = 0, 2 do
				local x, z = -6.6 + i * 0.9, -6.9 - i * 0.5
				local tall = 5.5 + 1.6 * (i % 2)
				pond:Add(
					Shape.tube(
						{ { x, 0, z }, { x - 0.5, tall, z - 0.2 } },
						0.2,
						{ sides = 4, colour = 0x2F9E4F }
					)
				)
				pond:Add(
					Shape.tube(
						{ { x - 0.42, tall - 0.4, z - 0.2 }, { x - 0.6, tall + 1.5, z - 0.2 } },
						0.42,
						{ sides = 5, colour = 0x8A5232 }
					)
				)
			end
			local pieces = dress(make, pond, 7, 0.2)
			local water = Shape.slab(Shape.Outline.circle(8.4, 18), 0.5, { colour = 0x49C1FA })
			water:Split(function(x, y)
				return math.sqrt((x - 1) ^ 2 + (y + 1) ^ 2) - 5.6 - 0.5 * math.sin(math.atan2(y, x) * 5)
			end, 0x2FA5EA)
			for _, ring in { { -2.6, 2.4, 1.7 }, { 3.4, -2, 1.2 } } do
				water:Split(function(x, y)
					local far = math.sqrt((x - ring[1]) ^ 2 + ((y - ring[2]) * 1.3) ^ 2)
					return 0.13 - math.abs(far - ring[3]) - (if x > ring[1] + ring[3] * 0.4 then 1 else 0)
				end, 0xE9FBFF)
			end
			pieces[1].shape:Add(water:Turn(-90, 0, 0):Calm(0.7), 0, 0.25, 0)
			return pieces
		end,
	},

	-- A leaf that carries a frog, 5 across, with its flower: a round pad with a rim that curls up, and three rings of petals. In the lake
	-- it is three times as large and one swims past it.
	["toon/lily"] = function(make)
		local Shape = make.Shape
		local outline = {}
		for i = 0, 27 do
			local a = 0.24 + i / 27 * (2 * math.pi - 0.48)
			local r = 2.5 + 0.05 * math.sin(a * 9)
			outline[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
		outline[29] = { 0.35, 0 }
		local leaf = Shape.slab(outline, 0.24, { round = 0.09, steps = 1, colour = 0x35B558 }):Turn(-90, 0, 0)
		leaf:Fine(1.1)
		leaf:Split(function(x, _, z) -- veins from the notch, thinner outwards
			local far = math.sqrt(x * x + z * z)
			return 0.15 - 0.03 * far - math.abs(math.sin(math.atan2(z, x) * 4.5)) * far * 0.22
		end, 0x86E37A)
		leaf:Warp(function(x, y, z)
			local far = math.sqrt(x * x + z * z) / 2.5
			return x, y + 0.34 * math.max(0, far - 0.72) ^ 1.4 * 4, z
		end)
		local flower = Shape.new()
		for ring, row in { { 8, 1.4, 26, 0xFF8FC4 }, { 7, 1.2, 50, 0xFFB9DB }, { 5, 0.95, 72, 0xFFE6F2 } } do
			for i = 1, row[1] do
				local petal = Shape.puff({
					{ 0, 0, 0.2, 0.15 },
					{ 0, 0, 0.55, 0.25 },
					{ 0, 0.04, 0.95, 0.1 },
				}, { detail = 1, blend = 0.3 })
					:Scale(row[2] * 1.15, row[2] * 0.5, row[2] * 1.1)
					:Paint(row[4])
				flower:Add(petal:Turn(-row[3], 0, 0):Turn(0, (i + ring * 0.5) / row[1] * 360, 0))
			end
		end
		flower:Add(Shape.ball(0.62, 3):Paint(0xFFC93C), 0, 0.62, 0)
		leaf:Add(flower:Turn(-10, 0, 8), -1.1, 0.24, 0.75)
		return dress(make, leaf, 4, 0.1)
	end,

	-- A frog with a crown who waits for something. 3 across, sits at 0, looks +z.
	["toon/frog_king"] = function(make)
		local Shape = make.Shape
		local frog = Shape.ball(Vector3.new(3, 2.5, 2.7), 3):Paint(0x57D66B):Move(0, 1.2, 0)
		frog:Paint(0xD8F7A0, function(x, y, z)
			return z > 0.7 and y < 1.5 and math.abs(x) < 1
		end)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			frog:Add(Shape.ball(1.25, 2):Paint(0x57D66B), side * 0.78, 2.45, 0.35)
			face:Add(
				Ink.eye(Shape, 0.92, { points = 7, look = { -side * 0.3, 0.8 } }),
				side * 0.78,
				2.52,
				1.02
			)
			frog:Add(Shape.ball(Vector3.new(1.3, 1.5, 1.9), 1, 2.3):Paint(0x3FBF62), side * 1.35, 0.6, -0.1)
			frog:Add(Shape.ball(Vector3.new(0.9, 0.4, 1.1), 1):Paint(0x3FBF62), side * 0.95, 0.12, 1.3)
			face:Add(Ink.disc(Shape, 0.5, 0.32, 0xFF9FB2, 7):Minor(), side * 1.05, 1.5, 1.28)
		end
		face:Add(Ink.line(Shape, { { -0.85, 0.22 }, { 0, -0.16 }, { 0.85, 0.22 } }, 0.1), 0, 1.45, 1.42)
		local crown = Shape.slab({
			{ -0.62, 0 },
			{ 0.62, 0 },
			{ 0.8, 0.9 },
			{ 0.32, 0.45 },
			{ 0, 1.05 },
			{ -0.32, 0.45 },
			{ -0.8, 0.9 },
		}, 0.55, { colour = Ink.GOLD })
		frog:Add(crown:Turn(0, 0, 10), 0, 2.75, 0.1)
		local pieces = dress(make, frog, 2.6, 0.11)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- 2.6 long, swims towards +z. Tint it.
	["toon/fish"] = function(make)
		local Shape = make.Shape
		local fish = Shape.ball(Vector3.new(1.1, 1.5, 2.3), 2):Paint(0xFFFFFF)
		fish:Split(function(_, y, z)
			return math.sin(z * 4 + y) - 0.3
		end, 0xFFC9A8)
		fish:Add(
			Shape.slab({ { 0.2, 0 }, { -1.1, 0.9 }, { -0.8, 0 }, { -1.1, -0.9 } }, 0.3, { colour = 0xFFC9A8 })
				:Turn(0, -90, 0),
			0,
			0,
			-0.95
		)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 0.5, { points = 6 }):Turn(0, side * 74, 0), side * 0.5, 0.2, 0.62)
		end
		local pieces = dress(make, fish, 2, 0.1)
		pieces[1].shape:Add(face)
		return pieces
	end,
}
