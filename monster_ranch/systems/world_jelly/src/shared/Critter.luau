--[[
	Critter: whoever is made of jelly and large enough to be looked at. Glossy, light collects at the foot, eyes in sockets, a
	muzzle; what each of them has swallowed sits in the mould below (Kit/tower.luau).

		Critter.make(make, kind) -> pieces        "frog" "axolotl" "hippo" "puffer" "bear" "bear_glad" "octopus" "cow" "calf"
		                                          "gummy" "gummy_glad": the bear for a small place, a third of the triangles
		Critter.wet(make, body, options) -> pieces      one opaque piece with gloss; options of Craft.jelly, `face` too

	Heads are about 90 wide with their middle at the origin, front +z.
]]
local Goo = require(script.Parent.Goo)

type Any = any

local NIGHT, WHITE = 0x3A1650, 0xFFF8EE

local Critter = {}

function Critter.wet(make: Any, body: Any, options: Any): Any
	local o = table.clone(options)
	o.core, o.clear = false, 0
	o.bubbles = o.bubbles or 0
	o.gloss = o.gloss or 4
	o.wobble = o.wobble or 0.005
	local pieces = make.Craft.jelly(body, o)
	-- Gloss and skin are one piece: nobody looks through this one.
	pieces[1].shape:Add(pieces[2].shape)
	pieces[1].reflectance = 0.05
	return { pieces[1] }
end

local function ball(Shape: Any, x: number, y: number, z: number, detail: number, colour: any): Any
	return Shape.ball(Vector3.new(x, y, z), detail):Paint(colour):Soft(180)
end

-- Puts a small thing on the skin in front, sunk in by a third.
local function on(out: Any, thing: Any, x: number, y: number, lift: number)
	local z = out:Front(x, y)
	if z then
		out:Add(thing, x, y, z + lift)
	end
end

type Kind = {
	body: (Any) -> Any,
	face: Any,
	glow: any,
	gloss: number?,
	unit: number?,
	late: ((Any, Any) -> ())?,
	light: boolean?, -- its face is put on, not carved
}
local Kinds: { [string]: Kind } = {}

-- Lime. Eyes on top of the head, a mouth from here to there, freckles.
Kinds.frog = {
	glow = 0xF6FF7A,
	body = function(Shape)
		local skin = 0x57D63C
		local out = Shape.puff({
			{ 0, -6, 0, 34 },
			{ 25, -14, 8, 21 },
			{ -25, -14, 8, 21 },
			{ 21, 20, 9, 16.5 },
			{ -21, 20, 9, 16.5 },
		}, { detail = 4, blend = 0.3, colour = skin })
		out:Split(function(x, y)
			return -19 - y + 0.006 * x * x
		end, 0xF4FFC0)
		return out
	end,
	face = {
		cute = true,
		cell = 1.2,
		sides = 12,
		y = 21,
		size = 21,
		apart = 1.02,
		mouth = "laugh",
		wide = 2,
		drop = 1.5,
		iris = 0xFFB52E,
		pupil = 0.66,
		cheeks = 0xFF8FA8,
		lid = 0.1,
	},
	late = function(Shape, out)
		for i, at in { { -8, 9, 5 }, { 7, 13, 4 }, { 1, 4, 3 } } do
			on(
				out,
				ball(Shape, at[3], at[3], 1.6, 1, if i == 2 then 0x9CF06A else 0x2FA53A),
				at[1],
				at[2] + 4,
				0.1
			)
		end
	end,
}

