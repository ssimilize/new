--!native
--[[
	Giant for a Moment. The lid of a box closes over the picture. A city at night, seen from the street: searchlights, sirens, and
	she is as tall as the towers. Each step shakes the ground. A tank shoots, it says plop, she roars, a tower falls over. Click,
	somebody has made light: a bedroom, everything of cardboard, a bear claps. She stands there with her arms in the air. But the
	lamp throws her shadow on the wall, and the shadow does not do what she does. It gets claws. It comes out of the wall: the
	great one, green and soft and as high as the sky, and both roar. Then the door opens. Nobody moves. The great one has buttons
	for eyes and a label. The door closes. One button blinks.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Fans = require(Build.Fans)
local Glory = require(Build.Glory)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
local Toys = require(Build.Toys)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, pi, clamp, exp, abs, floor, min, max =
	math.sin, math.cos, math.rad, math.pi, math.clamp, math.exp, math.abs, math.floor, math.min, math.max
local at, soft, into, pop, hop = Ease.at, Ease.soft, Ease.into, Ease.pop, Ease.hop

local HALL, STEP, SHOT, ROAR, LIGHT, SHADE = 0.42, 0.85, 1.42, 1.75, 2.45, 3.12
local BORN, NAME, DOOR, CLOSE, BLINK, SHUT, DAY = 3.9, 4.5, 5.45, 6.12, 6.38, 6.92, 7.12
-- The town: right, near, kind, size.
local TOWN = {
	{ -3.3, 0.9, 1, 0.56 },
	{ 3.5, 0.5, 2, 0.5 },
	{ -6.2, -1.4, 3, 0.7 },
	{ 6.4, -1.2, 4, 0.66 },
	{ -2.3, -3.6, 4, 0.52 },
	{ 2.7, -3.8, 1, 0.58 },
	{ -5.4, 4.0, 2, 0.4 },
	{ 5.8, 4.2, 3, 0.42 },
}
local FALLS = 2 -- the one that falls over

-- ─── The places ──────────────────────────────────────────────────────────────────────

local function hash(i: number, n: number): number
	local x = sin(i * 71.3 + n * 39.7) * 7331.77
	return x - floor(x)
end

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end

-- What is painted on the wall in pieces, so that it follows it.
local function plates(room: any): any
	return function(
		turn: number,
		up: number,
		u0: number,
		v0: number,
		u1: number,
		v1: number,
		colour: number,
		depth: number
	)
		local across, high = math.ceil((u1 - u0) / 2.6), math.ceil((v1 - v0) / 2.6)
		for i = 0, across - 1 do
			for n = 0, high - 1 do
				room:Draw(
					box(
						u0 + (u1 - u0) * i / across,
						v0 + (v1 - v0) * n / high,
						u0 + (u1 - u0) * (i + 1) / across,
						v0 + (v1 - v0) * (n + 1) / high
					),
					turn,
					up,
					colour,
					depth
				)
			end
		end
	end
end

local function wall(room: any, from: number, to: number, fn: (number) -> number)
	local rows: { any } = { { -20, fn(0) } }
	for up = from, to, 6 do
		table.insert(rows, { up, fn((up - from) / (to - from)) })
	end
	table.insert(rows, { 90, fn(1) })
	room:Wall(rows)
end

local function city(kit: any): any
	return Toon.thing(kit, "tinyterror.city", function(w, c)
		local mix, k = w.Colour.mix, Toys.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		local plate = plates(room)
		wall(room, 0, 66, function(s)
			return if s < 0.3
				then mix(0xB0486A, 0x5A3A8A, s / 0.3)
				else mix(0x5A3A8A, 0x14153C, min((s - 0.3) / 0.45, 1))
		end)
		for i = 1, 30 do
			room:Draw(
				Toon.Brush.star(0, 0, 0.14 + 0.3 * hash(i, 2), 0.3, 4),
				180 + (hash(i, 3) - 0.5) * 180,
				24 + 36 * hash(i, 4),
				0xFFF1C9,
				0.4
			)
		end
		-- A moon behind her, larger than life.
		room:Draw(Toon.Brush.oval(0, 0, 9.4, 9.4, 0, 2), 180, 21, mix(0x5A3A8A, 0xFFE9B0, 0.35), 0.5)
		room:Draw(Toon.Brush.oval(0, 0, 8.2, 8.2, 0, 2), 180, 21, 0xFFE9B0, 0.7)
		for _, at2 in { { -3, 2, 1.6 }, { 3.4, -1.5, 1.1 }, { 1.2, 4.4, 0.8 } } do
			room:Draw(Toon.Brush.oval(at2[1], at2[2], at2[3], at2[3], 0, 2), 180, 21, 0xEBCB8C, 0.9)
		end
		-- The town goes on and on.
		for row = 1, 2 do
			for i = 0, 26 do
				local turn = 84 + i * 7.4 + row * 3
				local tall = (if row == 1 then 6 else 3) + 8 * hash(i + row * 40, 1)
				local wide = 1.5 + 1.0 * hash(i + row * 40, 2)
				if row == 2 and abs(turn - 180) < 10 then
					tall *= 0.4
				end
				plate(
					turn,
					0,
					-wide,
					-3,
					wide,
					tall,
					if row == 1 then 0x3C2C6E else 0x211F52,
					0.9 + row * 0.4
				)
				for n = 0, floor(tall / 1.5) - 1 do
					for x = -1, 1 do
						if hash(i * 9 + n * 3 + x, row) > 0.55 then
							room:Draw(
								box(
									x * wide * 0.55 - 0.24,
									0.6 + n * 1.5,
									x * wide * 0.55 + 0.24,
									1.3 + n * 1.5
								),
								turn,
								0,
								if row == 1 then 0xC98A7A else k.glow,
								1.2 + row * 0.4
							)
						end
					end
				end
			end
		end
		room:Floor({ { 0, 0x4A3F70 }, { 9, 0x3A3260 }, { 44, 0x211F52 } })
		return room.shape
	end, Room.PLAIN)
end

-- lamp = the light is on; else only what comes through the door.
local function bedroom(kit: any, lamp: boolean): any
	return Toon.thing(kit, "tinyterror.bedroom" .. tostring(lamp), function(w, c)
		local mix, k = w.Colour.mix, Toys.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		local plate = plates(room)
		local gloom = 0x2A2356
		local function lit(colour: number): number
			return if lamp then colour else mix(colour, gloom, 0.72)
		end
		local paper, stripe = lit(0xF7C98B), lit(0xF2B56F)
		wall(room, 0, 66, function(s)
			return mix(paper, lit(0xC97F4E), s ^ 1.5)
		end)
		-- Stripes of the wallpaper, a board along the floor.
		for i = 0, 26 do
			for up = 0, 45, 5 do
				room:Draw(
					box(-0.9, -2.1, 0.9, 2.1),
					86 + i * 7.2,
					up,
					mix(stripe, lit(0xC97F4E), (up / 66) ^ 1.5),
					0.3
				)
			end
		end
		for i = 0, 50 do
			room:Draw(box(-1.6, -1, 1.6, 1.7), 78 + i * 4, 0, lit(0xFFF4DC), 0.5)
			room:Draw(box(-1.6, 1.4, 1.6, 1.7), 78 + i * 4, 0, lit(0xD9A877), 0.6)
		end
		-- A window; the moon that was so large is out there, and small.
		plate(141, 19, -6.4, -6.4, 6.4, 6.4, k.ink, 0.8)
		plate(141, 19, -5.8, -5.8, 5.8, 5.8, lit(0xFFFFFF), 1.0)
		plate(141, 19, -5.0, -5.0, 5.0, 5.0, 0x27306E, 1.2)
		room:Draw(Toon.Brush.oval(1.8, 1.6, 1.7, 1.7, 0, 2), 141, 19, 0xFFE9B0, 1.4)
		plate(141, 19, -0.3, -5.0, 0.3, 5.0, lit(0xFFFFFF), 1.6)
		plate(141, 19, -5.0, -0.3, 5.0, 0.3, lit(0xFFFFFF), 1.6)
		-- A picture a child has drawn: a monster on a house.
		plate(206, 22, -4.6, -3.6, 4.6, 3.6, k.ink, 0.8)
		plate(206, 22, -4.2, -3.2, 4.2, 3.2, lit(0xFFFDF0), 1.0)
		room:Draw(Toon.Brush.oval(-0.6, -0.4, 1.5, 1.9, 0, 3), 206, 22, lit(k.mint), 1.2)
		room:Draw(Toon.Brush.oval(-0.6, 1.5, 1.2, 0.9, 0, 3), 206, 22, lit(k.mint), 1.3)
		for s = -1, 1, 2 do
			room:Draw(Toon.Brush.oval(-0.6 + s * 0.5, 1.7, 0.2, 0.26), 206, 22, k.ink, 1.4)
		end
		room:Draw({ 1.6, -2.6, 3.4, -2.6, 3.4, -0.8, 2.5, 0.2, 1.6, -0.8 }, 206, 22, lit(k.red), 1.2)
		-- A bed on the left, a chest with toys on the right.
		plate(104, 3, -12, -4, 12, 3.4, k.ink, 1.0)
		plate(104, 3, -11.6, -4, 11.6, 3.0, lit(k.blue), 1.2)
		for i = 0, 6 do
			room:Draw(
				Toon.Brush.star(-10 + i * 3.3, 0.6 + 1.2 * (i % 2), 0.8, 0.45, 5),
				104,
				3,
				lit(0xFFF4DC),
				1.4
			)
		end
		room:Draw(Toon.Brush.oval(7.4, 4.2, 3.4, 1.6, 0, 4), 104, 3, k.ink, 1.4)
		room:Draw(Toon.Brush.oval(7.4, 4.3, 3.0, 1.25, 0, 4), 104, 3, lit(0xFFFDF0), 1.6)
		plate(240, 3, -6, -4, 6, 3.4, k.ink, 1.0)
		plate(240, 3, -5.6, -4, 5.6, 3.0, lit(k.orange), 1.2)
		for i, own in { k.red, k.glow, k.mint, k.blue, k.pink } do
			room:Draw(
				Toon.Brush.oval(-4.6 + i * 1.6, 4.0 + 0.4 * (i % 2), 1.0, 1.0, 0, 3),
				240,
				3,
				k.ink,
				1.3
			)
			room:Draw(
				Toon.Brush.oval(-4.6 + i * 1.6, 4.0 + 0.4 * (i % 2), 0.82, 0.82, 0, 3),
				240,
				3,
				lit(own),
				1.4
			)
		end
		-- A carpet with a road on it.
		room:Floor({
			{ 0, lit(0x8CCF7E) },
			{ 5.2, lit(0x8CCF7E) },
			{ 5.2, lit(0x6E6A88) },
			{ 7.2, lit(0x6E6A88) },
			{ 7.2, lit(0x8CCF7E) },
			{ 10, lit(0x8CCF7E) },
			{ 10, lit(0xFFF4DC) },
			{ 10.6, lit(0xFFF4DC) },
			{ 10.6, lit(0xC98A52) },
			{ 44, lit(0xB37444) },
		})
		return room.shape
	end, Room.PLAIN)
end

local function dream(kit: any): any
	return Toon.thing(kit, "tinyterror.dream", function(w, c)
		local mix, k = w.Colour.mix, Toys.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		local plate = plates(room)
		-- The sky of a film poster.
		wall(room, 0, 66, function(s)
			return if s < 0.4
				then mix(0xFFC24A, 0xF2643C, s / 0.4)
				else mix(0xF2643C, 0x9A2456, min((s - 0.4) / 0.5, 1))
		end)
		-- All rays come from behind the great one.
		for i = 0, 16 do
			local a = rad(-14 + i * 13)
			room:Beam(
				{ 180 + 8 * cos(a), 16 + 8 * sin(a) },
				{ 180 + 84 * cos(a), min(16 + 66 * sin(a), 84) },
				1.6,
				11,
				0xFFF3B0,
				mix(0xF2643C, 0xFFC24A, 0.45),
				0.2
			)
		end
		-- Stars of paper hang from the ceiling.
		for i = 1, 17 do
			local turn, up = 180 + (hash(i, 1) - 0.5) * 165, 24 + 26 * hash(i, 2)
			local size = 0.9 + 1.1 * hash(i, 3)
			plate(turn, up, -0.06, 0, 0.06, 26, k.ink, 0.5)
			room:Draw(
				Toon.Brush.star(0, 0, size * 1.22, 0.48, 5, 0.2 * (hash(i, 4) - 0.5)),
				turn,
				up,
				k.ink,
				0.7
			)
			room:Draw(Toon.Brush.star(0, 0, size, 0.48, 5, 0.2 * (hash(i, 4) - 0.5)), turn, up, k.glow, 0.9)
		end
		-- The whole town, of cardboard, and every window shines.
		for i = 0, 26 do
			local turn = 84 + i * 7.4
			local tall = 5 + 9 * hash(i, 1)
			local wide = 1.7 + 0.9 * hash(i, 2)
			local own = ({ k.card, k.pale, k.pink, k.blue, k.light })[i % 5 + 1]
			plate(turn, 0, -wide - 0.2, -3, wide + 0.2, tall + 0.2, k.ink, 1.0 + 0.3 * (i % 2))
			plate(turn, 0, -wide, -3, wide, tall, own, 1.1 + 0.3 * (i % 2))
			for n = 0, floor(tall / 1.6) - 1 do
				for x = -1, 1 do
					room:Draw(
						box(x * wide * 0.55 - 0.3, 0.6 + n * 1.6, x * wide * 0.55 + 0.3, 1.5 + n * 1.6),
						turn,
						0,
						if hash(i * 9 + n * 3 + x, 5) > 0.2 then 0xFFF3A8 else k.brown,
						1.3 + 0.3 * (i % 2)
					)
				end
			end
		end
		room:Floor({ { 0, 0xFFD27A }, { 10, 0xF29A4A }, { 44, 0xE0763C } })
		return room.shape
	end, Room.PLAIN)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function street(t: number): (Vector3, Vector3, number)
	return V(-3.0 + 0.9 * t, 0.75, 11.2 - 0.6 * t), V(0.2, 4.6, 0), 62
end
local function shot(t: number): (Vector3, Vector3, number)
	return V(1.9 - 0.3 * t, 1.0, 9.6), V(-0.9, 3.9, 0), 56
end
local function roar(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 7)
	return V(-1.6, 1.1, 9.8 - 1.8 * s), V(0, 4.4, 0), 56
end
local function room(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.2, 0, 1))
	return V(-2.0 + 0.8 * s, 9.6, 17.5 - 1.2 * s), V(0, 3.6, -3), 50
end
local function shade(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 0.7, 0, 1))
	return V(-3.4 + 1.2 * s, 2.2, 13.5 + 1.5 * s), V(0.6, 5.0 + 3.0 * s, -6), 56
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 6)
	return V(-1.4 + 0.45 * t, 1.5, 10 + 7.2 * s - 0.8 * t), V(0, 4 + 5.9 * s, -4), 66
