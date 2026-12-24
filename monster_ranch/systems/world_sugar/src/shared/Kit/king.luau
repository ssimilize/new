--[[
	King Pudding: custard with a cap of burnt caramel, 60 wide and 41 high, on y = 0, front +z. Two cheeks, a muzzle and two sockets
	are pressed out of him; his moustache is whipped cream. All of him is made around one foot (0, 0, 0) and unturned, so that
	client/King.luau can stretch him: that is how he wobbles. His looks are laid over him in the same frame: stern, laugh.
	Crown (on y = 0, stands on his head), cherry (its foot at 0), arm (from the shoulder at 0 to a hand at z = 15), sceptre.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Sweet = require(script.Parent.Parent.Sweet)

local BODY =
	{ { 0, 41 }, { 15, 41 }, { 19.5, 39.8 }, { 21.6, 37 }, { 28.6, 6 }, { 29.8, 2.4 }, { 28.4, 0 }, { 0, 0 } }
local EYE = { x = 9.6, y = 24.4, wide = 9.6 }
local SHADE = 0x5A2418

local function bell(x: number, wide: number): number
	return math.exp(-(x / wide) ^ 2)
end

-- What is pressed into him or out of him at an angle (0 = front) and a height.
local function relief(a: number, y: number): number
	if a > math.pi then
		a -= 2 * math.pi
	end
	local out = 0.62
		* math.cos(a * 15)
		* math.clamp((math.abs(a) - 0.85) / 0.3, 0, 1)
		* math.clamp((38 - y) / 8, 0, 1)
	for side = -1, 1, 2 do
		out += 3 * bell(a - side * 0.68, 0.3) * bell(y - 14, 6)
		out -= 2.1 * bell(a - side * 0.4, 0.17) * bell(y - EYE.y, 4.8)
	end
	return out + 2.2 * bell(a, 0.32) * bell(y - 13, 5)
end

local function pudding(Shape: any, sides: number, rows: number): any
	local out = Sweet.turned(Shape, sides, rows, Sweet.CUSTARD, function(a, t)
		local r, y = Sweet.along(BODY, 0.18 + 0.68 * t)
		if t >= 1 then
			r, y = 28.4, 0
		end
		return r + relief(a, y), y
	end)
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xFFB93E, 0xFFDC7A, math.clamp(y / 34, 0, 1))
	end)
	return Sweet.lit(out, { deep = 0.5, calm = 0.8 })
end

local function lidded(Shape: any, colour: any): any
	return Shape.ball(Vector3.new(EYE.wide * 1.2, EYE.wide * 1.24, 5.6), 4):Paint(colour)
end

local function moustache(Shape: any, body: any): any
	local out = Shape.new()
	for side = -1, 1, 2 do
		local line = {}
		for i, p in
			{
				{ 0.6, 14.6 },
				{ 5, 14.8 },
				{ 10, 12.8 },
				{ 14.6, 13 },
				{ 17.8, 16 },
				{ 17.4, 19 },
				{ 15, 19.4 },
			}
		do
			local z = body:Front(side * p[1], p[2]) or 20
			line[i] = { side * p[1], p[2], z + 1.3 }
		end
		out:Add(Shape.tube(line, function(t)
			return 0.7 + 2.9 * math.sin(math.min(1, 0.28 + t * 0.72) * math.pi) ^ 0.8
		end, { sides = 10, smooth = 3, colour = Sweet.CREAM }))
	end
	return Sweet.lit(out, { deep = 0.55, calm = 0.85 })
end

local function king(make)
	local Shape = make.Shape
	local out = pudding(Shape, 60, 15)
	local body = out:Clone()
	local cap = Sweet.icing(
		Shape,
		{ { 0, 41 }, { 15, 41 }, { 19.5, 39.8 }, { 21.6, 37 }, { 28.6, 6 }, { 29.8, 2.4 } },
		{
			low = 23.5,
			long = 17,
			drips = 13,
			thick = 1.5,
			colour = Sweet.CARAMEL,
			rows = 5,
			fine = true,
			seed = 3,
			wave = function(a)
				-- Over the flutes, and over his forehead.
				return 1 + 0.018 * math.clamp((math.min(a, 2 * math.pi - a) - 0.85) / 0.3, 0, 1)
			end,
		}
	)
	cap:Paint(function(x, y, z)
		local far = math.sqrt(x * x + z * z)
		return Shape.Colour.mix(
			0x8A3A12,
			0xC9691F,
			math.clamp((41.5 - y) / 14 + (if far < 12 then 0.35 else 0), 0, 1)
		)
	end)
	Sweet.lit(cap, { deep = 0.5, calm = 0.85 })
	local more = Shape.new()
	-- Wet light on the caramel.
	for _, p in { { -13.5, 35.4, 5.4, 2.2, 14 }, { -7.4, 36.6, 2.2, 1.7, 4 } } do
		Sweet.on(cap, Sweet.disc(Shape, p[3], p[4], 0xFFE3B0, 12):Turn(0, 0, p[5]), p[1], p[2], more, 0.2)
	end
	for side = -1, 1, 2 do
		Sweet.on(body, Sweet.disc(Shape, 7, 4.4, 0xFF9A6E, 18), side * 17.4, 15.6, more, 0.35)
	end
	more:Add(moustache(Shape, body))
	return Sweet.with(make, out:Add(cap), more)
