--[[
	The land of the Pirate Sky: an island with palms and a cross in the sand, a mountain that is a capybara asleep, a lighthouse on a
	rock, clouds, the gold pieces of the floor, and the water that turns: a piece of the spout, 120 high, 60 to each side, about its middle.
	What stands has its ground on y = 0 and its front to +z.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)
local Deck = require(script.Parent.Parent.Deck)
local Skin = require(script.Parent.Parent.Skin)

local TAU = 2 * math.pi

-- A palm: a trunk of rings that leans, seven leaves, coconuts.
local function palm(Shape: any, high: number, lean: number): any
	local out = Shape.new()
	local top = { high * lean, high }
	local count = 7
	for i = 0, count - 1 do
		local t = i / count
		local x, y = top[1] * t ^ 1.7, high * t
		local r = 1.7 - 0.7 * t
		local ring = Shape.lathe(
			{ { r, 0 }, { r * 1.22, high / count, true }, { 0, high / count } },
			{ sides = 9, colour = if i % 2 == 0 then 0xB07A48 else 0x9A6238, open = true }
		):Outward()
		out:Add(ring:Turn(0, 0, -math.deg(math.atan(lean * 1.7 * t ^ 0.7))), x, y, 0)
	end
	for k = 0, 6 do
		local a = k / 7 * TAU
		local long = high * (0.52 + 0.08 * math.sin(k * 2.3))
		local line = Shape.Outline.smooth({
			{ 0, 0 },
			{ long * 0.3, 1.7 },
			{ long * 0.75, 1.5 },
			{ long, 0 },
			{ long * 0.75, -1.5 },
			{ long * 0.3, -1.7 },
		}, 2)
		local leaf = Shape.slab(line, 0.5, { puff = 0.3, rings = 1, colour = Deck.LEAF })
		leaf:Paint(function(x, y)
			return Shape.Colour.mix(
				if (x * 0.62 + math.abs(y) * 0.5) % 1 < 0.5 then 0x37B07A else 0x2C9A6C,
				0xA6E06A,
				math.clamp(x / long - 0.55, 0, 0.6)
			)
		end)
		leaf:Turn(-90, 0, 0):Warp(function(x, y, z)
			local u = x / long
			return x, y + long * (0.42 * u - 0.86 * u * u) - math.abs(z) * 0.3, z
		end)
		out:Add(leaf:Turn(0, math.deg(a), 0), top[1], top[2] + 0.4, 0)
	end
	for k = 0, 2 do
		local a = k / 3 * TAU + 0.5
		out:Add(
			Shape.ball(2.1, 2):Paint(0x6E4428),
			top[1] + math.cos(a) * 1.4,
			top[2] - 0.6,
			math.sin(a) * 1.4
		)
	end
	return Deck.lit(out, { deep = 0.5, calm = 0.75 })
end

local function island(make)
	local Shape = make.Shape
	local out =
		Shape.isle(30, 34, { top = Deck.SAND, side = 0xB07A5E, seed = 5, lip = 1.6, dome = 3, sides = 26 })
	-- Grass in the middle of the sand.
	out:Paint(function(x, _, z, _, ny, _, old)
		local far = math.sqrt((x + 6) ^ 2 + (z + 5) ^ 2) + 2 * math.sin(math.atan2(z, x) * 5)
		return if ny > 0.5 and far < 13 then 0x7CCB6A else old
	end)
	Deck.lit(out, { deep = 0.5 })
	local more = Shape.new()
	more:Add(palm(Shape, 30, 0.34), -10, 2.4, -6)
	more:Add(palm(Shape, 21, 0.3):Turn(0, 150, 0), -13, 2.4, -3)
	-- X marks the spot, a spade, and the hole somebody began at the wrong place.
	for _, a in { 45, -45 } do
		more:Add(
			Shape.box(Vector3.new(11, 0.5, 2.4), { round = 0.2, colour = Deck.RED }):Turn(0, a, 0),
			13,
			2.6,
			8
		)
	end
	more:Add(Shape.tube({ { 3, 1, 14 }, { 1.6, 11, 13 } }, 0.5, { sides = 6, colour = Deck.WOOD }))
	more:Add(
		Deck.lit(
			Shape.lathe(
				{ { 1.6, 0 }, { 3.6, 1.5 }, { 5, 0 } },
				{ sides = 14, smooth = 1, colour = 0xE9BE7C, open = true }
			)
		),
		2.4,
		2,
		15
	)
	more:Add(
		Shape.lathe({ { 0, 0.4 }, { 2.6, 0.7 } }, { sides = 12, colour = 0x7A4A30, open = true }),
		2.4,
		2,
		15
	)
	return Deck.with(make, out, more)
end

-- A mountain, 92 wide: he lay down here a thousand years ago, and nobody dares to wake him.
local function mountain(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ -16, 10, -4, 24 },
		{ 4, 9, -2, 20 },
		{ 24, 12, 2, 14 },
		{ 26, 9, 4, 12, 40, 6, 9, 10 },
		{ 17, 25, -4, 3.4 },
		{ 27, 26, 5, 3 },
		{ -36, 2, 0, 12 },
		{ 10, -2, 14, 8, 26, -4, 18, 7 },
	}, 1.6)
	local out = Skin.make(Shape, field, { detail = 10, centre = { 2, 6, 0 }, reach = 62, colour = 0xB27C58 })
	out:Paint(function(x, y, z, _, ny)
		local grass = ny * 9 + y * 0.42 + 2 * math.sin(x * 0.4 + z * 0.3)
		return if grass > 13
			then Shape.Colour.mix(0x6FC47A, 0xA8DD78, math.clamp((y - 20) / 16, 0, 1))
			else Shape.Colour.mix(0xB27C58, 0x8A5A66, math.clamp(0.3 - y / 40, 0, 1))
	end)
	Deck.lit(out, { deep = 0.55, calm = 0.7 })
	local more = Shape.new()
	local body = out:Clone()
	-- His eyes are shut, his nose is a cave.
	for _, x in { 25, 37 } do
		Deck.on(
			body,
			Deck.line(
				Shape,
				{ { -2.6, 0.5 }, { -1.2, -0.8 }, { 1.2, -0.8 }, { 2.6, 0.5 } },
				1,
				Deck.INK,
				true
			),
			x,
			if x == 25 then 17 else 14.6,
			more,
			0.6
		)
	end
	for _, x in { 36, 40.6 } do
		Deck.on(body, Deck.disc(Shape, 1.6, 2.2, Deck.INK, 10), x, 9.4, more, 0.5)
	end
	Deck.on(body, Deck.disc(Shape, 6, 3.4, Deck.CHEEK, 16), 26, 11, more, 0.5)
	more:Add(palm(Shape, 22, 0.24), 20, 25, 0)
	-- He, too, has an orange.
	local sun = Shape.ball(Vector3.new(13, 12, 13), 4):Paint(Deck.ORANGE)
	more:Add(Deck.lit(sun, { deep = 0.4 }), 27, 30, 3)
	return Deck.with(make, out, more)
