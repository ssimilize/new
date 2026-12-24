--[[
	The giant of the Toy Room: a calico kitten who is still half asleep. She is put together by client/Kitten.luau: a base that sits, a
	chain of links that can grow as long as it has to, a head, two front legs, a tail. Head: 42 wide, origin in its middle, front +z.
	Her looks are laid over the head in its own frame: slit (awake), big (she has seen something), shut (asleep), meow (mouth).
]]
local Skin = require(script.Parent.Parent.Skin)
local Wood = require(script.Parent.Parent.Wood)

local FUR, GINGER, COCOA, PINK = 0xFFF4E2, 0xFF9A45, 0x6B4A5E, 0xFF97A4
local EYE = { x = 9.4, y = -0.6, wide = 10.6 }

-- ─── Head ───────────────────────────────────────────────────────────────────────────

local HEAD = Skin.field({
	{ 0, 0, 0, 17 },
	{ 0, 5, -1, 15.5 },
	{ -8, -5, 4, 11.5 },
	{ 8, -5, 4, 11.5 },
	{ -3.4, -8.4, 13.4, 4.9 },
	{ 3.4, -8.4, 13.4, 4.9 },
	{ 0, -11, 9.5, 5 },
}, 2.2)

local function skull(Shape: any, detail: number): any
	return Skin.make(Shape, HEAD, { detail = detail, centre = { 0, -1, 1 }, reach = 30, colour = FUR })
end

local function ear(Shape: any, side: number, colour: any): any
	local out = Shape.slab(
		Shape.Outline.smooth(
			{ { -7, 0 }, { 7, 0 }, { 5.4, 7 }, { 1.2, 14.6 }, { -1.2, 14.6 }, { -5.4, 7 } },
			3
		),
		4.4,
		{ puff = 1.6, rings = 2, colour = colour }
	)
	Wood.lit(out, { deep = 0.55 })
	local inner = Wood.flat(
		Shape,
		Shape.Outline.smooth({ { -4, 1 }, { 4, 1 }, { 3, 6 }, { 0, 11.4 }, { -3, 6 } }, 2),
		PINK
	)
	inner:Paint(function(_, y)
		return Shape.Colour.mix(0xE8697E, PINK, math.clamp(y / 9, 0, 1))
	end)
	out:Add(inner, 0, 0.6, 3.3)
	return out:Turn(-8, side * 16, -side * 24):Move(side * 12.4, 12.4, -1.5)
end

