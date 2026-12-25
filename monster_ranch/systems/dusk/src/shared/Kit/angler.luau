--[[
	The lamp fish: he lives where it is darkest, and is afraid of the dark. A copy of the giant of the Midnight Sea (systems/world_deep, which is not
	in the open world), as he looks up here in the evening: indigo and lilac with a cream belly, so that he does not vanish against a red sky, coral
	fins, and a tail that wags. Front +z, 0 = the middle of his body:
		angler                   head and back, 29 wide, from z = -31 to 13; below it is flat: the roof of his mouth, with teeth
		angler_jaw               the lower jaw, its 0 is where it turns: (0, -4, -8)
		angler_worry, _glad, _shut    his eyes: large with small pupils and brows of worry; dark and wet; asleep, or a blink
		angler_fin, angler_tail  the left fin (+x), root at 0 (the right one is the same turned round); the tail, its root at (0, 1.6, -24)
		lamp, lamp_off           the bedside lamp that grows out of his forehead; 0 = where it grows
		nightcap                 0 = where it sits
	and what he has with him: whale (9 long, from his bed), clam (a shell that is shut, 14 wide, on y = 0), pillow (44 wide, on y = 0), sheet (the
	cloth of the shadow theatre, 176 x 112, bottom middle at 0, its picture to -z), beast and outline (a shadow 10 high, feet at 0, and its rim),
	spark (a light that has been let go).
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Wood = require(script.Parent.Parent.Wood)

local TAU = 2 * math.pi
local INDIGO, LILAC, BELLY = 0x4A3BB4, 0x8E7BF2, 0xFFE2C6
local CORAL, ROSE, AQUA, LAMP, CREAM = 0xFF6F7D, 0xFFA3B1, 0x6CFFE2, 0xFFD66E, 0xFFF2DC

local HEAD = Skin.field({
	{ 0, 2, -2, 13 },
	{ 0, 6, 2, 10.6 },
	-- Cheeks, and the sockets of his eyes.
	{ -8, -1, 4, 6.4 },
	{ 8, -1, 4, 6.4 },
	{ -6.6, 7.6, 7, 5 },
	{ 6.6, 7.6, 7, 5 },
	-- The lip above.
	{ -6, -2.4, 9, 3.4, 6, -2.4, 9, 3.4 },
	-- He gets thin towards the tail.
	{ 0, 1, -12, 8, 0, 1.6, -25, 2.2 },
}, 1.4)

local JAW = Skin.field({
	{ 0, -5, 0, 11.4 },
	{ 0, -5.6, 6, 9.6 },
	{ -6.4, -4.6, 5, 6.8 },
	{ 6.4, -4.6, 5, 6.8 },
	-- The lip below, further forward than the one above.
	{ -7, -5, 11.4, 3.2, 7, -5, 11.4, 3.2 },
}, 1.3)

-- Warm light from the upper front left as everywhere, but what is pale gets lilac in the shade, not grey: he comes out of violet water.
local function lit(shape: any, deep: number?): any
	local Colour, much = shape.Colour, deep or 0.42
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.62 + nz * 0.58
		local r, g, b = Colour.split(old)
		local shade = if math.min(r, g, b) > 150
			then 0xB48CDC
			elseif r > 200 and g > 170 then 0xE0763A
			elseif r > 200 then 0xB02C68
			else 0x2B1F86
		local dark = math.clamp(0.42 - light * 0.75, 0, 1) * much
		return Colour.mix(Colour.mix(old, shade, dark), 0xFFF6DA, math.clamp(light - 0.7, 0, 1) * 0.6)
	end)
	return shape:Calm(0.65)
end

-- Indigo on the back, lilac on the face, cream below; and large round spots on the back.
local function coat(Shape: any, x: number, y: number, z: number): number
	local mix = Shape.Colour.mix
	local base = mix(INDIGO, LILAC, math.clamp(0.55 + z * 0.05 - y * 0.03, 0, 1))
	local spot = math.sin(x * 0.52 + 0.8) * math.cos(y * 0.5 - z * 0.2) + 0.5 * math.sin(z * 0.45 + 1)
	if spot > 0.86 and y > 2 and z < 0 then
		base = mix(base, 0x3A2C9C, 0.7)
	end
	return mix(base, BELLY, math.clamp((-y - 0.6) * 0.3 + (z - 9) * 0.05, 0, 1))
end

local function tooth(Shape: any, high: number, wide: number): any
	return Shape.lathe(
		{ { wide, -0.8 }, { wide * 0.9, high * 0.4 }, { wide * 0.55, high * 0.86 }, { 0, high } },
		{
			sides = 7,
			smooth = 1,
			colour = 0xFFFBEA,
		}
	)
end

local function angler(make)
	local Shape = make.Shape
	local out = Skin.make(Shape, HEAD, { detail = 11, centre = { 0, 2, 0 }, reach = 36, colour = LILAC })
	out:Paint(function(x, y, z)
		return coat(Shape, x, y, z)
	end)
	-- Below it is cut off: the roof of the mouth.
	out:Warp(function(x, y, z)
		local edge = -3.6 + math.max(0, -z - 9) * 0.5
		return x, if y < edge and z > -16 then edge + (y - edge) * 0.06 else y, z
	end)
	out:Paint(function(_, y, z, _, ny, _, old)
		return if z > -8 and y < -3.5 and ny < -0.55 then Shape.Colour.of(Wood.MOUTH) else old
	end)
	lit(out)
	local body = out:Clone()
	local more = Shape.new()
	-- Teeth above: six, small and round like those of a child.
	for i, high in { 2.6, 3.2, 2.2, 2.4, 3.4, 2.6 } do
		local x = (i - 3.5) * 3.4
		more:Add(lit(tooth(Shape, high, 1.2):Turn(180, 0, 0), 0.25), x, -3.2, 11.2 - x * x * 0.045)
	end
	for side = -1, 1, 2 do
		Wood.on(body, Wood.disc(Shape, 1.1, 1.6, 0x352A8C, 10), side * 1.6, 2.4, more, 0.12)
		Wood.on(body, Wood.disc(Shape, 4.4, 2.8, 0xFF9FC4, 16), side * 10.2, 2.4, more, 0.14)
	end
	local comb = Shape.slab(
		Shape.Outline.smooth({
			{ -14, -1 },
			{ 3, -1 },
			{ 3.6, 3 },
			{ 0.6, 2.6 },
			{ -1.4, 6 },
			{ -4.4, 4 },
			{ -7, 7 },
			{ -9.4, 3.8 },
			{ -13, 4.4 },
		}, 2),
		1.4,
		{ puff = 0.7, colour = CORAL }
	)
	more:Add(lit(comb):Turn(0, -90, 0):Turn(14, 0, 0), 0, 11.6, -7.6)
	out:Add(more)
	-- Small lights in two rows along his sides: he shines a little himself, and does not know it.
	local dots = Shape.new()
	for side = -1, 1, 2 do
		for i = 0, 4 do
			local a = math.rad(48 + i * 17)
			local r = 13.6 - i * 0.7
			dots:Add(
				Shape.ball(1.7 - i * 0.18, 2):Paint(AQUA),
				side * math.sin(a) * r * 1.02,
				0.6 + i * 0.6,
				math.cos(a) * r - 1
			)
		end
	end
	return {
		make.Craft.piece(out, "Plaster", { tile = false }),
		make.Craft.piece(dots:Calm(0.9), "Neon", { tile = false }),
	}
end

local function jaw(make)
	local Shape = make.Shape
	local out = Skin.make(Shape, JAW, { detail = 9, centre = { 0, -6, 2 }, reach = 24, colour = BELLY })
	out:Paint(function(x, y, z)
		return coat(Shape, x, y, z)
	end)
	out:Warp(function(x, y, z)
		return x, if y > -4.4 then -4.4 + (y + 4.4) * 0.06 else y, z
	end)
	out:Paint(function(x, y, z, _, ny, _, old)
		if y < -4.5 or ny < 0.55 then
			return old
		end
		local far = math.sqrt((x / 12.4) ^ 2 + ((z - 2.4) / 12.6) ^ 2)
		return if far < 0.92 then Shape.Colour.of(Wood.MOUTH) else old
	end)
	lit(out)
	local tongue = Shape.ball(Vector3.new(11, 3.4, 13), 5):Paint(Wood.TONGUE):Soft(180)
	out:Add(lit(tongue, 0.35), 0, -4.2, 4.4)
	-- Large teeth, outside those above; one is missing.
	for i, high in { 3.6, 4.6, 0, 3.8, 5, 3.4 } do
		if high > 0 then
			local x = (i - 3.5) * 4.2
			out:Add(lit(tooth(Shape, high, 1.5):Turn(4, 0, -x * 0.7), 0.25), x, -4.4, 13.6 - x * x * 0.052)
		end
	end
	return Wood.with(make, out:Move(0, 4, 8))
end

-- Eyes and brows; look = "worry" "glad" "shut".
local function eyes(look: string)
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for side = -1, 1, 2 do
			local ball = Shape.ball(10, 6):Paint(if look == "shut" then LILAC else 0xFFFFFF):Soft(180)
			lit(ball, if look == "shut" then 0.4 else 0.22)
			local eye = ball:Clone()
			-- What sits in his head nobody sees.
			Wood.cull(eye, function(_, _, z)
				return z < -1.6
			end)
			if look == "glad" then
				Wood.on(
					ball,
					Wood.eye(Shape, 6.6, { iris = 0x1FA8C4, points = 24 }),
					-side * 0.5,
					-0.2,
					eye,
					0.12
				)
			elseif look == "worry" then
				Wood.on(
					ball,
					Wood.eye(Shape, 4.6, { iris = 0x1FA8C4, points = 22 }),
					-side * 0.9,
					0,
					eye,
					0.12
				)
			else
				Wood.on(
					ball,
					Wood.line(
						Shape,
						{ { -3.2, 0.7 }, { -1.7, -0.9 }, { 1.7, -0.9 }, { 3.2, 0.7 } },
						0.9,
						0x2B2170,
						true
					),
					0,
					-0.6,
					eye,
					0.2
				)
			end
			if look ~= "shut" then
				local lid = Shape.ball(10.9, 6):Paint(LILAC):Soft(180)
				Wood.cull(lid, function(_, y, z)
					return z > (if look == "glad" then 3 else 1) - y * 0.5 or z < -2.4 or y < -3.4
				end)
				eye:Add(lit(lid):Turn(if look == "glad" then -10 else -22, 0, 0))
			end
			out:Add(eye:Turn(0, side * 12, 0), side * 6.8, 7.8, 8.6)
			local brow = Shape.tube(
				{ { -2.9, -0.5, 0 }, { 0, 0.7, 0.5 }, { 2.9, -0.2, 0 } },
				0.95,
				{ sides = 7, smooth = 3, colour = INDIGO }
			)
			out:Add(
				lit(brow, 0.3):Turn(0, side * 12, side * (if look == "worry" then -24 else -5)),
				side * 6.4,
				if look == "worry" then 15 else 14.6,
				10.8
			)
		end
		return Wood.with(make, out)
	end
end

local function fan(Shape: any, list: any, thick: number, tip: number): any
	local out = Shape.slab(Shape.Outline.smooth(list, 3), thick, { puff = 0.9, colour = CORAL })
	out:Paint(function(x, y)
		local ray = math.abs(((math.atan2(y, math.abs(x) + 3) * 6) % 1) - 0.5) * 2
		local c = Shape.Colour.mix(CORAL, ROSE, math.clamp(math.abs(x) * tip - 0.2, 0, 1))
		return if ray > 0.75 and math.abs(x) > 2 then Shape.Colour.mix(c, 0xE0476A, 0.5) else c
	end)
	return out
end

local function fin(make)
	return Wood.with(
		make,
		lit(fan(make.Shape, {
			{ 0, 2.6 },
			{ 4, 4.6 },
			{ 9.4, 5.4 },
			{ 8.4, 2.6 },
			{ 10.8, 0.6 },
			{ 8.6, -1.6 },
			{ 9.4, -4.4 },
			{ 4.6, -4 },
			{ 0, -2.6 },
		}, 1.7, 0.12))
	)
end

local function tail(make)
	return Wood.with(
		make,
		lit(fan(make.Shape, {
			{ 1, 1.6 },
			{ -4, 6 },
			{ -10, 9.6 },
			{ -8.4, 4 },
			{ -11, 0 },
			{ -8.4, -4 },
			{ -10, -9.6 },
			{ -4, -6 },
			{ 1, -1.6 },
		}, 1.7, 0.12)):Turn(0, -90, 0)
	)
end

local function lamp(on: boolean)
	return function(make)
		local Shape = make.Shape
		-- The stalk, like the neck of a swan, so high that the light stands over him.
		local out = Shape.tube(
			{ { 0, -2, 0 }, { 0, 12, -1 }, { 0, 24, 3 }, { 0, 25.4, 11 }, { 0, 20.4, 13 } },
			function(t)
				return 1.6 - 0.6 * t
			end,
			{ sides = 9, smooth = 4, colour = INDIGO }
		)
		lit(out)
		-- The shade: cloth with a hem, a fringe below.
		local rings: any = {}
		for i = 0, 7 do
			local t = i / 7
			rings[i + 1] = { 3.2 + 5.8 * t ^ 1.15, 6.4 - 10.2 * t }
		end
		rings[9] = { 8.6, -3.8 }
		rings[10] = { 3, 6.2 }
		local shade = Shape.lathe(rings, { sides = 28, colour = LAMP, open = true }):Outward()
		shade:Paint(function(x, y, z)
			local hem = y < -2.5 or y > 5.1
			local dot = (math.floor(math.atan2(z, x) / TAU * 14) + math.floor(y / 1.46)) % 4 == 0
			if on then
				return if hem
					then 0xFF7E8E
					elseif dot then 0xFFB45E
					else Shape.Colour.mix(
						0xFFBE52,
						0xFFF3BC,
						math.clamp(0.8 - math.abs(y + 0.4) * 0.15, 0, 1)
					)
			end
			return if hem then 0x6A4A8E elseif dot then 0x5C58A0 else 0x7A78B8
		end)
		local at = { 0, 14.6, 13.2 }
		for i = 0, 19 do
			local a = i / 20 * TAU
			out:Add(
				Shape.ball(Vector3.new(1.3, 2, 1.3), 1):Paint(if on then 0xFFE9A0 else 0x5C58A0),
				at[1] + math.cos(a) * 8.6,
				at[2] - 4.6,
				at[3] + math.sin(a) * 8.6
			)
		end
		-- The cord with a wooden bead.
		out:Add(Shape.tube({ { 3.4, 11, 14.4 }, { 4, 4.4, 14.8 } }, 0.28, { sides = 5, colour = CREAM }))
		out:Add(lit(Shape.ball(2.2, 3):Paint(0xFF6F7D), 0.3), 4, 3.4, 14.8)
		local bulb = Shape.ball(Vector3.new(7, 8, 7), 4):Paint(if on then 0xFFF9DA else 0x8A92C8):Soft(180)
		if not on then
			out:Add(lit(shade:Calm(0.8)), at[1], at[2], at[3])
			out:Add(bulb, at[1], at[2] - 1.6, at[3])
			return Wood.with(make, out)
		end
		-- The light shines through the cloth.
		local function halo(wide: number, clear: number): any
			return make.Craft.piece(
				Shape.ball(wide, 3):Paint(0xFFD27A):Soft(180):Move(at[1], at[2] - 2, at[3]),
				"Neon",
				{ tile = false, transparency = clear }
			)
		end
		local light = Shape.new()
		light:Add(shade, at[1], at[2], at[3])
		light:Add(bulb, at[1], at[2] - 1.6, at[3])
		return {
			make.Craft.piece(out, "Plaster", { tile = false }),
			make.Craft.piece(light:Calm(0.8), "Neon", { tile = false }),
			-- What one sees of him first, from the horizon: light in the dusk, softer towards its rim.
			halo(23, 0.9),
			halo(31, 0.93),
			halo(39, 0.95),
		}
	end
end

local function nightcap(make)
	local Shape = make.Shape
	local path = { { 0, -1, 0 }, { 0, 5, -1 }, { 4, 10.4, -2.4 }, { 11, 9.6, -3 }, { 15, 3, -2.6 } }
	local list = {}
	for i = 0, 20 do
		local t = i / 20 * 4
		local k = math.min(3, math.floor(t))
		local u = t - k
		local p: any = {}
		for axis = 1, 3 do
			local a, b, c, d =
				path[math.max(1, k)][axis],
				path[k + 1][axis],
				path[k + 2][axis],
				path[math.min(5, k + 3)][axis]
			p[axis] = 0.5
				* (
					2 * b
					+ (c - a) * u
					+ (2 * a - 5 * b + 4 * c - d) * u * u
					+ (3 * b - a - 3 * c + d) * u ^ 3
				)
		end
		list[i + 1] = p
	end
	local out = Shape.tube(list, function(t)
		return 7.6 * (1 - t) ^ 0.8 + 0.7
	end, { sides = 14, smooth = 1, colour = CREAM })
	-- Stripes that run around it, each three pieces of the tube long.
	out:Paint(function(x, y, z)
		local best, at = math.huge, 0
		for i = 1, 20 do
			local p, q = list[i], list[i + 1]
			local far = (x - (p[1] + q[1]) / 2) ^ 2
				+ (y - (p[2] + q[2]) / 2) ^ 2
				+ (z - (p[3] + q[3]) / 2) ^ 2
			if far < best then
				best, at = far, i
			end
		end
		return if (at - 1) // 3 % 2 == 0 then 0x2FB6C8 else CREAM
	end)
	lit(out)
	local rim = {}
	for i = 0, 19 do
		local a = i / 20 * TAU
		rim[i + 1] = { math.cos(a) * 8.1, 0, math.sin(a) * 8.1 }
	end
	out:Add(lit(Shape.tube(rim, 1.6, { sides = 8, smooth = 1, closed = true, colour = CREAM }), 0.35))
	out:Add(lit(Shape.ball(4.8, 4):Paint(LAMP):Soft(180), 0.35), 15.2, 0.4, -2.6)
	return Wood.with(make, out)
end

local function whale(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 0, 0, 3 },
		{ 0, 0, -2, 2.4, 0, 1.2, -5.4, 0.8 },
		{ -1.2, 2.6, -6.4, 0.9 },
		{ 1.2, 2.6, -6.4, 0.9 },
		{ -2.6, -1.2, 0.6, 0.7, -4.2, -2, 0.2, 0.6 },
		{ 2.6, -1.2, 0.6, 0.7, 4.2, -2, 0.2, 0.6 },
	}, 0.5)
	local out = Skin.make(Shape, field, { detail = 7, centre = { 0, 0, -1 }, reach = 11, colour = 0x4FB6F2 })
	out:Paint(function(_, y, z)
		return if y < -0.5 + z * 0.12 then 0xF4FBFF else 0x4FB6F2
	end)
	lit(out)
	local body = out:Clone()
	local more = Shape.new()
	Wood.face(Shape, body, more, {
		size = 1.1,
		apart = 1.5,
		y = 0.7,
		wide = 1.2,
		low = 0.9,
		iris = 0x3A6AC8,
		points = 14,
		lift = 0.1,
	})
	-- A patch: he has been loved for a long time.
	Wood.on(body, Wood.fill(Shape, Shape.Outline.rect(1.3, 1.2, 0.2), 0xFF9AB0), -1.5, 2, more, 0.12)
	return Wood.with(make, out, more)