end

-- A dome of an eye, wet, its iris of melted chocolate.
local function eyeball(Shape: any): any
	local w = EYE.wide
	local out = Shape.lathe({
		{ w * 0.55, -0.8, true },
		{ w * 0.53, 0.5 },
		{ w * 0.46, 1.2 },
		{ w * 0.36, 1.8 },
		{ w * 0.2, 2.2 },
		{ 0, 2.4 },
	}, {
		sides = 26,
		colour = 0xFFFFFF,
		open = true,
	})
		:Outward()
		:Turn(90, 0, 0)
		:Scale(1, 1.14, 1)
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xFFFDF6, 0xE8C6B4, math.clamp(0.1 + y / w * 1.2, 0, 1))
	end)
	out:Calm(0.95)
	local iris = Sweet.disc(Shape, w * 0.72, w * 0.8, 0x7A3C1C, 26)
	iris:Paint(function(_, y)
		return Shape.Colour.mix(0xD9822E, 0x3A1420, math.clamp(0.62 + y / w * 1.5, 0, 1))
	end)
	out:Add(iris, 0, -0.5, 2.35)
	out:Add(Sweet.disc(Shape, w * 0.36, w * 0.42, 0x2A0E18, 18), 0, -0.5, 2.45)
	out:Add(Sweet.disc(Shape, w * 0.24, w * 0.26, 0xFFFFFF, 14), -w * 0.15, w * 0.13, 2.6)
	out:Add(Sweet.disc(Shape, w * 0.11, w * 0.12, 0xFFFFFF, 10), w * 0.15, -w * 0.2, 2.6)
	return out
end

-- A brow of caramel, thick at the inner end.
local function brow(Shape: any, body: any, side: number, points: { { number } }, thick: number): any
	local line = {}
	for i, p in points do
		line[i] = { side * p[1], p[2], (body:Front(side * p[1], p[2]) or 18) + 1.5 }
	end
	return Sweet.lit(
		Shape.tube(line, function(t)
			return thick * (1.05 - 0.62 * t)
		end, { sides = 8, smooth = 3, colour = 0x7E3410 }),
		{ deep = 0.35, calm = 0.9 }
	)
end

local function stern(make)
	local Shape = make.Shape
	local body = pudding(Shape, 60, 15)
	local out = Shape.new()
	for side = -1, 1, 2 do
		Sweet.on(body, eyeball(Shape), side * EYE.x, EYE.y, out, 0.4)
		-- The upper lid comes down: he is not amused.
		local lid = Sweet.cull(lidded(Shape, 0xFFCB5C), function(x, y, z)
			return y < 1.1 + side * x * 0.24 or z < -0.5
		end)
		Sweet.lit(lid, { deep = 0.5, calm = 0.8 })
		local edge = {}
		for i = 0, 6 do
			local x = (i / 6 - 0.5) * EYE.wide * 1.12
			local y = 1.1 + side * x * 0.24
			edge[i + 1] = { x, y, (lid:Front(x * 0.97, y + 0.5) or 1.4) + 0.1 }
		end
		lid:Add(Shape.tube(edge, 0.42, { sides = 5, smooth = 1, colour = SHADE }):Calm(0.9))
		Sweet.on(body, lid, side * EYE.x, EYE.y + 0.2, out, 0.6)
		out:Add(brow(Shape, body, side, { { 3.4, 28.6 }, { 8, 31.4 }, { 14.4, 33.4 }, { 17.4, 32 } }, 1.7))
	end
	-- A small tight mouth under all that cream.
	local z = body:Front(0, 9.6) or 26
	out:Add(
		Shape.tube(
			{ { -3.6, 9, z - 0.2 }, { -1.4, 10, z + 0.4 }, { 1.4, 10, z + 0.4 }, { 3.6, 9, z - 0.2 } },
			0.62,
			{
				sides = 6,
				smooth = 3,
				colour = SHADE,
			}
		)
			:Calm(0.9)
	)
	return Sweet.with(make, out:Plain("ball"))
end

