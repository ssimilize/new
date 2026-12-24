-- What the call tower makes (content/Works): the lullaby shell, three fanfares, the great dinner bell with its clapper and the
-- horn. Things for the hand are drawn 2 to 3 studs high, great ones about 8; all look to +z and stand on 0.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local BARK, CREAM, INK, GOLD = Bits.BARK, Bits.CREAM, Bits.INK, Bits.GOLD
local RED, BLUE, GREEN, PURPLE, WHITE = 0xFF4F6D, 0x37B4FF, 0x63D94A, 0x9A6BFF, 0xFFFFFF
local CORAL, BRASS, DEEP, SILVER = 0xFF7FA8, 0xFFC22E, 0xD9771C, 0xBCD0F0

local function toon(make, shape, extra, unit, line)
	local pieces = make.Craft.toon(
		Bits.trim(shape),
		{ unit = unit or 3, strokes = 0, shine = false, line = line or 0.1 }
	)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

local function ball(Shape, x, y, z, colour, detail)
	return Shape.ball(V(x, y, z), detail or 2):Soft(180):Paint(colour)
end

-- A round body turned on the lathe, its axis towards z: as round from the front as a fine ball, with fewer triangles.
local function orb(Shape, x: number, y: number, z: number, colour: number, sides: number?)
	local out = Shape.lathe({
		{ 0, -z / 2 },
		{ x * 0.36, -z * 0.35 },
		{ x / 2, 0 },
		{ x * 0.36, z * 0.35 },
		{ 0, z / 2 },
	}, { sides = sides or 14, colour = colour })
	out:Turn(90, 0, 0)
	return out:Scale(1, y / x, 1)
end

local function great(make)
	return { landmark = true, make = make }
end