end

-- A shell that is shut, with ribs and a small smile between its halves.
local function clam(make)
	local Shape = make.Shape
	local out = Shape.new()
	for half = 0, 1 do
		local shell = Shape.ball(Vector3.new(15, 11, 13), 9):Paint(CORAL):Soft(180)
		shell:Warp(function(x, y, z)
			local a = math.atan2(x, z + 6.5)
			local rib = 1 + 0.055 * math.cos(a * 15) * math.clamp((z + 6) / 6, 0, 1)
			return x * rib, math.max(y, 0) * rib, z * rib
		end)
		shell:Paint(function(x, y, z)
			local far = math.sqrt(x * x + (z + 6.5) ^ 2) / 13
			local ring = math.floor(far * 5 + 0.4) % 2 == 0
			local base = if half == 1 then 0xFF8FA0 else 0xB79BF6
			local c = Shape.Colour.mix(base, 0xFFFFFF, if ring then 0.4 else 0)
			return if y < 0.05 then 0xFFF3EC else c
		end)
		lit(shell)
		if half == 1 then
			out:Add(shell:Turn(-9, 0, 0), 0, 4.6, -0.6)
		else
			out:Add(shell:Turn(0, 0, 180), 0, 4, 0)
		end
	end
	-- Two pearls on top that look like eyes.
	for side = -1, 1, 2 do
		local ball = Shape.ball(3.4, 4):Paint(0xFFFFFF):Soft(180)
		lit(ball, 0.25)
		local eye = ball:Clone()
		Wood.on(ball, Wood.eye(Shape, 2, { iris = 0x7A5BE0, points = 14 }), 0, 0, eye, 0.08)
		out:Add(eye, side * 2.6, 9.4, 4)
	end
	return Wood.with(make, out)
