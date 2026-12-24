-- Who lives here: the god of thunder and the cloud he makes of himself, three statues that cheat, a winged pony. All face +z.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Marble = require(script.Parent.Parent.Marble)
local Skin = require(script.Parent.Parent.Skin)

local FUR, CREAM = 0xF2A03C, 0xFFF2D8

-- ─── The hamster: 10 tall without his wreath, on 0 ──────────────────────────────────

local HAMSTER = {
	{ 0, 3.4, 0, 3.5 }, -- belly
	{ 0, 6.6, 0.3, 3.1 }, -- head
	{ -1.9, 5.7, 1.5, 1.75 }, -- cheeks full of who knows what
	{ 1.9, 5.7, 1.5, 1.75 },
	{ 0, 6, 2.2, 1.2 },
}

local function hamster(make)
	local Shape = make.Shape
	local field = Skin.field(HAMSTER, 0.42)
	local body = Skin.make(Shape, field, { detail = 8, centre = { 0, 5, 0 }, reach = 14, colour = FUR })
	-- A pale face, and a white stripe that runs up the brow.
	body:Split(function(x, y, z)
		local mask = 1 - math.sqrt((x / 3.3) ^ 2 + ((y - 5.2) / 1.7) ^ 2)
		local stripe = 0.42 - math.abs(x)
		return math.min(math.max(mask, if y > 5 then stripe else -1), z - 0.6)
	end, function()
		return CREAM
	end)
	-- The cloth: over the left shoulder, round the belly. White with a red seam.
	body:Split(function(x, y)
		return 3.9 - x * 0.42 - y
	end, function()
		return Marble.RED
	end)
	body:Split(function(x, y)
		return 3.35 - x * 0.42 - y
	end, function()
		return Marble.WHITE
	end)
	Marble.stone(body, { calm = 0.7, deep = 0.5 })
	local more = Shape.new()
	Marble.face(Shape, body, more, {
		size = 1.35,
		apart = 1.36,
		y = 7.15,
		iris = 0x6A3A1E,
		mouth = false,
		points = 20,
		cheeks = false,
		look = { 0, 0.4 },
	})
	-- A roar with two teeth in it.
	local mouth = Marble.bowl(Shape, 1.7, 1.35, Marble.MOUTH, 18)
	mouth:Add(Marble.disc(Shape, 0.9, 0.55, Marble.TONGUE, 12), 0, -0.92, 0.04)
	for side = -1, 1, 2 do
		mouth:Add(
			Marble.flat(Shape, { { -0.23, 0 }, { -0.21, -0.5 }, { 0.21, -0.5 }, { 0.23, 0 } }, 0xFFFFFF),
			side * 0.25,
			0,
			0.06
		)
	end
	Marble.on(body, mouth, 0, 5.75, more, 0.06)
	Marble.on(body, Shape.ball(Vector3.new(0.72, 0.5, 0.5), 3):Paint(0xF2707C), 0, 6.3, more, 0.1)
	for side = -1, 1, 2 do
		-- Brows of a god: thick, dark, and as angry as he can.
		Marble.on(
			body,
			Marble.line(Shape, { { -0.85, side * 0.3 }, { 0.85, -side * 0.3 } }, 0.5, 0x7A3A12),
			side * 1.3,
			8.2,
			more,
			0.2
		)
		Marble.on(body, Marble.disc(Shape, 1.15, 0.7, Marble.CHEEK, 14), side * 2.6, 5.5, more, 0.05)
		local ear = Shape.ball(Vector3.new(1.9, 1.9, 0.9), 4, 2):Paint(FUR)
		ear:Add(Marble.disc(Shape, 1.15, 1.15, 0xFFB0A0, 14), 0, 0, 0.47)
		more:Add(Marble.stone(ear, { deep = 0.4 }):Turn(0, side * 14, -side * 22), side * 2.25, 9.2, -0.1)
		-- Feet stick out from under the cloth.
		more:Add(
			Shape.ball(Vector3.new(1.7, 0.9, 2.3), 3):Paint(0xFFB59A):Turn(0, side * 16, 0),
			side * 1.6,
			0.35,
			3
		)
	end
	-- A clasp of gold where the cloth ends on the shoulder.
	Marble.on(
		body,
		Marble.stone(Shape.ball(Vector3.new(1.2, 1.2, 0.5), 3):Paint(Marble.GOLD)),
		-1.9,
		4.6,
		more,
		0.1
	)
	-- The wreath is too large for him: it sits on one ear.
	local wreath = Marble.wreath(Shape, 3, 7, 1.7, { colours = { 0xFFD13E, 0xFFB01F }, open = 2.75 })
	more:Add(Marble.stone(wreath, { deep = 0.45 }):Turn(-78, 0, 0):Turn(0, 0, -9), 0.2, 9, -0.2)
	return Marble.with(make, body, more)
