-- What belongs to Big Mama: her quilt, her glasses, the birds that live on her, and hats a yawn can blow away.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local PATCHES = { 0xFF7F96, 0xFFE08A, 0x7CC8FF, 0xFFFDF5, 0x8FE07A, 0xC9A0FF, 0xFFB45C }

local function dress(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.26 })
end

-- How far the grass of her hill has fallen at this distance from its middle (World/Mama.luau has the same numbers).
local FALL = { { 0, 0 }, { 9, 0.2 }, { 13.4, 1.4 }, { 16.4, 4 }, { 18, 6 } }
local function fallen(far: number): number
	for index = 2, #FALL do
		local a, b = FALL[index - 1], FALL[index]
		if far <= b[1] then
			return a[2] + (b[2] - a[2]) * (far - a[1]) / (b[1] - a[1])
		end
	end
	return FALL[#FALL][2]
end

-- Squares sewn together: a cloth of `n` by `m` patches over the height y = high(u, v), u and v from -1 to 1.
local function cloth(Shape: any, wide: number, long: number, n: number, m: number, high: any): any
	local out = Shape.new()
	local fine = 2
	local function row(count: number): { number }
		local list = {}
		for i = 0, count * fine do
			list[i + 1] = i / (count * fine) * 2 - 1
		end
		return list
	end
	local us, vs = row(n), row(m)
	local at = {}
	for i, u in us do
		at[i] = {}
		for k, v in vs do
			local x, y, z = high(u, v)
			at[i][k] = out:Vertex(x * wide / 2, y, z * long / 2)
		end
	end
	for i = 1, #us - 1 do
		for k = 1, #vs - 1 do
			local a, b = (i - 1) // fine, (k - 1) // fine
			local colour = Shape.Colour.of(PATCHES[(a * 3 + b * 5 + a * b) % #PATCHES + 1])
			out:Triangle(at[i][k], at[i][k + 1], at[i + 1][k + 1], colour, -1, 0)
			out:Triangle(at[i][k], at[i + 1][k + 1], at[i + 1][k], colour, -1, 0)
		end
	end
	return out
end

return {
	-- Lies over her while she sleeps: 27 across, 36 long, head end at -z; its hem lies on the slope all around.
	["toon/quilt"] = function(make)
		local Shape = make.Shape
		local quilt = cloth(Shape, 27, 34, 6, 7, function(u, v)
			-- Over her like a barrel cut in half, lower at her neck, its hem in waves on the ground.
			local a = u * math.pi / 2
			local along = math.max(0, 1 - math.abs(v) ^ (if v < 0 then 6 else 3.4)) ^ 0.5
			local top = 9.8 + 2.4 * math.exp(-((v - 0.4) / 0.34) ^ 2)
			local y = top * math.max(0, math.cos(a)) ^ 0.75 * along
			local wide = math.sin(a) * (0.86 + 0.14 * along)
			local hem = if y < 0.4 then 1 else 0
			local round = math.atan2(v, u)
			local out = 1 + hem * 0.06 * math.sin(round * 13)
			-- The hem follows the hill down.
			local down = fallen(math.sqrt((wide * out * 13.5) ^ 2 + (v * out * 17) ^ 2)) * (1 - y / top)
			return wide * out, y + 0.12 + hem * 0.5 * math.abs(math.sin(round * 6.5)) - down, v * out
		end)
		quilt:Add(Shape.ball(Vector3.new(20, 14, 27), 1):Paint(PATCHES[1]):Move(0, 1, 0)) -- all of it that a weak phone sees first
		-- One heart, sewn on.
		local heart = Shape.slab(Shape.Outline.heart(5, 8), 0.5, { colour = 0xFF5A5F })
		quilt:Add(heart:Turn(-78, 0, 0):Minor(), 0, 11.6, 5.4)
		return dress(make, quilt, 16, 0.3)
	end,

	-- The same quilt after she got up, in a heap: 22 across, 3 high.
	["toon/quilt_heap"] = function(make)
		local Shape = make.Shape
		local heap = cloth(Shape, 24, 20, 6, 5, function(u, v)
			local far = math.max(math.abs(u), math.abs(v))
			local y = (1 - far ^ 3)
				* (1.6 + 1.1 * math.sin(u * 5 + 1) * math.cos(v * 4) + 0.6 * math.sin(v * 7))
			local a = math.atan2(v, u)
			local out = 0.86 + 0.12 * math.sin(a * 5 + 1)
			return u * out, math.max(0.1, y), v * out
		end)
		heap:Add(Shape.ball(Vector3.new(16, 1.6, 13), 1):Paint(PATCHES[3]))
		return dress(make, heap, 12, 0.26)
	end,

	-- Her reading glasses: 8.6 across, look towards -z from the origin between her eyes.
	["toon/glasses"] = function(make)
		local Shape = make.Shape
		local glasses = Shape.new()
		for _, side in { -1, 1 } do
			local ring = {}
			for i = 0, 12 do
				local a = i / 12 * 2 * math.pi
				ring[i + 1] = { side * 2.4 + math.cos(a) * 1.9, math.sin(a) * 1.6, 0 }
			end
			glasses:Add(Shape.tube(ring, 0.24, { sides = 5, smooth = 1, colour = 0xFF5A7A }))
			glasses:Add(
				Shape.tube(
					{ { side * 4.3, 0.3, 0 }, { side * 5, 0.7, 3 }, { side * 5, 0.2, 6 } },
					0.2,
					{ sides = 4, smooth = 2, colour = 0xFF5A7A }
				)
			)
		end
		glasses:Add(Shape.tube({ { -0.5, 0.3, 0 }, { 0, 0.7, -0.2 }, { 0.5, 0.3, 0 } }, 0.22, {
			sides = 4,
			colour = 0xFF5A7A,
		}))
		return dress(make, glasses, 5, 0.1)
	end,

	-- A round bird, 2 tall, sits at 0 and looks +z. White, takes a colour.
	["toon/bird"] = function(make)
		local Shape = make.Shape
		local bird = Shape.ball(Vector3.new(1.9, 1.8, 2), 3):Paint(0xFFFFFF):Move(0, 0.95, 0)
		bird:Paint(0xFFF3DC, function(_, y, z)
			return z > 0.35 and y < 1.05
		end)
		bird:Add(
			Shape.slab({ { -0.45, 0 }, { 0.45, 0 }, { 0.6, 1.2 }, { -0.6, 1.2 } }, 0.2, { colour = 0xE8E2F2 })
				:Turn(-62, 0, 0),
			0,
			1,
			-0.8
		)
		for _, side in { -1, 1 } do
			bird:Add(
				Shape.ball(Vector3.new(0.35, 0.9, 1.2), 2):Paint(0xE8E2F2):Turn(20, 0, side * 14),
				side * 0.92,
				1,
				-0.05
			)
		end
		bird:Add(Shape.ball(0.3, 1):Paint(0xFFD23F), 0, 1.95, 0)
		bird:Add(
			Shape.lathe({ { 0, 0.62 }, { 0.26, 0 }, { 0, -0.02 } }, { sides = 5, colour = 0xFF9A2E })
				:Turn(90, 0, 0)
				:Minor(),
			0,
			1.15,
			0.9
		)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Ink.eye(Shape, 0.46, { points = 6, look = { -side * 0.4, 0.2 } }),
				side * 0.4,
				1.42,
				0.88
			)
		end
		local pieces = dress(make, bird, 2, 0.09)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A hat for the wind: 2.2 across, stands on 0. White, takes a colour.
	["toon/hat"] = function(make)
		local Shape = make.Shape
		local hat = Shape.lathe({
			{ 0, 1.5 },
			{ 0.62, 1.4 },
			{ 0.7, 0.3 },
			{ 1.15, 0.12 },
			{ 1.1, 0 },
			{ 0, 0 },
		}, { sides = 10, colour = 0xFFFFFF })
		hat:Split(function(_, y)
			return 0.2 - math.abs(y - 0.52)
		end, 0x4A3A6B)
		return dress(make, hat, 2, 0.09)
	end,
}