end

local function pillow(make)
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(50, 11, 40), 9, 3.4):Paint(0x7ED8E8):Soft(180)
	-- The buttons pull it in, and it is thin at the hem.
	out:Warp(function(x, y, z)
		local dip = 0
		for _, p in { { 0, 0 }, { -13, -9 }, { 13, -9 }, { -13, 9 }, { 13, 9 } } do
			dip += math.exp(-((x - p[1]) ^ 2 + (z - p[2]) ^ 2) / 16)
		end
		return x, y * (1 - 0.35 * dip), z
	end)
	out:Paint(function(x, y, z)
		if math.abs(y) < 0.9 then
			return CREAM
		end
		return if (math.floor((x + z) / 6) + math.floor((x - z) / 6)) % 2 == 0 then 0x7ED8E8 else 0x9AE6F0
	end)
	lit(out)
	for _, p in { { 0, 0 }, { -13, -9 }, { 13, -9 }, { -13, 9 }, { 13, 9 } } do
		out:Add(lit(Shape.ball(Vector3.new(3, 1.6, 3), 3):Paint(LAMP):Soft(180), 0.3), p[1], 3.6, p[2])
	end
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			out:Add(lit(Shape.ball(3.6, 3):Paint(CORAL):Soft(180), 0.3), sx * 20.6, 0, sz * 16.4)
		end
	end
	return Wood.with(make, out:Move(0, 5, 0))