end

-- Both arms and the bolt they hold up: turns about the shoulders (0 = 5.2 over his feet).
local function thunder(make)
	local Shape = make.Shape
	-- High over his right ear, so that the whole face is free.
	local out = Marble.bolt(Shape, 13, 5, 1.2):Turn(0, 0, -20):Move(3.5, 1.7, 2.1):Calm(0.85)
	local arms = Shape.new()
	arms:Add(
		Shape.tube(
			{ { 2.8, -0.7, 0.7 }, { 4.5, 0.8, 1.6 }, { 4.2, 3.4, 2.6 } },
			0.72,
			{ sides = 9, smooth = 3, colour = FUR }
		)
	)
	-- The other paw on his hip.
	arms:Add(
		Shape.tube(
			{ { -2.8, -0.7, 0.7 }, { -4.7, -1.7, 1 }, { -3.2, -2.9, 1.9 } },
			0.72,
			{ sides = 9, smooth = 3, colour = FUR }
		)
	)
	for _, p in { { 4.1, 3.9, 3 }, { -3, -3, 2.1 } } do
		arms:Add(Shape.ball(Vector3.new(1.6, 1.4, 1.5), 3):Paint(0xFFB59A), p[1], p[2], p[3])
	end
	return Marble.with(make, Marble.stone(arms, { deep = 0.45, calm = 0.7 }), out)
end

-- ─── The cloud he makes of himself: 100 tall, in two halves that slide apart ────────

local function storm(side: number)
	return function(make)
		local Shape = make.Shape
		local s = side
		local cloud = Shape.puff({
			{ s * 9, 20, 0, 25 },
			{ s * 35, 13, -2, 15 },
			{ s * 38, 32, -4, 13 },
			{ s * 6, 8, 10, 16 },
		}, { detail = 6, blend = 0.1, colour = 0x3E3FA6 })
		cloud:Add(Shape.puff({
			{ s * 8, 62, 2, 27 },
			{ s * 28, 50, 8, 17 },
			{ s * 10, 78, 0, 16 },
			{ s * 9, 48, 14, 15 },
		}, { detail = 7, blend = 0.1, colour = 0x3E3FA6 }))
		cloud:Add(Shape.ball(Vector3.new(21, 21, 13), 4):Paint(0x3E3FA6), s * 29, 84, -3)
		cloud:Paint(function(_, y, _, nx, ny, nz)
			local light = nx * -0.4 + ny * 0.75 + nz * 0.35
			local base = Shape.Colour.mix(0x2A2A7E, 0x5B5BD0, math.clamp(y / 100 + 0.1, 0, 1))
			base = Shape.Colour.mix(base, 0xB9B6FF, math.clamp(light * 1.1, 0, 1) ^ 1.4 * 0.85)
			-- The sun is behind him: a rim of gold.
			return Shape.Colour.mix(base, 0xFFCF6A, math.clamp(ny * 0.7 - nz * 0.75 - 0.35, 0, 1))
		end)
		cloud:Calm(0.75)
		local more = Shape.new()
		-- An eye of gold under a heavy brow, half of a mouth like a bolt.
		local eye = Marble.flat(Shape, {
			{ -8.5 * s, -2.5 },
			{ -4 * s, -7 },
			{ 4 * s, -7 },
			{ 8.5 * s, -1 },
			{ 8.5 * s, 7.5 },
		}, 0xFFE066)
		eye:Add(Marble.disc(Shape, 6, 7.5, 0x2A1E6E, 14), -0.5 * s, -0.5, 0.5)
		Marble.on(cloud, eye, s * 14, 66, more, 1.2)
		-- The mouth: a bolt that lies down, half of it on each side.
		local front = cloud:Front(s * 8, 47) or 28
		more:Add(
			Marble.flat(Shape, {
				{ 0, 5 },
				{ s * 6, 1 },
				{ s * 11, 6 },
				{ s * 19, 2 },
				{ s * 15, -4 },
				{ s * 11, -1 },
				{ s * 6, -7 },
				{ 0, -3 },
			}, 0xFFE066),
			0,
			47,
			front + 2.4
		)
		return Marble.with(make, cloud, more)
	end