local function laugh(make)
	local Shape = make.Shape
	local body = pudding(Shape, 60, 15)
	local out = Shape.new()
	for side = -1, 1, 2 do
		-- Squeezed shut with laughing.
		local lid = Sweet.lit(lidded(Shape, 0xFFCF66), { deep = 0.5, calm = 0.8 })
		local arc = {}
		for i = 0, 8 do
			local a = math.pi * (0.1 + 0.8 * i / 8)
			local x, y = math.cos(a) * 4.5, -1.9 + math.sin(a) * 4
			arc[i + 1] = { x, y, (lid:Front(x, y) or 1.6) + 0.15 }
		end
		lid:Add(Shape.tube(arc, 0.66, { sides = 6, smooth = 1, colour = SHADE }):Calm(0.9))
		Sweet.on(body, lid, side * EYE.x, EYE.y, out, 0.4)
		out:Add(
			brow(Shape, body, side, { { 4.4, 33.6 }, { 8.4, 35.8 }, { 13.4, 35.2 }, { 16.4, 32.6 } }, 1.5)
		)
		-- A tear of joy.
		local tear = Shape.ball(Vector3.new(2, 2.7, 1.6), 3):Paint(0xBFEFFF)
		Sweet.on(body, tear, side * 16.4, 24.4, out, 0.6)
	end
	local mouth = Sweet.flat(
		Shape,
		Sweet.round({ { -7.2, 4.4 }, { 7.2, 4.4 }, { 5.4, -2.6 }, { 0, -5.4 }, { -5.4, -2.6 } }, 2.4, 4),
		Sweet.MOUTH
	)
	mouth:Add(Sweet.disc(Shape, 7.4, 4.6, Sweet.TONGUE, 18), 0, -2.6, 0.25)
	Sweet.on(body, mouth, 0, 7.6, out, 1.4)
	return Sweet.with(make, out:Plain("ball"))
end

-- A crown of golden wafer around a swirl of cream; gumdrops on its points.
local function crown(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 11.6, 0 }, { 13, 0, true }, { 14, 5.6 }, { 12.9, 5.6, true }, { 11.6, 0 } },
		{ sides = 32, colour = Sweet.GOLD, open = true }
	):Outward()
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * 2 * math.pi
		local point = Shape.slab(
			Sweet.round({ { -4.6, 0 }, { 4.6, 0 }, { 0, 8.4 } }, 0.8, 1),
			1.5,
			{ colour = Sweet.GOLD }
		)
		out:Add(point:Turn(8, 0, 0):Move(0, 4.4, 13.6):Turn(0, math.deg(a), 0))
	end
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xF09A20, 0xFFDC6A, math.clamp(y / 11, 0, 1))
	end)
	Sweet.lit(out, { deep = 0.4 })
	local more = Shape.new()
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * 2 * math.pi
		local gum = Shape.ball(2.7, 3)
			:Paint(({ Sweet.ROSE, Sweet.MINT, Sweet.BLUE, Sweet.CHERRY })[i % 4 + 1])
		more:Add(gum, math.sin(a) * 15, 13, math.cos(a) * 15)
	end
	Sweet.lit(more, { deep = 0.35 })
	-- A heart on the front of the band.
	more:Add(Sweet.fill(Shape, Shape.Outline.heart(4.4, 18), Sweet.CHERRY), 0, 3.6, 14.4)
	local cream = Sweet.lit(Sweet.cream(Shape, 12, 15, { sides = 20 }), { deep = 0.5, calm = 0.85 })
	return Sweet.with(make, out:Add(cream), more)
end

-- The cherry on top. She is not brave at all.
local function cherry(make)
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(10, 9.4, 10), 6):Paint(Sweet.CHERRY):Move(0, 4.7, 0)
	out:Paint(function(_, y, _, _, _, nz)
		return Shape.Colour.mix(0xC01634, 0xFF4A50, math.clamp(y / 9 + nz * 0.15, 0, 1))
	end)
	Sweet.lit(out, { deep = 0.45, calm = 0.85 })
	local more = Shape.new()
	Sweet.face(Shape, out, more, {
		size = 2.7,
		apart = 1.9,
		y = 5.4,
		iris = 0xFFB040,
		mouth = "oh",
		wide = 1.5,
		low = 2.7,
		points = 18,
		cheek = 0xFF8E8E,
		lift = 0.1,
	})
	Sweet.on(out, Sweet.disc(Shape, 1.8, 1, 0xFFD5CE, 10):Turn(0, 0, 24), -2.6, 8.2, more, 0.1)
	more:Add(
		Shape.tube(
			{ { 0, 9, 0 }, { 0.8, 13, 0 }, { 3.6, 16.6, 0 } },
			0.5,
			{ sides = 6, smooth = 3, colour = 0x6A8A2E }
		)
	)
	local leaf = Shape.slab(Shape.Outline.leaf(6.4, 3.2), 0.6, { puff = 0.3, colour = 0x7CC04A })
	more:Add(Sweet.lit(leaf, { deep = 0.4 }):Turn(0, 0, -24):Move(4.4, 14.6, 0))
	return Sweet.with(make, out, more)
