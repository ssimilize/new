--[[
	The kraken: as large as an island, soft as a cushion, and nobody ever hugs him. Pieces for client/Kraken.luau:
		kraken_head     the whole of him above the arms: a high mantle that leans back, brows, cheeks, eye sockets. 74 wide, 92 high; y = 0
		                where the arms begin, front +z
		kraken_sleepy, kraken_big, kraken_happy      his eyes, laid on the head in the same place
		kraken_smile, kraken_open                    his mouth
		kraken_hat      a captain's hat, much too small for him; y = 0 where it sits
		kraken_link     a piece of an arm along y, 11 wide, its suckers to +z; the next one stands 9 higher
		kraken_tip      the last piece, curled up like a fern
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Deck = require(script.Parent.Parent.Deck)
local Skin = require(script.Parent.Parent.Skin)

local TAU = 2 * math.pi
local EYE = { x = 16.5, y = 25 }

local HEAD = Skin.field({
	-- The face, broad and low.
	{ 0, 20, 2, 26 },
	{ -15, 15, 5, 17 },
	{ 15, 15, 5, 17 },
	-- The mantle: high, and a little too heavy, so that it leans back and to one side.
	{ 0, 46, -8, 25 },
	{ 3, 66, -15, 18 },
	{ 8, 80, -21, 10 },
	-- Brows.
	{ -20, 36, 21, 5, -9, 37.6, 24, 5 },
	{ 20, 36, 21, 5, 9, 37.6, 24, 5 },
	-- Cheeks.
	{ -26, 13, 17, 8.4 },
	{ 26, 13, 17, 8.4 },
	-- Where the arms begin.
	{ -20, 2, 8, 9 },
	{ 20, 2, 8, 9 },
	{ -8, 0, 17, 8 },
	{ 8, 0, 17, 8 },
	{ -18, 2, -12, 9 },
	{ 18, 2, -12, 9 },
	-- Eye sockets.
	{ -EYE.x, EYE.y, 30, -9 },
	{ EYE.x, EYE.y, 30, -9 },
}, 2.2)

local function skin(Shape: any, detail: number): any
	return Skin.make(Shape, HEAD, { detail = detail, centre = { 0, 30, 0 }, reach = 74, colour = Deck.TEAL })
end

local function head(make)
	local Shape = make.Shape
	local out = skin(Shape, 13)
	local Colour = Shape.Colour
	out:Paint(function(x, y, z)
		-- Darker on the back and the top, light where the face is.
		local base = Colour.mix(0x1B93A6, 0x3CCFC0, math.clamp(0.55 + z / 60 - y / 260, 0, 1))
		local face = math.clamp(1.25 - ((x / 27) ^ 2 + ((y - 14) / 15) ^ 2), 0, 1) * math.clamp(z / 12, 0, 1)
		return Colour.mix(base, 0xBFF7E6, face * 0.62)
	end)
	-- Spots on his mantle, large and small.
	for i, p in
		{
			{ -11, 62, 6.4 },
			{ 4, 55, 4.4 },
			{ 14, 66, 5.4 },
			{ -3, 74, 4.6 },
			{ 24, 50, 5.6 },
			{ -24, 47, 4.4 },
			{ 11, 82, 3 },
		}
	do
		out:Split(function(x, y, z)
			local wave = 1 + 0.12 * math.sin(math.atan2(y - p[2], x - p[1]) * 3 + i)
			return if z > -14 then p[3] * wave - math.sqrt((x - p[1]) ^ 2 + (y - p[2]) ^ 2) else -1
		end, function(_, _, _, _, _, _, old)
			return Colour.mix(old, 0x0F6E8C, 0.62)
		end)
	end
	Deck.lit(out, { deep = 0.55, calm = 0.8 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		Deck.on(out, Deck.disc(Shape, 12, 6.6, 0xFF9E90, 24), side * 27, 13.4, more, 0.3)
		Deck.on(out, Deck.disc(Shape, 3, 1.2, 0xFFD6CC, 12):Turn(0, 0, 24), side * 27 - 3, 14.8, more, 0.5)
		-- Freckles.
		for k = 0, 2 do
			Deck.on(
				out,
				Deck.disc(Shape, 1.5, 1.5, 0x178A9C, 10),
				side * (13.6 + k * 2.6),
				11.6 - (k % 2) * 2,
				more,
				0.3
			)
		end
	end
	-- A shine on the mantle.
	Deck.on(out, Deck.disc(Shape, 13, 5, 0xD6FFF4, 22):Turn(0, 0, 38), -13, 71, more, 0.35)
	Deck.on(out, Deck.disc(Shape, 3.4, 3, 0xD6FFF4, 14), -20.5, 62, more, 0.35)
	return Deck.with(make, out, more)
end

-- Eyes and mouths lie on the same skin, so they are made with it.
local function face(kind: string)
	return function(make)
		local Shape = make.Shape
		local body = skin(Shape, 11)
		local out = Shape.new()
		if kind == "smile" then
			Deck.on(
				body,
				Deck.line(Shape, {
					{ -6.6, 1.6 },
					{ -4.6, -1 },
					{ -1.6, -1 },
					{ 0, 0.9 },
					{ 1.6, -1 },
					{ 4.6, -1 },
					{ 6.6, 1.6 },
				}, 1.5, Deck.INK, true),
				0,
				12.6,
				out,
				0.9
			)
		elseif kind == "open" then
			local mouth = Deck.bowl(Shape, 17, 13.5, Deck.MOUTH, 28)
			mouth:Add(Deck.disc(Shape, 11, 7, Deck.TONGUE, 22), 0, -9.6, 0.25)
			Deck.on(body, mouth, 0, 16, out, 1.6)
		else
			for side = -1, 1, 2 do
				if kind == "happy" then
					local arc = {}
					for i = 0, 8 do
						local a = math.pi * (0.04 + 0.92 * i / 8)
						arc[i + 1] = { math.cos(a) * 7, math.sin(a) * 7 - 3 }
					end
					Deck.on(body, Deck.line(Shape, arc, 2.3, Deck.INK, true), side * EYE.x, EYE.y, out, 1.2)
				else
					-- An eyeball in its socket, a golden iris, a wide pupil that lies across like that of an octopus.
					local ball = Shape.ball(Vector3.new(17, 18, 9), 5):Paint(0xFFF8EC)
					ball:Paint(function(_, y)
						return Shape.Colour.mix(0xFFFDF6, 0xE8B8C8, math.clamp(y / 12 + 0.1, 0, 0.6))
					end)
					local eye = ball:Calm(0.9)
					local low = if kind == "sleepy" then -1.6 else 0
					eye:Add(Deck.disc(Shape, 12.4, 13.2, Deck.INK, 28), -side * 0.7, low, 4.5)
					local iris = Deck.disc(Shape, 11, 11.8, 0xFFC234, 28)
					iris:Paint(function(_, y)
						return Shape.Colour.mix(0xFFD65A, 0xE0641E, math.clamp(0.35 + y / 9, 0, 1))
					end)
					eye:Add(iris, -side * 0.7, low, 4.75)
					eye:Add(
						Deck.fill(
							Shape,
							Deck.round({ { -4, -2.3 }, { 4, -2.3 }, { 4, 2.3 }, { -4, 2.3 } }, 2.2, 4),
							Deck.INK
						),
						-side * 0.7,
						low,
						5
					)
					eye:Add(Deck.disc(Shape, 4, 4.4, 0xFFFFFF, 16), -2.6, low + 3.1, 5.3)
					eye:Add(Deck.disc(Shape, 1.9, 2, 0xFFFFFF, 10), 2.3, low - 3, 5.3)
					if kind == "sleepy" then
						-- Lids, half shut.
						local lid = Shape.ball(Vector3.new(18.4, 19.4, 10.8), 5):Paint(0x2BB6B4)
						Deck.cull(lid, function(_, y)
							return y < 1.2
						end)
						eye:Add(Deck.lit(lid, { deep = 0.5 }))
						eye:Add(Shape.tube({
							{ -9, 1.4, 1.6 },
							{ -5, 1.1, 5 },
							{ 0, 1, 6 },
							{ 5, 1.1, 5 },
							{ 9, 1.4, 1.6 },
						}, 0.6, { sides = 6, smooth = 3, colour = Deck.INK }))
					end
					Deck.on(body, eye, side * EYE.x, EYE.y, out, -1.6)
				end
			end
		end
		return Deck.with(make, out:Plain("ball"))
	end
end

-- Red, with a border of gold and a white feather; it was made for somebody smaller. 30 wide.
local function hat(make)
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(17, 17, 15), 4):Paint(Deck.RED):Move(0, 3.6, 0)
	Deck.lit(out, { deep = 0.5 })
	-- The brim: turned up at three sides.
	local rim, sides, rows = Shape.new(), 30, { 0.42, 0.72, 1 }
	local before, count = nil, 0
	local edge = {}
	for side = 1, -1, -2 do
		before = nil
		for r, t in rows do
			local now = {}
			for i = 0, sides - 1 do
				local a = i / sides * TAU
				local fold = 0.5 + 0.5 * math.cos(a * 3)
				local far = 15.5 * t * (1 - 0.2 * fold)
				now[i + 1] = rim:Vertex(
					math.sin(a) * far,
					0.4 + side * 0.55 + 10.5 * fold * t ^ 2.4,
					math.cos(a) * far * 0.92
				)
			end
			if before then
				for i = 1, sides do
					local n = i % sides + 1
					if side > 0 then
						rim:Quad(before[i], now[i], now[n], before[n], Shape.Colour.of(Deck.RED), 0.4, 0)
					else
						rim:Quad(now[i], before[i], before[n], now[n], Shape.Colour.of(0xB02440), 0.4, 0)
					end
				end
			end
			if side > 0 and r == #rows then
				for i = 1, sides do
					local v = now[i]
					edge[i] = { rim.x[v], rim.y[v] - 0.5, rim.z[v] }
				end
			end
			before = now
			count += 1
		end
	end
	local more = Shape.new()
	more:Add(Deck.lit(rim, { deep = 0.45 }))
	more:Add(
		Deck.lit(Shape.tube(edge, 0.95, { sides = 6, closed = true, colour = Deck.GOLD }), { deep = 0.4 })
	)
	-- An octopus of gold on the front, because he likes himself.
	local badge = Deck.disc(Shape, 5, 4.6, Deck.GOLD, 18)
	for k = -1.5, 1.5 do
		badge:Add(Deck.disc(Shape, 1.3, 3, Deck.GOLD, 10), k * 1.35, -2.6, 0)
	end
	for side = -1, 1, 2 do
		badge:Add(Deck.disc(Shape, 0.9, 1.1, Deck.RED, 10), side * 1.1, 0.2, 0.15)
	end
	more:Add(badge:Turn(-14, 0, 0), 0, 6.6, 12.6)
	-- A feather.
	local feather = Shape.slab(
		Shape.Outline.smooth({ { 0, 0 }, { 3, 5 }, { 2.4, 12 }, { -2, 17 }, { -3, 9 }, { -2, 3 } }, 3),
		0.9,
		{ puff = 0.4, rings = 1, colour = 0xFFF8EC }
	)
	more:Add(Deck.lit(feather, { deep = 0.4 }):Turn(0, 30, -34), 11, 8, -3)
	return Deck.with(make, out, more)
end

-- One piece of an arm: thick in its middle, so that the chain of them stays round when it bends.
local function link(make)
	local Shape = make.Shape
	-- Open at both ends: they are inside of its neighbours, and there are a hundred of it.
	local out = Shape.lathe({
		{ 2.8, -6 },
		{ 5.1, -3.2 },
		{ 5.6, 0.6 },
		{ 5.2, 4.4 },
		{ 3.2, 7.9 },
	}, { sides = 12, smooth = 1, colour = Deck.TEAL, open = true }):Outward()
	out:Paint(function(_, y, z)
		return Shape.Colour.mix(
			Shape.Colour.mix(0x1B93A6, 0x3CCFC0, math.clamp(0.6 + z / 14 + y / 60, 0, 1)),
			0xBFF7E6,
			math.clamp((z - 2.4) / 2.4, 0, 1) * 0.75
		)
	end)
	Deck.lit(out, { deep = 0.5, calm = 0.8 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		local cup = Shape.lathe(
			{ { 0.4, 0.2 }, { 1.45, 0.95 }, { 2, -0.5 } },
			{ sides = 8, smooth = 1, colour = Deck.SUCKER, open = true }
		)
		cup:Paint(function(x, _, z)
			return if x * x + z * z < 1.3 then 0xF08C82 else Deck.SUCKER
		end)
		more:Add(Deck.lit(cup, { deep = 0.35 }):Turn(90, side * 24, 0), side * 2.3, side * 1.6 + 1, 5)
	end
	return Deck.with(make, out:Plain("ball"), more)
end

-- The end of an arm: it curls towards +z like a fern.
local function tip(make)
	local Shape = make.Shape
	local points, turns = {}, 13
	local y, z, a = -3, 0, 0
	for i = 0, turns do
		points[i + 1] = { 0, y, z }
		local step = 4.4 * (1 - 0.055 * i)
		y += math.cos(a) * step
		z += math.sin(a) * step
		a += 0.1 + 0.05 * i
	end
	local out = Shape.tube(points, function(t)
		return 4.9 * (1 - t) ^ 0.7 * 0.86 + 1
	end, { sides = 12, smooth = 1, colour = Deck.TEAL })
	out:Paint(function(_, _, _, _, ny, nz)
		return Shape.Colour.mix(0x25A9B0, 0x3CCFC0, math.clamp(0.5 + nz * 0.5 + ny * 0.2, 0, 1))
	end)
	Deck.lit(out, { deep = 0.5, calm = 0.8 })
	return Deck.with(make, out:Plain("ball"))
end

return Far.Recipes({
	["pirate/kraken_head"] = { landmark = true, make = head },
	["pirate/kraken_sleepy"] = face("sleepy"),
	["pirate/kraken_big"] = face("big"),
	["pirate/kraken_happy"] = face("happy"),
	["pirate/kraken_smile"] = face("smile"),
	["pirate/kraken_open"] = face("open"),
	["pirate/kraken_hat"] = hat,
	["pirate/kraken_link"] = link,
	["pirate/kraken_tip"] = tip,
}, {}, {
	["pirate/kraken_head"] = 0.003,
	["pirate/kraken_hat"] = 0.004,
	["pirate/kraken_sleepy"] = 0.004,
	["pirate/kraken_big"] = 0.004,
	["pirate/kraken_tip"] = 0.006,
})
