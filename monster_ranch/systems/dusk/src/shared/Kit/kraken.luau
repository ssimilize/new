--[[
	The kraken: as wide as a village, soft as a cushion, and nobody ever hugs him. A copy of the giant of the Pirate Sky (systems/world_pirate, which is
	not in the open world), made lower and broader, for here he lies in the grass. Pieces for client/Figures/Kraken:
		head            the whole of him above the arms: mantle, brows, cheeks, eye sockets. 80 wide, 70 high; y = 0 where the arms begin, front +z
		sleepy, big, happy     his eyes, laid on the head in the same place         smile, open     his mouth
		hat             a captain's hat, much too small for him; y = 0 where it sits
		link            a piece of an arm along y, 11 wide, its suckers to +z; the next one stands 9 higher       tip     the last one, curled up
	and what he has with him: ball (22 across), shade (what falls has one), barrel (a seat), belt (for whoever may be hugged)
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Wood = require(script.Parent.Parent.Wood)

local TAU = 2 * math.pi
local TEAL, SUCKER, RED, GOLD = 0x25B9B4, 0xFFC2A6, 0xE0384C, 0xFFC234
local INK, MOUTH, TONGUE = 0x35203F, 0x8A2440, 0xFF8A8C
local EYE = { x = 16.5, y = 25 }

local HEAD = Skin.field({
	-- The face, as broad as a sofa.
	{ 0, 19, 2, 26 },
	{ -19, 15, 5, 18 },
	{ 19, 15, 5, 18 },
	-- The mantle: a cushion on top, a little too heavy, so that it hangs over to one side.
	{ 0, 36, -9, 27 },
	{ 5, 49, -17, 20 },
	{ 14, 58, -23, 11 },
	-- Brows: thin, high and round, for he means well.
	{ -24, 35, 18, 3, -13, 39.5, 21, 3.6 },
	{ 24, 35, 18, 3, 13, 39.5, 21, 3.6 },
	-- Cheeks.
	{ -31, 12, 16, 9 },
	{ 31, 12, 16, 9 },
	-- Where the arms begin.
	{ -22, 2, 8, 10 },
	{ 22, 2, 8, 10 },
	{ -9, 0, 17, 9 },
	{ 9, 0, 17, 9 },
	{ -20, 2, -14, 10 },
	{ 20, 2, -14, 10 },
	-- Eye sockets.
	{ -EYE.x, EYE.y, 30, -9 },
	{ EYE.x, EYE.y, 30, -9 },
}, 2.2)

local function skin(Shape: any, detail: number): any
	return Skin.make(Shape, HEAD, { detail = detail, centre = { 0, 30, 0 }, reach = 74, colour = TEAL })
end

local function head(make)
	local Shape = make.Shape
	local out = skin(Shape, 25)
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
			{ -13, 50, 6.4 },
			{ 4, 45, 4.2 },
			{ 17, 53, 5.6 },
			{ 0, 59, 4.4 },
			{ 27, 42, 5.2 },
			{ -28, 38, 4.4 },
			{ 14, 65, 3 },
		}
	do
		out:Split(function(x, y, z)
			local wave = 1 + 0.05 * math.sin(math.atan2(y - p[2], x - p[1]) * 3 + i)
			return if z > -14 then p[3] * wave - math.sqrt((x - p[1]) ^ 2 + (y - p[2]) ^ 2) else -1
		end, function(_, _, _, _, _, _, old)
			return Colour.mix(old, 0xFFA45C, 0.86)
		end)
	end
	Wood.lit(out, { deep = 0.55, calm = 0.8 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		Wood.on(out, Wood.disc(Shape, 12, 6.6, 0xFF9E90, 24), side * 31, 11.6, more, 0.3)
		Wood.on(out, Wood.disc(Shape, 3, 1.2, 0xFFD6CC, 12):Turn(0, 0, 24), side * 31 - 3, 13, more, 0.5)
		-- Freckles.
		for k = 0, 2 do
			Wood.on(
				out,
				Wood.disc(Shape, 1.5, 1.5, 0x178A9C, 10),
				side * (13.6 + k * 2.6),
				11.6 - (k % 2) * 2,
				more,
				0.3
			)
		end
	end
	-- A shine on the mantle.
	Wood.on(out, Wood.disc(Shape, 13, 5, 0xD6FFF4, 22):Turn(0, 0, 38), -14, 60, more, 0.35)
	Wood.on(out, Wood.disc(Shape, 3.4, 3, 0xD6FFF4, 14), -23, 49, more, 0.35)
	return Wood.with(make, out, more)
end

-- Eyes and mouths lie on the same skin, so they are made with it.
local function face(kind: string)
	return function(make)
		local Shape = make.Shape
		local body = skin(Shape, 11)
		local out = Shape.new()
		if kind == "smile" then
			Wood.on(
				body,
				Wood.line(Shape, {
					{ -6.6, 1.6 },
					{ -4.6, -1 },
					{ -1.6, -1 },
					{ 0, 0.9 },
					{ 1.6, -1 },
					{ 4.6, -1 },
					{ 6.6, 1.6 },
				}, 1.5, INK, true),
				0,
				12.6,
				out,
				0.9
			)
		elseif kind == "open" then
			local mouth = Wood.bowl(Shape, 17, 13.5, MOUTH, 28)
			mouth:Add(Wood.disc(Shape, 11, 7, TONGUE, 22), 0, -9.6, 0.25)
			Wood.on(body, mouth, 0, 16, out, 1.6)
		else
			for side = -1, 1, 2 do
				if kind == "happy" then
					local arc = {}
					for i = 0, 8 do
						local a = math.pi * (0.04 + 0.92 * i / 8)
						arc[i + 1] = { math.cos(a) * 7, math.sin(a) * 7 - 3 }
					end
					Wood.on(body, Wood.line(Shape, arc, 2.3, INK, true), side * EYE.x, EYE.y, out, 1.2)
				else
					-- An eyeball in its socket, a golden iris, a wide pupil that lies across like that of an octopus.
					local ball = Shape.ball(Vector3.new(17, 18, 9), 5):Paint(0xFFF8EC)
					ball:Paint(function(_, y)
						return Shape.Colour.mix(0xFFFDF6, 0xE8B8C8, math.clamp(y / 12 + 0.1, 0, 0.6))
					end)
					local eye = ball:Calm(0.9)
					local low = if kind == "sleepy" then -1.6 else 0
					eye:Add(Wood.disc(Shape, 12.4, 13.2, INK, 28), -side * 0.7, low, 4.5)
					local iris = Wood.disc(Shape, 11, 11.8, 0xFFC234, 28)
					iris:Paint(function(_, y)
						return Shape.Colour.mix(0xFFD65A, 0xE0641E, math.clamp(0.35 + y / 9, 0, 1))
					end)
					eye:Add(iris, -side * 0.7, low, 4.75)
					eye:Add(
						Wood.fill(
							Shape,
							Wood.round({ { -4, -2.3 }, { 4, -2.3 }, { 4, 2.3 }, { -4, 2.3 } }, 2.2, 4),
							INK
						),
						-side * 0.7,
						low,
						5
					)
					eye:Add(Wood.disc(Shape, 4, 4.4, 0xFFFFFF, 16), -2.6, low + 3.1, 5.3)
					eye:Add(Wood.disc(Shape, 1.9, 2, 0xFFFFFF, 10), 2.3, low - 3, 5.3)
					if kind == "sleepy" then
						-- Lids, half shut.
						local lid = Shape.ball(Vector3.new(18.4, 19.4, 10.8), 5):Paint(0x2BB6B4)
						Wood.cull(lid, function(_, y)
							return y < 1.2
						end)
						eye:Add(Wood.lit(lid, { deep = 0.5 }))
						eye:Add(Shape.tube({
							{ -9, 1.4, 1.6 },
							{ -5, 1.1, 5 },
							{ 0, 1, 6 },
							{ 5, 1.1, 5 },
							{ 9, 1.4, 1.6 },
						}, 0.6, { sides = 6, smooth = 3, colour = INK }))
					end
					Wood.on(body, eye, side * EYE.x, EYE.y, out, -1.6)
				end
			end
		end
		return Wood.with(make, out:Plain("ball"))
	end
end

-- Red, with a border of gold and a white feather; it was made for somebody smaller. 30 wide.
local function hat(make)
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(17, 17, 15), 4):Paint(RED):Move(0, 3.6, 0)
	Wood.lit(out, { deep = 0.5 })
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
						rim:Quad(before[i], now[i], now[n], before[n], Shape.Colour.of(RED), 0.4, 0)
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
	more:Add(Wood.lit(rim, { deep = 0.45 }))
	more:Add(Wood.lit(Shape.tube(edge, 0.95, { sides = 6, closed = true, colour = GOLD }), { deep = 0.4 }))
	-- An octopus of gold on the front, because he likes himself.
	local badge = Wood.disc(Shape, 5, 4.6, GOLD, 18)
	for k = -1.5, 1.5 do
		badge:Add(Wood.disc(Shape, 1.3, 3, GOLD, 10), k * 1.35, -2.6, 0)
	end
	for side = -1, 1, 2 do
		badge:Add(Wood.disc(Shape, 0.9, 1.1, RED, 10), side * 1.1, 0.2, 0.15)
	end
	more:Add(badge:Turn(-14, 0, 0), 0, 6.6, 12.6)
	-- A feather.
	local feather = Shape.slab(
		Shape.Outline.smooth({ { 0, 0 }, { 3, 5 }, { 2.4, 12 }, { -2, 17 }, { -3, 9 }, { -2, 3 } }, 3),
		0.9,
		{ puff = 0.4, rings = 1, colour = 0xFFF8EC }
	)
	more:Add(Wood.lit(feather, { deep = 0.4 }):Turn(0, 30, -34), 11, 8, -3)
	return Wood.with(make, out, more)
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
	}, { sides = 12, smooth = 1, colour = TEAL, open = true }):Outward()
	out:Paint(function(_, y, z)
		return Shape.Colour.mix(
			Shape.Colour.mix(0x1B93A6, 0x3CCFC0, math.clamp(0.6 + z / 14 + y / 60, 0, 1)),
			0xBFF7E6,
			math.clamp((z - 2.4) / 2.4, 0, 1) * 0.75
		)
	end)
	Wood.lit(out, { deep = 0.5, calm = 0.8 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		local cup = Shape.lathe(
			{ { 0.4, 0.2 }, { 1.45, 0.95 }, { 2, -0.5 } },
			{ sides = 8, smooth = 1, colour = SUCKER, open = true }
		)
		cup:Paint(function(x, _, z)
			return if x * x + z * z < 1.3 then 0xF08C82 else SUCKER
		end)
		more:Add(Wood.lit(cup, { deep = 0.35 }):Turn(90, side * 24, 0), side * 2.3, side * 1.6 + 1, 5)
	end
	return Wood.with(make, out:Plain("ball"), more)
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
	end, { sides = 12, smooth = 1, colour = TEAL })
	out:Paint(function(_, _, _, _, ny, nz)
		return Shape.Colour.mix(0x25A9B0, 0x3CCFC0, math.clamp(0.5 + nz * 0.5 + ny * 0.2, 0, 1))
	end)
	Wood.lit(out, { deep = 0.5, calm = 0.8 })
	return Wood.with(make, out:Plain("ball"))
end

-- A ball for the beach, 22 across: six wedges in three colours.
local function ball(make)
	local Shape = make.Shape
	local out = Shape.ball(22, 9):Paint(0xFFF8EC):Soft(180)
	out:Paint(function(x, y, z)
		if math.abs(y) > 10.2 then
			return 0xFFFFFF
		end
		return ({ RED, 0xFFF8EC, GOLD, 0xFFF8EC, 0x3A8EE0, 0xFFF8EC })[math.floor(
			(math.atan2(z, x) / TAU + 0.5) * 6
		) % 6 + 1]
	end)
	return Wood.with(make, Wood.lit(out, { deep = 0.4 }))
end

-- What falls from above has a shadow, 20 across.
local function shade(make)
	return {
		make.Craft.piece(
			Wood.disc(make.Shape, 20, 20, 0x2B3A66, 26):Turn(-90, 0, 0),
			"SmoothPlastic",
			{ transparency = 0.45, tile = false }
		),
	}
end

-- A barrel to stand on, 42 across, its lid at y = 7.8 above the middle.
local function barrel(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, -8 },
		{ 19, -8, true },
		{ 21, -3 },
		{ 21, 3 },
		{ 19.4, 7.8, true },
		{ 18, 7.8, true },
		{ 17.6, 6.8 },
		{ 0, 6.8 },
	}, { sides = 30, colour = 0xC98446 })
	out:Paint(function(x, _, z, _, ny)
		if ny > 0.7 then
			return if math.floor(x / 5) % 2 == 0 then 0xF2C184 else 0xE6AE6C
		end
		return if math.floor((math.atan2(z, x) / TAU + 0.5) * 15) % 2 == 0 then 0xC98446 else 0xB87338
	end)
	Wood.lit(out, { deep = 0.5 })
	for _, y in { -5.4, 4.8 } do
		local rim = {}
		for i = 0, 23 do
			local a = i / 24 * TAU
			rim[i + 1] = { math.cos(a) * 20.7, y, math.sin(a) * 20.7 }
		end
		out:Add(
			Wood.lit(
				Shape.tube(rim, 1.3, { sides = 6, closed = true, smooth = 1, colour = GOLD }),
				{ deep = 0.4 }
			)
		)
	end
	local anchor = Shape.tube({ { 0, 7, 0 }, { 0, -6, 0 } }, 0.9, { sides = 5, colour = 0x2F6FD0 })
	anchor:Add(
		Shape.tube(
			{ { -6, -1.6, 0 }, { -4, -6, 0 }, { 0, -7.6, 0 }, { 4, -6, 0 }, { 6, -1.6, 0 } },
			0.9,
			{ sides = 5, smooth = 2, colour = 0x2F6FD0 }
		)
	)
	anchor:Add(Shape.tube({ { -4, 3.6, 0 }, { 4, 3.6, 0 } }, 0.8, { sides = 5, colour = 0x2F6FD0 }))
	local eye = {}
	for i = 0, 9 do
		local a = i / 10 * TAU
		eye[i + 1] = { math.cos(a) * 2, 9 + math.sin(a) * 2, 0 }
	end
	anchor:Add(Shape.tube(eye, 0.7, { sides = 5, closed = true, colour = 0x2F6FD0 }))
	out:Add(anchor:Scale(1.2, 1.2, 0.5):Turn(-90, 0, 0):Move(0, 7, 0))
	return Wood.with(make, out)
