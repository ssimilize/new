--[[
	What is around the small cold kitten: her blanket (in the units of her body, shared/Form), and later what lies on the square.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)
local Skin = require(Systems.Dusk.Skin) :: any
local Wood = require(Systems.Dusk.Wood) :: any

local clamp, sin, cos, sqrt, abs = math.clamp, math.sin, math.cos, math.sqrt, math.abs

local CLOTH, BAND, PATCH, THREAD = 0x5E93A8, 0xF3E3C4, 0xE58773, 0xFFF6E0

-- It lies round her like a tent: over her shoulders, out to the ground, a corner behind her. Held together under her chin.
local DRAPE = Skin.field({
	{ 0, 14, -4, 21 },
	{ 0, 30, 0, 15.5 },
	{ 0, 40, 1, 10.5 },
	{ -17, 6, 1, 16 },
	{ 17, 6, 1, 16 },
	{ 0, 3, -17, 17 },
	{ -10, 30, 5, 9.4 },
	{ 10, 30, 5, 9.4 },
	{ -14, 14, 10, 10 },
	{ 14, 14, 10, 10 },
	{ -17, 2, 12, 9 },
	{ 17, 2, 12, 9 },
}, 7)

-- How far above its lower edge, which lies in waves on the ground.
local function above(x: number, y: number, z: number): number
	local a = math.atan2(x, z)
	return y - (2.4 + 1.5 * sin(a * 9 + 0.6) + 0.9 * sin(a * 4 + 1))
end

-- Above 0: here is cloth. In front it is open like a tent, closed at the top.
local function cloth(x: number, y: number, z: number): number
	local gap = 1.4 + math.max(0, 40 - y) * 0.5 + 0.8 * sin(y * 0.35 + (if x > 0 then 1 else 0))
	return math.min(above(x, y, z), 46 - y, if z > 0 then abs(x) - gap else 99)
end

local function folds(x: number, y: number, z: number): number
	local a = math.atan2(x, z)
	return sin(a * 12 + 0.7 * sin(a * 5)) * clamp((36 - y) / 24, 0, 1)
end

local function blanket(make)
	local Shape = make.Shape
	local out = Skin.make(Shape, DRAPE, { detail = 15, centre = { 0, 18, 0 }, reach = 50, colour = CLOTH })
	-- three patches somebody has sewn on
	local function square(cx: number, cy: number, cz: number, r: number, turn: number): any
		local flat = sqrt(cx * cx + cz * cz)
		return function(x, y, z)
			if x * cx + z * cz < 0 then
				return -9
			end
			local along, up = (x * cz - z * cx) / flat, y - cy
			local u, v = along * cos(turn) - up * sin(turn), along * sin(turn) + up * cos(turn)
			-- a square with round corners
			return r - (abs(u) ^ 5 + abs(v) ^ 5) ^ 0.2
		end
	end
	local sewn = {
		{ square(24, 21, 9, 5.8, 0.2), PATCH },
		{ square(-22, 24, -4, 5, -0.25), 0xF2C15B },
		{ square(6, 27, -20, 5.4, 0.3), 0xB9D9A0 },
	}
	for _, one in sewn do
		out:Split(one[1], function()
			return one[2]
		end)
	end
	out:Split(cloth, function(_, _, _, _, _, _, old)
		return old
	end)
	Skin.smooth(out, DRAPE, 1.2)
	local hems, seams = out:Trace(cloth), {}
	for _, one in sewn do
		for _, line in out:Trace(one[1]) do
			table.insert(seams, line)
		end
	end
	local function fold(x: number, y: number, z: number): (number, number, number)
		local d = 1 + 0.045 * folds(x, y, z)
		return x * d, y, z * d
	end
	out = Wood.cull(out, function(x, y, z)
		return cloth(x, y, z) < -0.02
	end)
	local function lay(points: { any }, every: number): { { number } }
		local list = {}
		for i = 1, #points, every do
			table.insert(list, { points[i][1], points[i][2], points[i][3] })
		end
		return list
	end
	Wood.lit(out, { deep = 0.5, calm = 0.6 })
	-- folds: what lies deeper is darker
	out:Paint(function(x, y, z, _, _, _, old)
		return Shape.Colour.mix(old, 0x2D4A6B, clamp(-folds(x, y, z), 0, 1) * 0.28)
	end)
	for _, one in hems do
		if #one.points > 8 then
			local hem = Shape.tube(
				lay(one.points, 3),
				0.9,
				{ sides = 6, smooth = 1, closed = one.closed, colour = BAND }
			)
			out:Add(Wood.lit(hem, { deep = 0.4 }))
		end
	end
	for _, one in seams do
		local points = one.points
		for i = 1, #points - 1, 3 do
			local p = points[i]
			if cloth(p[1], p[2], p[3]) > 0.5 then
				local nx, ny, nz = p[4] or 0, p[5] or 0, p[6] or 0
				local stitch =
					Shape.ball(Vector3.new(1.5, 0.7, 0.7), 1):Paint(THREAD):Soft(180):Turn(0, i * 40, 20)
				out:Add(stitch, p[1] + nx * 0.2, p[2] + ny * 0.2, p[3] + nz * 0.2)
			end
		end
	end
	out:Warp(fold)
	return Wood.with(make, out)
end

-- ─── What lies and flies around her ─────────────────────────────────────────────────

local function puffs(Shape: any, balls: { any }, colour: any, detail: number, k: number, low: number?): any
	local field = Skin.field(balls, k)
	local reach = 0
	for _, b in balls do
		reach = math.max(reach, sqrt(b[1] * b[1] + b[2] * b[2] + b[3] * b[3]) + b[4])
	end
	local out = Skin.make(Shape, field, { detail = detail, reach = reach + 2, colour = colour })
	if low then
		out:Warp(function(x, y, z)
			return x, if y < low then low + (y - low) * 0.35 else y, z
		end)
	end
	out:Paint(function(_, y, _, nx, ny, nz)
		local light = nx * -0.35 + ny * 0.75 + nz * 0.4
		local old = Shape.Colour.mix(0xFFFFFF, 0x9FA6D8, clamp(0.42 - light * 0.55, 0, 1) * 0.75)
		return Shape.Colour.mix(old, 0xFFC4DC, clamp(-y * 0.05, 0, 0.35))
	end)
	return out:Calm(0.7)
end

-- Her own little cloud: it snows on nobody but her. White; its mood comes from outside.
local function cloud(make)
	return Wood.with(
		make,
		puffs(make.Shape, {
			{ 0, 0, 0, 2.5 },
			{ -2.9, -0.3, 0.3, 1.9 },
			{ 2.8, -0.2, 0.2, 2.1 },
			{ -1.3, 1.5, -0.2, 1.8 },
			{ 1.3, 1.7, 0.1, 1.9 },
			{ -4.5, -0.8, 0.2, 1.1 },
			{ 4.6, -0.7, 0, 1.2 },
			{ 0.4, -0.3, 1.5, 1.8 },
		}, 0xFFFFFF, 11, 0.32, -1)
	)
end

-- A cloud one can stand on: flat on top as a bun, 10 across, its top at 0.
local function step(make)
	return Wood.with(
		make,
		puffs(make.Shape, {
			{ 0, -2.3, 0, 2.6 },
			{ 3.1, -1.7, 0.5, 1.7 },
			{ -3.2, -1.8, -0.4, 1.75 },
			{ 0.9, -1.6, 3.1, 1.6 },
			{ -1, -1.7, -3.1, 1.65 },
			{ 2.7, -2.6, 2.4, 1.3 },
			{ -2.3, -1.9, 2.4, 1.45 },
			{ 2.3, -1.9, -2.5, 1.5 },
			{ -2.8, -2.7, -2.4, 1.2 },
			{ 4.3, -2.6, -0.9, 0.95 },
			{ -4.3, -2.7, 1.1, 0.9 },
		}, 0xFFFFFF, 13, 0.35)
	)
end

-- The cold around her: a rag of ice, thin at its edge, with needles that stand up. 10 across.
local function frost(make)
	local Shape = make.Shape
	local rim = {}
	for i = 0, 27 do
		local a = i / 28 * 2 * math.pi
		local r = 4.4 + 0.5 * sin(a * 5) + 0.35 * sin(a * 11 + 1)
		rim[i + 1] = { cos(a) * r, sin(a) * r }
	end
	local out = Shape.slab(rim, 0.24, { puff = 0.1, rings = 2, colour = 0xDDF3FF })
	out:Turn(-90, 0, 0)
	out:Paint(function(x, _, z)
		return Shape.Colour.mix(0xF6FCFF, 0x9FD3F2, clamp((sqrt(x * x + z * z) - 1.5) / 3.4, 0, 1))
	end)
	for i = 1, 22 do
		local a = i * 2.399
		local r = 2.9 + 1.7 * ((i * 0.618) % 1)
		local tall = 0.5 + 0.8 * ((i * 0.37) % 1)
		local lean = 0.5
		local x, z = cos(a) * r, sin(a) * r
		out:Add(
			Shape.tube(
				{ { x, 0, z }, { x + cos(a) * tall * lean, tall, z + sin(a) * tall * lean } },
				function(t)
					return 0.17 * (1 - t) + 0.01
				end,
				{ sides = 5, colour = 0xBDE6FF }
			)
		)
	end
	return make.Craft.piece(out, "Plaster", { tile = false })
end

-- What comes up where it was. 1 high; the colour of its leaves from outside.
local function flower(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 4 do
		local a = i / 5 * 2 * math.pi
		local leaf = Shape.ball(Vector3.new(0.42, 0.13, 0.36), 2):Paint(0xFFFFFF)
		leaf:Turn(0, 0, 24):Turn(0, -math.deg(a), 0)
		out:Add(leaf, cos(a) * 0.27, 0.84, sin(a) * 0.27)
	end
	out:Add(Shape.ball(0.26, 3):Paint(0xFFE27A), 0, 0.88, 0)
	out:Add(
		Shape.tube(
			{ { 0, 0, 0 }, { 0.06, 0.45, 0 }, { 0, 0.84, 0 } },
			0.05,
			{ sides = 6, smooth = 2, colour = 0x9BE38A }
		)
	)
	for side = -1, 1, 2 do
		local leaf = Shape.ball(Vector3.new(0.44, 0.07, 0.2), 2):Paint(0x9BE38A)
		out:Add(leaf:Turn(0, 0, side * 28), side * 0.22, 0.2, 0)
	end
	return Wood.with(make, Wood.lit(out, { deep = 0.4 }))
end

-- A ray of the star over the land: from the middle outwards along +y, 10 long.
local function ray(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 0, 0 }, { 0, 3, 0 }, { 0, 10, 0 } }, function(t)
		return 1.5 * (1 - t) ^ 1.4 + 0.02
	end, { sides = 8, smooth = 3, colour = 0xFFE58A })
	out:Scale(1, 1, 0.55)
	return make.Craft.piece(out, "Neon", { tile = false })