local function head(make)
	local Shape = make.Shape
	local out = skull(Shape, 13)
	-- A patch of ginger over her left eye, one of cocoa over the other: edges like those of a cloud.
	local function patch(x0: number, y0: number, z0: number, r: number, seed: number): any
		return function(x, y, z)
			local dx, dy, dz = x - x0, y - y0, z - z0
			local a = math.atan2(dy, dx)
			return r
				+ 1.3 * math.sin(a * 3 + seed)
				+ 0.8 * math.sin(a * 5 + seed * 2)
				- math.sqrt(dx * dx + dy * dy + dz * dz)
		end
	end
	local field = HEAD
	out:Split(patch(-13, 10, 5, 13.5, 1), function()
		return GINGER
	end)
	out:Split(patch(15, 13, -2, 12.5, 4), function()
		return COCOA
	end)
	Skin.smooth(out, field, 0.4)
	-- Three stripes on her brow.
	Wood.lit(out, { deep = 0.5, calm = 0.6 })
	local body = out:Clone()
	local more = Shape.new()
	more:Add(ear(Shape, -1, GINGER)):Add(ear(Shape, 1, COCOA))
	for side = -1, 1, 2 do
		-- White, a rim of ink, an iris like water with light falling through.
		local eye = Wood.disc(Shape, EYE.wide * 1.1, EYE.wide * 1.2, Wood.INK, 28)
		local iris = Wood.disc(Shape, EYE.wide * 0.97, EYE.wide * 1.07, 0x35D6B4, 28)
		iris:Paint(function(x, y)
			local t = math.clamp(0.42 + y / EYE.wide * 1.1, 0, 1)
			local r = math.sqrt(x * x + y * y) / EYE.wide * 2
			return Shape.Colour.mix(
				Shape.Colour.mix(0xC8FFC0, 0x1FA8A8, t),
				0x0E6A86,
				math.clamp(r * 2 - 1.2, 0, 0.7)
			)
		end)
		eye:Add(iris, 0, 0, 0.25)
		Wood.on(body, eye, side * EYE.x, EYE.y, more, 0.5)
		Wood.on(body, Wood.disc(Shape, 6, 3.4, 0xFFB0A4, 16), side * 14.6, -8.4, more, 0.35)
		-- Whiskers.
		for k = -1, 1 do
			more:Add(Shape.tube({
				{ side * 9, -9 + k * 1.5, 14 },
				{ side * 17, -9.4 + k * 3, 15 },
				{ side * 26, -10.6 + k * 4.6, 11 },
			}, function(t)
				return 0.34 - 0.24 * t
			end, { sides = 5, smooth = 3, colour = 0xFFFFFF }):Calm(0.9))
		end
	end
	-- Nose and the two bows under it.
	Wood.on(
		body,
		Wood.flat(Shape, Wood.round({ { -2.3, 1.2 }, { 2.3, 1.2 }, { 0, -1.8 } }, 0.9, 3), 0xF2647E),
		0,
		-5.6,
		more,
		0.9
	)
	for side = -1, 1, 2 do
		local bow = {}
		for i = 0, 6 do
			local a = math.pi * (1 + i / 6)
			local x, y = side * 2.5 + math.cos(a) * 2.5, -9 + math.sin(a) * 2.1
			local z = body:Front(x, y)
			bow[i + 1] = { x, y, (z or 18) + 0.15 }
		end
		more:Add(Shape.tube(bow, 0.42, { sides = 5, smooth = 1, colour = 0x7A3A4E }):Calm(0.9))
	end
	return Wood.with(make, out, more)
end

-- Something laid over her eyes: fn(side) -> a flat drawing.
local function look(draw: any, lift: number)
	return function(make)
		local Shape = make.Shape
		local body = skull(Shape, 9)
		local out = Shape.new()
		for side = -1, 1, 2 do
			Wood.on(body, draw(Shape, side), side * EYE.x, EYE.y, out, lift)
		end
		return Wood.with(make, out:Plain("ball"))
	end
end

local function glint(Shape: any, out: any, size: number)
	out:Add(Wood.disc(Shape, size, size * 1.1, 0xFFFFFF, 14), -size * 0.75, size * 0.95, 0.3)
	out:Add(Wood.disc(Shape, size * 0.45, size * 0.5, 0xFFFFFF, 10), size * 0.75, -size * 0.8, 0.3)
end

local slit = look(function(Shape)
	local out =
		Wood.flat(Shape, Shape.Outline.smooth({ { 0, 5 }, { 1.7, 0 }, { 0, -5 }, { -1.7, 0 } }, 3), Wood.INK)
	glint(Shape, out, 2.2)
	return out
end, 1.05)

local big = look(function(Shape)
	local out = Wood.disc(Shape, 9, 9.8, Wood.INK, 26)
	-- A little of the room in it.
	out:Add(Wood.bowl(Shape, 6.4, 3, 0x2C6C94, 14), 0, -0.9, 0.12)
	glint(Shape, out, 3.4)
	return out
end, 1.05)

local shut = look(function(Shape, side)
	local colour = if side < 0 then GINGER else FUR
	local out = Wood.disc(Shape, EYE.wide * 1.26, EYE.wide * 1.34, colour, 26)
	out:Paint(function(_, y)
		return Shape.Colour.mix(colour, 0xC86A5A, math.clamp(-y / 14, 0, 0.3))
	end)
	out:Add(
		Wood.line(Shape, { { -5.4, 0.8 }, { -2.8, -2.6 }, { 2.8, -2.6 }, { 5.4, 0.8 } }, 1.3, 0x5A2C44, true),
		0,
		-0.6,
		0.35
	)
	return out
end, 1.5)