end

-- The sheet with the light of the lamp on it, on a cord between two posts, with pegs. Its picture to -z.
local function sheet(make)
	local Shape = make.Shape
	local cloth = Shape.sheet(176, 104, {
		cells = { 30, 8 },
		thick = 0.8,
		colour = CREAM,
		height = function(u, v)
			return 1.3 * math.sin(u * 40) * (0.25 + 0.75 * v)
		end,
	})
	cloth:Paint(function(x, _, z)
		local far = math.sqrt((x / 88) ^ 2 + ((z - 6) / 60) ^ 2)
		return Shape.Colour.mix(0xFFF4C4, 0xF2A878, math.clamp(far * 1.15 - 0.3, 0, 1))
	end)
	-- It lies with its top to -z; stood up, the front of the cloth looks to -z.
	cloth:Turn(-90, 0, 0):Turn(0, 180, 0):Calm(0.85):Move(0, 56, 0)
	local out = Shape.new()
	for side = -1, 1, 2 do
		local post = Shape.tube(
			{ { side * 92, -4, 0 }, { side * 90, 50, 1 }, { side * 93, 119, 0 } },
			function(t)
				return 2.9 - 0.8 * t
			end,
			{ sides = 10, smooth = 3, colour = 0xFF7F6E }
		)
		out:Add(lit(post))
		for i, twig in { { 38, 1 }, { 74, -1 }, { 96, 1 } } do -- corals: they branch
			local up, way = twig[1], twig[2] * side
			out:Add(lit(Shape.tube({
				{ side * 91, up, 0.6 },
				{ side * 91 + way * 6, up + 5, -1 },
				{ side * 91 + way * 8, up + 13 - i, -1 },
			}, 1.6, { sides = 8, smooth = 3, colour = 0xFF9C82 })))
		end
		out:Add(lit(Shape.ball(9, 5):Paint(LAMP):Soft(180), 0.35), side * 93, 122, 0)
	end
	local cord = {}
	for i = 0, 12 do
		local u = i / 6 - 1
		cord[i + 1] = { u * 92, 113 - 4.5 * (1 - u * u), 0 }
	end
	out:Add(lit(Shape.tube(cord, 0.7, { sides = 6, smooth = 1, colour = 0xB06A4C }), 0.3))
	for i = -4, 4 do
		local peg = Shape.box(Vector3.new(2.4, 8, 3.4)):Paint(({ CORAL, 0x2FB6C8, LAMP })[i % 3 + 1])
		out:Add(lit(peg, 0.3), i * 20.5, 108.6, 0)
	end
	return {
		make.Craft.piece(out, "Plaster", { tile = false }),
		make.Craft.piece(cloth, "Plaster", { tile = false }),
	}