end

local function lighthouse(make)
	local Shape = make.Shape
	local out =
		Shape.isle(13, 20, { top = 0x8CCB7A, side = 0xA8746A, seed = 9, lip = 1, dome = 2, sides = 18 })
	local tower = Shape.lathe(
		{ { 7, 0 }, { 5, 34, true }, { 6.4, 34, true }, { 6.4, 36, true }, { 0, 36 } },
		{ sides = 20, colour = 0xFFF6E4 }
	)
	for k = 0, 1 do
		Deck.band(tower, function(_, y)
			return y
		end, 6 + k * 14, 13 + k * 14, Deck.RED)
	end
	Deck.lit(out:Add(tower, 0, 1.4, 0), { deep = 0.5 })
	local more = Shape.new()
	local lamp = Shape.lathe({ { 3.6, 0 }, { 3.6, 6.4 } }, { sides = 14, colour = 0xFFF3A0, open = true })
		:Outward()
	more:Add(lamp:Calm(0.95), 0, 37.4, 0)
	more:Add(
		Deck.lit(
			Shape.lathe({ { 5.4, 0, true }, { 3.4, 3.4 }, { 0, 6 } }, { sides = 16, colour = Deck.RED }),
			{ deep = 0.4 }
		),
		0,
		43.6,
		0
	)
	more:Add(Deck.lit(Shape.ball(2, 2):Paint(Deck.GOLD)), 0, 50, 0)
	Deck.face(Shape, tower, more, {
		size = 2.8,
		apart = 2.2,
		y = 18,
		eyes = "shut",
		mouth = "oh",
		wide = 1.4,
		low = 3,
		points = 14,
		lift = 1.6,
	})
	more:Add(
		Deck.fill(Shape, Deck.round({ { -2, 0 }, { 2, 0 }, { 2, 5 }, { -2, 5 } }, 1.8, 3), Deck.DARK),
		0,
		1.6,
		6.9
	)
	return Deck.with(make, out, more)
end

local function cloud(make)
	local Shape = make.Shape
	local out = Shape.bunch({
		{ 0, 0, 0, 15 },
		{ -19, -3, 2, 11 },
		{ 19, -3, 0, 12 },
		{ -8, 7, -2, 11 },
		{ 9, 6, 2, 10 },
		{ 2, -5, 9, 10 },
		{ 31, -6, 0, 7 },
		{ -31, -6, 0, 7 },
	}, { detail = 5, colour = 0xFFE4D2 })
	out:Paint(function(_, y, _, _, ny)
		return Shape.Colour.mix(0xE88FA6, 0xFFF0DC, math.clamp(0.45 + y / 26 + ny * 0.3, 0, 1))
	end)
	return Deck.with(make, out:Calm(0.85))
