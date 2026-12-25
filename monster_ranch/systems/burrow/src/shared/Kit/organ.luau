-- The snore organ (tasks, kind organ): the low slanted stump before each sleeper, the bubble painted on it and the gold ring round a right
-- one. The bubble is 10 across and lies flat; tasks scales it to the size that is wanted and lays it on the slant (TILT in the view).
local Ink = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Ink)

local V = Vector3.new
local BARK, WOOD, RING, MOSS = 0x9A6A44, 0xF2D29B, 0xC99A62, 0x5CC24A
local SKY, DEEP, GOLD, WHITE = 0x9FE3FF, 0x3FA7E8, 0xFFD23F, 0xFFFFFF

-- 10 across, top at y = 1.6 before it is slanted; it reaches into the ground so that no edge hovers.
local function stump(make)
	local Shape = make.Shape
	local wood = Shape.lathe(
		{ { 0, -2.4 }, { 5.8, -2.4 }, { 5.3, 0 }, { 4.9, 0.9 }, { 5, 1.6 }, { 0, 1.6 } },
		{
			sides = 20,
			smooth = 0,
			colour = BARK,
			wave = function(a)
				return 1 + 0.035 * math.sin(a * 7)
			end,
		}
	)
	wood:Split(function(x, y, z)
		return if y > 1.55 then 4.5 - math.sqrt(x * x + z * z) else -1
	end, WOOD)
	wood:Split(function(x, y, z)
		local r = math.sqrt(x * x + z * z)
		return if y > 1.55 then 0.22 - math.min(math.abs(r - 1.4), math.abs(r - 3)) else -1
	end, RING)
	wood:Turn(18, 0, 0)
	for n, at in { { -4.6, 3.6 }, { 5.2, 2.2 }, { 1.4, 5.8 } } do
		for i = -1, 1 do
			wood:Add(
				Shape.tube(
					{
						{ at[1] + i * 0.3, -0.4, at[2] },
						{ at[1] + i * 0.9, 1.1 + (n + i) % 2 * 0.4, at[2] + 0.2 },
					},
					0.28,
					{ sides = 4, smooth = 0, colour = MOSS }
				)
			)
		end
	end
	wood:Add(Shape.ball(V(1.1, 0.8, 1.1), 1, 2):Paint(0xFF7FA6), -3.4, 0.7, 4.8)
	wood:Add(Shape.ball(V(0.5, 0.5, 0.5), 1, 2):Paint(0xFFE066), -3.4, 1.15, 4.8)
	return make.Craft.toon(wood, { unit = 6, line = 0.22, strokes = 0, shade = 0.2 })
end

-- The painted bubble: pale blue, a deeper rim, and the shine that says "bubble" from far away.
local function bubble(make)
	local Shape = make.Shape
	local disc = Shape.lathe(
		{ { 0, 0 }, { 4.7, 0 }, { 5, 0.25 }, { 4.6, 0.5 }, { 0, 0.55 } },
		{ sides = 24, smooth = 0, colour = DEEP }
	)
	disc:Split(function(x, y, z)
		return if y > 0.45 then 4 - math.sqrt(x * x + z * z) else -1
	end, SKY)
	local shine = {}
	for n = 0, 5 do
		local a = math.rad(195 + n * 17)
		table.insert(shine, { math.cos(a) * 2.9, 0.62, math.sin(a) * 2.9 })
	end
	disc:Add(Shape.tube(shine, 0.34, { sides = 4, smooth = 1, colour = WHITE }))
	disc:Add(Shape.ball(V(1, 0.4, 1), 1, 2):Paint(WHITE), 1.9, 0.6, 1.6)
	return make.Craft.toon(disc, { unit = 5, line = 0.3, strokes = 0, shade = 0.06 })
end

-- A thick gold ring a little wider than the bubble, with four points like a little sun.
local function gold(make)
	local Shape = make.Shape
	local points = {}
	for n = 0, 24 do
		local a = n / 24 * math.pi * 2
		table.insert(points, { math.cos(a) * 5.7, 0.3, math.sin(a) * 5.7 })
	end
	local ring = Shape.tube(points, 0.6, { sides = 6, smooth = 0, colour = GOLD })
	for n = 0, 3 do
		local a = n * math.pi / 2 + math.pi / 4
		ring:Add(
			Shape.ball(V(1.8, 0.9, 1.8), 1, 2):Paint(Ink.CHEEK),
			math.cos(a) * 5.9,
			0.4,
			math.sin(a) * 5.9
		)
	end
	return make.Craft.toon(ring, { unit = 5, line = 0.2, strokes = 0, shade = 0.1 })
end

return {
	["toon/task_organ_stump"] = stump,
	["toon/task_organ_bubble"] = bubble,
	["toon/task_organ_gold"] = gold,
}