return {
	-- A big spiral shell, its mouth to the side one holds to a sleeper's ear, in a nightcap of its own.
	["toon/made_shell"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 15 do
			local t = i / 15
			local a = -math.pi / 2 - (1 - t) * 4 * math.pi
			local r = 0.1 + 0.98 * t
			-- the small whorls stand out to the front, so that the spiral is seen
			points[i + 1] = { math.cos(a) * r - 0.1, 1.68 + math.sin(a) * r, (1 - t) * 0.55 }
		end
		table.insert(points, { 0.62, 0.66, 0.05 })
		local shell = Shape.tube(points, function(t)
			return 0.1 + 0.56 * t ^ 1.3
		end, { sides = 8, smooth = 1, cap = "flat", colour = CORAL })
		shell:Split(function(x, y)
			return math.sin(math.atan2(y - 1.68, x + 0.1) * 5) - 0.45
		end, CREAM)
		-- the lip, and the rosy inside one sings into
		local lip = {}
		for i = 1, 8 do
			local a = i / 8 * 2 * math.pi
			lip[i] = { 0.66, 0.68 + math.sin(a) * 0.62, 0.05 + math.cos(a) * 0.64 }
		end
		shell:Add(Shape.tube(lip, 0.17, { sides = 4, smooth = 1, closed = true, colour = CREAM }))
		-- little horns of the shell along its back
		for _, at in { { -1.55, 1.8 }, { -1.3, 0.95 } } do
			local x, y = at[1], at[2]
			local dx, dy = x + 0.1, y - 1.68
			local long = math.sqrt(dx * dx + dy * dy)
			shell:Add(Shape.tube({
				{ x + dx / long * 0.02, y + dy / long * 0.02, 0 },
				{ x + dx / long * 0.38, y + dy / long * 0.38, 0 },
			}, { 0.17, 0.03 }, { sides = 4, colour = CREAM }))
		end
		-- the nightcap
		shell:Add(
			Shape.tube(
				{ { -0.1, 2.88, 0 }, { -0.32, 3.34, 0 }, { -0.85, 3.42, 0 }, { -1.3, 2.98, 0.08 } },
				function(t)
					return 0.52 - 0.43 * t
				end,
				{ sides = 7, smooth = 1, colour = BLUE }
			)
		)
		shell:Add(ball(Shape, 1.12, 0.3, 1.05, WHITE, 2):Turn(0, 0, 14), -0.12, 2.86, 0)
		shell:Add(ball(Shape, 0.42, 0.42, 0.42, WHITE, 2), -1.34, 2.9, 0.08)
		-- the rosy inside, seen as the mouth turns to whoever looks
		local inside = Bits.disc(Shape, 1.08, 1.0, 0xD6336C, 14):Turn(0, 90, 0):Move(0.7, 0.68, 0.05)
		shell:Move(0.25, 0.16, 0):Turn(0, -30, 0):Scale(0.85)
		inside:Move(0.25, 0.16, 0):Turn(0, -30, 0):Scale(0.85)
		return toon(make, shell, inside, 2, 0.065)
	end,

	-- Three golden trumpets tied into a fan on a purple cushion; somebody has had enough and put a cork in the middle one.
	["toon/made_fanfares"] = function(make)
		local Shape = make.Shape
		local function trumpet(long: number)
			local horn = Shape.lathe({
				{ 0.2, 0 },
				{ 0.11, 0.14 },
				{ 0.12, long - 0.8 },
				{ 0.24, long - 0.34 },
				{ 0.62, long - 0.04 },
				{ 0.55, long + 0.07 },
				{ 0, long - 0.22 },
			}, { sides = 8, colour = BRASS })
			horn:Split(function(x, y, z)
				return math.min(y - (long - 0.2), 0.52 - math.sqrt(x * x + z * z))
			end, DEEP)
			return horn
		end
		local fan = Shape.lathe(
			{ { 0.85, 0 }, { 1.1, 0.24 }, { 0.9, 0.48 }, { 0, 0.56 } },
			{ sides = 12, colour = PURPLE }
		)
		fan:Add(trumpet(2.3):Turn(0, 0, 36), -0.22, 0.4, 0.14)
		fan:Add(trumpet(2.3):Turn(0, 0, -36), 0.22, 0.4, 0.14)
		fan:Add(trumpet(2.65), 0, 0.42, -0.16)
		fan:Add(Shape.tube({ { 0, 2.82, -0.16 }, { 0, 3.3, -0.16 } }, { 0.24, 0.32 }, {
			sides = 9,
			cap = "flat",
			colour = 0xC98A4B,
		}))
		-- the ribbon that holds them
		fan:Add(
			Shape.lathe({ { 0.4, 0 }, { 0.5, 0.16 }, { 0.38, 0.34 } }, { sides = 10, colour = RED }),
			0,
			0.66,
			-0.02
		)
		for _, side in { -1, 1 } do
			fan:Add(
				Shape.slab(
					{ { 0, -0.07 }, { 0.5, -0.26 }, { 0.56, 0.2 }, { 0, 0.08 } },
					0.2,
					{ colour = RED }
				)
					:Scale(side, 1, 1),
				side * 0.08,
				0.92,
				0.52
			)
			fan:Add(
				Shape.tube(
					{ { side * 0.08, 0.85, 0.48 }, { side * 0.26, 0.5, 0.72 }, { side * 0.5, 0.16, 0.86 } },
					0.1,
					{ sides = 5, smooth = 1, flat = 0.45, colour = RED }
				)
			)
		end
		fan:Add(ball(Shape, 0.3, 0.3, 0.26, GOLD, 1), 0, 0.9, 0.56)
		-- two pennants hang from the outer ones
		local badges = Shape.new()
		for _, side in { -1, 1 } do
			local colour = if side < 0 then BLUE else GREEN
			local flag = Shape.slab(
				{ { -0.42, 0 }, { -0.42, -1.02 }, { 0, -0.76 }, { 0.42, -1.02 }, { 0.42, 0 } },
				0.1,
				{ colour = colour }
			)
			fan:Add(flag, side * 1.22, 1.66, 0.4)
			fan:Add(
				Shape.tube(
					{ { side * 0.72, 1.66, 0.34 }, { side * 1.7, 1.66, 0.4 } },
					0.075,
					{ sides = 5, cap = "round", colour = BARK }
				)
			)
			badges:Add(
				Bits.disc(Shape, 0.4, 0.4, if side < 0 then GOLD else WHITE, 10),
				side * 1.22,
				1.3,
				0.49
			)
		end
		return toon(make, fan:Scale(0.9), badges:Scale(0.9), 2, 0.065)
	end,

	-- A bell as big as a house between a giant fork and a giant spoon. Its clapper is made_dinnerbell_top.
	["toon/made_dinnerbell"] = great(function(make)
		local Shape = make.Shape
		local stand = Shape.lathe({
			{ 0, 5 },
			{ 1.25, 4.8 },
			{ 1.75, 3.9 },
			{ 2.1, 2.7 },
			{ 2.55, 2.05 },
			{ 2.85, 1.8 },
			{ 3.02, 2 },
			{ 2.65, 2.5 },
			{ 2.28, 3.5 },
			{ 2, 4.7 },
			{ 1.3, 5.45 },
			{ 0, 5.65 },
		}, { sides = 16, colour = BRASS })
		-- a tablecloth band round its hips: red and white checks
		stand:Split(function(_, y)
			return math.min(y - 2.75, 3.65 - y)
		end, RED)
		stand:Split(function(x, y, z)
			local check = math.sin(math.atan2(z, x) * 6) * math.sin((y - 2.75) * math.pi / 0.45)
			return math.min(y - 2.75, 3.65 - y, check)
		end, WHITE)
		local loop = {}
		for i = 1, 8 do
			local a = i / 8 * 2 * math.pi
			loop[i] = { 0, 6.05 + math.sin(a) * 0.55, math.cos(a) * 0.55 }
		end
		stand:Add(Shape.tube(loop, 0.17, { sides = 6, smooth = 1, closed = true, colour = DEEP }))
		stand:Add(
			Shape.tube(
				{ { -3.9, 6.2, 0 }, { 3.9, 6.2, 0 } },
				0.34,
				{ sides = 8, cap = "round", colour = BARK }
			)
		)
		-- the fork
		for _, side in { -1, 1 } do
			stand:Add(
				Shape.tube(
					{ { side * 3.9, 0, 0 }, { side * 3.9, 2.8, 0 }, { side * 3.9, 6.3, 0 } },
					{ 0.5, 0.3, 0.38 },
					{ sides = 8, smooth = 1, cap = "flat", colour = SILVER }
				)
			)
			stand:Add(
				Shape.lathe({ { 0.9, 0 }, { 0.75, 0.4 }, { 0, 0.55 } }, { sides = 10, colour = 0xC9B8E8 }),
				side * 3.9,
				0,
				0
			)
		end
		stand:Add(
			Shape.slab({
				{ -0.35, 6.1 },
				{ 0.35, 6.1 },
				{ 1.05, 6.9 },
				{ 1.05, 8.7 },
				{ 0.62, 8.7 },
				{ 0.55, 7.3 },
				{ 0.23, 7.3 },
				{ 0.21, 8.7 },
				{ -0.21, 8.7 },
				{ -0.23, 7.3 },
				{ -0.55, 7.3 },
				{ -0.62, 8.7 },
				{ -1.05, 8.7 },
				{ -1.05, 6.9 },
			}, 0.5, { round = 0.16, steps = 1, colour = SILVER }),
			-3.9,
			0,
			0
		)
		-- the spoon
		stand:Add(orb(Shape, 2.3, 2.9, 0.9, SILVER, 16), 3.9, 7.35, 0)
		local small = Shape.new()
		small:Add(Bits.disc(Shape, 1.35, 1.9, 0x93A8D6, 14, 0xE8F1FF), 3.9, 7.35, 0.47)
		small:Add(Bits.disc(Shape, 0.34, 0.6, WHITE, 8):Turn(0, 0, -24), 3.62, 7.75, 0.49)
		for i, at in { { -4.9, 0.9 }, { -2.9, 0.7 }, { 4.8, 1 }, { 3, 0.8 } } do
			small:Add(Bits.tuft(Shape, 0.9, GREEN, 3, i), at[1], 0, at[2])
		end
		return toon(make, stand, small, 6, 0.14)
	end),
	-- Swings about z and x; its middle is the origin, inside the bell at { 0, 4.5, 0 }. A drumstick on a rope.
	["toon/made_dinnerbell_top"] = great(function(make)
		local Shape = make.Shape
		local clapper = Shape.tube(
			{ { 0, 0.55, 0 }, { 0, -1.9, 0 } },
			0.16,
			{ sides = 6, cap = "round", colour = BARK }
		)
		-- the meat: fat below the rope, narrow towards the bone
		clapper:Add(Shape.lathe({
			{ 0, -3.55 },
			{ 0.42, -3.38 },
			{ 0.95, -2.75 },
			{ 0.98, -2.2 },
			{ 0.62, -1.7 },
			{ 0, -1.55 },
		}, { sides = 12, colour = 0xD9771C }))
		clapper:Add(Shape.tube({ { 0, -3.4, 0 }, { 0, -3.9, 0 } }, 0.22, { sides = 7, colour = CREAM }))
		for _, side in { -1, 1 } do
			clapper:Add(ball(Shape, 0.44, 0.44, 0.44, CREAM, 2), side * 0.2, -3.94, 0)
		end
		return toon(make, clapper, nil, 3, 0.11)
	end),

	-- One long note over nine lands: a horn so long that two snails carry it, one straining, one asleep on the job.
	["toon/made_horn"] = great(function(make)
		local Shape = make.Shape
		local horn = Shape.tube({
			{ -6.6, 4.1, 0 },
			{ -5.9, 2.9, 0 },
			{ -5.1, 2.35, 0 },
			{ -4.2, 2.2, 0 },
			{ -1.6, 2.15, 0 },
			{ 1, 2.15, 0 },
			{ 2.9, 2.5, 0 },
			{ 4, 3.4, 0 },
			{ 4.6, 4.6, 0 },
		}, function(t)
			return 0.24 + 0.82 * t ^ 1.6
		end, { sides = 8, smooth = 1, cap = "flat", colour = BRASS })
		horn:Split(function(x)
			return math.sin(x * 1.5 + 0.6) - 0.7
		end, RED)
		local bell = Shape.lathe({
			{ 1.02, -0.15 },
			{ 1.2, 0.8 },
			{ 1.62, 1.6 },
			{ 2.45, 2.25 },
			{ 2.6, 2.55 },
			{ 2.25, 2.6 },
			{ 0, 1.5 },
		}, { sides = 14, colour = BRASS })
		bell:Split(function(x, y, z)
			return math.min(y - 1.55, 2.2 - math.sqrt(x * x + z * z))
		end, DEEP)
		bell:Split(function(x, y, z)
			return math.min(y - 2.05, math.sqrt(x * x + z * z) - 2.22)
		end, RED)
		horn:Add(bell:Turn(30, 0, -30), 4.55, 4.5, 0)
		horn:Add(ball(Shape, 0.95, 0.95, 0.95, RED, 2), -6.62, 4.16, 0)
		-- the snails: shell under the horn, the head out to the front
		local small = Shape.new()
		for i, row in { { -3.9, 1.14, 1, PURPLE, 0xB8E05A }, { 1.35, 0.98, -1, 0xFF6FA8, 0x8FDB6A } } do
			local x, high, look, shellColour, skin = row[1], row[2], row[3], row[4], row[5]
			horn:Add(orb(Shape, high * 1.9, high * 1.8, high * 1.7, shellColour), x, high, -0.2)
			horn:Add(
				Shape.tube(
					{ { x, 0.32, -1.25 }, { x + look * 0.3, 0.4, 0.5 }, { x + look * 0.95, 0.55, 1.2 } },
					{ 0.22, 0.42, 0.45 },
					{ sides = 8, smooth = 1, colour = skin }
				)
			)
			local hx, hy, hz = x + look * 1.02, 0.9, 1.4
			horn:Add(ball(Shape, 1.15, 1.1, 0.95, skin, 2), hx, hy, hz)
			for _, side in { -1, 1 } do
				local ex, ey = hx + side * 0.34, hy + 1.02
				horn:Add(Shape.tube({ { hx + side * 0.25, hy + 0.3, hz }, { ex, ey, hz + 0.05 } }, 0.1, {
					sides = 5,
					colour = skin,
				}))
				local asleep = i == 2
				small:Add(
					ball(Shape, 0.56, 0.56, 0.5, if asleep then skin else WHITE, 2),
					ex,
					ey + 0.12,
					hz + 0.05
				)
				if asleep then
					small:Add(Bits.arc(Shape, 0.36, -0.13, 0.07, INK), ex, ey + 0.14, hz + 0.32)
				else
					small:Add(Bits.disc(Shape, 0.24, 0.28, INK, 10), ex - side * 0.04, ey + 0.1, hz + 0.32)
					small:Add(Bits.disc(Shape, 0.09, 0.09, WHITE, 6), ex - side * 0.08, ey + 0.17, hz + 0.34)
					small:Add(
						Bits.line(Shape, { { side * -0.2, -0.07 }, { side * 0.2, 0.07 } }, 0.08, INK),
						ex,
						ey + 0.34,
						hz + 0.31
					)
				end
			end
			if i == 1 then
				small:Add(Bits.disc(Shape, 0.5, 0.2, INK, 8), hx, hy - 0.14, hz + 0.49)
				small:Add(Bits.disc(Shape, 0.38, 0.07, WHITE, 6), hx, hy - 0.11, hz + 0.5)
			else
				small:Add(Bits.disc(Shape, 0.18, 0.2, INK, 9), hx, hy - 0.14, hz + 0.49)
			end
			for _, side in { -1, 1 } do
				small:Add(Bits.disc(Shape, 0.24, 0.16, Bits.CHEEK, 8), hx + side * 0.34, hy - 0.04, hz + 0.45)
			end
			-- the whirl of the shell, on the side the head leaves free
			local whirl = {}
			for k = 0, 11 do
				local a, r = k * 0.85, 0.05 + k * 0.045
				whirl[k + 1] = { math.cos(a) * r, math.sin(a) * r }
			end
			Bits.on(horn, Bits.line(Shape, whirl, 0.09, CREAM), x - look * 0.3, high + 0.05, small, 0.04)
		end
		for i, at in { { -5.6, 0.9 }, { -1.6, 0.7 }, { -0.7, -0.6 }, { 3.7, 0.4 } } do
			small:Add(Bits.tuft(Shape, 0.85, GREEN, 3, i), at[1], 0, at[2])
		end
		return toon(make, horn, small, 6, 0.13)
	end),
}
