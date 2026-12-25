--[[
	Thorn: what sticks in a paw. Each points down at 0 (that end was in the paw) and goes up +y; about 34 high. The umbrella is two: shut as long as it
	sticks, open when it comes down with somebody on its handle.
]]
local Skin = require(game:GetService("ReplicatedStorage").Systems.Hills.Skin)
local Sweet = require(game:GetService("ReplicatedStorage").Systems.Dusk.Sweet)

type Any = any

local WOOD, GOLD, RED, CREAM = 0xB5652F, 0xFFCB4A, 0xEE4B5E, 0xFFF3DC
local TAU = 2 * math.pi

local function pole(Shape: Any, out: Any, high: number, thick: number, colour: any)
	out:Add(Shape.tube({ { 0, 0, 0 }, { 0, high / 2, 0 }, { 0, high, 0 } }, function(t)
		return thick * math.clamp(t * 9, 0.12, 1)
	end, { sides = 10, smooth = 1, colour = colour }))
end

local function striped(x: number, _: number, z: number): number
	return if math.floor(math.atan2(z, x) / TAU * 8 + 8) % 2 == 0 then RED else CREAM
end

-- The handle is at the top as long as it sticks with its tip in the paw.
local function shut(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	pole(Shape, out, 30, 0.9, WOOD)
	local cloth = Shape.lathe({ { 0, 5 }, { 2.4, 9 }, { 4, 17 }, { 4.8, 23 }, { 3.6, 23.4 }, { 0, 22 } }, {
		sides = 32,
		smooth = 1,
		colour = RED,
		wave = function(a)
			return 1 + 0.13 * math.sin(a * 8)
		end,
	})
	out:Add(cloth:Paint(striped))
	out:Add(Shape.tube({
		{ 0, 29, 0 },
		{ 0, 33, 0 },
		{ 1.8, 35.4, 0 },
		{ 4.2, 34.4, 0 },
		{ 4.4, 32, 0 },
	}, 1.3, { sides = 10, smooth = 2, colour = GOLD }))
	return Skin.toon(make, out, 18, 0.3)
end

-- Open, the handle below: whoever hangs on it hangs at 0; the roof is 22 to 34 over that.
local function open(make: Any): Any
	local Shape = make.Shape
	local function wave(a: number): number
		return 1 - 0.055 * math.abs(math.cos(a * 4))
	end
	local out = Shape.lathe({
		{ 0, 34 },
		{ 11, 32.4 },
		{ 20, 28.4 },
		{ 26, 23 },
		{ 27, 20.6 },
		{ 25.4, 21.6 },
		{ 19, 27 },
		{ 10, 31 },
		{ 0, 32.4 },
	}, { sides = 48, smooth = 1, colour = RED, wave = wave })
	out:Paint(striped)
	out:Add(
		Shape.tube(
			{ { 0, 3, 0 }, { 0, 20, 0 }, { 0, 38, 0 } },
			0.9,
			{ sides = 10, smooth = 1, colour = WOOD }
		)
	)
	out:Add(Shape.ball(3, 2):Paint(GOLD), 0, 38.4, 0)
	out:Add(Shape.tube({
		{ 0, 4, 0 },
		{ 0, 0.4, 0 },
		{ 1.8, -2, 0 },
		{ 4.2, -1, 0 },
		{ 4.4, 1.4, 0 },
	}, 1.3, { sides = 10, smooth = 2, colour = GOLD }))
	return Skin.toon(make, out, 34, 0.36)
end

local function flag(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	pole(Shape, out, 36, 1, CREAM)
	for i = 0, 5 do -- a barber's pole
		out:Add(
			Shape.lathe(
				{ { 0, 1.5 }, { 1.25, 1.5 }, { 1.25, -1.5 }, { 0, -1.5 } },
				{ sides = 12, smooth = 1, colour = 0x4FB6E8 }
			),
			0,
			9 + i * 4.6,
			0
		)
	end
	out:Add(Shape.ball(4, 3):Paint(GOLD), 0, 37.4, 0)
	-- a pennant that waves: drawn flat, then set upright
	local points = {}
	for i = 0, 8 do
		points[i + 1] = { 1 + i * 2.6, math.sin(i * 0.8) * 1.3, math.sin(i * 0.9) * 0.9 }
	end
	out:Add(
		Shape.tube(points, function(t)
			return 6 - 4.6 * t
		end, { sides = 12, flat = 0.14, smooth = 1, colour = 0xFFB02E }):Turn(90, 0, 0),
		0,
		29.4,
		0
	)
	return Skin.toon(make, out, 20, 0.3)
end

-- Baron Most has lost it, and says it has been stolen.
local function key(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	pole(Shape, out, 24, 1.7, GOLD)
	for _, p in { { 4.4, 5 }, { 3.2, 9.4 } } do
		out:Add(
			Shape.box(Vector3.new(p[1] + 1, 2.8, 1.8), { colour = GOLD, round = 0.5 }),
			p[1] / 2 + 0.6,
			p[2],
			0
		)
	end
	out:Add(
		Shape.lathe(
			{ { 0, 22 }, { 3, 22 }, { 3.2, 23.2 }, { 3, 24.4 }, { 0, 24.4 } },
			{ sides = 16, smooth = 1, colour = 0xF2A81E }
		)
	)
	local ring = {}
	for i = 0, 20 do
		local a = i / 20 * TAU
		ring[i + 1] = { math.sin(a) * 6, 31 - math.cos(a) * 6, 0 }
	end
	out:Add(Shape.tube(ring, 1.7, { sides = 10, smooth = 1, colour = GOLD }))
	-- a crown in it, of course
	out:Add(Shape.box(Vector3.new(6, 2, 1.6), { colour = 0xE94B5C, round = 0.4 }), 0, 29.4, 0)
	for i = -1, 1 do
		out:Add(Shape.ball(2, 2):Paint(0xE94B5C), i * 2.2, 31.8 + (if i == 0 then 0.9 else 0), 0)
	end
	return Skin.toon(make, out, 18, 0.28)
end

-- Where it stuck: a red place that throbs, 15 wide, on y = 0.
local function hurt(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.4 }, { 3.6, 0.6 }, { 6, 0.9 }, { 7.6, 0 }, { 7.8, -2 } },
		{ sides = 24, smooth = 1, colour = 0xFF8FA6, open = true }
	)
	out:Paint(function(x, _, z)
		return Shape.Colour.mix(0xE2506E, 0xFFA7B8, math.clamp(math.sqrt(x * x + z * z) / 7.4, 0, 1))
	end)
	return { make.Craft.piece(out, "SmoothPlastic", { tile = false }) }
end

-- Two strips crosswise, as wide as a barn door: what remains until sunrise.
local function plaster(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for side = -1, 1, 2 do
		out:Add(
			Shape.box(Vector3.new(21, 1.1, 7), { colour = 0xFFD7A8, round = 0.5 }):Turn(0, side * 38, 0),
			0,
			0.5 + side * 0.25,
			0
		)
	end
	local more, heart = Shape.new(), Shape.new()
	for side = -1, 1, 2 do
		heart:Add(Sweet.disc(Shape, 2.9, 4.6, 0xEE4B5E, 14):Turn(0, 0, side * 38), side * 0.95, 0, 0)
	end
	more:Add(heart:Turn(-90, 0, 0), 0, 1.42, 0)
	return Skin.toon(make, out, 14, 0.24, more)
end

return {
	["care/umbrella"] = shut,
	["care/umbrella_open"] = open,
	["care/flag"] = flag,
	["care/key"] = key,
	["care/hurt"] = hurt,
	["care/plaster"] = plaster,
}