-- Pink, six feathers around its face, always pleased.
Kinds.axolotl = {
	glow = 0xFFD9E8,
	body = function(Shape)
		local skin = 0xFF8FBE
		local out = Shape.puff({
			{ 0, 2, 0, 35 },
			{ 23, -8, 8, 21 },
			{ -23, -8, 8, 21 },
			{ 0, -12, 22, 18 },
		}, { detail = 4, blend = 0.4, colour = skin })
		for _, side in { -1, 1 } do
			for k = 0, 2 do
				local lift = 32 - 34 * k
				local plume = Shape.tube({ { 0, 0, 0 }, { 14, 3, -2 }, { 28, 9, -6 } }, function(t)
					return 5.4 - 3 * t
				end, { sides = 6, smooth = 1, cap = "round", colour = 0xE0407E, soft = 180 })
				for j = 0, 1 do
					for _, up in { -1, 1 } do
						plume:Add(
							Shape.ball(Vector3.new(6, 12 - 2 * j, 3.6), 1)
								:Paint(0xFF4F8A)
								:Soft(180)
								:Turn(0, 0, up * -24),
							9 + 11 * j,
							1.4 + 2.2 * j + up * 6,
							-1.4 * j
						)
					end
				end
				if side < 0 then
					plume:Mirror("x")
				end
				out:Add(plume:Turn(0, side * 12, side * lift), side * (28 - 2 * k), 17 - 14 * k, -4)
			end
		end
		return out
	end,
	face = {
		cute = true,
		cell = 1.2,
		sides = 12,
		y = 3,
		size = 17,
		apart = 1.42,
		mouth = "smile",
		wide = 1.9,
		drop = 0.7,
		iris = 0x7A2FB0,
		pupil = 0.76,
		cheeks = 0xFF4F8A,
		lid = 0.06,
	},
}

-- Blueberry. Mostly muzzle; two teeth that went their own way.
Kinds.hippo = {
	glow = 0x8FE6FF,
	body = function(Shape)
		local skin = 0x4C7BF0
		local out = Shape.puff({
			{ 0, 16, -4, 27 },
			{ 0, 30, -4, 20 },
			{ 17, -10, 16, 23 },
			{ -17, -10, 16, 23 },
			{ 0, -18, 14, 20 },
		}, { detail = 4, blend = 0.34, colour = skin })
		out:Split(function(x, y, z)
			return math.min(-2 - y + 0.12 * z - 0.004 * x * x, (z - 4) / 3)
		end, 0xA9C8FF)
		for _, side in { -1, 1 } do
			local one = ball(Shape, 13, 14, 7, 2, skin)
			one:Add(ball(Shape, 7.6, 8.6, 4, 2, 0xFF9CC4), 0, -0.6, 2.4)
			out:Add(one:Turn(-10, side * 18, side * -22), side * 20, 46, -4)
		end
		return out
	end,
	face = {
		cute = true,
		cell = 1.2,
		sides = 12,
		y = 24,
		size = 17,
		apart = 0.94,
		mouth = "smile",
		wide = 2.5,
		drop = 2.4,
		iris = 0x2B2F8A,
		pupil = 0.72,
		cheeks = false,
		lid = 0.2,
	},
	late = function(Shape, out)
		for _, side in { -1, 1 } do
			on(out, ball(Shape, 7, 5, 3.4, 2, 0x27348F), side * 11, 1, -0.4)
			local tooth = Shape.lathe(
				{ { 0, 9 }, { 3, 8 }, { 4, 0 }, { 0, -1 } },
				{ sides = 8, smooth = 1, colour = WHITE, soft = 180 }
			)
			on(out, tooth:Turn(6, 0, side * -7), side * 13, -21, 1)
		end
	end,
}

-- Mango. Held its breath too long; wears the cherry of the whole tower.
Kinds.puffer = {
	glow = 0xFFF08A,
	body = function(Shape)
		local skin = 0xFF9A2E
		local out = Shape.ball(Vector3.new(80, 74, 74), 4):Paint(skin):Soft(180)
		out:Split(function(_, y, z)
			return -8 - y + 0.1 * z
		end, 0xFFF3C0)
		for i = 0, 25 do
			-- Spikes everywhere but in the face.
			local up = 1 - 2 * (i + 0.5) / 26
			local a = i * 2.39996
			local flat = math.sqrt(1 - up * up)
			local x, y, z = math.sin(a) * flat, up, math.cos(a) * flat
			if z > 0.35 and y > -0.75 and y < 0.86 then
				continue
			end
			out:Add(
				Shape.lathe(
					{ { 0, 13 }, { 2.6, 5 }, { 4.6, -2 }, { 0, -3 } },
					{ sides = 5, colour = if y < -0.2 then 0xFFD36A else 0xE4672E, soft = 180 }
				)
					:Turn(math.deg(math.acos(y)), 0, 0)
					:Turn(0, math.deg(math.atan2(x, z)), 0),
				x * 39,
				y * 36,
				z * 36
			)
		end
		for _, side in { -1, 1 } do
			out:Add(
				Shape.slab(Shape.Outline.leaf(26, 20, 4), 4, { puff = 2, rings = 1, colour = 0xFF6A4D })
					:Turn(0, side * -24, side * 14 + (if side < 0 then 180 else 0))
					:Outward(),
				side * 46,
				-4,
				4
			)
		end
		out:Add(ball(Shape, 26, 25, 26, 3, Goo.RED), 0, 46, 0)
		out:Add(
			Shape.tube(
				{ { 0, 56, 0 }, { 3, 68, 0 }, { 13, 76, 0 } },
				1.7,
				{ sides = 5, smooth = 1, cap = "round", colour = 0x3FBF62 }
			)
		)
		return out
	end,
	face = {
		cute = true,
		cell = 1.2,
		sides = 12,
		y = 7,
		size = 21,
		apart = 0.98,
		mouth = false,
		iris = 0x2FB6C9,
		pupil = 0.62,
		cheeks = 0xFF6A7A,
		lid = 0.02,
	},
	late = function(Shape, out)
		-- Lips like for a kiss: it is holding its breath.
		local lips = Shape.tube(
			Goo.arc(14, function()
				return 5.4
			end),
			3,
			{ closed = true, sides = 6, smooth = 1, colour = 0xFF5A6E, soft = 180 }
		)
		lips:Add(ball(Shape, 9, 9, 3, 1, 0x5A1230), 0, 0, -0.8)
		on(out, lips:Turn(8, 0, 0), 0, -13, 1.6)
	end,
}