end

-- ─── The floor ──────────────────────────────────────────────────────────────────────

-- Who is on the coin: him, of course. Laid in front of a disc of gold; `lift` studs before it.
local function head(Shape: any, size: number): any
	local out = Shape.new()
	local dark = 0xC8801E
	out:Add(Deck.fill(
		Shape,
		Deck.round({
			{ -size, -size * 0.8 },
			{ size, -size * 0.8 },
			{ size * 0.86, size },
			{ -size * 0.86, size },
		}, size * 0.6, 5),
		dark
	))
	for side = -1, 1, 2 do
		out:Add(Deck.disc(Shape, size * 0.44, size * 0.5, dark, 14), side * size * 0.66, size * 1.02, 0)
		out:Add(
			Deck.line(Shape, { { side * size * 0.32, 0 }, { side * size * 0.76, 0 } }, size * 0.14, 0xFFE48A),
			0,
			size * 0.36,
			0.3
		)
		out:Add(
			Deck.disc(Shape, size * 0.18, size * 0.28, 0xFFE48A, 10),
			side * size * 0.22,
			-size * 0.2,
			0.3
		)
	end
	local fruit = Deck.disc(Shape, size * 0.8, size * 0.72, 0xFF8A1E, 18)
	out:Add(fruit, 0, size * 1.3, 0.2)
	return out
end

local function coin(make)
	local Shape = make.Shape
	local count = 40
	local out = Shape.lathe({
		{ 0, -1.4 },
		{ 17.4, -1.4, true },
		{ 18, -2.4, true },
		{ 21.4, -2.4, true },
		{ 22, 0 },
		{ 21.4, 2.4, true },
		{ 18, 2.4, true },
		{ 17.4, 1.4, true },
		{ 0, 1.4 },
	}, { sides = count, colour = Deck.GOLD })
	out:Paint(function(x, y, z)
		local far = math.sqrt(x * x + z * z)
		return if far > 17.7
			then (if math.abs(y) < 2 then 0xE89A22 else 0xFFD75A)
			else Shape.Colour.mix(0xF2AE2A, 0xFFD04A, math.clamp(far / 17, 0, 1))
	end)
	Deck.lit(out, { deep = 0.35, calm = 0.8 })
	local more = Shape.new()
	for side = 0, 1 do
		local art = head(Shape, 7.4):Move(0, -2, 1.7)
		-- Pearls along the rim.
		for i = 0, 15 do
			local a = i / 16 * TAU
			art:Add(Deck.disc(Shape, 1.7, 1.7, 0xFFF0A8, 8), math.cos(a) * 14.8, math.sin(a) * 14.8, 1.6)
		end
		-- Below, the head is up for whoever flies here.
		more:Add(art:Turn(if side == 0 then 90 else -90, 0, 0))
	end
	return Deck.with(make, out:Plain("box"), more:Minor())
end

-- A coin with a hole in the middle, bent up a little where somebody flew through.
local function coin_open(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 13.4, -1.4, true },
		{ 17.4, -1.4, true },
		{ 18, -2.4, true },
		{ 21.4, -2.4, true },
		{ 22, 0 },
		{ 21.4, 2.4, true },
		{ 18, 2.4, true },
		{ 17.4, 1.4, true },
		{ 13.4, 1.4, true },
		{ 13.4, -1.4, true },
	}, { sides = 40, colour = Deck.GOLD, open = true }):Outward()
	out:Paint(function(x, _, z)
		local far = math.sqrt(x * x + z * z)
		return if far > 17.7 then 0xFFD75A elseif far < 13.6 then 0xFFF0A8 else 0xF6B634
	end)
	Deck.lit(out, { deep = 0.35, calm = 0.8 })
	local more = Shape.new()
	-- Its middle, in eight slices that stand up like the peel of an orange.
	for i = 0, 7 do
		local peel = Shape.slab(
			{ { -4.6, 0 }, { 4.6, 0 }, { 1.4, 8.4 }, { -1.4, 8.4 } },
			0.9,
			{ colour = 0xF6B634 }
		)
		more:Add(Deck.lit(peel, { deep = 0.4 }):Turn(24, 0, 0):Move(0, 1, 13.6):Turn(0, i * 45, 0))
	end
	return Deck.with(make, out, more)
end

-- ─── The spout ──────────────────────────────────────────────────────────────────────

