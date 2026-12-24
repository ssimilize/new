-- The house of Toon Meadows for whoever stands before its door as a kitten: plaster that has come off, tiles one can count, a door that
-- stands open, with a ring for a horse and a flap for a kitten. It is as large as world_toon's "toon/cottage", which the old tower keeps,
-- and "toon/cottage_home" fits on it as well. "toon/house" is what one sees from the hill; "toon/house_near" lies on it and is only there
-- for who is close (Rows: `on house_near 0,0,0 within110`).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local CREAM, WARM = 0xFFEBC4, 0xF4CF96
local WOOD, DARK, PALE, IRON = 0xB5703F, 0x7E4526, 0xD69A54, 0x4A4766
local RED, CORAL, WINE = 0xFF5A5F, 0xFF8A7A, 0xC9364C
local STONE = { 0xCFC8E6, 0xB9B1D8, 0xDDD8EE }
local BRICK = { 0xE8895C, 0xD9714A, 0xF29D6E }
local GOLD, TEAL, PINK, CLAY = 0xFFC93C, 0x35BDB2, 0xFF7F96, 0xB08A72

local TAU, sin, cos, rad = 2 * math.pi, math.sin, math.cos, math.rad
local FLAT = 0.86 -- it is not as deep as it is wide

local WALL = { { 11.4, 7.3 }, { 9, 7.9 }, { 5, 8.62 }, { 2, 8.7 }, { -0.4, 8.2 } }
local function wide(y: number): number
	for i = 2, #WALL do
		local a, b = WALL[i], WALL[i - 1]
		if y >= a[1] then
			return a[2] + (b[2] - a[2]) * math.min(1, (y - a[1]) / (b[1] - a[1]))
		end
	end
	return 8.2
end
local DOOR = wide(3) * FLAT -- z of the wall at the door

-- On the wall: turn = degrees from the front, +z looks out of it, y goes up.
local function wall(turn: number, y: number, out: number): CFrame
	local a, r = rad(turn), wide(y)
	local at = Vector3.new(sin(a) * r, y, cos(a) * r * FLAT)
	local back = Vector3.new(sin(a) * FLAT, 0.06, cos(a)).Unit
	local right = Vector3.new(0, 1, 0):Cross(back).Unit
	return CFrame.fromMatrix(at + back * out, right, back:Cross(right), back)
end

-- The roof is a hat that somebody has slept on, pushed back from the forehead: from its brim (t 0) to the tip (1), and around.
local function radius(t: number): number
	return 11.4 * math.max(0, 1 - t) ^ 0.88 + 0.45
end
local function hat(t: number, a: number): Vector3
	local r = radius(t)
	local over, left = math.max(0, t - 0.45), math.max(0, 1 - t)
	return Vector3.new(
		-0.8 * sin(t * 3) + 13.5 * over ^ 1.45 + sin(a) * r,
		10 + 12.8 * t ^ 0.94 - 5 * over ^ 2 + (0.35 * sin(a * 3 + 1) + 1.35 * cos(a)) * left,
		-0.5 * sin(t * 3) + cos(a) * r * 0.93
	)
end

local function hash(a: number, b: number): number
	local n = sin(a * 12.9 + b * 78.2) * 43758.5
	return n - math.floor(n)
end
local function tone(n: number): number
	return if n < 0.2 then CORAL elseif n < 0.34 then WINE else RED
end