-- A gummy bear, 60 tall, its middle at 0, arms wide open so that eight can hold hands: 56 from hand to hand. White: the
-- clone brings the colour, and leaves nose and eyes alone.
local function gummy(glad: boolean): Kind
	return {
		glow = 0xFFFFFF,
		unit = 34,
		gloss = 3,
		body = function(Shape)
			local out = Shape.puff({
				{ 0, -8, 0, 13.4 },
				{ 0, 13, 1, 12 },
				{ 0, 9.6, 9, 6.4 },
			}, { detail = 3, blend = 0.3, colour = 0xFFFFFF })
			-- Arms and legs are lumps of their own, as in the mould they come from; the soles have a heart.
			for _, side in { -1, 1 } do
				out:Add(
					ball(Shape, 21, 13, 13, 2, 0xFFFFFF):Turn(0, side * -14, side * 14),
					side * 17.6,
					3,
					2
				)
				out:Add(ball(Shape, 14.6, 20, 16, 2, 0xFFFFFF):Turn(-24, 0, side * 14), side * 9, -21, 5)
				out:Add(ball(Shape, 9, 3, 8.4, 1, 0xFFD9E6):Turn(-24, 0, side * 14), side * 11.4, -29.4, 9)
			end
			-- A tummy one would like to poke.
			on(out, ball(Shape, 17, 15, 4, 2, 0xFFEAF3), 0, -9, -0.6)
			for _, side in { -1, 1 } do
				local one = ball(Shape, 10, 10, 6, 2, 0xFFFFFF)
				one:Add(ball(Shape, 5.6, 5.6, 3, 1, 0xFFD9E6), 0, -0.4, 2.2)
				out:Add(one, side * 9.6, 24, 0)
			end
			return out
		end,
		face = {
			cute = true,
			cell = 1.3,
			sides = 10,
			y = 15.4,
			size = 7,
			apart = 0.84,
			mouth = if glad then "laugh" else "smile",
			wide = if glad then 0.9 else 0.8,
			drop = 1,
			nose = { colour = NIGHT, wide = 0.5, tall = 0.34, y = 0.56 },
			iris = 0x8A3FC0,
			pupil = 0.76,
			cheeks = 0xFFC4D6,
			lid = 0.06,
			skin = 0xF4E6F2,
		},
	}
end
Kinds.bear, Kinds.bear_glad = gummy(false), gummy(true)

-- Eyes that are balls and a mouth, laid on the skin.
local function wake(Shape: Any, out: Any, o: Any)
	local into = Shape.new()
	for _, side in { -1, 1 } do
		Goo.on(out, Goo.ball(Shape, o.size, o.iris), side * o.apart, o.y, into, o.size * 0.06)
		Goo.on(
			out,
			Goo.disc(Shape, o.size * 0.7, o.size * 0.45, o.cheeks, 7):Minor(),
			side * o.apart * 1.5,
			o.y - o.size * 0.8,
			into,
			o.size * 0.05
		)
	end
	if o.glad then
		Goo.on(out, Goo.mouth(Shape, o.wide, o.wide * 0.6), 0, o.low, into, o.size * 0.08)
	else
		Goo.on(
			out,
			Goo.line(Shape, { { -o.wide / 2, 0 }, { 0, -o.wide * 0.2 }, { o.wide / 2, 0 } }, o.size * 0.07),
			0,
			o.low,
			into,
			o.size * 0.08
		)
	end
	if o.nose then
		Goo.on(
			out,
			ball(Shape, o.nose, o.nose * 0.7, o.nose * 0.7, 1, NIGHT):Minor(),
			0,
			o.low + o.wide * 0.5,
			into,
			0
		)
	end
	out:Add(into)
