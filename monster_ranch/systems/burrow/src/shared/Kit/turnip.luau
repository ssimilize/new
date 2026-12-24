-- The turnip (tasks, kind turnip): as large as a barn, up to its leaves in the ground, and it sleeps. It stands on y = 0 with the tip of its
-- root, the leaves begin 20 up; tasks sinks it. Its face looks to +z. `_awake` is the same one, laughing.
local Ink = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Ink)

local V = Vector3.new
local WHITE, PURPLE, DEEP = 0xFFF6E6, 0xC65BD6, 0x9A3FB4
local LEAF, VEIN, SOIL, DARK = 0x5CC24A, 0xA8E67C, 0x9A6A44, 0x7C5234

local function leaf(Shape: any, long: number, wide: number): any
	-- it bends outward by its own weight
	local one = Shape.ball(V(wide, long, 1.3), 2, 2):Move(0, long / 2, 0):Paint(LEAF)
	one:Split(function(x)
		return 0.35 - math.abs(x)
	end, VEIN)
	return one
end

local function turnip(awake: boolean): any
	return function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, 0 },
			{ 0.7, 2 },
			{ 1.9, 4.4 },
			{ 6, 7 },
			{ 9.6, 11 },
			{ 9.8, 14.6 },
			{ 7.6, 18.2 },
			{ 3.4, 20 },
			{ 0, 20.2 },
		}, {
			sides = 22,
			smooth = 1,
			colour = WHITE,
			wave = function(a, t)
				return 1 + 0.025 * math.sin(a * 5 + t * 6)
			end,
		})
		body:Split(function(x, y, z)
			return y - 13.4 - math.sin(math.atan2(z, x) * 7) * 0.8
		end, PURPLE)
		body:Split(function(x, y, z)
			return y - 18.6 - math.sin(math.atan2(z, x) * 5) * 0.4
		end, DEEP)
		for n = 0, 5 do
			local a = n * 60 + 14
			body:Add(
				leaf(Shape, 11 + (n % 3) * 2, 4.6):Turn(26 + (n % 2) * 16, 0, 0):Turn(0, a, 0),
				math.sin(math.rad(a)) * 1.3,
				19.2,
				math.cos(math.rad(a)) * 1.3
			)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			if awake then
				face:Add(
					Ink.disc(Shape, 1.15, 1.5, Ink.INK, 12):Turn(0, side * 20, 0),
					side * 3.4,
					12.6,
					9.35
				)
				face:Add(
					Ink.disc(Shape, 0.42, 0.42, 0xFFFFFF, 8):Turn(0, side * 20, 0),
					side * 3.4 + 0.35,
					13.2,
					9.5
				)
			else
				-- shut: a bow downward
				for i = -2, 2 do
					face:Add(
						Ink.disc(Shape, 0.42, 0.3, Ink.INK, 8):Turn(0, side * 20, 0),
						side * 3.4 + i * 0.5,
						12.2 + 0.14 * i * i,
						9.45 - side * i * 0.18
					)
				end
			end
			face:Add(Ink.disc(Shape, 1.3, 0.85, Ink.CHEEK, 10):Turn(0, side * 34, 0), side * 5.6, 10.5, 7.9)
		end
		if awake then
			face:Add(Ink.disc(Shape, 1.7, 1.2, 0x8C2F45, 12), 0, 10, 9.55)
			face:Add(Ink.disc(Shape, 1.1, 0.5, 0xFF8FA3, 10), 0, 9.5, 9.62)
		else
			face:Add(Ink.disc(Shape, 0.7, 0.8, 0x8C2F45, 10), 0, 10.2, 9.6)
		end
		local pieces = make.Craft.toon(body, { unit = 8, line = 0.24, strokes = 0, shade = 0.2 })
		pieces[1].shape:Add(face)
		return pieces
	end
end

-- The ground it has lifted: clods in a ring, 26 wide.
local function soil(make)
	local Shape = make.Shape
	local ring = Shape.new()
	for n = 0, 12 do
		local a, wide = n * math.pi * 2 / 13, 3.6 + (n * 7 % 5) * 0.5
		ring:Add(
			Shape.ball(V(wide, wide * 0.72, wide), 1)
				:Paint(if n % 3 == 0 then DARK else SOIL)
				:Turn(0, n * 40, 0),
			math.sin(a) * 11.4,
			0.5,
			math.cos(a) * 11.4
		)
	end
	return make.Craft.toon(ring, { unit = 5, line = 0.18, strokes = 0, shade = 0.2 })
end

return {
	["toon/task_turnip"] = { landmark = true, make = turnip(false) },
	["toon/task_turnip_awake"] = { landmark = true, make = turnip(true) },
	["toon/task_turnip_soil"] = soil,
}