-- A wave that runs round and round: deep at its foot, light where it is thin, white where it breaks, and it curls inwards.
local WATER = {
	{ -1, 0x1B74BC },
	{ -0.55, 0x2496D2 },
	{ 0, 0x3CBFE0 },
	{ 0.42, 0x7FE6EC },
	{ 0.62, 0xD9FBFA },
	{ 1, 0xFFFFFF },
}
local function tone(Shape, u)
	for i = 2, #WATER do
		if u <= WATER[i][1] then
			local from, to = WATER[i - 1], WATER[i]
			return Shape.Colour.mix(from[2], to[2], math.clamp((u - from[1]) / (to[1] - from[1]), 0, 1))
		end
	end
	return WATER[#WATER][2]
end

local ACROSS = { -1, -0.5, 0.05, 0.55, 1 }
local STEPS = 30

local function spout(make)
	local Shape = make.Shape
	local out, foam = Shape.new(), Shape.new()
	for k = 0, 1 do
		local wave = Shape.new()
		local paint, rings = {}, {}
		for i = 0, STEPS do
			local t = i / STEPS
			local a = k * math.pi + t * TAU * 0.6
			local wide = 13 * math.sin(math.pi * math.clamp(t, 0.012, 0.988)) ^ 0.55
			local ring = {}
			local function point(u, out_)
				local lip = if u > 0.9 then 1.5 * math.abs(math.sin(t * 27 + k)) else 0
				local thick = (1 - u * u) * 0.17 * wide + 0.35
				local r = 60 + 2 * math.sin(t * 9 + k) - 0.42 * wide * math.max(u, 0) ^ 2 + out_ * thick
				local n = wave:Vertex(math.cos(a) * r, -58 + 116 * t + wide * u + lip, math.sin(a) * r)
				-- Two lighter threads run along in it.
				local thread = math.abs(math.sin(t * 7 + u * 4 + k * 2)) ^ 6 * 0.45
				paint[n] = Shape.Colour.mix(tone(Shape, u), 0xBDF4F6, if u < 0.5 then thread else 0)
				table.insert(ring, n)
			end
			for _, u in ACROSS do
				point(u, -1)
			end
			for j = #ACROSS, 1, -1 do
				point(ACROSS[j], 1)
			end
			rings[i] = ring
		end
		local part
		for i = 1, STEPS do
			if i % 6 == 1 then -- the plain version: five boards one after another
				local a = k * math.pi + (i + 2.5) / STEPS * TAU * 0.6
				local along = Vector3.new(-math.sin(a) * 226, 116, math.cos(a) * 226).Unit
				local away = Vector3.new(math.cos(a), 0, math.sin(a))
				local up = away:Cross(along)
				part =
					wave:Part("box", { along.X, up.X, away.X, along.Y, up.Y, away.Y, along.Z, up.Z, away.Z })
			end
			local from, to = rings[i - 1], rings[i]
			for s = 1, #from do
				local n = s % #from + 1
				wave:Quad(from[s], from[n], to[n], to[s], 0xFFFFFF, Shape.SOFT, part)
			end
		end
		for _, i in { 0, STEPS } do
			local ring = rings[i]
			-- From its inner to its outer skin, step by step.
			for s = 1, #ACROSS - 1 do
				local a, b, c, d = ring[s], ring[s + 1], ring[#ring - s], ring[#ring + 1 - s]
				if i == 0 then
					wave:Quad(d, c, b, a, 0xFFFFFF, Shape.SOFT, part)
				else
					wave:Quad(a, b, c, d, 0xFFFFFF, Shape.SOFT, part)
				end
			end
		end
		wave:Touch():Outward()
		for i, n in wave.f do
			wave.c[i] = paint[n]
		end
		out:Add(wave:Calm(0.8))
		-- What it throws up.
		for i = 1, 5 do
			local t = i / 5.6
			local a = k * math.pi + t * TAU * 0.6 + 0.09
			local r = 52 - i % 2 * 5
			local size = 5.4 - i % 3 * 1.3
			foam:Add(
				Shape.ball(size, 2):Paint(0xF4FFFF):Calm(0.9):Minor(),
				math.cos(a) * r,
				-58 + 116 * t + 13 + i % 2 * 5,
				math.sin(a) * r
			)
		end
	end
	return Deck.with(make, out, foam)
end

return Far.Recipes(
	{
		["pirate/island"] = { landmark = true, make = island },
		["pirate/mountain"] = { landmark = true, make = mountain },
		["pirate/lighthouse"] = { landmark = true, make = lighthouse },
		["pirate/cloud"] = cloud,
		["pirate/coin"] = { landmark = true, make = coin },
		["pirate/coin_open"] = { landmark = true, make = coin_open },
		["pirate/spout"] = { landmark = true, make = spout },
	},
	{ "pirate/island", "pirate/lighthouse", { "pirate/cloud", 0.02 }, "pirate/coin" },
	{ ["pirate/mountain"] = 0.004 }
)