end

-- A life belt for somebody as large as a hill, 60 across, on y = 0.
local function belt(make)
	local Shape = make.Shape
	local ring = {}
	for i = 0, 35 do
		local a = i / 36 * TAU
		ring[i + 1] = { math.cos(a) * 23, 6, math.sin(a) * 23 }
	end
	local out = Shape.tube(ring, 7, { sides = 14, closed = true, smooth = 1, colour = 0xFFF8EC })
	out:Paint(function(x, _, z)
		return if (math.atan2(z, x) / TAU * 4 + 4.25) % 1 < 0.5 then RED else 0xFFF8EC
	end)
	Wood.lit(out, { deep = 0.45 })
	local rope = {}
	for i = 0, 31 do
		local a = i / 32 * TAU
		rope[i + 1] = {
			math.cos(a) * (30.6 + 1.6 * math.cos(a * 8)),
			6 + math.sin(a * 8),
			math.sin(a) * (30.6 + 1.6 * math.cos(a * 8)),
		}
	end
	out:Add(
		Wood.lit(
			Shape.tube(rope, 0.8, { sides = 6, closed = true, smooth = 1, colour = 0xE9C388 }),
			{ deep = 0.4 }
		)
	)
	return Wood.with(make, out)
end

return Far.Recipes({
	["kraken/head"] = { landmark = true, make = head },
	["kraken/sleepy"] = face("sleepy"),
	["kraken/big"] = face("big"),
	["kraken/happy"] = face("happy"),
	["kraken/smile"] = face("smile"),
	["kraken/open"] = face("open"),
	["kraken/hat"] = hat,
	["kraken/link"] = link,
	["kraken/tip"] = tip,
	["kraken/ball"] = ball,
	["kraken/shade"] = shade,
	["kraken/barrel"] = { landmark = true, make = barrel },
	["kraken/belt"] = { landmark = true, make = belt },
}, {}, {
	["kraken/head"] = 0.003,
	["kraken/hat"] = 0.004,
	["kraken/sleepy"] = 0.004,
	["kraken/big"] = 0.004,
	["kraken/tip"] = 0.006,
})