end

-- ─── Statues: they sit, 12 tall, on 0. Arms and eyes are things of their own ────────

local function statue(kind: string)
	return function(make)
		local Shape = make.Shape
		-- A cloth of stone: a bell with folds, a hem and a sash of gold.
		local body = Shape.lathe({
			{ 0, 0 },
			{ 3.5, 0, true },
			{ 3.7, 0.5 },
			{ 3.3, 1.7 },
			{ 2.6, 3.8 },
			{ 2.1, 5.4 },
			{ 1.7, 6.6 },
			{ 0, 7 },
		}, {
			sides = 27,
			smooth = 1,
			colour = Marble.WHITE,
			wave = function(angle, share)
				return 1 + 0.07 * math.cos(angle * 9) * math.clamp(1.1 - share * 1.4, 0, 1)
			end,
		})
		for i, colour in { Marble.GOLD, Marble.WHITE } do
			body:Split(function(x, y)
				return 5.1 - (i - 1) * 0.75 - x * 0.55 - y
			end, function()
				return colour
			end)
		end
		body:Split(function(_, y)
			return 0.55 - y
		end, function()
			return Marble.GOLD
		end)
		for side = -1, 1, 2 do
			body:Add(Shape.ball(Vector3.new(2, 1.2, 2.2), 3):Paint(Marble.WHITE), side * 1.35, 0.5, 3.4)
		end
		local head = Skin.make(
			Shape,
			Skin.field({ { 0, 9.3, 0, 3.05 }, { -1, 8.4, 1.2, 1.9 }, { 1, 8.4, 1.2, 1.9 } }, 0.35),
			{ detail = 5, centre = { 0, 9, 0.2 }, reach = 8, colour = Marble.WHITE }
		)
		local more = Shape.new()
		for side = -1, 1, 2 do
			if kind == "cat" then
				local ear = Shape.lathe(
					{ { 1.35, 0 }, { 0.9, 1.3 }, { 0.25, 2.5 }, { 0, 2.65 } },
					{ sides = 10, smooth = 1, colour = Marble.WHITE }
				)
				more:Add(ear:Scale(1, 1, 0.7):Turn(0, 0, -side * 24), side * 1.75, 11, 0)
			elseif kind == "bear" then
				local ear = Shape.ball(Vector3.new(2.3, 2.3, 1.3), 4):Paint(Marble.WHITE)
				ear:Add(Marble.disc(Shape, 1.35, 1.35, 0xB9BFF2, 12), 0, 0, 0.68)
				more:Add(ear:Turn(0, 0, -side * 20), side * 2.3, 11.8, 0)
			else
				local ear = Shape.tube(
					{ { side * 0.9, 11.4, 0 }, { side * 1.3, 13.6, 0 }, { side * 2.5, 15.6, 0.3 } },
					function(t)
						return 0.72 + 0.3 * math.sin(t * math.pi)
					end,
					{ sides = 9, smooth = 3, colour = Marble.WHITE }
				)
				more:Add(ear)
			end
		end
		Marble.stone(head)
		Marble.stone(body)
		Marble.stone(more)
		for side = -1, 1, 2 do
			-- Eyes cut into the stone; what looks out of them is another thing (gaze).
			Marble.on(head, Marble.disc(Shape, 1.95, 2.3, 0x6D78D6, 18), side * 1.35, 9.6, more, 0.04)
			Marble.on(head, Marble.disc(Shape, 1.7, 1.95, 0xFFFFFF, 18), side * 1.35, 9.52, more, 0.08)
			Marble.on(head, Marble.disc(Shape, 1.2, 0.7, 0xB9BFF2, 12), side * 2.3, 8.2, more, 0.05)
		end
		Marble.on(head, Shape.ball(Vector3.new(0.85, 0.55, 0.5), 2):Paint(Marble.GOLD), 0, 8.75, more, 0.1)
		-- A mouth that knows nothing at all.
		Marble.on(
			head,
			Marble.line(
				Shape,
				{ { -0.75, 0 }, { -0.25, 0.16 }, { 0.25, -0.1 }, { 0.75, 0.12 } },
				0.26,
				0x4A54B4
			),
			0,
			7.8,
			more,
			0.08
		)
		local wreath = Marble.wreath(Shape, 2.95, 5, 1.9, { colours = { 0xFFD13E, 0xFFB01F }, open = 2.5 })
		more:Add(Marble.stone(wreath, { deep = 0.45 }):Turn(-80, 0, 0), 0, 11.2, 0)
		return Marble.with(make, body:Add(head), more)
	end
