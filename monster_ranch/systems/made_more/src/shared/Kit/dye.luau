-- What the dye tub makes (content/Works): a pot of dye, war paint for three, the paint fountain and the new colour for the hill.
-- At the end what is seen once one of them is used (system work): war paint on a face, and the new colour growing on a ranch.
-- Things for the hand are drawn 2 to 3 studs high, great ones about 8; all look to +z and stand on 0.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local BARK, CREAM, INK, GOLD = Bits.BARK, Bits.CREAM, Bits.INK, Bits.GOLD
local RED, YELLOW, BLUE, GREEN = 0xFF4F6D, 0xFFD23F, 0x37B4FF, 0x63D94A
local MAGENTA, PINK, TURQUOISE, WHITE = 0xFF4FA3, 0xFF7EC2, 0x22D3BE, 0xFFFFFF

-- raw: keep what lies inside other boxes (a slanted body is not as large as the box around it).
local function toon(make, shape, extra, unit, line, raw)
	local pieces = make.Craft.toon(
		if raw then shape else Bits.trim(shape),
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

-- A short flat stroke facing +z: two triangles.
local function bar(Shape, long: number, thick: number, colour: number)
	local out = Shape.new()
	local a = out:Vertex(-long / 2, thick / 2, 0)
	local b = out:Vertex(-long / 2, -thick / 2, 0)
	local c = out:Vertex(long / 2, -thick / 2, 0)
	local d = out:Vertex(long / 2, thick / 2, 0)
	out:Triangle(a, b, c, colour, -1, 0)
	out:Triangle(a, c, d, colour, -1, 0)
	return out:Calm(0.95):Minor()
end

local function great(make)
	return { landmark = true, make = make }
end

-- A mound of paint with drops of different length running down over an edge at height y, lying outside what it covers.
local function spill(Shape, into, radius: number, y: number, colour: number, drops: number, long: number)
	local hem = Shape.lathe({
		{ 0, 0.34 },
		{ radius * 0.8, 0.3 },
		{ radius * 1.04, 0.08 },
		{ radius * 1.06, -0.12 },
		{ radius * 0.96, -0.2 },
	}, { sides = drops * 4, colour = colour })
	hem:Warp(function(x, h, z)
		if h < -0.05 then
			local a = math.atan2(z, x)
			local wave = 0.5 + 0.5 * math.cos((a - 1.2566) * drops)
			local r = math.max(math.sqrt(x * x + z * z), 1e-6)
			local out = radius * (if r < radius then 1.08 else 1.14)
			h -= wave * wave * long * (0.75 + 0.25 * math.sin(math.floor((a + 3) * drops / 6.283) * 2.6))
			x, z = x / r * out, z / r * out
		end
		return x, h, z
	end)
	into:Add(hem, 0, y, 0)
end

local shapes = {
	-- A plump blue pot heaped with pink, a paw print on its belly (somebody dipped in first), the brush leaning on it.
	["toon/made_dye"] = function(make)
		local Shape = make.Shape
		local pot = Shape.lathe(
			{ { 0.82, 0 }, { 1.02, 0.22 }, { 1.1, 0.75 }, { 1.04, 1.3 }, { 0.98, 1.55 } },
			{ sides = 14, colour = BLUE }
		)
		spill(Shape, pot, 1.04, 1.6, MAGENTA, 5, 0.62)
		pot:Add(
			Shape.tube({ { 0, 1.75, 0 }, { -0.05, 2.2, 0 }, { 0.15, 2.45, 0 }, { 0.45, 2.4, 0 } }, function(t)
				return 0.46 - 0.38 * t
			end, { sides = 7, smooth = 1, colour = MAGENTA })
		)
		-- The brush: its end on the ground, leaning on the pot, the hair loaded with paint.
		pot:Add(
			Shape.tube(
				{ { 1.85, 0.14, 0.35 }, { 1.36, 1.6, 0.32 } },
				0.14,
				{ sides = 6, cap = "round", colour = YELLOW }
			)
		)
		pot:Add(
			Shape.tube(
				{ { 1.38, 1.55, 0.32 }, { 1.25, 1.93, 0.31 } },
				0.2,
				{ sides = 7, cap = "flat", colour = 0xAEB9D6 }
			)
		)
		pot:Add(Shape.tube({ { 1.26, 1.9, 0.31 }, { 1.13, 2.28, 0.3 }, { 1.12, 2.62, 0.3 } }, function(t)
			return 0.21 + 0.13 * math.sin(t * math.pi) - 0.17 * t
		end, { sides = 7, smooth = 2, colour = MAGENTA }))
		local print = Shape.new()
		print:Add(Bits.disc(Shape, 0.56, 0.44, WHITE, 12), 0, 0, 0)
		for i, at in { { -0.36, 0.22 }, { -0.14, 0.4 }, { 0.14, 0.4 }, { 0.36, 0.22 } } do
			print:Add(Bits.disc(Shape, 0.19, 0.23, WHITE, 8):Turn(0, 0, (2.5 - i) * 16), at[1], at[2], 0)
		end
		local small = Bits.on(pot, print:Turn(0, 0, 14), -0.2, 0.48, Shape.new(), 0.05)
		return toon(make, pot, small, 2, 0.07)
	end,

	-- Three little pots that already wear it: one growls, one shouts, one sticks out its tongue.
	["toon/made_paint"] = function(make)
		local Shape = make.Shape
		local pots, faces = Shape.new(), Shape.new()
		-- x, z, size, lean, colour, stripes, feather's tip, mood
		for _, row in
			{
				{ -1.28, 0.2, 0.94, 7, RED, WHITE, YELLOW, "grump" },
				{ 0, -0.12, 1.14, 0, YELLOW, RED, BLUE, "laugh" },
				{ 1.28, 0.2, 0.94, -7, BLUE, WHITE, RED, "tongue" },
			}
		do
			local x, z, size, lean, colour, stripe, tip, mood =
				row[1], row[2], row[3], row[4], row[5], row[6], row[7], row[8]
			local pot = Shape.lathe(
				{ { 0.47, 0 }, { 0.66, 0.4 }, { 0.62, 0.94 }, { 0.54, 1.12 }, { 0.68, 1.26 } },
				{ sides = 10, colour = colour }
			)
			pot:Add(
				Shape.lathe({ { 0.56, 0 }, { 0.46, 0.26 }, { 0, 0.4 } }, { sides = 10, colour = colour }),
				0,
				1.24,
				0
			)
			local feather = Shape.slab({
				{ 0, 0 },
				{ 0.23, 0.34 },
				{ 0.26, 0.8 },
				{ 0, 1.16 },
				{ -0.21, 0.86 },
				{ -0.19, 0.34 },
			}, 0.14, { colour = WHITE })
			feather:Split(function(_, y)
				return y - 0.66
			end, tip)
			pot:Add(feather:Turn(0, 0, lean * 2), 0, 1.45, -0.05)
			local face = Shape.new()
			local drawn = Shape.new()
			for _, side in { -1, 1 } do
				drawn:Add(Bits.eye(Shape, 0.28, { bead = true }), side * 0.2, 0.06, 0)
				-- brows: down to the middle for a growl, raised otherwise
				local tilt = if mood == "grump" then side * 26 else side * -16
				drawn:Add(bar(Shape, 0.27, 0.075, INK):Turn(0, 0, tilt), side * 0.2, 0.3, 0.02)
				for i = 0, 1 do
					drawn:Add(
						bar(Shape, 0.24, 0.07, stripe):Turn(0, 0, side * 24),
						side * 0.37,
						-0.15 - i * 0.12,
						0
					)
				end
			end
			if mood == "laugh" then
				drawn:Add(Bits.mouth(Shape, 0.34, 0.27, { teeth = true }), 0, -0.13, 0)
			elseif mood == "grump" then
				drawn:Add(Bits.disc(Shape, 0.34, 0.16, INK, 8), 0, -0.23, 0)
				drawn:Add(bar(Shape, 0.24, 0.055, WHITE), 0, -0.21, 0.012)
			else
				drawn:Add(Bits.disc(Shape, 0.3, 0.08, INK, 8), 0, -0.16, 0)
				drawn:Add(Bits.disc(Shape, 0.2, 0.26, PINK, 9), 0.04, -0.29, 0.012)
			end
			Bits.on(pot, drawn, 0, 0.68, face, 0.04)
			pots:Add(pot:Scale(size), x, 0, z)
			faces:Add(face:Scale(size), x, 0, z)
		end
		return toon(make, pots, faces, 2, 0.065)
	end,

	-- A striped post with a bowl on top: four thick arches of paint to run under, a puddle where each lands, a beach ball
	-- dancing on the jet, and paw prints in the wrong colours walking away.
	["toon/made_fountain"] = great(function(make)
		local Shape = make.Shape
		local fountain = Shape.lathe(
			{ { 2.1, 0 }, { 2.45, 0.45 }, { 2.4, 0.95 }, { 2.05, 1.05 }, { 1.85, 0.6 } },
			{ sides = 12, colour = 0xE4D8F7 }
		)
		local pool = ball(Shape, 3.9, 0.45, 3.9, BLUE, 2)
		pool:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 2 + math.sqrt(x * x + z * z) * 2.2)
		end, MAGENTA)
		fountain:Add(pool, 0, 0.72, 0)
		local post = Shape.lathe({
			{ 0.95, 0.6 },
			{ 0.6, 1.3 },
			{ 0.55, 2.4 },
			{ 0.55, 3.5 },
			{ 0.7, 4.3 },
			{ 1.6, 4.85 },
			{ 1.65, 5.2 },
			{ 1.3, 5.3 },
		}, { sides = 10, colour = WHITE })
		post:Split(function(x, y, z)
			return math.sin(math.atan2(z, x) * 3 + y * 2.4) - 0.1
		end, 0xFF8A3D)
		fountain:Add(post)
		for i, colour in { RED, YELLOW, BLUE, GREEN } do
			local a = math.pi / 4 + (i - 1) * math.pi / 2
			local c, d = math.cos(a), math.sin(a)
			local points = {}
			for j, at in
				{
					{ 0.9, 5.15 },
					{ 1.6, 5.95 },
					{ 2.55, 6.15 },
					{ 3.35, 5.55 },
					{ 3.95, 4.3 },
					{ 4.28, 2.45 },
					{ 4.4, 0.25 },
				}
			do
				points[j] = { c * at[1], at[2], d * at[1] }
			end
			fountain:Add(Shape.tube(points, function(t)
				return 0.36 + 0.2 * t * t
			end, { sides = 6, smooth = 1, colour = colour }))
			fountain:Add(
				Shape.lathe({ { 1.1, 0 }, { 0.85, 0.28 }, { 0, 0.4 } }, { sides = 11, colour = colour }),
				c * 4.35,
				0,
				d * 4.35
			)
		end
		fountain:Add(Shape.tube({ { 0, 5.1, 0 }, { 0, 6.6, 0 } }, function(t)
			return 0.62 - 0.36 * t
		end, { sides = 8, colour = MAGENTA }))
		local beach = Shape.lathe({
			{ 0, -0.93 },
			{ 0.66, -0.66 },
			{ 0.93, 0 },
			{ 0.66, 0.66 },
			{ 0, 0.93 },
		}, { sides = 12, colour = WHITE, soft = 180 })
		beach:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 3)
		end, RED)
		fountain:Add(beach:Turn(16, 0, -18), 0, 7.3, 0)
		local small = Shape.new()
		small:Add(ball(Shape, 0.55, 0.3, 0.55, YELLOW, 1), 0.3, 8.14, 0.28)
		-- prints of somebody who ran through: yellow from one puddle, turning green on the way
		for i, at in { { 2.2, 3.85 }, { 1.35, 4.4 }, { 0.55, 4.05 }, { -0.25, 4.6 } } do
			local colour = if i < 3 then YELLOW else GREEN
			local print = Bits.disc(Shape, 0.52, 0.46, colour, 10)
			for j = -1, 1 do
				print:Add(Bits.disc(Shape, 0.2, 0.2, colour, 7), -0.35, -j * 0.24, 0)
			end
			small:Add(print:Turn(-90, 0, 0), at[1], 0.03, at[2])
		end
		return toon(make, fountain, small, 6, 0.14)
	end),

	-- The hill, half done: a bucket tipped over it pours pink down like icing. One tree is turquoise already, one still
	-- green, and a sheep that did not get out of the way is pink on top.
	["toon/made_hillcolour"] = great(function(make)
		local Shape = make.Shape
		local profile = { { 4.5, 0 }, { 4.32, 1 }, { 3.75, 2.2 }, { 2.75, 3.35 }, { 1.5, 4.1 }, { 0, 4.4 } }
		local hill = Shape.lathe(profile, { sides = 18, colour = GREEN })
		local function wide(h: number): number
			for i = 2, #profile do
				local a, b = profile[i - 1], profile[i]
				if h <= b[2] then
					return a[1] + (b[1] - a[1]) * math.clamp((h - a[2]) / (b[2] - a[2]), 0, 1)
				end
			end
			return 0
		end
		-- the poured pink: it lies on the hill, and its hem hangs in long tongues
		local cap = Bits.open(
			Shape,
			{ { 0, 4.55 }, { 1.62, 4.25 }, { 2.9, 3.48 }, { 3.56, 2.75 }, { 3.84, 2.35 } },
			PINK,
			24
		)
		cap:Warp(function(x, h, z)
			if h < 2.6 then
				local a = math.atan2(z, x)
				local wave = 0.5 + 0.5 * math.cos((a - 1.309) * 6)
				h -= wave * wave * (1 + 0.45 * math.sin(math.floor((a + 3) * 6 / 6.283) * 2.3))
				local r = wide(h) + 0.14
				local now = math.max(math.sqrt(x * x + z * z), 1e-6)
				x, z = x / now * r, z / now * r
			end
			return x, h, z
		end)
		hill:Add(cap)
		-- the bucket, tipped, and what runs out of it
		local bucket = Shape.lathe(
			{ { 0.95, 0 }, { 1.1, 0.9 }, { 1.2, 1.75 }, { 1.34, 1.85 }, { 1.15, 1.95 } },
			{ sides = 12, colour = YELLOW }
		)
		bucket:Add(ball(Shape, 2.3, 0.7, 2.3, PINK, 2), 0, 1.86, 0)
		bucket:Add(
			Shape.tube(
				{ { -1.15, 1.6, 0.05 }, { -0.9, 2.75, 0.3 }, { 0.3, 2.9, 0.4 }, { 1.15, 1.6, 0.05 } },
				0.11,
				{
					sides = 5,
					smooth = 1,
					colour = 0x8D99BD,
				}
			)
		)
		bucket:Add(ball(Shape, 1.05, 0.85, 0.3, WHITE, 2), 0, 0.85, 1.06)
		hill:Add(bucket:Turn(0, 0, 118), 2.35, 6.75, 0)
		hill:Add(Shape.tube({ { 0.85, 5.95, 0 }, { 0.1, 5.5, 0 }, { -0.2, 4.2, 0 } }, function(t)
			return 0.72 + 0.28 * t
		end, { sides = 7, smooth = 1, colour = PINK }))
		-- the two trees
		for _, tree in { { 3.25, 2.4, 1.35, TURQUOISE, 1.15 }, { -3.55, 2, 1.3, 0x3FBF3A, 1 } } do
			local x, from, z, colour, size = tree[1], tree[2], tree[3], tree[4], tree[5]
			hill:Add(
				Shape.tube(
					{ { x, from - 0.6, z }, { x * 1.02, from + 1.4 * size, z } },
					0.24,
					{ sides = 6, colour = BARK }
				)
			)
			hill:Add(
				ball(Shape, 1.8 * size, 1.95 * size, 1.8 * size, colour, 2),
				x * 1.02,
				from + 2.05 * size,
				z
			)
		end
		-- the sheep at the paint line
		local wool = Shape.new()
		for _, puff in { { 0, 0, 0, 1.45 }, { -0.55, -0.05, -0.1, 1.05 }, { 0.55, -0.08, -0.1, 1.05 } } do
			wool:Add(ball(Shape, puff[4], puff[4] * 0.95, puff[4], CREAM, 2), puff[1], puff[2], puff[3])
		end
		wool:Split(function(x, y)
			return y - 0.16 - 0.14 * math.sin(x * 7)
		end, PINK)
		hill:Add(wool, -1.25, 1.6, 4.2)
		for _, side in { -1, 1 } do
			hill:Add(ball(Shape, 0.34, 0.75, 0.34, INK, 1), -1.25 + side * 0.38, 0.75, 4.45)
		end
		local head = ball(Shape, 0.9, 0.95, 0.75, 0x5A4A78, 2)
		for _, side in { -1, 1 } do
			head:Add(
				ball(Shape, 0.55, 0.24, 0.24, 0x5A4A78, 1):Turn(0, 0, side * -22),
				side * 0.54,
				0.16,
				-0.05
			)
		end
		head:Add(ball(Shape, 0.6, 0.4, 0.45, PINK, 1), 0.06, 0.5, 0)
		hill:Add(head, -1.3, 1.62, 4.95)
		local small = Shape.new()
		for _, side in { -1, 1 } do
			small:Add(
				Bits.eye(Shape, 0.3, { look = { 0.6, 1 }, lid = false }),
				-1.3 + side * 0.18,
				1.72,
				5.37
			)
		end
		small:Add(Bits.arc(Shape, 0.26, -0.08, 0.05, WHITE), -1.3, 1.34, 5.34)
		for i, at in { { 3.7, 3.1 }, { -3.6, 3.2 }, { 1.3, 4.5 }, { -4.55, -0.6 }, { 4.6, -0.3 } } do
			small:Add(Bits.tuft(Shape, 0.8, if i % 2 == 0 then TURQUOISE else GREEN, 3, i), at[1], 0, at[2])
		end
		small:Add(Bits.flower(Shape, 0.9, WHITE, GOLD), 2.1, 0.02, 4.45)
		return toon(make, hill, small, 6, 0.15, true)
	end),
}