end

local function small(glad: boolean): Kind
	return {
		glow = 0xFFFFFF,
		unit = 34,
		gloss = 2,
		light = true,
		body = function(Shape)
			local out = ball(Shape, 27, 28, 25, 2, 0xFFFFFF):Move(0, -8, 0)
			out:Add(ball(Shape, 25, 23, 23, 2, 0xFFFFFF), 0, 13, 1)
			out:Add(ball(Shape, 13, 10, 9, 2, 0xFFFFFF), 0, 9, 10)
			for _, side in { -1, 1 } do
				out:Add(
					ball(Shape, 21, 13, 13, 1, 0xFFFFFF):Turn(0, side * -14, side * 14),
					side * 17.6,
					3,
					2
				)
				out:Add(ball(Shape, 14.6, 20, 16, 1, 0xFFFFFF):Turn(-24, 0, side * 14), side * 9, -21, 5)
				out:Add(ball(Shape, 10, 10, 6, 1, 0xFFFFFF), side * 9.6, 24, 0)
				out:Add(ball(Shape, 5.6, 5.6, 3, 1, 0xFFD9E6), side * 9.6, 23.6, 2.6)
			end
			return out
		end,
		face = {
			size = 7,
			apart = 5.6,
			y = 16,
			low = 7.6,
			wide = if glad then 6 else 5,
			glad = glad,
			nose = 3.6,
			iris = 0x8A3FC0,
			cheeks = 0xFFC4D6,
		},
	}
end
Kinds.gummy, Kinds.gummy_glad = small(false), small(true)

-- Grape, eight arms that end in hands. 100 across.
Kinds.octopus = {
	glow = 0xFF8FD0,
	body = function(Shape)
		local skin = 0x9A55F0
		local out = Shape.puff({
			{ 0, 20, 0, 27 },
			{ 0, 6, 3, 23 },
			{ 0, 34, -5, 22 },
		}, { detail = 4, blend = 0.4, colour = skin })
		Goo.around(8, function(a, i)
			local c, s = math.cos(a), math.sin(a)
			local high = if i % 2 == 0 then 20 else 4
			out:Add(Shape.tube({
				{ c * 13, -6, s * 13 },
				{ c * 31, -17, s * 31 },
				{ c * 44, -10 + high * 0.4, s * 44 },
				{ c * 46, high, s * 46 },
				{ c * 39, high + 6, s * 39 },
			}, function(t)
				return 8 - 5.4 * t
			end, { sides = 6, smooth = 1, cap = "round", colour = skin, soft = 180 }))
			for k = 0, 1 do
				out:Add(
					ball(Shape, 4.4, 2.2, 4.4, 1, 0xFFC4EC),
					c * (26 + 10 * k),
					-9 + 2 * k,
					s * (26 + 10 * k)
				)
			end
		end, math.pi / 8)
		return out
	end,
	face = {
		cute = true,
		cell = 1.2,
		sides = 12,
		y = 18,
		size = 16,
		apart = 0.92,
		mouth = "laugh",
		wide = 1.1,
		iris = 0xFFB52E,
		pupil = 0.66,
		cheeks = 0xFF5FB0,
		lid = 0.05,
	},
}