end

-- An arm that hangs down from its shoulder (0) and holds nothing. 5 long.
local function arm(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 0.4, 0 }, { 0.3, -1.8, 0.4 }, { 0, -3.6, 1.2 } }, function(t)
		return 0.85 - 0.12 * t
	end, { sides = 9, smooth = 3, colour = Marble.WHITE })
	out:Add(Shape.ball(Vector3.new(1.9, 1.7, 1.8), 3):Paint(Marble.WHITE), 0, -4, 1.4)
	out:Add(
		Shape.tube(
			{ { -0.8, -2.5, 0.85 }, { 0, -2.6, 1.7 }, { 0.95, -2.5, 0.85 }, { 0.1, -2.35, 0 } },
			0.22,
			{ sides = 5, closed = true, smooth = 2, colour = Marble.GOLD }
		)
	)
	return Marble.with(make, Marble.stone(out, { deep = 0.7 }))
end

-- The two pupils, for the eyes of a statue: they are pushed about by the world. Origin in the middle between the eyes.
local function gaze(make)
	local Shape = make.Shape
	local out = Shape.new()
	for side = -1, 1, 2 do
		out:Add(Marble.disc(Shape, 1.2, 1.4, Marble.INK, 14), side * 1.35, 0, 0)
		out:Add(Marble.disc(Shape, 0.36, 0.4, 0xFFFFFF, 8), side * 1.35 - 0.2, 0.3, 0.05)
	end
	return Marble.with(make, out:Plain("ball"))
end

-- ─── The pony: 13 long, round, in a gallop. Wings are a thing of their own ──────────

-- { hip, knee, hoof }: in front they reach out, behind they push off.
local LEGS = {
	{ { -1.35, -1, 1.7 }, { -1.6, -2, 4 }, { -1.6, -3.7, 5 } },
	{ { 1.35, -1, 1.7 }, { 1.6, -1.2, 4.3 }, { 1.6, -2.4, 6 } },
	{ { -1.35, -0.9, -2.7 }, { -1.6, -3, -3.9 }, { -1.6, -3.7, -6.2 } },
	{ { 1.35, -0.9, -2.7 }, { 1.6, -2.4, -4.6 }, { 1.6, -2.2, -7 } },
}

