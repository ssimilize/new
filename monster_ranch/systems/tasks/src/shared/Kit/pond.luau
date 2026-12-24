-- Soft ground that keeps prints. The print is 10 wide at scale 1, a heel and four toes, its toes to +z; the water is a thing of its own.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local MUD, WET, RIM, WATER, SHINE = 0xA9744C, 0x7A4E33, 0xC08E61, 0x5CC8F5, 0xD9F6FF
local TOES = { { -3.7, 2.2, 1.15 }, { -1.35, 3.9, 1.3 }, { 1.35, 3.9, 1.3 }, { 3.7, 2.2, 1.15 } }

local function flat(
	Shape: any,
	x: number,
	y: number,
	z: number,
	wide: number,
	long: number,
	colour: number,
	n: number
): any
	return Ink.disc(Shape, wide, long, colour, n):Turn(-90, 0, 0), x, y, z
end

return {
	-- 38 across, level; its rim is trodden into the grass.
	["toon/task_mud"] = function(make)
		local Shape = make.Shape
		local mud = Shape.lathe({ { 0, 0.32 }, { 13, 0.3 }, { 17, 0.22 }, { 19, -0.7 } }, {
			sides = 26,
			smooth = 1,
			colour = MUD,
			wave = function(a)
				return 1 + 0.05 * math.sin(a * 5) + 0.03 * math.sin(a * 11 + 1)
			end,
		})
		mud:Split(function(x, _, z)
			return math.sin(x * 0.5 + math.sin(z * 0.4) * 1.5) + math.sin(z * 0.6) - 1.25
		end, RIM)
		for n = 0, 6 do
			local a, r = n * 2.399, 9 + (n * 37 % 8)
			mud:Add(
				Shape.ball(Vector3.new(1.4, 0.9, 1.2) * (0.7 + 0.12 * (n % 4)), 1):Paint(RIM),
				math.sin(a) * r,
				0.4,
				math.cos(a) * r
			)
		end
		return make.Craft.toon(mud, { unit = 14, line = 0.2, strokes = 0, shade = 0.16 })
	end,

	["toon/task_pondprint"] = function(make)
		local Shape = make.Shape
		local paw = Shape.new()
		local function hollow(x: number, z: number, wide: number, long: number, n: number)
			paw:Add(flat(Shape, x, 0.06, z, wide * 2, long * 2, WET, n))
			local ring = {}
			for i = 0, n do
				local a = i * math.pi * 2 / n
				ring[i + 1] = { x + math.sin(a) * wide, 0.16, z + math.cos(a) * long }
			end
			paw:Add(Shape.tube(ring, 0.36, { sides = 4, smooth = 1, colour = RIM }))
		end
		hollow(0, -1.4, 3.5, 2.7, 14)
		for _, toe in TOES do
			hollow(toe[1], toe[2], toe[3], toe[3] * 1.2, 7)
		end
		return make.Craft.toon(paw, { unit = 8, line = 0.14, strokes = 0, shine = false, shade = 0.12 })
	end,

	["toon/task_pondwater"] = function(make)
		local Shape = make.Shape
		local water = Shape.lathe({ { 0, 0 }, { 3.4, 0 }, { 3.4, -0.1 } }, { sides = 16, colour = WATER })
			:Scale(1, 1, 0.77)
			:Move(0, 0, -1.4)
		water:Add(flat(Shape, -1.2, 0.03, -2.1, 1.9, 0.5, SHINE, 8))
		for _, toe in TOES do
			water:Add(flat(Shape, toe[1], 0, toe[2], toe[3] * 1.9, toe[3] * 2.3, WATER, 10))
		end
		return make.Craft.toon(water, { unit = 8, line = 0, strokes = 0, shine = false, shade = 0 })
	end,
}