-- A cow in a swimming ring, 60 long. Nobody has asked her.
Kinds.cow = {
	glow = 0xFFE3F0,
	body = function(Shape)
		local out = Shape.puff({
			{ 0, 14, 20, 14 },
			{ 7, 6, 28, 9 },
			{ -7, 6, 28, 9 },
			{ 0, -4, -2, 18 },
			{ 0, -4, -16, 17 },
		}, { detail = 4, blend = 0.3, colour = 0xFFFFFF })
		out:Split(function(x, y, z)
			return if z > 14 and y < 9
				then -1
				else math.noise(x * 0.055 + 4, y * 0.055, z * 0.055 + 2) - 0.13 + (if z > 20
					then 0.16 * (x - 6) / 8 - 0.1
					else 0)
		end, 0x7A4FB0)
		out:Split(function(x, y, z)
			return math.min((z - 22) / 3, 8.6 - y - 0.02 * x * x)
		end, 0xFFB3CF)
		for _, side in { -1, 1 } do
			out:Add(ball(Shape, 15, 6, 8, 2, 0x7A4FB0):Turn(0, 0, side * -18), side * 17, 17, 16)
			out:Add(
				Shape.tube(
					{ { side * 7, 25, 17 }, { side * 11, 31, 17 }, { side * 9, 36, 18 } },
					{ 2.6, 2, 0.8 },
					{ sides = 6, smooth = 1, cap = "round", colour = 0xFFE3A6, soft = 180 }
				)
			)
			for _, z in { 8, -18 } do
				out:Add(
					Shape.lathe(
						{ { 0, 0 }, { 4.6, 0 }, { 4.2, -12 }, { 0, -13 } },
						{ sides = 7, colour = 0xFFFFFF, soft = 60 }
					):Paint(0x5A2A86, function(_, y)
						return y < -8
					end),
					side * 9,
					-16,
					z
				)
			end
		end
		-- The ring, red and white.
		local ring = Shape.tube(
			Goo.arc(20, function()
				return 25
			end),
			7,
			{ closed = true, sides = 7, smooth = 1, colour = 0xFFFFFF, soft = 180 }
		):Turn(90, 0, 0)
		ring:Paint(0xFF3D5E, function(x, _, z)
			return math.sin(math.atan2(z, x) * 5) > 0
		end)
		out:Add(ring, 0, -7, -6)
		return out
	end,
	face = {
		cute = true,
		cell = 1.1,
		sides = 12,
		y = 17,
		size = 9.6,
		apart = 0.8,
		mouth = "smile",
		wide = 1,
		drop = 1.7,
		iris = 0x5A3A8A,
		pupil = 0.74,
		cheeks = false,
		lid = 0.22,
		angle = -0.4,
	},
	late = function(Shape, out)
		for _, side in { -1, 1 } do
			on(out, ball(Shape, 3, 2.4, 1.6, 1, 0xB04A80), side * 5.4, 6.4, 0.1)
		end
	end,
}

-- A young whale, 72 long, on its way somewhere. She sings.
Kinds.calf = {
	glow = 0xA0F6FF,
	unit = 40,
	body = function(Shape)
		local skin = 0x1FB9E8
		local out = Shape.puff({
			{ 0, 2, 6, 21 },
			{ 9, -3, 12, 15 },
			{ -9, -3, 12, 15 },
			{ 0, 2, -12, 16 },
			{ 0, 5, -28, 9 },
			{ 0, 10, -39, 5 },
		}, { detail = 3, blend = 0.4, colour = skin })
		out:Split(function(_, y, z)
			return -5 - y + z * 0.12
		end, 0xE2FFF8)
		for _, side in { -1, 1 } do
			out:Add(ball(Shape, 22, 4, 12, 1, skin):Turn(0, side * 32, side * 14), side * 10, 14, -44)
			out:Add(ball(Shape, 24, 4.6, 12, 1, 0x1597CC):Turn(0, side * 24, side * -24), side * 27, -10, 2)
		end
		for i = 0, 2 do
			out:Add(ball(Shape, 7 - i, 7 - i, 7 - i, 1, 0xE8FBFF), 2 * (i % 2), 26 + 7 * i, 4)
		end
		return out
	end,
	light = true,
	face = { y = 5, size = 10, apart = 13, wide = 20, low = -4.5, iris = 0x2B6FD8, cheeks = 0xFF8FB4 },
}

function Critter.make(make: Any, kind: string): Any
	local row = Kinds[kind]
	local Shape = make.Shape
	local pieces = Critter.wet(make, row.body(Shape), {
		unit = row.unit or 70,
		glow = row.glow,
		gloss = row.gloss or 3,
		face = if row.light then nil else row.face,
	})
	if row.light then
		wake(Shape, pieces[1].shape, row.face)
	end
	if row.late then
		row.late(Shape, pieces[1].shape)
	end
	return pieces
end

return Critter