end
local function core(make)
	return make.Craft.piece(make.Shape.ball(3.4, 5):Paint(0xFFF4C2), "Neon", { tile = false })
end

-- A star that swims: five fat points, two eyes, a long tail behind it (-z). 2 across.
local function fish(make)
	local Shape = make.Shape
	local rim = {}
	for i = 0, 9 do
		local a = i / 10 * 2 * math.pi + math.pi / 2
		local r = if i % 2 == 0 then 1 else 0.56
		rim[i + 1] = { cos(a) * r, sin(a) * r }
	end
	local body = Shape.slab(Wood.round(rim, 0.22, 3), 0.62, { puff = 0.34, rings = 3, colour = 0xFFD84F })
	body:Paint(function(_, y)
		return Shape.Colour.mix(0xFFB23E, 0xFFEE96, clamp(y * 0.6 + 0.5, 0, 1))
	end)
	Wood.lit(body, { deep = 0.3 })
	for side = -1, 1, 2 do
		body:Add(Wood.disc(Shape, 0.17, 0.25, Wood.INK, 12), side * 0.2, 0.08, 0.335)
		body:Add(Wood.disc(Shape, 0.07, 0.08, 0xFFFFFF, 7), side * 0.2 - 0.03, 0.14, 0.345)
		body:Add(Wood.disc(Shape, 0.16, 0.09, 0xFF9A8A, 10), side * 0.36, -0.1, 0.32)
	end
	body:Turn(0, 0, 0)
	for k = -1, 1 do
		body:Add(Shape.tube({
			{ k * 0.2, k * k * -0.14, -0.2 },
			{ k * 0.34, 0.1 - k * k * 0.3, -1.2 },
			{ k * 0.24, 0.24 - k * k * 0.3, -2.5 + k * k * 0.5 },
		}, function(t)
			return 0.2 * (1 - t) + 0.01
		end, { sides = 7, smooth = 4, colour = if k == 0 then 0xFFF1B0 else 0xFFB6D9 }))
	end
	return Wood.with(make, body)