local function pony(make)
	local Shape = make.Shape
	local WHITE = Marble.WHITE
	local body = Skin.make(
		Shape,
		Skin.field({ { 0, 0.1, 1.2, 2.5 }, { 0, 0.2, -2, 2.55 } }, 0.5),
		{ detail = 5, centre = { 0, 0, -0.4 }, reach = 9, colour = WHITE }
	)
	body:Add(Shape.tube({ { 0, 0.8, 2 }, { 0, 3.4, 3 }, { 0, 5.4, 3.7 } }, function(t)
		return 2 - 0.5 * t
	end, { sides = 12, smooth = 2, colour = WHITE }))
	for _, leg in LEGS do
		body:Add(Shape.tube(leg, function(t)
			return 1.15 - 0.4 * t
		end, { sides = 9, smooth = 2, colour = WHITE }))
		local knee, foot = leg[2], leg[3]
		local hoof = {}
		for i = 1, 3 do
			hoof[i] = foot[i] + (foot[i] - knee[i]) * 0.32
		end
		body:Add(Shape.tube({ foot, hoof }, 0.98, { sides = 9, cap = "flat", colour = Marble.GOLD }))
	end
	local head = Skin.make(
		Shape,
		Skin.field({ { 0, 6.6, 3.9, 2.35 }, { 0, 5.6, 5.9, 1.6 } }, 0.35),
		{ detail = 7, centre = { 0, 6.3, 4.6 }, reach = 8, colour = WHITE }
	)
	for side = -1, 1, 2 do
		local ear = Shape.lathe(
			{ { 0.7, 0 }, { 0.65, 0.7 }, { 0.2, 1.9 }, { 0, 2 } },
			{ sides = 8, smooth = 1, colour = WHITE }
		)
		body:Add(ear:Turn(-12, 0, -side * 24), side * 1.3, 8.3, 3.4)
	end
	Marble.stone(body)
	Marble.stone(head)
	local more = Shape.new()
	Marble.face(Shape, head, more, {
		size = 1.5,
		apart = 1.35,
		y = 7,
		iris = 0x2F7BE6,
		mouth = "smile",
		wide = 1.1,
		low = 2.1,
		points = 18,
	})
	for side = -1, 1, 2 do -- nostrils
		Marble.on(head, Marble.disc(Shape, 0.3, 0.4, 0x7C86DE, 8), side * 0.5, 5.9, more, 0.05)
	end
	body:Add(head)
	-- Mane and tail: fat locks in the colours of the morning.
	local COLOURS = { 0xFFB347, 0xFF8C7A, 0xFFD66B }
	for i, p in { { 9.1, 4.3 }, { 8.6, 2.5 }, { 7.1, 1.5 }, { 5.4, 1.4 }, { 3.9, 0.9 }, { 2.7, 0 } } do
		local lock = Shape.ball(Vector3.new(1.8, 2.3, 2), 3):Paint(COLOURS[i % 3 + 1])
		more:Add(
			Marble.stone(lock, { deep = 0.4 }):Turn(24 - 10 * i, 0, (i % 2 * 2 - 1) * 14),
			(i % 2 - 0.5) * 0.7,
			p[1],
			p[2]
		)
	end
	for i = -1, 1 do
		more:Add(Marble.stone(
			Shape.tube({
				{ 0, 1, -4.6 },
				{ i * 0.8, 2.6, -6.6 },
				{ i * 1.7, 1.4 + i * 0.4, -9.2 },
				{ i * 1.6, 2.4, -11 },
			}, function(t)
				return 0.95 * math.sin((t * 0.88 + 0.12) * math.pi) + 0.08
			end, { sides = 6, smooth = 3, colour = COLOURS[i + 2] }),
			{ deep = 0.4 }
		))
	end
	return Marble.with(make, body, more)
end

-- A right wing (its left one is this one turned round z by 180 and over): from 0 out along +x, 11 long, feathers behind.
local function wing(make)
	local Shape = make.Shape
	local out = Shape.new()
	for row = 0, 1 do
		for i = 0, 5 - row do
			local t = i / 5
			local long = (if row == 0 then 7.6 else 4.8) * (0.8 + 0.35 * t)
			local feather = Shape.lathe(
				{ { 0, 0 }, { 1.1, long * 0.35 }, { 1.35, long * 0.7 }, { 0.7, long * 0.95 }, { 0, long } },
				{ sides = 8, smooth = 1, colour = if row == 0 then 0xFFFFFF else 0xFFD98A }
			)
			-- Its root lies at 0; along +y before, it shall point behind and out.
			feather:Scale(1, 1, 0.28):Turn(-90, 0, 0):Turn(0, -14 - 62 * t, 0)
			out:Add(feather, 0.4 + t * 6.2, 0.2 + row * 0.5 + t * 1, 0.7)
		end
	end
	out:Add(Shape.tube({ { 0, 0, 0 }, { 2.4, 0.8, 0.9 }, { 5, 1.4, 0.9 }, { 7.6, 1.8, -0.2 } }, function(t)
		return 1.1 - 0.5 * t
	end, { sides = 7, smooth = 2, colour = 0xFFFFFF }))
	return Marble.with(make, Marble.stone(out, { deep = 0.4 }))
end

return Far.Recipes({
	["temple/hamster"] = { landmark = true, make = hamster },
	["temple/thunder"] = thunder,
	["temple/storm_left"] = { landmark = true, make = storm(-1) },
	["temple/storm_right"] = { landmark = true, make = storm(1) },
	["temple/statue_cat"] = { landmark = true, make = statue("cat") },
	["temple/statue_bear"] = { landmark = true, make = statue("bear") },
	["temple/statue_bunny"] = { landmark = true, make = statue("bunny") },
	["temple/arm"] = arm,
	["temple/gaze"] = gaze,
	["temple/pony"] = { landmark = true, make = pony },
	["temple/wing"] = wing,
}, {}, {
	["temple/pony"] = 0.01,
	["temple/wing"] = 0.01,
	["temple/hamster"] = 0.003,
	["temple/statue_cat"] = 0.003,
	["temple/statue_bear"] = 0.003,
	["temple/statue_bunny"] = 0.003,
	["temple/storm_left"] = 0.004,
	["temple/storm_right"] = 0.004,
})
