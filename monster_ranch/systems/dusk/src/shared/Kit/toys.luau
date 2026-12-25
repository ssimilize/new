-- What the giant kitten has with her, out of the Toy Room: a drum to bounce on, clockwork mice, boxes with a bow, her ball of wool, blocks for
-- a tower, the cushion on which somebody as large as she is may sit.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Wood = require(script.Parent.Parent.Wood)

local TAU = 2 * math.pi

local function heart(Shape: any, size: number, colour: any): any
	return Wood.fill(Shape, Shape.Outline.heart(size, 18), colour)
end

local function star(Shape: any, size: number, colour: any): any
	return Wood.flat(Shape, Shape.Outline.star(5, size, size * 0.52, size * 0.14), colour)
end

local function print(Shape: any, size: number, colour: any): any -- of a paw
	local out = Wood.disc(Shape, size * 1.1, size * 0.95, colour, 18):Move(0, -size * 0.3, 0)
	for i = 0, 3 do
		local a = math.rad(30 + i * 40)
		out:Add(
			Wood.disc(Shape, size * 0.5, size * 0.62, colour, 12):Turn(0, 0, math.deg(a) - 90),
			math.cos(a) * size,
			math.sin(a) * size * 0.85 - size * 0.12,
			0
		)
	end
	return out
end

local function ring(
	Shape: any,
	r: number,
	y: number,
	thick: number,
	colour: any,
	points: number?,
	wave: any?
): any
	local list, n = {}, points or 22
	for i = 0, n - 1 do
		local a = i / n * TAU
		list[i + 1] = { math.cos(a) * r, y + (if wave then wave(i) else 0), math.sin(a) * r }
	end
	return Shape.tube(
		list,
		thick,
		{ sides = 6, closed = true, smooth = if wave then nil else 1, colour = colour }
	)
end

-- 43 across, its skin at y = 7.8 above and below.
local function drum(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, -7.6 }, { 21, -7.6, true }, { 21, 7.6, true }, { 0, 7.6 } },
		{ sides = 28, colour = Wood.TEAL }
	)
	Wood.lit(out, { deep = 0.5 })
	for side = -1, 1, 2 do
		out:Add(Wood.lit(ring(Shape, 21.4, side * 7.4, 1.7, Wood.YELLOW), { deep = 0.45 }))
	end
	out:Add(Wood.lit(
		ring(Shape, 21.7, 0, 0.55, Wood.CREAM, 18, function(i)
			return if i % 2 == 0 then 6 else -6
		end),
		{ deep = 0.3 }
	))
	local skin = Wood.disc(Shape, 40, 40, 0xFFF0D0, 28)
	skin:Paint(function(x, y)
		return Shape.Colour.mix(0xFFF7E2, 0xE8C48E, math.clamp(math.sqrt(x * x + y * y) / 20 - 0.45, 0, 1))
	end)
	skin:Add(print(Shape, 9, Wood.RED), 0, 0, 0.2)
	out:Add(skin:Turn(-90, 0, 0):Move(0, 7.9, 0))
	return Wood.with(make, out)
end

