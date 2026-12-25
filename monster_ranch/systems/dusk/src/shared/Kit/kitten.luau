--[[
	The second giant of the dusk, from the Toy Room (a copy from systems/world_toys): a calico kitten. She is put together by client/Figures/Kitten.luau: a base that sits, a
	chain of links that can grow as long as it has to, a head, two front legs, a tail. Head: 42 wide, origin in its middle, front +z.
	Her looks are laid over the head in its own frame: slit (awake), big (she has seen something), shut (asleep), meow (mouth).
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Wood = require(script.Parent.Parent.Wood)

local FUR, GINGER, COCOA, PINK = 0xFFF0DA, 0xFF9A45, 0x6B4A5E, 0xFF97A4
local EYE = { x = 11.2, y = -0.6, wide = 13.2 }

-- ─── Head ───────────────────────────────────────────────────────────────────────────

local HEAD = Skin.field({
	{ -6.5, 1.5, -1, 15 },
	{ 6.5, 1.5, -1, 15 },
	{ 0, 4, -3, 15.5 },
	-- Cheeks, wider than anything else on her.
	{ -13, -5.5, 2.5, 9.6 },
	{ 13, -5.5, 2.5, 9.6 },
	-- Muzzle and chin.
	{ -3.7, -7.6, 13.6, 4.7 },
	{ 3.7, -7.6, 13.6, 4.7 },
	{ 0, -5.4, 13.4, 4.4 },
	{ 0, -11.4, 10.4, 4.2 },
	-- Sockets.
	{ -11.4, -0.6, 17, -7.5 },
	{ 11.4, -0.6, 17, -7.5 },
}, 1.5)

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
	out:Add(inner, 0, 0.6, 3.95)
	return out:Turn(-6, side * 14, -side * 25):Move(side * 13.4, 11.4, -2)
end

-- A dome: ink around it, thicker above like a lid with lashes, in it an iris like water with light falling through.
local function eyeball(Shape: any): any
	local w = EYE.wide
	local out = Shape.lathe({
		{ w * 0.54, -0.6, true },
		{ w * 0.53, 0.5 },
		{ w * 0.47, 1.1 },
		{ w * 0.38, 1.7 },
		{ w * 0.27, 2.2 },
		{ w * 0.14, 2.5 },
		{ 0, 2.6 },
	}, { sides = 30, colour = Wood.INK, open = true })
		:Outward()
		:Turn(90, 0, 0)
		:Scale(1, 1.08, 1)
	out:Paint(function(x, y)
		local far = math.sqrt(x * x + (y + 0.45) ^ 2 * 0.86) / (w * 0.5)
		if far > 0.93 then
			return Wood.INK
		end
		local t = math.clamp(0.5 + y / w * 1.1, 0, 1)
		return Shape.Colour.mix(
			Shape.Colour.mix(0xC9FFB8, 0x18A6A4, t),
			0x0D5E7C,
			math.clamp(far * 2.2 - 1.35, 0, 0.75)
		)
	end)
	return out:Calm(0.95)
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
	out:Split(patch(-14, 9, 5, 14, 1), function()
		return GINGER
	end)
	out:Split(patch(16, 12.5, -2, 12, 4), function()
		return COCOA
	end)
	Skin.smooth(out, field, 0.4)

	Wood.lit(out, { deep = 0.5, calm = 0.6 })
	local body = out:Clone()
	local more = Shape.new()
	more:Add(ear(Shape, -1, GINGER)):Add(ear(Shape, 1, COCOA))
	for side = -1, 1, 2 do
		Wood.on(body, eyeball(Shape), side * EYE.x, EYE.y, more, 0.1)
		Wood.on(body, Wood.disc(Shape, 6.4, 3.6, 0xFFAFA2, 18), side * 17.4, -8.2, more, 0.3)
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
	-- A nose one can press, and the two bows under it.
	local nose = Shape.slab(
		Wood.round({ { -2.6, 1.3 }, { 2.6, 1.3 }, { 0, -2 } }, 1.1, 3),
		1.4,
		{ puff = 0.8, rings = 2, colour = 0xF4708A }
	)
	Wood.on(body, Wood.lit(nose, { deep = 0.35 }), 0, -4.4, more, 0.9)
	for side = -1, 1, 2 do
		local bow = {}
		for i = 0, 6 do
			local a = math.pi * (1 + i / 6)
			local x, y = side * 2.7 + math.cos(a) * 2.7, -8.4 + math.sin(a) * 2.2
			local z = body:Front(x, y)
			bow[i + 1] = { x, y, (z or 18) + 0.15 }
		end
		more:Add(Shape.tube(bow, 0.45, { sides = 5, smooth = 1, colour = 0x7A3A4E }):Calm(0.9))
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
	local out = Wood.flat(
		Shape,
		Shape.Outline.smooth({ { 0, 5.4 }, { 1.9, 0 }, { 0, -5.4 }, { -1.9, 0 } }, 3),
		Wood.INK
	)
	glint(Shape, out, 2.6)
	return out
end, 3)

local big = look(function(Shape)
	local out = Wood.disc(Shape, 10.8, 11.6, Wood.INK, 28)
	-- A little of the room shines in it, from below.
	out:Paint(function(_, y)
		return Shape.Colour.mix(0x2F7CA8, Wood.INK, math.clamp(0.75 + y / 7, 0, 1))
	end)
	glint(Shape, out, 4)
	return out
end, 3)

-- Lids: round, because there are eyes behind them.
local shut = look(function(Shape, side)
	local lid = Shape.ball(Vector3.new(EYE.wide * 1.16, EYE.wide * 1.2, 5.4), 4)
		:Paint(if side < 0 then GINGER else FUR)
	Wood.lit(lid, { deep = 0.5, calm = 0.6 })
	local arc = {}
	for i = 0, 8 do
		local a = math.pi * (1.08 + 0.84 * i / 8)
		local x, y = math.cos(a) * 5.4, 0.6 + math.sin(a) * 3.8
		arc[i + 1] = { x, y, (lid:Front(x, y) or 2) + 0.1 }
	end
	lid:Add(Shape.tube(arc, 0.62, { sides = 6, smooth = 1, colour = 0x5A2C44 }):Calm(0.9))
	return lid
end, 0.9)

-- Her mouth wide open, over the closed one.
local function meow(make)
	local Shape = make.Shape
	local body = skull(Shape, 9)
	local out = Shape.new()
	-- A smile that is all tongue: with teeth it was a hiss.
	local mouth = Wood.bowl(Shape, 10.4, 7.4, 0x8A1F45, 26)
	mouth:Add(Wood.bowl(Shape, 5.8, 4.4, 0xFF8294, 16):Turn(0, 0, 180), 0, -6, 0.2)
	mouth:Move(0, 3.6, 0)
	Wood.on(body, mouth, 0, -9.8, out, 1.6)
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
-- One piece of her body, 18 high. patched: with a patch of ginger on one side and one of cocoa on the other, like every calico.
local function link(patched: boolean)
	return function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, -9 },
			{ 11, -8.6 },
			{ 13, -6.8 },
			{ 13.3, 0 },
			{ 13, 6.8 },
			{ 11, 8.6 },
			{ 0, 9 },
		}, { sides = 26, smooth = 1, colour = FUR })
		out:Split(function(x, _, z)
			return -z - 6 - math.abs(x) * 0.35
		end, function()
			return GINGER
		end)
		if patched then
			out:Split(function(x, y, z)
				return 8.4 - math.sqrt((x + 11) ^ 2 + (y - 1) ^ 2 + (z - 7) ^ 2) + 0.8 * math.sin(y * 1.1)
			end, function()
				return GINGER
			end)
			out:Split(function(x, y, z)
				return 7 - math.sqrt((x - 12) ^ 2 + (y + 1.6) ^ 2 + (z - 5) ^ 2) + 0.7 * math.sin(y * 1.3 + 1)
			end, function()
				return COCOA
			end)
		end
		-- The same light all the way up, or one would count the links.
		out:Paint(function(_, _, _, nx, _, nz, old)
			local light = nx * -0.45 + nz * 0.7
			local shade = if old == Shape.Colour.of(FUR)
				then 0x5A93B0
				elseif old == Shape.Colour.of(GINGER) then 0xB8481E
				else 0x2E1E3C
			return Shape.Colour.mix(old, shade, math.clamp(0.36 - light * 0.6, 0, 0.62))
		end)
		return Wood.with(make, out:Calm(1))
	end