-- What lies on something and is never seen from behind (unless back): rings of points { across, up, out }, the last one closed by its middle.
local function pad(Shape, rings: { { { number } } }, colour: number, back: boolean?): any
	local out = Shape.new()
	local n = #rings[1]
	for _, ring in rings do
		for _, p in ring do
			out:Vertex(p[1], p[2], p[3])
		end
	end
	local c = Shape.Colour.of(colour)
	for r = 0, #rings - 2 do
		for i = 1, n do
			local k = i % n + 1
			out:Triangle(r * n + i, r * n + k, r * n + n + k, c, -1, 0)
			out:Triangle(r * n + i, r * n + n + k, r * n + n + i, c, -1, 0)
		end
	end
	local last = (#rings - 1) * n
	for i = 2, n - 1 do
		out:Triangle(last + 1, last + i, last + i + 1, c, -1, 0)
		if back then
			out:Triangle(1, i + 1, i, c, -1, 0)
		end
	end
	return out
end

local function round(across: number, up: number, out: number, square: number?): { { number } }
	local ring, s = {}, 2 / (square or 2)
	for i = 1, 8 do
		local a = (i - 0.5) / 8 * TAU
		local x, y = cos(a), sin(a)
		ring[i] = { math.sign(x) * math.abs(x) ^ s * across, math.sign(y) * math.abs(y) ^ s * up, out }
	end
	return ring
end

local function brick(Shape, w: number, h: number, colour: number): any
	return pad(Shape, { round(w / 2, h / 2, 0, 5), round(w / 2 - 0.08, h / 2 - 0.08, 0.24, 5) }, colour):Soft(
		30
	)
end

local function pebble(Shape, size: Vector3, colour: number): any
	local w, h, d = size.X / 2, size.Y / 2, size.Z
	return pad(Shape, {
		round(w, h, -d * 0.4, 2.5),
		round(w * 0.9, h * 0.88, d * 0.3, 2.4),
		round(w * 0.5, h * 0.46, d * 0.6),
	}, colour):Soft(75)
end

-- A door on its hinge at x 0, and back again: things on both of its faces.
local HINGE = CFrame.new(3.6, 0.3, DOOR + 0.55) * CFrame.Angles(0, rad(-62), 0)

return {
	["toon/house"] = function(make)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local big, face = Shape.new(), Shape.new()

		-- Walls: plaster by hand, warmer towards the ground.
		local profile = {}
		for i, row in WALL do
			profile[i] = { row[2], row[1] }
		end
		local walls = Shape.lathe(profile, { sides = 16, smooth = 1, colour = CREAM, open = true })
			:Scale(1, 1, FLAT)
		walls:Paint(function(x, y, z)
			return mix(CREAM, WARM, math.clamp(0.8 - y / 5 + 0.5 * math.noise(x / 3, y / 3, z / 3), 0, 1))
		end)
		big:Add(walls)
		big:Add(Shape.sheet(1, 1, {
			cells = { 18, 8 },
			soft = 40,
			colour = RED,
			at = function(u, v)
				local p = hat(v * 0.99, u * TAU)
				return p.X, p.Y, p.Z
			end,
		})
			:Flip()
			:Paint(function(x, y, z)
				return tone(0.36 + 0.8 * math.noise(x / 2.6, y / 2.6, z / 2.6))
			end))
		local tip = hat(1, 0)
		big:Add(Shape.ball(Vector3.new(1.7, 1.4, 1.7), 1):Paint(CORAL), tip.X, tip.Y, tip.Z)
		-- From below: the hat has a lining.
		big:Add(Shape.sheet(1, 1, {
			cells = { 18, 1 },
			colour = WINE,
			at = function(u, v)
				local p = hat(0, u * TAU)
				local k = 1 - 0.42 * v
				return p.X * k, p.Y - 0.5 * v, p.Z * k
			end,
		}))
		big:Add(Shape.box(Vector3.new(2.5, 6.4, 2.5), { colour = CLAY }):Turn(0, 20, 8), -5.7, 17.4, -2)
		big:Add(Shape.box(Vector3.new(3.3, 0.7, 3.3), { colour = STONE[1] }):Turn(0, 20, 8), -6.19, 20.9, -2)

		-- The door is its mouth: the lintel smiles, two teeth hang from it, a light is on inside, and the tongue is the doormat.
		local inside = Shape.slab(
			{ { -3.1, 0 }, { 3.1, 0 }, { 3.2, 5 }, { 0, 4.4 }, { -3.2, 5 } },
			0.5,
			{ colour = 0x7A2140 }
		)
		inside:Fine(2.2):Paint(function(_, y)
			local up = math.clamp(y / 4.6, 0, 1)
			return if up < 0.45
				then mix(0xFFC163, 0xD9583F, up / 0.45)
				else mix(0xD9583F, 0x5C1838, (up - 0.45) / 0.55)
		end)
		face:Add(inside, 0, 0, DOOR + 0.12)
		big:Add(Shape.tube({
			{ -4.35, 5.85, DOOR - 0.2 },
			{ -2.1, 4.95, DOOR + 0.35 },
			{ 0, 4.7, DOOR + 0.45 },
			{ 2.1, 4.95, DOOR + 0.35 },
			{ 4.35, 5.85, DOOR - 0.2 },
		}, function(u)
			return 0.36 + 0.3 * sin(u * math.pi)
		end, { sides = 6, smooth = 1, cap = "round", colour = WOOD }))
		for _, side in { -1, 1 } do
			big:Add(Shape.tube({
				{ side * 3.35, -0.2, DOOR + 0.25 },
				{ side * 3.5, 2.6, DOOR + 0.35 },
				{ side * 3.35, 5.2, DOOR + 0.1 },
			}, 0.42, { sides = 5, smooth = 0, cap = "flat", colour = DARK }))
			face:Add(
				Shape.slab(Shape.Outline.rect(1.15, 1.1, 0.4, 1), 0.4, { colour = 0xFFFFFF }),
				side * 0.66,
				4.05,
				DOOR + 0.45
			)
			-- Two windows for eyes, each with a brow.
			local at = wall(side * 25, 8, 0.12) * CFrame.Angles(rad(-4), 0, 0)
			face:Add(Ink.eye(Shape, 3.2, { look = { -side * 0.15, 0.35 }, points = 14 }), at)
			face:Add(Ink.disc(Shape, 2, 1.25, Ink.CHEEK, 12), wall(side * 39, 5, 0.1))
			big:Add(
				Shape.tube({ { -1.8, 0, 0 }, { 0, 0.5, 0.25 }, { 1.8, 0, 0 } }, function(u)
					return 0.2 + 0.24 * sin(u * math.pi)
				end, { sides = 5, smooth = 1, cap = "point", colour = DARK }),
				at * CFrame.new(0, 2.45, 0.3) * CFrame.Angles(0, 0, rad(-side * 8))
			)
		end
		face:Add(Shape.sheet(1, 1, {
			cells = { 4, 6 },
			thick = 0.24,
			soft = 60,
			colour = PINK,
			at = function(u, v)
				local far = v * 7.4
				local half = 1.75 * math.min(1, math.sqrt(math.max(0, 1.02 - v ^ 6)) + 0.02)
				return (u - 0.5) * 2 * half,
					0.42 - 0.042 * far + 0.16 * math.abs(u - 0.5) + 0.1 * sin(v * 9),
					DOOR - 0.3 + far
			end,
		}))
		face:Add(Shape.box(Vector3.new(5.3, 4.5, 0.42), { colour = TEAL }), HINGE * CFrame.new(2.65, 2.25, 0))

		local pieces =
			make.Craft.toon(big, { unit = 13, line = 0.3, strokes = 0, shine = false, shade = 0.14 })
		pieces[1].shape:Add(face)
		return pieces
	end,

	["toon/house_near"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local out = Shape.new()

			-- Where the plaster has come off one sees what holds it.
			for n, patch in { { -62, 3.9, 1 }, { 62, 4.4, 0.8 }, { 122, 6, 0.75 }, { 218, 4.4, 1 } } do
				local size = patch[3]
				out:Add(
					Shape.slab(
						Shape.Outline.smooth({
							{ -2.6 * size, -1.1 * size },
							{ -0.6 * size, -1.75 * size },
							{ 2.4 * size, -1.2 * size },
							{ 2.9 * size, 0.5 * size },
							{ 0.9 * size, 1.7 * size },
							{ -2.1 * size, 1.4 * size },
						}, 1),
						0.2,
						{ colour = CLAY }
					),
					wall(patch[1], patch[2], 0.03)
				)
				for row = -1, 1 do
					local many = if row == 0 then 3 else 2
					for i = 0, many - 1 do
						out:Add(
							brick(Shape, 1.5 * size, 0.88 * size, BRICK[(i + row + n) % 3 + 1]),
							wall(patch[1], patch[2], 0.1)
								* CFrame.new((i - (many - 1) / 2) * 1.62 * size, row * 0.98 * size, 0)
								* CFrame.Angles(0, 0, 0.05 * sin(i * 5 + row * 3 + n))
						)
					end
				end
			end
			-- River stones at its foot, but not where somebody walks in.
			for i = 0, 21 do
				local turn = i * 360 / 22 + 6
				if turn > 28 and turn < 332 and math.abs(turn - 180) > 22 and math.abs(turn - 135) > 12 then
					local s = 1 + 0.28 * sin(i * 2.4)
					out:Add(
						pebble(Shape, Vector3.new(2.6 * s, 1.9 + 0.5 * sin(i * 1.7), 1.1), STONE[i % 3 + 1]),
						wall(turn, 0.5, 0.2)
					)
				end
			end
			-- The ends of the rafters look out from under the hat.
			for i = 0, 11 do
				local a = rad(i * 30 + 15)
				local p = hat(0, a)
				out:Add(
					Shape.box(Vector3.new(0.7, 0.75, 4), { colour = if i % 2 == 0 then DARK else WOOD }),
					CFrame.new(p.X * 0.8, p.Y - 0.75, p.Z * 0.8) * CFrame.Angles(0, a, 0)
				)
			end

			-- The tiles, each a little different, from the brim up; its brim is rolled, as of a good hat.
			for row, t in { 0.02, 0.17, 0.32, 0.46, 0.59, 0.71, 0.82, 0.91 } do
				local r = radius(t)
				local many = math.max(6, math.floor(TAU * r / 2.8))
				local w, long = TAU * r / many / 2, if row < 6 then 3.5 else 2.7
				local edge = {
					{ -w * 0.95, 0 },
					{ -w, -long * 0.55 },
					{ -w * 0.62, -long * 0.88 },
					{ 0, -long },
					{ w * 0.62, -long * 0.88 },
					{ w, -long * 0.55 },
					{ w * 0.95, 0 },
				}
				local low, high = {}, {}
				for i, p in edge do
					low[i] = { p[1], p[2], -0.14 }
					high[i] = { p[1] * 0.93, p[2] * 0.97, 0.26 }
				end
				for i = 1, many do
					local a = (i + row % 2 * 0.5) / many * TAU
					local n = hash(i, row)
					local p = hat(t + 0.11, a)
					local up = (hat(t + 0.13, a) - hat(t + 0.05, a)).Unit
					local right = (hat(t + 0.11, a + 0.05) - hat(t + 0.11, a - 0.05)).Unit
					local back = right:Cross(up).Unit
					out:Add(
						pad(Shape, { low, high }, mix(tone(n), 0xFFE0B0, 0.12 * n), row < 3):Soft(30),
						CFrame.fromMatrix(p + back * 0.6, up:Cross(back), up, back)
							* CFrame.Angles(rad(-7), 0, rad((n - 0.5) * 7))
					)
				end
			end
			local brim = {}
			for i = 1, 16 do
				local p = hat(0, i / 16 * TAU)
				brim[i] = { p.X, p.Y - 0.1, p.Z }
			end
			out:Add(
				Shape.tube(brim, 0.55, { closed = true, sides = 5, smooth = 0, colour = CORAL, soft = 180 })
			)

			-- The chimney is of bricks, too, and has a pot.
			local stack = Shape.new()
			for row = 2, 5 do
				for side = 0, 3 do
					stack:Add(
						brick(Shape, 1.6, 0.92, BRICK[(row + side) % 3 + 1])
							:Move((row % 2 - 0.5) * 0.7, 0, 1.22)
							:Turn(0, side * 90, 0),
						0,
						-2.6 + row * 1.04,
						0
					)
				end
			end
			stack:Add(
				Shape.lathe(
					{ { 0.6, 1.3 }, { 0.62, 1.9 }, { 1.05, 1.9 }, { 1.1, 1.5 }, { 0.85, 0 } },
					{ sides = 9, smooth = 1, colour = BRICK[2], open = true }
				),
				0,
				3.8,
				0
			)
			out:Add(stack:Turn(0, 20, 8), -5.7, 17.4, -2)

			-- The door: planks, iron, a ring for a horse; and in it the flap for a kitten with a handle of its own.
			local door = Shape.new()
			local ring = Ink.ring(9, function()
				return 0.5, 0
			end)
			for _, side in { -1, 1 } do
				local one = Shape.new()
				for i = 0, 4 do
					local shade = mix(TEAL, if i % 2 == 0 then 0xFFFFFF else 0x2B1230, 0.12)
					one:Add(
						pad(Shape, { round(0.53, 2.32, 0, 12), round(0.46, 2.24, 0.12, 12) }, shade):Soft(30),
						(i - 2) * 1.06,
						0.02 * (i % 2),
						0.2
					)
				end
				for _, y in { -1.2, 1.3 } do
					one:Add(
						pad(Shape, { round(2.3, 0.26, 0, 4), round(2.22, 0.18, 0.12, 4) }, IRON):Soft(30),
						-side * 0.3,
						y,
						0.32
					)
				end
				one:Add(pebble(Shape, Vector3.new(0.6, 0.9, 0.3), IRON), side * 2.1, 0.35, 0.34)
				one:Add(
					Shape.tube(
						ring,
						0.12,
						{ closed = true, sides = 5, smooth = 0, colour = GOLD, soft = 180 }
					),
					side * 2.1,
					-0.1,
					0.56
				)
				local function arch(w: number, h: number, z: number)
					return {
						{ -w, 0, z },
						{ w, 0, z },
						{ w, h * 0.6, z },
						{ w * 0.7, h * 0.88, z },
						{ 0, h, z },
						{ -w * 0.7, h * 0.88, z },
						{ -w, h * 0.6, z },
					}
				end
				local flap = pad(Shape, { arch(0.98, 2.4, 0), arch(0.92, 2.32, 0.14) }, DARK):Soft(30)
				flap:Add(
					pad(Shape, { arch(0.74, 2.08, 0.1), arch(0.68, 2, 0.24) }, GOLD):Soft(30),
					0,
					0.08,
					0
				)
				flap:Add(pebble(Shape, Vector3.new(0.28, 0.28, 0.2), WINE), side * 0.44, 0.9, 0.3)
				flap:Add(pad(Shape, { round(0.23, 0.19, 0) }, 0xFFFFFF), 0, 1.26, 0.26)
				for i = -1, 1 do
					flap:Add(
						pad(Shape, { round(0.09, 0.11, 0.01) }, 0xFFFFFF),
						i * 0.22,
						1.58 - 0.05 * math.abs(i),
						0.25
					)
				end
				one:Add(flap, 0, -2.2, 0.32)
				door:Add(if side > 0 then one else one:Turn(0, 180, 0), 0, 0, 0)
			end
			out:Add(door, HINGE * CFrame.new(2.65, 2.25, 0))

			-- On the other side: a lamp on a bracket and a letterbox. The eyes have frames and sills.
			local arm = wall(-37, 6.2, 0)
			out:Add(
				Shape.tube(
					{ { 0, 0, 0 }, { 0, 0.5, 1 }, { 0, 0.3, 1.9 }, { 0, -0.2, 2 } },
					0.14,
					{ sides = 5, smooth = 1, cap = "flat", colour = IRON }
				),
				arm
			)
			out:Add(
				Shape.lathe({ { 0, 0.9 }, { 0.75, 0.45 }, { 0.62, 0.35 } }, { sides = 8, colour = IRON }),
				arm * CFrame.new(0, -0.7, 2)
			)
			local lamp = Shape.lathe(
				{ { 0, 0.42 }, { 0.5, 0.36 }, { 0.62, -0.1 }, { 0.42, -0.7 }, { 0, -0.75 } },
				{ sides = 9, colour = 0xFFD873 }
			)
			local box = Shape.ball(Vector3.new(1.7, 1.25, 0.95), 2, 3.4):Paint(RED)
			box:Add(Shape.box(Vector3.new(1.05, 0.13, 0.1), { colour = 0x4A1630 }), 0, 0.22, 0.48)
			box:Add(Shape.slab(Shape.Outline.heart(0.42, 10), 0.1, { colour = 0xFFFFFF }), 0, -0.2, 0.47)
			out:Add(box, wall(-33, 2.9, 0.35))
			for _, side in { -1, 1 } do
				local at = wall(side * 25, 8, 0.12) * CFrame.Angles(rad(-4), 0, 0)
				local frame = {}
				for i = 1, 14 do
					local a = i / 14 * TAU
					frame[i] = { cos(a) * 1.72, sin(a) * 2.12, 0.08 }
				end
				out:Add(
					Shape.tube(
						frame,
						0.25,
						{ closed = true, sides = 5, smooth = 0, colour = WOOD, soft = 180 }
					),
					at
				)
				out:Add(
					Shape.box(Vector3.new(3.4, 0.45, 1.1), { round = 0.2, steps = 1, colour = PALE }),
					at * CFrame.new(0, -2.3, 0.4)
				)
			end
			local light = Shape.new():Add(lamp, arm * CFrame.new(0, -0.75, 2))
			return {
				make.Craft.piece(out:Calm(0.4), "SmoothPlastic"),
				make.Craft.lamp(light, { spot = 0.7 }),
			}
		end,
	},
}