-- Her mouth wide open, over the closed one.
local function meow(make)
	local Shape = make.Shape
	local body = skull(Shape, 9)
	local out = Shape.new()
	local mouth = Wood.disc(Shape, 7.4, 8.4, 0x8A1F45, 24)
	mouth:Add(Wood.bowl(Shape, 5.4, 3, 0xFF8294, 16), 0, -0.9, 0.2)
	for side = -1, 1, 2 do
		mouth:Add(Wood.flat(Shape, { { -0.7, 0 }, { 0.7, 0 }, { 0, -1.7 } }, 0xFFFFFF), side * 2, 3.3, 0.3)
	end
	Wood.on(body, mouth, 0, -11.4, out, 1.4)
	return Wood.with(make, out:Plain("ball"))
end

-- ─── What she sits on, and how long she gets ────────────────────────────────────────

-- Haunches, belly and hind paws. Stands on 0, 64 wide, open for the first link at y = 34.
local function base(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 16, 0, 19 },
		{ 0, 28, 1, 15 },
		{ -15, 13, 2, 14 },
		{ 15, 13, 2, 14 },
		{ 0, 13, -13, 13 },
	}, 3)
	local out = Skin.make(Shape, field, { detail = 11, centre = { 0, 17, 0 }, reach = 44, colour = FUR })
	out:Split(function(x, y, z)
		return 14
			+ 1.6 * math.sin(math.atan2(y - 16, z) * 4)
			- math.sqrt((x + 24) ^ 2 + (y - 16) ^ 2 + (z + 2) ^ 2)
	end, function()
		return GINGER
	end)
	out:Split(function(x, y, z)
		return 17
			+ 1.6 * math.sin(math.atan2(y - 20, x) * 5)
			- math.sqrt((x - 12) ^ 2 + (y - 20) ^ 2 + (z + 22) ^ 2)
	end, function()
		return COCOA
	end)
	Skin.smooth(out, field, 0.5)
	Wood.lit(out, { deep = 0.55 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		more:Add(
			Wood.lit(Shape.ball(Vector3.new(13, 8.5, 19), 6):Paint(FUR), { deep = 0.5 }),
			side * 17,
			4,
			15
		)
		for k = -1, 1, 2 do
			more:Add(
				Shape.tube({ { k * 2.1, 5.6, 23.6 }, { k * 2.3, 3.2, 24.9 }, { k * 2.2, 1.2, 24.3 } }, 0.35, {
					sides = 4,
					smooth = 2,
					colour = 0xC9A0A0,
				}):Calm(0.9),
				side * 17,
				0,
				0
			)
		end
	end
	return Wood.with(make, out, more)
end

-- One link of her: 17 high about its middle, 27 across. Cream in front, a ginger saddle on her back.
local function link(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, -9 },
		{ 9, -8.4 },
		{ 12.6, -5.4 },
		{ 13.5, 0 },
		{ 12.6, 5.4 },
		{ 9, 8.4 },
		{ 0, 9 },
	}, { sides = 26, smooth = 1, colour = FUR })
	out:Split(function(x, y, z)
		return -z - 5 - 1.4 * math.sin(y * 0.6 + x * 0.3)
	end, function(x)
		return if x < 3 then GINGER else COCOA
	end)
	-- The same light all the way up, or one would count the links.
	out:Paint(function(_, _, _, nx, _, nz, old)
		local light = nx * -0.45 + nz * 0.7
		local shade = if old == Shape.Colour.of(FUR)
			then 0x5A93B0
			elseif old == Shape.Colour.of(GINGER) then 0xB8481E
			else 0x2A1F4A
		return Shape.Colour.mix(old, shade, math.clamp(0.36 - light * 0.6, 0, 0.62))
	end)
	return Wood.with(make, out:Calm(1))
