--[[
	Who works in the hangar: chicks. The pilot (a bust, he sits in the robot's cockpit), the marshal with a light stick in each wing, the
	mechanic with a spanner. And the eggs with fins and fire that only want to come along; when they arrive, somebody hatches.
	All stand on y = 0 with their front to +z.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Metal = require(script.Parent.Parent.Metal)
local Skin = require(script.Parent.Parent.Skin)

local TAU = 2 * math.pi
local DOWN, SOFT = 0xFFD94A, 0xFFF0A0

-- A chick, 12 high: one round body, a beak, a tuft. where = "all" or "bust".
local function chick(Shape: any, bust: boolean?): (any, any)
	local field = Skin.field({
		{ 0, 7.4, 0, 4.4 },
		{ 0, 3.6, -0.2, 4 },
		{ 0, 3.4, -3.4, 1.8 },
		{ -2.4, 6.4, 2, 2 },
		{ 2.4, 6.4, 2, 2 },
	}, 0.5)
	local out = Skin.make(
		Shape,
		field,
		{ detail = if bust then 6 else 7, centre = { 0, 5.4, 0 }, reach = 11, colour = DOWN }
	)
	out:Paint(function(_, y, z)
		return Shape.Colour.mix(DOWN, SOFT, math.clamp((3.6 - y) * 0.3 + z * 0.12, 0, 1))
	end)
	Metal.lit(out, { deep = 0.4, calm = 0.75 })
	return out, field
end

local function rodded(Shape: any, wide: number, long: number, colour: any): any
	return Shape.lathe(
		{ { 0, -long / 2 }, { wide / 2, -long / 2, true }, { wide / 2, long / 2, true }, { 0, long / 2 } },
		{ sides = 12, colour = colour }
	):Turn(0, 0, 90)
end

local function beak(Shape: any, body: any, into: any, open: boolean?)
	local z = body:Front(0, 7) or 4
	for side = 1, if open then 2 else 1 do
		local half = Shape.lathe(
			{ { 0, 0 }, { 1.15, 0, true }, { 0.7, 1.1 }, { 0, 1.9 } },
			{ sides = 10, smooth = 1, colour = 0xFF8A2E }
		)
		half:Scale(1, 1, 0.62):Turn(90, 0, 0)
		Metal.lit(half, { deep = 0.4 })
		into:Add(
			half:Turn(if open then (if side == 1 then -20 else 26) else 0, 0, 0),
			0,
			if open then 7 - (side - 1.5) * 1 else 6.9,
			z - 0.3
		)
	end
end

local function feet(Shape: any, into: any)
	for side = -1, 1, 2 do
		for i = -1, 1 do
			into:Add(
				Shape.tube(
					{ { side * 1.8, 0.35, 0.6 }, { side * 1.8 + i * 0.9, 0.35, 2.7 } },
					0.42,
					{ sides = 6, smooth = 1, colour = 0xFF8A2E }
				):Calm(0.7)
			)
		end
	end
end

-- A helmet over the head, 9 wide, with a comb on it like his robot has.
local function helmet(Shape: any, colour: any, into: any)
	local cap = Shape.lathe(
		{ { 4.95, 8.4 }, { 4.9, 9.4 }, { 4, 11.4 }, { 2, 12.6 }, { 0, 12.9 } },
		{ sides = 22, smooth = 1, colour = colour, open = true }
	):Outward()
	Metal.band(cap, function(x)
		return x
	end, -0.7, 0.7, Metal.WHITE)
	into:Add(Metal.lit(cap, { deep = 0.5 }))
	local rim = {}
	for i = 0, 17 do
		local a = i / 18 * TAU
		rim[i + 1] = { math.cos(a) * 5, 8.4, math.sin(a) * 5 }
	end
	into:Add(
		Metal.lit(
			Shape.tube(rim, 0.42, { sides = 6, closed = true, smooth = 1, colour = colour }),
			{ deep = 0.5 }
		)
	)
end

local function eyes(Shape: any, body: any, into: any, mood: string?)
	Metal.face(Shape, body, into, {
		size = 2.1,
		apart = 1.85,
		y = 7.9,
		iris = 0x3A6AE0,
		eyes = mood,
		mouth = false,
		points = 16,
		lift = 0.08,
	})
end

-- The pilot: goggles on his helmet, both wings at the levers. His seat is y = 0.
local function pilot(make)
	local Shape = make.Shape
	local out = chick(Shape, true)
	local more = Shape.new()
	eyes(Shape, out, more)
	beak(Shape, out, more, true)
	helmet(Shape, Metal.CORAL, more)
	for side = -1, 1, 2 do
		local glass = Shape.lathe(
			{ { 0, 0.5 }, { 1.1, 0.4, true }, { 1.5, 0.3, true }, { 1.6, -0.6 } },
			{ sides = 14, colour = Metal.GOLD, open = true }
		):Outward()
		glass:Paint(function(x, _, z, _, _, _, old)
			return if x * x + z * z < 1.3 then (if x + z > 0.5 then 0xE8FFFB else 0x6FE8E0) else old
		end)
		more:Add(glass:Turn(76, side * 22, 0), side * 1.8, 10.4, 4.1)
		more:Add(
			Metal.lit(Shape.ball(Vector3.new(2.6, 4.4, 1.6), 3):Paint(DOWN), { deep = 0.4 })
				:Turn(-50, 0, side * 24),
			side * 4.4,
			4,
			2.2
		)
		more:Add(
			Shape.tube(
				{ { side * 4.2, 0.4, 3.6 }, { side * 4, 3.4, 4 } },
				0.36,
				{ sides = 6, colour = Metal.GREY }
			)
		)
		more:Add(Metal.lit(Shape.ball(1.5, 2):Paint(Metal.CORAL), { deep = 0.4 }), side * 4, 3.8, 4)
	end
	return Metal.with(make, out:Add(more):Scale(1.24))
end

-- The marshal: vest, ear guards, a light stick in each wing, both up. The one who is in charge of who may start.
local function marshal(make)
	local Shape = make.Shape
	local out = chick(Shape)
	-- A vest: orange, with two bands that shine.
	out:Split(function(_, y)
		return 5.4 - y
	end, function(_, _, _, _, _, _, old)
		return Shape.Colour.mix(old, 0xFF7A2E, 0.94)
	end)
	Metal.band(out, function(_, y)
		return y
	end, 2.6, 3.7, 0xF6FFD0)
	local more = Shape.new()
	local body = out:Clone()
	eyes(Shape, body, more)
	beak(Shape, body, more, true)
	helmet(Shape, Metal.GOLD, more)
	feet(Shape, more)
	-- He stands on a plate that hovers.
	local plate = Shape.lathe({
		{ 0, -1.8 },
		{ 3.6, -1.7, true },
		{ 5.6, -0.9, true },
		{ 5.6, -0.3, true },
		{ 5.2, 0, true },
		{ 0, 0 },
	}, { sides = 20, colour = Metal.WHITE })
	Metal.band(plate, function(_, y)
		return y
	end, -0.95, -0.25, Metal.CORAL)
	more:Add(Metal.lit(plate, { deep = 0.5 }))
	for side = -1, 1, 2 do
		more:Add(Metal.lit(rodded(Shape, 2.6, 1.4, Metal.TEAL), { deep = 0.4 }), side * 4.7, 8, 0)
		more:Add(
			Metal.lit(Shape.ball(Vector3.new(2.6, 5, 1.7), 3):Paint(DOWN), { deep = 0.4 })
				:Turn(0, 0, -side * 128),
			side * 5.4,
			6.6,
			0.6
		)
		more:Add(
			Shape.tube(
				{ { side * 7, 8, 0.8 }, { side * 8, 9.6, 0.8 } },
				0.5,
				{ sides = 7, colour = Metal.INK }
			)
		)
	end
	local light = Shape.new()
	for side = -1, 1, 2 do
		light:Add(
			Shape.lathe(
				{ { 0, -2.3 }, { 2.2, -2.2 }, { 3, -1.75 } },
				{ sides = 14, colour = 0x9CF4FF, open = true }
			)
				:Outward()
		)
		light:Add(
			Shape.tube(
				{ { side * 8, 9.6, 0.8 }, { side * 9.6, 15.2, 0.8 } },
				0.72,
				{ sides = 8, colour = if side < 0 then 0xFF9A3E else 0x8CFFB0 }
			)
		)
	end
	out:Add(more)
	return {
		make.Craft.piece(out, "Plaster", { tile = false }),
		make.Craft.piece(light:Calm(1), "Neon", { light = true }),
	}
end

-- ─── Eggs with fire ─────────────────────────────────────────────────────────────────

local EGG =
	{ { 0, -6 }, { 2.6, -5.5 }, { 4.3, -3.6 }, { 4.9, -1 }, { 4.4, 2 }, { 3, 4.8 }, { 1.3, 6.3 }, { 0, 6.6 } }

-- 13 high, it flies up (+y), its face to +z. It has seen a friend.
local function egg(make)
	local Shape = make.Shape
	local out = Shape.lathe(EGG, { sides = 22, smooth = 1, colour = 0xFFF4E2 })
	local field = function(_, y)
		return y
	end
	Metal.band(out, field, -4.6, -2.6, Metal.CORAL)
	Metal.band(out, field, -2, -1.4, Metal.TEAL)
	Metal.lit(out, { deep = 0.5 })
	local more = Shape.new()
	Metal.face(Shape, out:Clone(), more, {
		size = 2,
		apart = 1.7,
		y = 2,
		iris = 0xFF6A3E,
		mouth = "sing",
		wide = 1.7,
		low = 1.7,
		points = 16,
		cheek = 0xFFA08A,
		lift = 0.1,
	})
	for i = 0, 3 do
		local fin = Metal.lit(
			Shape.slab(
				{ { 3.8, -1.6 }, { 7.6, -5.2 }, { 7.6, -8 }, { 2.6, -5.4 } },
				0.8,
				{ round = 0.2, steps = 1, colour = Metal.TEAL }
			),
			{ deep = 0.5 }
		)
		more:Add(fin:Turn(0, i * 90 + 45, 0))
	end
	more:Add(
		Metal.lit(
			Shape.lathe(
				{ { 0, -5.4 }, { 1.8, -5.6, true }, { 2.4, -7, true }, { 0, -6.6 } },
				{ sides = 12, colour = Metal.DARK }
			),
			{ deep = 0.4 }
		)
	)
	out:Add(more)
	local fire = Shape.new()
	for k, p in { { 1, 0xFF8A2E }, { 0.62, 0xFFF2C0 } } do
		fire:Add(
			Shape.lathe(
				{ { 0, -8 * p[1] }, { 1 * p[1], -4.6 * p[1] }, { 1.5 * p[1], -1.6 * p[1] }, { 0, 0.1 * k } },
				{ sides = 10, smooth = 1, colour = p[2] }
			),
			0,
			-7,
			if k == 2 then 0.9 else 0
		)
	end
	return {
		make.Craft.piece(out, "Plaster", { tile = false }),
		make.Craft.piece(fire:Calm(1), "Neon", { light = true }),
	}
end

-- The same egg once it is there: half a shell with somebody in it who cheers, the other half is his hat.
local function hatched(make)
	local Shape = make.Shape
	local function shell(top: boolean): any
		local edge = {}
		local line = if top
			then { { 0, 6.6 }, { 1.3, 6.3 }, { 3, 4.8 }, { 3.9, 3 } }
			else { { 0, -6 }, { 2.6, -5.5 }, { 4.3, -3.6 }, { 4.9, -1 } }
		-- Broken, one sees both sides of it.
		local out = Shape.lathe(line, { sides = 20, smooth = 1, colour = 0xFFF4E2, open = true }):Outward()
		out:Add(out:Clone():Flip())
		local last = line[#line]
		-- Teeth where it broke.
		for i = 0, 19 do
			local a = i / 20 * TAU
			edge[i + 1] = {
				math.cos(a) * last[1],
				last[2] + (if top then -1 else 1) * (0.7 + (i % 2) * 1.3),
				-math.sin(a) * last[1],
			}
		end
		local ring = {}
		for i = 0, 19 do
			local a = i / 20 * TAU
			ring[i + 1] = out:Vertex(math.cos(a) * last[1], last[2], -math.sin(a) * last[1])
			edge[i + 1] = out:Vertex(table.unpack(edge[i + 1]))
		end
		for i = 1, 20 do
			local n = i % 20 + 1
			for _, turn in { false, true } do
				local a, b, c, d = ring[i], ring[n], edge[n], edge[i]
				if turn then
					a, b, c, d = d, c, b, a
				end
				out:Quad(a, b, c, d, Shape.Colour.of(0xFFF4E2), 0.5, 0)
			end
		end
		return Metal.lit(out, { deep = 0.5 })
	end
	local out = chick(Shape, true):Move(0, -5, 0)
	local more = Shape.new()
	local face = Shape.new()
	local body = chick(Shape, true)
	eyes(Shape, body, face, "happy")
	beak(Shape, body, face, true)
	more:Add(face, 0, -5, 0)
	more:Add(shell(false))
	more:Add(shell(true), 0, 1.2, 0)
	for side = -1, 1, 2 do
		more:Add(
			Metal.lit(Shape.ball(Vector3.new(2.4, 4.8, 1.6), 3):Paint(DOWN), { deep = 0.4 })
				:Turn(0, 0, -side * 132),
			side * 5.2,
			2.4,
			0.6
		)
	end
	return Metal.with(make, out, more)
end

-- A clod of the trail an egg leaves. 5 across.
local function smoke(make)
	local Shape = make.Shape
	local out = Shape.puff({
		{ 0, 0, 0, 1.8 },
		{ -1.7, 0.5, 0.3, 1.25 },
		{ 1.6, -0.5, 0.5, 1.35 },
		{ 0.3, 1.6, -0.3, 1.2 },
		{ -0.6, -1.5, 0.4, 1.1 },
		{ 0.2, 0.2, 1.6, 1.1 },
	}, { detail = 4, blend = 0.1, colour = 0xFFFFFF })
	-- Smoke, not a stone: hardly any shade.
	return Metal.with(make, Metal.lit(out, { deep = 0.2, calm = 0.95 }))
end

return Far.Recipes({
	["mecha/robot_pilot"] = pilot,
	["mecha/marshal"] = { landmark = true, make = marshal },
	["mecha/egg"] = egg,
	["mecha/hatched"] = hatched,
	["mecha/smoke"] = smoke,
}, { "mecha/marshal" })