end

-- A beast as a shadow: two ears, a round body, a tuft of a tail; ten high, eight wide.
local function shadow(Shape: any): any
	return Shape.Outline.smooth({
		{ -2.5, 0 },
		{ 2.5, 0 },
		{ 3.7, 1.6 },
		{ 4.7, 2.6 },
		{ 4.4, 3.8 },
		{ 3.4, 4 },
		{ 3.1, 6 },
		{ 3.3, 9.7 },
		{ 1.5, 8.2 },
		{ -1.5, 8.2 },
		{ -3.3, 9.7 },
		{ -3.1, 6 },
		{ -3.6, 3.4 },
		{ -3.6, 1.4 },
	}, 4)
end

local function beast(make)
	local Shape = make.Shape
	local out = Wood.flat(Shape, shadow(Shape), 0x54307A)
	-- What stands before the light has its rim a little lighter.
	return { make.Craft.piece(out:Turn(0, 180, 0), "SmoothPlastic", { tile = false, transparency = 0.12 }) }
end

local function outline(make)
	local Shape = make.Shape
	local list = {}
	for i, p in shadow(Shape) do
		if i % 2 == 1 then
			list[#list + 1] = { p[1], p[2], 0 }
		end
	end
	local out = Shape.tube(list, 0.26, { sides = 6, closed = true, colour = 0xFF6F9A })
	return { make.Craft.piece(out, "Neon", { tile = false }) }
end

local function spark(make)
	local Shape = make.Shape
	local out = Shape.ball(5, 4):Paint(0xFFF6CE):Soft(180)
	for i = 0, 4 do
		local a = i / 5 * TAU
		out:Add(Shape.ball(1.5, 2):Paint(LAMP), math.cos(a) * 4, math.sin(a) * 4, 0)
	end
	return { make.Craft.piece(out:Calm(0.9), "Neon", { tile = false }) }
end

return Far.Recipes({
	["angler/angler"] = { landmark = true, make = angler },
	["angler/angler_jaw"] = { landmark = true, make = jaw },
	["angler/angler_worry"] = eyes("worry"),
	["angler/angler_glad"] = eyes("glad"),
	["angler/angler_shut"] = eyes("shut"),
	["angler/angler_fin"] = fin,
	["angler/angler_tail"] = tail,
	["angler/lamp"] = lamp(true),
	["angler/lamp_off"] = lamp(false),
	["angler/nightcap"] = nightcap,
	["angler/whale"] = whale,
	["angler/clam"] = { landmark = true, make = clam },
	["angler/pillow"] = { landmark = true, make = pillow },
	["angler/sheet"] = { landmark = true, make = sheet },
	["angler/beast"] = beast,
	["angler/outline"] = outline,
	["angler/spark"] = spark,
}, {}, { ["angler/angler"] = 0.002, ["angler/angler_jaw"] = 0.002 })