end
local function door(t: number): (Vector3, Vector3, number)
	return V(-3.0 + 0.5 * t, 4.4, 15.2 - 0.6 * t), V(1.2, 5.4, -4), 54
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "tinyterror",
	slot = "awakening",
	name = "Giant for a Moment",
	line = "A city trembles, until somebody makes light. But your shadow has got claws.",
	set = "tinyterror",
	tier = 5,
	seconds = 8.0,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 100, parts = 110, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xF2643C, 0.5), mix(c.tip, 0xFFC24A, 0.8)
	c.main, c.second = mix(c.main, 0x18C9A0, 0.75), mix(c.second, 0xFFFFFF, 0.6)
	c.accent, c.glow = mix(c.accent, 0xFF4A4A, 0.8), mix(c.glow, 0xFFF9C0, 0.4)
	c.metal = mix(c.metal, 0xFFC24A, 0.7)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye, new.face.eye2 = 0xE0701C, 0xFFE27A
	return new
end

function piece.start(kit: any): any
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot, state.muzzle = kit:Point(), kit:Point()
	state.spot.Size = V(if as == "film" then 12 else 4, 1, 3)
	state.bits = kit:Spray(state.spot, {
		sprite = "paper",
		n = if as == "film" then 36 elseif as == "flight" then 14 else 12,
		life = { 0.9, 1.7 },
		speed = if as == "film" then { 14, 28 } else { 5, 10 },
		size = { { 0, if as == "film" then 0.9 else 0.4 }, { 0.8, 0.7 }, { 1, 0 } },
		colour = { 0xFCE425, 0xFC922B, 0x66DC98, 0xFFF3D9, 0xC98A52 },
		from = "up",
		spread = 55,
		gravity = if as == "film" then 26 else 12,
		drag = 0.8,
		spin = { -360, 360 },
		glow = 0.2,
		behind = 1.5,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	local function great(): any
		return {
			body = Toys.monster(kit),
			face = Toon.flip(kit, {
				Toys.face(kit, "roar"),
				Toys.face(kit, "joy"),
				Toys.face(kit, "plush"),
				Toys.face(kit, "peek"),
			}),
			arms = { Toys.arm(kit), Toys.arm(kit, true) },
		}
	end
	if as == "flight" then
		-- A flying machine of cardboard: wings on her back and houses that wave below.
		state.copters = {
			Toon.flip(kit, { Toys.copter(kit, 1), Toys.copter(kit, 2) }),
			Toon.flip(kit, { Toys.copter(kit, 1, true), Toys.copter(kit, 2, true) }),
		}
		state.house = Toys.house(kit, 4, "oh")
		return state
	end
	state.great = great()
	Toon.rest()
	if as == "far" then
		return state
	end
	state.dust = kit:Spray(state.spot, {
		sprite = "puff",
		n = 14,
		life = { 0.4, 0.9 },
		speed = { 5, 12 },
		size = { { 0, 0.5 }, { 0.4, 1.5 }, { 1, 0 } },
		colour = { 0xD8C2E0, 0xB59AC8 },
		from = "ring",
		drag = 4,
		glow = 0,
	})
	state.plop = kit:Spray(state.muzzle, {
		sprite = "star",
		n = 6,
		life = { 0.25, 0.5 },
		speed = { 3, 8 },
		size = { { 0, 0.6 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xFCE425 },
		from = "ball",
		drag = 4,
		glow = 0.6,
		behind = 1,
	})
	state.flaps = { Toys.flap(kit), Toys.flap(kit, true) }
	Toon.rest()
	state.halls = Toon.flip(kit, { city(kit), bedroom(kit, true), dream(kit), bedroom(kit, false) })
	Toon.rest()
	state.town = {}
	for i, row in TOWN do
		state.town[i] = Toon.flip(kit, {
			Toys.tower(kit, row[3], "night"),
			Toys.tower(kit, row[3], "card"),
			Toys.tower(kit, row[3], "lit"),
		})
		Toon.rest()
	end
	state.fallen = Toys.back(kit, TOWN[FALLS][3])
	state.beams = { Fans.beam(kit, 1), Fans.beam(kit, 2) }
	state.cars = { Toys.car(kit, 1), Toys.car(kit, 2, true), Toys.car(kit, 3) }
	state.copter = Toon.flip(kit, { Toys.copter(kit, 1), Toys.copter(kit, 2) })
	state.tank, state.dart, state.burst = Toys.tank(kit), Toys.dart(kit), Toys.burst(kit)
	state.shadow = Toon.flip(kit, { Toys.shadow(kit, 1), Toys.shadow(kit, 2) })
	state.bear = Toon.flip(kit, { Toys.bear(kit, "wow"), Toys.bear(kit, "joy"), Toys.bear(kit, "sleep") })
	state.door, state.light = Toys.door(kit), Toys.light(kit)
	return state
end

-- The great one: its head at `own`, one unit = `size`; raise = 0 its arms hang, 1 they are up.
local function great(state: any, own: CFrame, size: Vector3, mood: number, raise: number, wave: number)
	local one = state.great
	one.body:Put(own, size)
	one.face:Show(mood, one.body:On(own, size), V(size.X, size.Y, size.Z * 0.4))
	for i, arm in one.arms do
		local side = if i == 1 then 1 else -1
		local turn = side * (0.12 + 2.35 * raise + 0.14 * sin(wave + i * 1.6) * raise)
		arm:Put(
			one.body:On(own * CFrame.new(-side * 0.92 * size.X, -0.78 * size.Y, 0), size)
				* CFrame.Angles(0, 0, -turn),
			V(size.X, size.Y, size.Z * 0.4)
		)
	end
end

local function noGreat(state: any)
	state.great.body:Hide()
	state.great.face:Hide()
	state.great.arms[1]:Hide()
	state.great.arms[2]:Hide()
end

local function short(state: any, t: number)
	local kit = state.kit
	local hero = kit.hero
	local feet = hero:Feet()
	if state.as == "flight" then
		-- Two helicopters come alongside, a little below; a frightened house hangs between them.
		local place = feet * CFrame.new(0, -0.6, 0.6)
		local size = 0.8 * pop(t - 0.25, 0.7) * (1 - into(at(t, 1.25, 1.55)))
		for i, copter in state.copters do
			local side = if i == 1 then -1 else 1
			if size > 0.05 then
				local own = Toon.upright(
					kit,
					(
						place
						* CFrame.new(side * (1.9 + 1.2 * (1 - at(t, 0.25, 0.6))), 0.25 * sin(t * 6 + i), 0)
					).Position
				)
				copter:Show(floor(t * 16) % 2 + 1, own, V(size, size, 0.3))
			else
				copter:Hide()
			end
		end
		if size > 0.05 then
			state.house:Put(
				Toon.upright(kit, (place * CFrame.new(0, -1.5, 0)).Position)
					* CFrame.Angles(0, 0, 0.3 * sin(t * 7)),
				V(size * 1.1, size * 1.1, 0.3)
			)
		else
			state.house:Hide()
		end
		kit:Put(state.spot, feet)
	else
		local face = Toon.upright(kit, feet.Position)
		local gone = 1 - into(at(t, 1.6, 1.85))
		local up = pop(t - 0.35, 0.6) * gone
		if t > 0.35 and up > 0.04 then
			local size = 2.05 * (0.6 + 0.4 * up)
			local shake = if t > 0.72 and t < 1.4 then 0.05 * sin(t * 55) else 0
			great(
				state,
				face * CFrame.new(shake, 7.2 * up + 0.2, 2.2) * CFrame.Angles(0, 0, 0.04 * sin(t * 6)),
				V(size, size * up, 0.35),
				if t < 0.68 then 4 elseif t < 1.35 then 1 else 2,
				soft(at(t, 0.6, 0.78)),
				t * 14
			)
		else
			noGreat(state)
		end
		kit:Put(state.spot, CFrame.new(feet.Position + V(0, 1.2, 0)))
	end
	if t > (if state.as == "flight" then 0.5 else 0.7) and not state.done then
		state.done = true
		state.bits:Burst(if state.as == "flight" then 14 else 12)
	end
end

function piece.step(state: any, dt: number)
	local kit = state.kit
	local hero, t = kit.hero, state.t
	state.t = t + dt
	if state.as ~= "film" then
		return short(state, t)
	end
	local ground = Away.at(hero)
	local eye = workspace and workspace.CurrentCamera
	state.soft:Step(eye, t, { HALL, LIGHT, BORN, DOOR, { SHUT, DAY } })
	local inside = t >= HALL and t < DAY
	local place = if t < LIGHT then 1 elseif t < BORN then 2 elseif t < DOOR then 3 else 4
	local function spot(x: number, y: number, z: number): CFrame
		return CFrame.new(Away.spot(ground, x, y, z)) * ground.Rotation
	end
	local lens = if eye then math.tan(rad(eye.FieldOfView or 70) / 2) / 0.7 else 1

	-- The lid of the box.
	for i, flap in state.flaps do
		local side = if i == 1 then 1 else -1
		local shut = 0
		if t < HALL + 0.5 then
			shut = into(at(t, 0.04, 0.27)) - soft(at(t, HALL + 0.02, HALL + 0.4))
		elseif t > SHUT - 0.24 then
			shut = into(at(t, SHUT - 0.24, SHUT)) - soft(at(t, DAY + 0.02, DAY + 0.4))
		end
		if eye and shut > 0.01 then
			local since = if t < 1 then t - 0.27 else t - SHUT
			local jolt = if since > 0 then 0.03 * exp(-since * 16) * sin(since * 60) else 0
			flap:Put(
				eye.CFrame
					* CFrame.new(side * (2.5 * (1 - shut) + jolt), 0, -1.7 / lens)
					* CFrame.Angles(0, pi, side * 0.1 * (1 - shut)),
				V(1, 1, 0.2)
			)
		else
			flap:Hide()
		end
	end
	state.halls:Show(if inside then place else 0, ground)
	if not inside then
		noGreat(state)
		for _, list in
			{
				state.town,
				state.beams,
				state.cars,
				{
					state.fallen,
					state.copter,
					state.tank,
					state.dart,
					state.burst,
					state.shadow,
					state.bear,
					state.door,
					state.light,
				},
			}
		do
			for _, thing in list do
				thing:Hide()
			end
		end
		return
	end

	-- How much the ground shakes: two steps, a roar, a birth.
	local quake = 0
	for _, when in { STEP, STEP + 0.4, ROAR + 0.05, BORN + 0.05 } do
		if t > when then
			quake = max(quake, exp(-(t - when) * 7) * abs(sin((t - when) * 17)))
		end
	end
	if place == 1 and t > ROAR and t < LIGHT then
		quake = max(quake, 0.35 * abs(sin(t * 30)))
	end

	-- The town.
	local tips = ROAR + 0.18
	for i, tower in state.town do
		local row = TOWN[i]
		local size = row[4]
		local lift = 0.5 * quake * (if i % 2 == 0 then 1 else 0.7)
		local lean = 0.05 * quake * sin(t * 40 + i * 2)
		local which = if place == 1 then 1 elseif place == 3 then 3 else 2
		if place == 3 then
			-- They dance.
			local s = t - BORN
			lift = 0.5 * abs(sin(s * 6.3 + i * 0.6))
			size *= 1 + 0.35 * pop(s - 0.04 * i, 0.6)
			lean = 0.07 * sin(s * 6.3 + i)
		end
		local own = spot(row[1], 0.02 + lift, row[2]) * CFrame.Angles(0, 0, lean)
		if i == FALLS and place ~= 3 and t > tips then
			-- Slowly, slower, and then quickly: flat on its face. Behind it there is sticky tape.
			local f = into(at(t, tips, LIGHT - 0.08))
			if t < LIGHT - 0.08 then
				tower:Show(which, own * CFrame.Angles(-rad(86) * f, 0, 0), V(size, size, 0.3))
				state.fallen:Hide()
			else
				tower:Hide()
				local r = t - LIGHT + 0.08
				state.fallen:Put(
					spot(row[1], 0.12 + 0.25 * exp(-r * 8) * abs(sin(r * 20)), row[2])
						* CFrame.Angles(-rad(90), 0, 0)
						* CFrame.Angles(0, pi, 0),
					V(size, size, 0.2)
				)
			end
		else
			tower:Show(which, own, V(size, size, 0.3))
			if i == FALLS then
				state.fallen:Hide()
			end
		end
	end

	-- Searchlights, cars that flee, a helicopter.
	for i, beam in state.beams do
		if place == 1 then
			local side = if i == 1 then -1 else 1
			local a = side * (0.42 - 0.38 * soft(at(t, HALL, HALL + 0.5 + 0.2 * i))) + 0.07 * sin(t * 2.4 + i)
			local from = Away.spot(ground, side * 8.5, 0.2, -4)
			local to = Away.spot(ground, side * 8.5 - side * 9 + 22 * a, 22, -6)
			beam:Put(Toon.along(kit, from, to), V(2.6, 24, 0.4))
		else
			beam:Hide()
		end
	end
	for i, car in state.cars do
		if place == 1 then
			local way = if i == 2 then -1 else 1
			local s = t - HALL
			local x = way * (-9 + 7.5 * s) + (if i == 3 then -5 else 0)
			local z = ({ 3.2, 4.4, -2.4 })[i]
			car:Put(
				spot(x, 0.02 + 0.7 * quake + 0.05 * abs(sin(t * 25 + i)), z)
					* CFrame.Angles(0, 0, 0.15 * quake * way),
				V(0.62, 0.62, 0.3)
			)
		elseif place == 2 then
			-- One lies on its roof.
			car:Put(
				spot(({ -4.6, 2.0, 7.6 })[i], if i == 2 then 0.85 else 0.1, ({ 5.4, 5.6, 2.2 })[i])
					* CFrame.Angles(0, 0, if i == 2 then pi else 0.1),
				V(0.62, 0.62, 0.3)
			)
		else
			car:Hide()
		end
	end
	if place <= 2 then
		local a = t * 1.3
		local own = if place == 1
			then spot(-4.6 + 3.4 * sin(a), 6.2 + 0.4 * sin(t * 3), 0.6)
			else spot(-3.4, 0.62, 6.2) * CFrame.Angles(0, 0, 0.5)
		state.copter:Show(
			if place == 1 then floor(t * 15) % 2 + 1 else 1,
			own * CFrame.Angles(0, 0, -0.12),
			V(0.85, 0.85, 0.3)
		)
	else
		state.copter:Hide()
	end

	-- The tank: plop, right on the nose.
	local hit = SHOT + 0.2
	if place <= 2 then
		local kick = if t > SHOT then 0.4 * exp(-(t - SHOT) * 7) else 0
		state.tank:Put(spot(-4.0 - kick, 0.02, 2.6), V(0.8, 0.8, 0.3))
	else
		state.tank:Hide()
	end
	local nose = hero:Head().Position + ground.LookVector * 1.25
	if t > SHOT and t < hit + 0.55 then
		local s = at(t, SHOT, hit)
		local from = Away.spot(ground, -3.1, 1.25, 2.6)
		local p, turn
		if s < 1 then
			p = from:Lerp(nose, s) + V(0, 0.9 * hop(s), 0)
			turn = -0.9 + 0.5 * s
		else
			-- It falls off and turns.
			local r = t - hit
			p = nose + ground.LookVector * 1.2 * r + V(-1.6 * r, 2.6 * r - 24 * r * r, 0)
			turn = -0.4 - 14 * r
		end
		state.dart:Put(CFrame.new(p) * ground.Rotation * CFrame.Angles(0, 0, turn), V(0.75, 0.75, 0.3))
		kit:Put(state.muzzle, CFrame.new(nose))
	else
		state.dart:Hide()
	end
	-- She roars: rays behind her head.
	local ray = if place == 1
		then pop(t - ROAR, 0.8) * (1 - into(at(t, LIGHT - 0.14, LIGHT - 0.02)))
		elseif place == 3 then pop(t - BORN - 0.02, 0.6) * (1 - into(at(t, BORN + 0.35, BORN + 0.6)))
		else 0
	if ray > 0.03 then
		local size = if place == 1 then 5.6 else 17
		state.burst:Put(
			spot(0, if place == 1 then 4.4 else 9, if place == 1 then -1.6 else -11)
				* CFrame.Angles(0, 0, 0.12 * sin(t * 13)),
			V(size * ray, size * 0.82 * ray, 0.2)
		)
	else
		state.burst:Hide()
	end

	-- Who looks on.
	if place == 2 or place == 4 then
		local clap = if place == 2 and t > LIGHT + 0.25 then abs(sin(t * 15)) else 0
		state.bear:Show(
			if place == 4 then 3 elseif clap > 0.5 then 2 else 1,
			spot(-7.4, 0, 3.4) * CFrame.Angles(0, 0, if place == 4 then 0.25 else 0.04 * sin(t * 15)),
			V(1.5, 1.5 * (1 + 0.04 * clap), 0.4)
		)
	else
		state.bear:Hide()
	end

	-- The shadow on the wall: first it is hers, then it grows and has its own mind.
	if place == 2 and t > LIGHT + 0.05 then
		local grow = soft(at(t, SHADE + 0.05, BORN - 0.22))
		local own = t > SHADE + 0.24
		local size = 2.7 + 3.1 * grow
		local shake = if own then 0.05 * sin(t * 48) * grow else 0
		state.shadow:Show(
			if own then 2 else 1,
			spot(3.6 * (1 - grow) + shake, 0.1, -13 + 1.5 * grow)
				* CFrame.Angles(0, 0, 0.07 * sin(t * 5) * (if own then 1 else 0)),
			V(size * (1.05 + 0.1 * grow), size, 0.3)
		)
	else
		state.shadow:Hide()
	end

	-- The great one.
	if place == 3 then
		local s = t - BORN
		local size = 4.4 * min(pop(s, 0.45), 1.15)
		local shake = if s < 0.75 then 0.1 * sin(s * 60) * (1 - s / 0.75) else 0
		great(
			state,
			spot(shake, 3.6 * size + 0.35 * abs(sin(s * 6.3)), -8.5)
				* CFrame.Angles(0, 0, 0.05 * sin(s * 6.3)),
			V(size, size * (1 + 0.03 * sin(s * 12.6)), 0.5),
			if s < 0.95 then 1 else 2,
			soft(at(s, 0.0, 0.16)),
			s * 12
		)
	elseif place == 4 then
		-- As still as it can; only at first it sways a little.
		local s = t - DOOR
		local size = 2.55
		local slip = 0.05 * exp(-s * 5) * sin(s * 26)
		local blink = t > BLINK
		local breath = if t > CLOSE + 0.1 then 0.012 * sin(t * 5) else 0
		great(
			state,
			spot(3.4, 3.6 * size - 1.0, -5.2) * CFrame.Angles(0, 0, -0.1 + slip),
			V(size * (1 + breath), size * (1 - 2 * breath), 0.5),
			if blink then 4 else 3,
			0,
			0
		)
	else
		noGreat(state)
	end

	-- The door, somebody, and the light that comes in.
	if place == 4 then
		local open = soft(at(t, DOOR + 0.02, DOOR + 0.22)) * (1 - into(at(t, CLOSE - 0.12, CLOSE + 0.04)))
		if open > 0.02 then
			state.door:Put(spot(-7.4, 0, -13), V(1.25 * open, 1.12, 0.3))
			state.light:Put(
				CFrame.lookAt(Away.spot(ground, -7.4, 0.06, -12.6), Away.spot(ground, -2.2, 0.06, 6)),
				V(26 * open, 1, 21)
			)
		else
			state.door:Hide()
			state.light:Hide()
		end
	else
		state.door:Hide()
		state.light:Hide()
	end

	-- She: two steps through the town.
	local x, z, up = 0, 0, 0
	if place == 1 then
		local a, b = at(t, STEP - 0.24, STEP), at(t, STEP + 0.16, STEP + 0.4)
		z = -2.4 + 1.2 * soft(a) + 1.2 * soft(b)
		up = 0.7 * (hop(a) + hop(b))
		x = 0.25 * (hop(a) - hop(b))
	elseif place == 3 then
		up = 0.3 * abs(sin((t - BORN) * 6.3))
	end
	Away.walk(hero, x, up, z, 0)
	kit:Put(state.spot, spot(0, if place == 1 then 0.4 else 1.4, z))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

local function sound(when: number, name: string): any
	return {
		when,
		function(s)
			s:Sound(name)
		end,
	}
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s:Duck(0.1, 7)
			s:Sound("slide")
			s:Aura(0)
		end,
	},
	{
		0.27,
		function(s)
			s:Sound("thud")
			s:Shake(0.25)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "tiny.street", street)
			s.hero:Pose("ready")
			s.hero:Face("determined")
			s:Sound("alarm")
		end,
	},
	{
		STEP,
		function(s)
			s:Sound("land")
			s:Shake(0.8)
			s.state.dust:Burst(12)
		end,
	},
	{
		STEP + 0.4,
		function(s)
			s:Sound("land")
			s:Shake(0.9)
			s.state.dust:Burst(14)
		end,
	},
	{
		SHOT,
		function(s)
			Away.camera(s, "tiny.shot", shot)
			s:Sound("pop")
			s.hero:Pose("stand")
			s.hero:Face("surprised")
		end,
	},
	{
		SHOT + 0.2,
		function(s)
			s:Sound("bounce")
			s.hero:Face("wobble")
			s.state.plop:Burst(6)
		end,
	},
	{
		ROAR,
		function(s)
			Away.camera(s, "tiny.roar", roar)
			s.hero:Pose("cheer")
			s.hero:Face("shout")
			s:Sound("thunder")
			s:Sound("honk")
			s:Shake(0.9)
		end,
	},
	sound(ROAR + 0.2, "creak"),
	{
		LIGHT,
		function(s)
			Away.camera(s, "tiny.room", room)
			s:Sound("press")
			s:Sound("clunk")
			s.hero:Face("surprised")
		end,
	},
	{
		LIGHT + 0.3,
		function(s)
			s:Sound("giggle")
			s.hero:Face("blink")
		end,
	},
	{
		LIGHT + 0.42,
		function(s)
			s.hero:Pose("stand")
			s.hero:Face("sad")
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.tinyterror")
		end,
	},
	{
		SHADE,
		function(s)
			Away.camera(s, "tiny.shade", shade)
			s:Sound("creak")
			s:Lift(0.6, 0.3)
		end,
	},
	{
		SHADE + 0.24,
		function(s)
			s:Sound("thunder")
			s.hero:Face("surprised")
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("cheer")
			s.hero:Face("shout")
			Away.camera(s, "tiny.born", born)
			s:Flash(0xFFE9A8, 0.1, 0.45)
			s:Shake(1)
			s:Lift(1, 0.15)
			s:Sound("awake.tinyterror")
			s.state.bits:Burst(36)
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, DOOR - NAME - 0.05, 0.4)
			s:Sound("cheer")
			s.hero:Face("laugh")
		end,
	},
	{
		DOOR,
		function(s)
			Away.camera(s, "tiny.door", door)
			s:Lift(0, 0.05)
			s:Sound("creak")
			s.hero:Pose("sit")
			s.hero:Face("blink")
		end,
	},
	sound(CLOSE, "close"),
	{
		BLINK,
		function(s)
			s:Sound("squeak")
			s.hero:Face("wink")
		end,
	},
	sound(BLINK + 0.2, "giggle"),
	sound(SHUT - 0.24, "slide"),
	sound(SHUT, "thud"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("shout", 0.7)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
		end,
	},
}

local function awake(when: number): { any }
	return {
		{
			0,
			function(s)
				s.hero:Face("determined")
				s:Sound("creak")
				s:Aura(0)
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("shout", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.tinyterror")
				s:Shake(0.3)
			end,
		},
		{
			when + 0.8,
			function(s)
				s:Lift(0.3, 0.4)
				s:Aura(0.8)
			end,
		},
	}
end

piece.flight = { seconds = 1.6, rows = awake(0.5), budget = { particles = 40, parts = 10, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.72), budget = { particles = 24, parts = 16, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