end

-- ─── Legs and tail ──────────────────────────────────────────────────────────────────

-- A piece of her front leg along +z, from -3 to 29. As many as it takes, one in the other.
local function leg(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 0, -3 }, { 0, 0, 12 }, { 0, 0, 29 } }, function(t)
		return 6.6 - 0.9 * math.sin(t * math.pi)
	end, { sides = 16, smooth = 3, colour = FUR })
	return Wood.with(make, Wood.lit(out, { deep = 0.5 }))
end

-- Her paw, 17 wide, its wrist at 0, the toes along +z, and beans under it (-y): the most important part of a kitten.
local function paw(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 0, 0, 6 },
		{ 0, 0.4, 7, 7.6 },
		{ -5.6, 0, 12, 4.2 },
		{ -1.9, 0.6, 14.2, 4.4 },
		{ 1.9, 0.6, 14.2, 4.4 },
		{ 5.6, 0, 12, 4.2 },
	}, 1.1)
	local out = Skin.make(Shape, field, { detail = 8, centre = { 0, 0, 7 }, reach = 18, colour = FUR })
	Wood.lit(out, { deep = 0.45 })
	local more = Shape.new()
	local function bean(x: number, z: number, wide: number, long: number)
		local pad = Shape.ball(Vector3.new(wide, 2.6, long), 4):Paint(PINK)
		Wood.lit(pad, { deep = 0.35 })
		-- As deep as the fur is there.
		local y = -2
		while field(x, y, z) < 0 and y > -12 do
			y -= 0.25
		end
		more:Add(pad, x, y + 0.45, z)
	end
	bean(0, 6, 8.4, 6.6)
	bean(-5.9, 13, 3.4, 4.2)
	bean(-2.05, 15.6, 3.5, 4.4)
	bean(2.05, 15.6, 3.5, 4.4)
	bean(5.9, 13, 3.4, 4.2)
	return Wood.with(make, out, more)
end

-- It lies around her on the floor: from her back (0, 8, -22) to her right side, its tip up.
local function tail(make)
	local Shape = make.Shape
	local points = {}
	for i = 0, 9 do
		local t = i / 9
		local a = math.rad(-90 + t * 165)
		local r = 30 + 5 * math.sin(t * math.pi)
		points[i + 1] = { math.cos(a) * r, 6 + 5 * math.max(0, t - 0.75) * 4, math.sin(a) * r }
	end
	local out = Shape.tube(points, function(t)
		return 4.6 + 1.6 * math.sin(math.min(1, t * 1.1) * math.pi)
	end, { sides = 14, smooth = 2, colour = GINGER })
	out:Split(function(x, _, z)
		return math.sin(math.atan2(z, x) * 11) - 0.35
	end, function()
		return 0xE8742E
	end)
	out:Split(function(x, _, z)
		return math.atan2(z, x) - math.rad(58)
	end, function()
		return FUR
	end)
	return Wood.with(make, Wood.lit(out, { deep = 0.55 }))
end

-- What she says while she sleeps: three bubbles, without a letter in them. 8 across.
local function dream(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i, r in { 1.1, 1.9, 3.2 } do
		out:Add(Shape.ball(r * 2, 3):Paint(0xDFF6FF), (i - 2) * 3.6, (i - 2) * 4, 0)
	end
	return Wood.with(make, Wood.lit(out, { deep = 0.4 }))
end

return {
	["toys/kitten_head"] = { landmark = true, make = head },
	["toys/kitten_slit"] = slit,
	["toys/kitten_big"] = big,
	["toys/kitten_shut"] = shut,
	["toys/kitten_meow"] = meow,
	["toys/kitten_base"] = { landmark = true, make = base },
	["toys/kitten_link"] = link,
	["toys/kitten_leg"] = leg,
	["toys/kitten_paw"] = { landmark = true, make = paw },
	["toys/kitten_tail"] = tail,
	["toys/kitten_dream"] = dream,
}