end

-- A short arm of custard with a mitten of a hand; the same left and right.
local function arm(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 0, -3 }, { 0, -1, 6 }, { 0, 0.4, 13 } }, function(t)
		return 4.6 - 1.2 * math.sin(t * math.pi)
	end, { sides = 14, smooth = 3, colour = Sweet.CUSTARD })
	out:Add(Shape.ball(Vector3.new(10.6, 9, 9.6), 5):Paint(Sweet.CUSTARD), 0, 0.6, 15)
	out:Add(Shape.ball(Vector3.new(4, 5.4, 4), 3):Paint(Sweet.CUSTARD), 4, 3.6, 13.4)
	out:Paint(function(_, _, z)
		return Shape.Colour.mix(0xFFC24C, 0xFFDC7A, math.clamp(z / 14, 0, 1))
	end)
	-- A cuff of cream.
	local cuff = {}
	for i = 0, 11 do
		local a = i / 12 * 2 * math.pi
		cuff[i + 1] = { math.cos(a) * 4.4, math.sin(a) * 4.4, 9.4 }
	end
	out:Add(Shape.tube(cuff, 1.5, { sides = 7, closed = true, smooth = 1, colour = Sweet.CREAM }))
	return Sweet.with(make, Sweet.lit(out, { deep = 0.5, calm = 0.8 }))
end

-- His sceptre is a spoon, 40 long, held at 0, the bowl up (+y).
local function sceptre(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, -13, 0 }, { 0, 0, 0 }, { 0, 17, 0 } }, function(t)
		return 1.3 - 0.4 * t
	end, { sides = 9, smooth = 1, colour = Sweet.GOLD })
	local bowl = Shape.lathe(
		{ { 0, -2 }, { 3.6, -1.4 }, { 5.6, 0.6 }, { 5, 0.8 }, { 3, -0.8 }, { 0, -1.2 } },
		{ sides = 20, smooth = 1, colour = Sweet.GOLD }
	)
	out:Add(bowl:Turn(90, 0, 0):Scale(1, 1.4, 1):Move(0, 24, 0))
	out:Add(
		Shape.slab(Shape.Outline.heart(6, 18), 1.8, { puff = 0.6, rings = 2, colour = Sweet.CHERRY }),
		0,
		-14,
		0
	)
	return Sweet.with(make, Sweet.lit(out, { deep = 0.5 }))
end

-- The plate he is served on. 92 across, he stands on its y = 0.
local function plate(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, -5 },
		{ 26, -5, true },
		{ 28, -3.6 },
		{ 44, 1.6 },
		{ 46, 2.6 },
		{ 45, 3.4 },
		{ 31, 0 },
		{ 0, 0 },
	}, {
		sides = 44,
		smooth = 1,
		colour = 0xFFFBF4,
	})
	out:Paint(function(x, _, z)
		local far = math.sqrt(x * x + z * z)
		return if far > 43 then Sweet.ROSE else 0xFFFBF4
	end)
	Sweet.lit(out, { deep = 0.45 })
	-- Caramel that has run down to him.
	local pool = {}
	for i = 0, 27 do
		local a = i / 28 * 2 * math.pi
		local r = 33 + 3 * math.sin(a * 5 + 1) + 1.6 * math.sin(a * 8)
		pool[i + 1] = { math.cos(a) * r, math.sin(a) * r }
	end
	out:Add(
		Sweet.lit(Shape.slab(pool, 1.6, { puff = 0.5, rings = 1, colour = 0xC0641E }), { deep = 0.3 })
			:Turn(-90, 0, 0)
			:Move(0, 0.8, 0)
	)
	return Sweet.with(make, out)
end

return Far.Recipes({
	["sugar/king"] = { landmark = true, make = king },
	["sugar/king_stern"] = { landmark = true, make = stern },
	["sugar/king_laugh"] = { landmark = true, make = laugh },
	["sugar/king_crown"] = { landmark = true, make = crown },
	["sugar/king_arm"] = arm,
	["sugar/king_sceptre"] = sceptre,
	["sugar/king_plate"] = plate,
	["sugar/cherry"] = cherry,
}, {}, {
	["sugar/king"] = 0.002,
	["sugar/king_crown"] = 0.004,
	["sugar/king_laugh"] = 0.003,
	["sugar/king_stern"] = 0.002,
})