end

-- ─── Legs and tail ──────────────────────────────────────────────────────────────────

-- A piece of her front leg along +z, from -3 to 29. As many as it takes, one in the other.
local function leg(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 0, -3 }, { 0, 0, 12 }, { 0, 0, 29 } }, function(t)
		return 6.6 - 0.9 * math.sin(t * math.pi)
	end, { sides = 16, smooth = 3, colour = FUR })
	return Wood.with(make, Wood.lit(out, { deep = 0.26 }))
end

-- Her paw, 17 wide, its wrist at 0, the toes along +z, and beans under it (-y): the most important part of a kitten.
local function paw(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 0, 0, 6 },
		{ 0, 0.2, 6.4, 7.2 },
		{ -6.2, -0.2, 11, 3.9 },
		{ -2.15, 0.5, 14, 4.1 },
		{ 2.15, 0.5, 14, 4.1 },
		{ 6.2, -0.2, 11, 3.9 },
	}, 0.55)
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
	for k = -1, 1 do
		local line = {}
		for i = 0, 5 do
			local y, z = 3 - i * 0.7, 0
			local x = k * 4.1
			z = 9
			while field(x, y, z) < 0 and z < 20 do
				z += 0.2
			end
			line[i + 1] = { x, y, z - 0.12 }
		end
		more:Add(Shape.tube(line, 0.3, { sides = 4, smooth = 1, colour = 0xC9908E }):Calm(0.9))
	end
	bean(0, 6, 8.4, 6.6)
	bean(-6.3, 12, 3.3, 4.2)
	bean(-2.05, 15.6, 3.5, 4.4)
	bean(2.05, 15.6, 3.5, 4.4)
	bean(6.3, 12, 3.3, 4.2)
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

return Far.Recipes({
	["dusk/kitten_head"] = { landmark = true, make = head },
	["dusk/kitten_slit"] = slit,
	["dusk/kitten_big"] = big,
	["dusk/kitten_shut"] = shut,
	["dusk/kitten_meow"] = meow,
	["dusk/kitten_base"] = { landmark = true, make = base },
	["dusk/kitten_link"] = link(false),
	["dusk/kitten_patch"] = link(true),
	["dusk/kitten_leg"] = leg,
	["dusk/kitten_paw"] = { landmark = true, make = paw },
	["dusk/kitten_tail"] = tail,
}, {}, { ["dusk/kitten_base"] = 0.003, ["dusk/kitten_tail"] = 0.004 })