-- A mouse of tin, 14 long on two wheels, front +z, on y = 0. The key in its back is what makes it run.
local function mouse(make)
	local Shape = make.Shape
	local out = Shape.puff(
		{ { 0, 4.6, -2.6, 4.7 }, { 0, 4.3, 1.4, 4.1 }, { 0, 3.6, 5, 2.7 }, { 0, 3.2, 7, 1.5 } },
		{ detail = 6, blend = 0.5, colour = 0x9CC3E8 }
	)
	Wood.lit(out, { deep = 0.5, calm = 0.8 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		local ear = Shape.lathe({ { 0, -0.5 }, { 2.4, -0.5 }, { 2.9, 0 }, { 2.4, 0.5 }, { 0, 0.3 } }, {
			sides = 16,
			smooth = 1,
			colour = 0x9CC3E8,
		}):Turn(90, 0, 0)
		Wood.lit(ear, { deep = 0.4 })
		ear:Add(Wood.disc(Shape, 3.8, 3.8, Wood.PINK, 16), 0, 0, 0.62)
		more:Add(ear:Turn(-14, side * 24, 0), side * 3.5, 8.6, 1.2)
		local wheel = Shape.lathe(
			{ { 0, -0.7 }, { 2, -0.7, true }, { 2.2, 0 }, { 2, 0.7, true }, { 0, 0.7 } },
			{
				sides = 14,
				colour = Wood.RED,
			}
		)
		Wood.lit(wheel, { deep = 0.4 })
		wheel:Add(Shape.ball(1.5, 2):Paint(Wood.YELLOW), 0, 0.7, 0)
		more:Add(wheel:Turn(0, 0, -90 * side), side * 4, 2, -1.4)
		for k = -1, 1 do
			more:Add(Shape.tube({
				{ side * 1, 3.4, 7.2 },
				{ side * 3.6, 3.7 + k * 0.9, 7.4 },
				{ side * 5.2, 3.9 + k * 1.5, 6.6 },
			}, 0.14, { sides = 3, smooth = 1, colour = Wood.INK }))
		end
	end
	Wood.face(Shape, out:Clone(), more, {
		size = 1.9,
		apart = 1.5,
		y = 4.9,
		iris = 0x2E9FD8,
		mouth = "cat",
		wide = 1.1,
		low = 2.4,
		points = 16,
		lift = 0.1,
	})
	more:Add(Wood.lit(Shape.ball(1.6, 3):Paint(0xF4708A), { deep = 0.3 }), 0, 3.6, 8.4)
	-- The seam of the tin, and rivets along it.
	for i = 0, 6 do
		local a = math.rad(-64 + i * 21)
		more:Add(Shape.ball(0.5, 1):Paint(0xEAF6FF), math.sin(a) * 4.75, 4.6 + math.cos(a) * 4.75, -2.6)
	end
	more:Add(Wood.key(Shape, 4.2):Turn(-72, 0, 0), 0, 8.4, -4)
	more:Add(
		Wood.lit(
			Shape.tube(
				{ { 0, 3.6, -6.8 }, { 1.4, 3, -9.6 }, { -0.8, 4.4, -12 }, { 0.8, 6.8, -13.6 } },
				function(t)
					return 0.62 - 0.34 * t
				end,
				{ sides = 6, smooth = 3, colour = Wood.PINK }
			),
			{ deep = 0.3 }
		)
	)
	return Wood.with(make, out, more)
end

-- A box with a lid and a bow, 14 wide, from y = -8 up. It knows what is in it, and can hardly keep it to itself.
local function box(make)
	local Shape = make.Shape
	local function block(x: number, y: number, z: number, colour: any, round: number): any
		return Shape.box(Vector3.new(x, y, z), { round = round, steps = 1, colour = colour })
	end
	local out = Wood.lit(block(13, 13, 13, Wood.YELLOW, 1), { deep = 0.55, calm = 0.6 }):Move(0, -1.5, 0)
	local front = out:Clone()
	local more = Shape.new()
	for i, at in { { -4.4, -5.6 }, { 4.6, -5.8 }, { 0.2, -6.4 } } do -- dots of the paper, where the face leaves room
		Wood.on(
			front,
			Wood.disc(Shape, 1.7, 1.7, if i == 3 then Wood.TEAL else Wood.ORANGE, 12),
			at[1],
			at[2],
			more,
			0.06
		)
	end
	Wood.face(Shape, front, more, {
		size = 2.9,
		apart = 2.7,
		y = 0.4,
		iris = 0x8A5BFF,
		mouth = "cat",
		wide = 1.9,
		low = 2,
		points = 18,
		lift = 0.08,
	})
	for turn = 90, 270, 90 do
		more:Add(star(Shape, 3.4, Wood.ORANGE):Move(0, -1.6, 6.56):Turn(0, turn, 0))
	end
	more:Add(Wood.lit(block(14.4, 3.2, 14.4, Wood.RED, 0.8), { deep = 0.45 }), 0, 5.6, 0)
	for turn = 0, 90, 90 do
		more:Add(Wood.lit(block(3, 3.6, 14.8, Wood.CREAM, 0.4), { deep = 0.4 }):Turn(0, turn, 0), 0, 5.7, 0)
	end
	for side = -1, 1, 2 do
		local loop = {}
		for i = 0, 9 do
			local a = i / 10 * TAU
			loop[i + 1] = { side * (2.9 - 2.9 * math.cos(a)), 9.2 + 1.9 * math.sin(a) + side * 0, 0 }
		end
		more:Add(
			Wood.lit(
				Shape.tube(loop, 0.95, { sides = 6, closed = true, smooth = 1, colour = Wood.CREAM }),
				{ deep = 0.4 }
			):Turn(0, 24, 0)
		)
		more:Add(
			Wood.lit(
				Shape.tube({ { 0, 8.6, 0 }, { side * 2.6, 7.9, 2.4 }, { side * 3.8, 7.7, 5 } }, 0.7, {
					sides = 5,
					smooth = 2,
					colour = Wood.CREAM,
				}),
				{ deep = 0.4 }
			)
		)
	end
	more:Add(Wood.lit(Shape.ball(2.8, 3):Paint(Wood.CREAM), { deep = 0.35 }), 0, 9, 0)
	return Wood.with(make, out, more)
end

-- 14 across, its lowest point at y = 0: threads this way and that way, and an end that has come loose.
local function wool(make)
	local Shape = make.Shape
	local PINKS = { 0xFF7FA6, 0xFF9DBB, 0xF7648F }
	local out = Wood.lit(Shape.ball(13.2, 6):Paint(PINKS[3]), { deep = 0.5 })
	for i = 0, 10 do
		local tilt = CFrame.Angles(i * 1.13, i * 2.4, i * 0.7)
		local off = (i % 3 - 1) * 2.4
		local r = math.sqrt(6.7 ^ 2 - off ^ 2)
		local list = {}
		for k = 0, 17 do
			local a = k / 18 * TAU
			local p = tilt * Vector3.new(math.cos(a) * r, off, math.sin(a) * r)
			list[k + 1] = { p.X, p.Y, p.Z }
		end
		out:Add(
			Wood.lit(
				Shape.tube(
					list,
					0.72,
					{ sides = 4, closed = true, smooth = 1, soft = 180, colour = PINKS[i % 2 + 1] }
				),
				{ deep = 0.4 }
			)
		)
	end
	out:Add(
		Wood.lit(
			Shape.tube(
				{ { 5, -4.6, 2 }, { 9, -6.6, 4 }, { 11, -6.6, 0.5 }, { 14.5, -6.6, 2.6 }, { 17, -6.5, 1 } },
				0.62,
				{
					sides = 5,
					smooth = 3,
					colour = PINKS[2],
				}
			),
			{ deep = 0.3 }
		)
	)
	return Wood.with(make, out:Move(0, 7, 0))
end

-- One block of the tower, 37 wide and 12.2 high; she stands at y = 3 on it. A picture on each side, all four different.
local function block(colour: any, turn: number)
	return function(make)
		local Shape = make.Shape
		local out = Shape.box(Vector3.new(37, 12.2, 37), { round = 1.5, steps = 1, colour = colour })
		Wood.lit(out, { deep = 0.5, calm = 0.6 })
		-- A frame carved into each side, paler than the block.
		for k = 0, 3 do
			local face = Shape.new()
			local frame = {}
			for i, p in Wood.round({ { -15.8, -4.4 }, { 15.8, -4.4 }, { 15.8, 4.4 }, { -15.8, 4.4 } }, 1.6, 3) do
				frame[i] = { p[1], p[2], 0 }
			end
			face:Add(
				Shape.tube(
					frame,
					0.42,
					{ sides = 4, closed = true, smooth = 1, soft = 60, colour = Wood.PALE }
				)
			)
			local draw = ({ heart, star, print, star })[(k + turn) % 4 + 1]
			face:Add(draw(Shape, 3.5, Wood.CREAM), 0, 0.3, 0.12)
			for side = -1, 1, 2 do
				face:Add(Wood.disc(Shape, 2, 2, Wood.CREAM, 12), side * 8, 0, 0.12)
				face:Add(Wood.disc(Shape, 1.3, 1.3, Wood.CREAM, 10), side * 12, 0, 0.12)
			end
			out:Add(face:Move(0, 0, 18.52):Turn(0, k * 90, 0))
		end
		out:Add(Wood.disc(Shape, 25, 25, Wood.PALE, 26):Turn(-90, 0, 0), 0, 6.13, 0)
		out:Add(star(Shape, 9, colour):Turn(-90, 0, 0), 0, 6.2, 0)
		return Wood.with(make, out:Move(0, -3.1, 0))
	end
end

-- 78 across, its upper side at y = 0, with a great heart on it: there is room for one more.
local function cushion(make)
	local Shape = make.Shape
	local function wide(a: number): number
		return 1 + 0.025 * math.cos(a * 10)
	end
	local out = Shape.lathe(
		{ { 0, -13 }, { 24, -12 }, { 36, -7 }, { 38, -4.5 }, { 36, -2 }, { 25, 0.6 }, { 0, 0 } },
		{
			sides = 40,
			smooth = 1,
			colour = 0xFF8FA8,
			wave = function(angle, share)
				return 1 + 0.025 * math.cos(angle * 10) * math.sin(share * math.pi)
			end,
		}
	)
	Wood.lit(out, { deep = 0.45 })
	local rim = {}
	for i = 0, 29 do
		local a = i / 30 * TAU
		rim[i + 1] = { math.cos(a) * 38 * wide(a), -4.5, math.sin(a) * 38 * wide(a) }
	end
	out:Add(
		Wood.lit(
			Shape.tube(rim, 1.1, { sides = 6, closed = true, smooth = 1, colour = Wood.YELLOW }),
			{ deep = 0.4 }
		)
	)
	out:Add(heart(Shape, 15, Wood.CREAM):Turn(-90, 0, 0), 0, 1, 0)
	for i = 0, 9 do -- buttons that hold the feathers
		local a = (i + 0.5) / 10 * TAU
		out:Add(
			Shape.ball(Vector3.new(2.6, 1.2, 2.6), 2):Paint(Wood.YELLOW),
			math.cos(a) * 29,
			0.2,
			math.sin(a) * 29
		)
	end
	return Wood.with(make, out)
end

-- The shadow of her paw where it is about to come down, 28 across, toes to +z.
local function pawshade(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function pad(x: number, z: number, wide: number, long: number)
		out:Add(Wood.disc(Shape, wide, long, 0x3B2150, 22):Turn(-90, 0, 0), x, 0, z)
	end
	pad(0, -3.4, 17, 14)
	pad(-10, 5.4, 7, 8.6)
	pad(-3.6, 9.6, 7.4, 9.4)
	pad(3.6, 9.6, 7.4, 9.4)
	pad(10, 5.4, 7, 8.6)
	return { make.Craft.piece(out, "SmoothPlastic", { transparency = 0.42, tile = false }) }
end

-- Ten studs of her wool along +z, two threads round each other.
local function thread(make)
	local Shape = make.Shape
	local out = Shape.new()
	for k = 0, 1 do
		local list = {}
		for i = 0, 8 do
			local a = i / 8 * TAU * 1.5 + k * math.pi
			list[i + 1] = { math.cos(a) * 0.55, math.sin(a) * 0.55, i / 8 * 10.4 - 0.2 }
		end
		out:Add(
			Wood.lit(
				Shape.tube(
					list,
					0.72,
					{ sides = 6, smooth = 1, colour = if k == 0 then 0xFF7FA6 else 0xFF9DBB }
				),
				{ deep = 0.4 }
			)
		)
	end
	return Wood.with(make, out)
end

return Far.Recipes({
	["dusk/pawshade"] = pawshade,
	["dusk/thread"] = thread,
	["dusk/drum"] = { landmark = true, make = drum },
	["dusk/mouse"] = mouse,
	["dusk/box"] = { landmark = true, make = box },
	["dusk/wool"] = { landmark = true, make = wool },
	["dusk/block_red"] = { landmark = true, make = block(Wood.RED, 0) },
	["dusk/block_teal"] = { landmark = true, make = block(Wood.TEAL, 1) },
	["dusk/block_blue"] = { landmark = true, make = block(Wood.BLUE, 2) },
	["dusk/cushion"] = { landmark = true, make = cushion },
}, {
	{ "dusk/mouse", 0.025 },
	{ "dusk/block_red", 0.025 },
	{ "dusk/block_teal", 0.025 },
	{ "dusk/block_blue", 0.025 },
}, {
	["dusk/drum"] = 0.003,
	["dusk/cushion"] = 0.003,
})