end

-- A tuft of her fur that wants to throw somebody: three locks around a bowl. 4 across; its colour from outside.
local function tuft(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 7 do
		local a = i / 8 * 2 * math.pi
		local c, s = cos(a), sin(a)
		out:Add(Shape.tube({
			{ c * 1.1, -0.4, s * 1.1 },
			{ c * 1.9, 0.7, s * 1.9 },
			{ c * 1.7, 1.9 + 0.3 * (i % 2), s * 1.7 },
			{ c * 1.1, 2.3, s * 1.1 },
		}, function(t)
			return 0.5 * (1 - t) ^ 0.7 + 0.03
		end, { sides = 8, smooth = 2, colour = if i % 2 == 0 then 0xFFFFFF else 0xD6CEDA }))
	end
	local bed = Shape.ball(Vector3.new(3, 0.9, 3), 5):Paint(0xFF93A6)
	out:Add(bed, 0, 0, 0)
	return Wood.with(make, Wood.lit(out, { deep = 0.4 }))
end

return Far.Recipes({
	["warm/blanket"] = { landmark = true, make = blanket },
	["warm/cloud"] = cloud,
	["warm/step"] = { landmark = true, make = step },
	["warm/frost"] = frost,
	["warm/flower"] = flower,
	["warm/ray"] = ray,
	["warm/core"] = core,
	["warm/fish"] = fish,
	["warm/tuft"] = tuft,
}, {}, {})