-- Three strokes on each cheek, bent back with the face. The middle is the mouth; the monster wears it over that.
shapes["toon/dyed_face"] = function(make)
	local Shape = make.Shape
	local stripes = Shape.new()
	for _, side in { -1, 1 } do
		for i, colour in { RED, WHITE, BLUE } do
			local y = 0.75 - (i - 1) * 0.42
			stripes:Add(
				Shape.tube(
					{ { side * 0.6, y, 0.12 }, { side * 1.65, y + 0.32, -0.34 } },
					0.14,
					{ sides = 5, cap = "round", colour = colour }
				)
			)
		end
	end
	return toon(make, stripes, nil, 1.5, 0.05, true)
end

-- The hill's new colour: a patch of meadow and a tree in each of the three (Work Config.DYE.hill.looks).
for look, colours in { pink = { PINK, TURQUOISE }, lilac = { 0xB58CFF, GOLD }, orange = { 0xFF8A3D, BLUE } } do
	local meadow, crown = colours[1], colours[2]
	shapes["toon/dyed_" .. look] = function(make)
		local Shape = make.Shape
		-- a low mound of the colour: what is still seen from far away
		local patch = Shape.lathe({ { 2.3, 0 }, { 1.5, 0.3 }, { 0, 0.42 } }, { sides = 9, colour = meadow })
		for i, at in { { 0, 0 }, { 1.5, 0.6 }, { -1.3, 0.9 } } do
			patch:Add(Bits.tuft(Shape, 1.2, meadow, 5, i), at[1], 0, at[2])
		end
		patch:Add(Bits.flower(Shape, 0.8, WHITE, crown), 0.4, 0.05, 1.2)
		return toon(make, patch, nil, 2, 0.06, true)
	end
	shapes["toon/dyed_" .. look .. "_tree"] = function(make)
		local Shape = make.Shape
		local tree = Shape.tube({ { 0, 0, 0 }, { 0.1, 2.6, 0 } }, 0.34, { sides = 6, colour = BARK })
		tree:Add(ball(Shape, 3, 2.7, 3, crown, 2), 0.1, 3.5, 0)
		tree:Add(ball(Shape, 1.7, 1.5, 1.7, meadow, 1), 0.9, 4.5, 0.4)
		return toon(make, tree, nil, 3, 0.09)
	end
end

return shapes
