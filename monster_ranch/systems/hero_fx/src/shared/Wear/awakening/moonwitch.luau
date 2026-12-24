--!native
--[[
	Moon on a String. A hat falls over the picture; the stars on the inside of its brim are the stars of the night. She sits on a
	crooked roof and fishes, and so does the frog. The bell rings. What has bitten is large: it comes down in jerks, and it is the
	moon. It hangs there nose to nose with her, and it sulks. Nobody says a word. She pokes its nose. It giggles, and all the stars
	that were in it fall out; it takes her up like a cradle, and the pictures of stars in the sky wake up one after the other: a
	cat, a whale, a ship, a rabbit, a frog. Later the moon sleeps, tied to the chimney. Where it was there is a dashed line and a
	nail. The frog has a bite too. It was not a small one.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
local Witch = require(Build.Witch)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, pi, exp, abs, floor, min, max =
	math.sin, math.cos, math.rad, math.pi, math.exp, math.abs, math.floor, math.min, math.max
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, BITE, PULL, NOSE, HIDE, BOOP = 0.46, 1.45, 1.75, 2.6, 2.95, 3.32
local BORN, NAME, ROOF, TUG, ZIP, SHUT, DAY = 3.95, 4.55, 5.6, 6.15, 6.42, 7.1, 7.25
-- Pictures of stars: right, up, far, size.
local SIGNS = {
	{ -23, 8.5, -15, 7.6 },
	{ 23, 18.5, -15, 8.2 },
	{ -19, 24.5, -15, 7.4 },
	{ 1.5, 28.5, -15, 6.4 },
	{ 22, 4, -14, 6.2 },
}
local SLEEP, OH, SULK, LOOK, HAPPY, BLISS = 1, 2, 3, 4, 5, 6
local MOODS = { "sleep", "oh", "sulk", "look", "happy", "bliss" }

-- ─── The sky ─────────────────────────────────────────────────────────────────────────

local function hash(i: number, n: number): number
	local x = sin(i * 63.7 + n * 151.3) * 8317.77
	return x - floor(x)
end

-- 1 a night over the town, 2 the same when all stars are awake
local function sky(kit: any, kind: number): any
	return Toon.thing(kit, "moonwitch.sky" .. kind, function(w, c)
		local mix, k = w.Colour.mix, Witch.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		local wake = kind == 2
		local low, mid, top = 0xE58AC4, 0x6A44B8, 0x1E1650
		if wake then
			low, mid, top = 0xFF9EC4, 0x8A48D8, 0x2A1A78
		end
		local rows: { any } = { { -40, low } }
		for up = -36, 84, 6 do
			local s = (up + 6) / 78
			table.insert(rows, {
				up,
				if s < 0
					then low
					elseif s < 0.36 then mix(low, mid, s / 0.36)
					else mix(mid, top, min((s - 0.36) / 0.4, 1)),
			})
		end
		table.insert(rows, { 90, top })
		room:Wall(rows)
		-- A band across the sky, of stars as small as dust.
		for i = 1, if wake then 190 else 120 do
			local s = hash(i, 11)
			local off = (hash(i, 12) + hash(i, 13) - 1) * 9
			local r = 0.1 + 0.2 * hash(i, 14) ^ 2
			room:Draw(
				Toon.oval(0, 0, r, r),
				105 + 150 * s + off * 0.5,
				14 + 40 * sin(s * pi * 0.85) + off,
				if i % 3 == 0 then 0xFFC8F0 else mix(mid, 0xFFFFFF, if wake then 0.75 else 0.5),
				0.4
			)
		end
		for i = 1, if wake then 130 else 80 do
			local turn, up = 180 + (hash(i, 1) - 0.5) * 220, 4 + 66 * hash(i, 2)
			local r = (0.16 + 0.42 * hash(i, 3) ^ 2) * (if wake then 1.35 else 1)
			room:Draw(
				Toon.Brush.star(0, 0, r, 0.32, 4),
				turn,
				up,
				if i % 4 == 0 then k.moon elseif i % 4 == 1 then 0xFFC8F0 else 0xFFFFFF,
				0.9
			)
		end
		-- The town far below: roofs like hats, and lit windows.
		for row = 1, 2 do
			for i = 0, 38 do
				local turn = 62 + i * 6.2 + row * 2.4
				local tall = 1.4 + 2.6 * hash(i + row * 50, 1) - row * 0.9
				local wide = 1.1 + 0.8 * hash(i + row * 50, 2)
				local own = if row == 1 then mix(0x4A2F8E, low, 0.22) else 0x34206E
				local base = -13 + (if row == 1 then 1.4 else 0)
				room:Draw({ -wide, -9, wide, -9, wide, tall, -wide, tall }, turn, base, own, 1 + row * 0.5)
				local bent = 0.7 * (hash(i, 6) - 0.5)
				room:Draw({
					-wide * 1.35,
					tall,
					wide * 1.35,
					tall,
					bent + 0.1,
					tall + 2.2 + wide,
					bent - 0.12,
					tall + 2.2 + wide,
				}, turn, base, mix(own, k.ink, 0.35), 1.1 + row * 0.5)
				for n = 0, 2 do
					if hash(i * 3 + n, row + 3) > 0.4 then
						room:Draw(
							Toon.oval((n - 1) * wide * 0.55, tall - 1.2 - 1.1 * (n % 2), 0.24, 0.32),
							turn,
							base,
							k.star,
							1.3 + row * 0.5
						)
					end
				end
			end
		end
		return room.shape
	end, Room.PLAIN)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function fish(t: number): (Vector3, Vector3, number)
	local s = soft(at(t, 0, 1))
	return V(-2.4 + 0.8 * s, 1.0 + 0.4 * s, 14.2 - 1.6 * s), V(0.4, 3.0, 0), 52
end
local function pull(t: number): (Vector3, Vector3, number)
	return V(-3.6 + 0.8 * t, 0.2, 10.4), V(1.6, 6.4 - 0.7 * t, -3), 66
end
local function nose(t: number): (Vector3, Vector3, number)
	return V(0.4, 3.0, 12.4 - 0.7 * t), V(0.4, 3.5, 0), 46
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 4)
	return V(-2.4 + 1.0 * t, 3.0 - 1.2 * s, 10 + 9 * s - 0.5 * t), V(0, 5.5 + 4.2 * s, -3), 64
end
local function home(t: number): (Vector3, Vector3, number)
	return V(-1.6 + 0.5 * t, 1.9, 14.4 - 0.5 * t), V(0.3, 4.1, 0), 54
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "moonwitch",
	slot = "awakening",
	name = "Moon on a String",
	line = "You fish on a roof. What bites is the moon, and it sulks.",
	set = "moonwitch",
	tier = 5,
	seconds = 8.0,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 90, parts = 110, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xFFF1B8, 0.9), mix(c.tip, 0xFF9EC4, 0.85)
	c.main, c.second = mix(c.main, 0x8A2BD6, 0.7), mix(c.second, 0xFFFFFF, 0.6)
	c.accent, c.glow = mix(c.accent, 0xFF6FB4, 0.7), mix(c.glow, 0xFFFBE0, 0.4)
	c.metal = mix(c.metal, 0xFFD24A, 0.8)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye, new.face.eye2 = 0xF2B01C, 0xFFF3A8
	return new
end

local function newMoon(kit: any): any
	local faces = {}
	for i, mood in MOODS do
		faces[i] = Witch.face(kit, mood)
	end
	return { body = Witch.moon(kit), face = Toon.flip(kit, faces) }
end

function piece.start(kit: any): any
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if as == "film" then 9 else 2.5, 1, 2)
	state.stars = kit:Spray(state.spot, {
		sprite = "star",
		n = if as == "film" then 38 else 14,
		life = { 0.9, 1.7 },
		speed = if as == "film" then { 9, 20 } else { 3, 7 },
		size = { { 0, 0.2 }, { 0.25, if as == "film" then 1.25 else 0.5 }, { 1, 0 } },
		colour = { 0xFFD23C, 0xFFF3B0, 0xFFFFFF, 0xFF9EC4 },
		from = "up",
		spread = 65,
		gravity = if as == "film" then 14 else 8,
		drag = 0.8,
		spin = { -200, 200 },
		glow = 0.3,
		behind = 1.2,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	state.moon = newMoon(kit)
	state.bells = { Witch.star(kit, 1), Witch.star(kit, 1) }
	state.cords = { Witch.string(kit), Witch.string(kit) }
	Toon.rest()
	if as ~= "film" then
		return state
	end
	state.hat = Witch.hat(kit)
	state.skies = Toon.flip(kit, { sky(kit, 1), sky(kit, 2) })
	Toon.rest()
	state.roof = Witch.roof(kit)
	Toon.rest()
	state.gap = Witch.gap(kit)
	state.frog = Toon.flip(kit, {
		Witch.frog(kit, "calm"),
		Witch.frog(kit, "croak"),
		Witch.frog(kit, "blink"),
		Witch.frog(kit, "side"),
	})
	Toon.rest()
	state.rods, state.lines =
		{ Witch.rod(kit), Witch.rod(kit) }, { Witch.string(kit), Witch.string(kit), Witch.string(kit) }
	state.book = Toon.flip(kit, { Witch.book(kit, 1), Witch.book(kit, 2), Witch.book(kit, 0) })
	state.signs = {}
	for i = 1, #SIGNS do
		state.signs[i] = Witch.sign(kit, i)
	end
	state.catch = Witch.star(kit, 2)
	state.rain = {}
	for i = 1, 6 do
		state.rain[i] = Witch.star(kit, i % 3 + 1)
	end
	return state
end

-- Two stars on cords from the tips of a moon that lies on its back.
local function putBells(state: any, own: CFrame, size: number, turn: number, long: number, swing: number)
	for i, bell in state.bells do
		if size < 0.05 or long < 0.05 then
			bell:Hide()
			state.cords[i]:Hide()
			continue
		end
		local a = turn + (if i == 1 then 0.86 else -0.86)
		local tip = own * CFrame.new(-cos(a) * size * 0.98, sin(a) * size * 0.98, 0)
		local way = own * CFrame.Angles(0, 0, swing * (if i == 1 then 1 else -0.8))
		local low = tip.Position - way.UpVector * long
		state.cords[i]:Put(CFrame.new(tip.Position) * way.Rotation, V(1.2, long, 0.2))
		local big = 0.15 * size + 0.12
		bell:Put(CFrame.new(low) * way.Rotation * CFrame.new(0, -big * 0.8, 0), V(big, big, 0.3))
	end
end

local function short(state: any, t: number)
	local kit = state.kit
	local feet = kit.hero:Feet()
	local flight = state.as == "flight"
	local from = if flight then 0.3 else 0.45
	local last = if flight then 1.25 else 1.5
	local s = t - from
	local shown = if s > 0 then 1 - into(at(t, last, last + 0.3)) else 0
	local down = min(pop(s, 0.5), 1.1)
	local size = (if flight then 1.75 else 3.0) * shown * (0.4 + 0.6 * down)
	local rock = 0.16 * sin(s * 7)
	local own, turn
	if flight then
		-- It carries her for a moment: open to the top, under her.
		own = Toon.upright(kit, (feet * CFrame.new(0, 1.0 + 3 * (1 - down), -0.9)).Position)
		turn = pi / 2 + rock
	else
		own = Toon.upright(kit, feet.Position) * CFrame.new(0, 3.2 + 9 * (1 - down), 1.6)
		turn = 0.35 + rock
	end
	local mood = if s < 0.3 then OH elseif s < 0.85 then HAPPY else BLISS
	Witch.putMoon(state.moon.body, state.moon.face, mood, own, max(size, 0), turn)
	putBells(state, own, max(size, 0), turn, if flight then 0.5 else 0.9, 0.3 * sin(s * 9))
	kit:Put(state.spot, if flight then feet else CFrame.new(feet.Position + V(0, 1.5, 0)))
	if s > 0.12 and not state.done then
		state.done = true
		state.stars:Burst(14)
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
	state.soft:Step(eye, t, { HALL, BORN, ROOF, { SHUT, DAY } })
	local inside = t >= HALL and t < DAY
	local function spot(x: number, y: number, z: number): CFrame
		return CFrame.new(Away.spot(ground, x, y, z)) * ground.Rotation
	end
	local function line(thing: any, from: Vector3, to: Vector3, wide: number?)
		thing:Put(Toon.along(kit, from, to), V(wide or 1, (to - from).Magnitude, 0.3))
	end
	local lens = if eye then math.tan(rad(eye.FieldOfView or 70) / 2) / 0.7 else 1

	-- The hat over the picture.
	local over = 1.5
	if t < HALL then
		over = 1.5 - 2.85 * into(at(t, 0.08, 0.4))
	elseif t < BITE then
		over = -1.35 + 2.85 * soft(at(t, HALL + 0.05, HALL + 0.42))
	elseif t > SHUT - 0.3 and t < DAY then
		over = 1.5 - 2.85 * into(at(t, SHUT - 0.3, SHUT))
	elseif t >= DAY then
		over = -1.35 + 2.85 * soft(at(t, DAY + 0.04, DAY + 0.4))
	end
	if eye and over < 1.45 then
		state.hat:Put(
			eye.CFrame * CFrame.new(0, over, -1.5 / lens) * CFrame.Angles(0, pi, 0.05 * sin(t * 9)),
			V(1, 1, 0.2)
		)
	else
		state.hat:Hide()
	end

	local place = if t < BORN then 1 elseif t < ROOF then 2 else 3
	state.skies:Show(if not inside then 0 elseif place == 2 then 2 else 1, ground)
	if not inside then
		state.moon.body:Hide()
		state.moon.face:Hide()
		for _, list in
			{
				state.bells,
				state.cords,
				state.rods,
				state.lines,
				state.signs,
				state.rain,
				{ state.roof, state.gap, state.frog, state.book, state.catch },
			}
		do
			for _, thing in list do
				thing:Hide()
			end
		end
		return
	end
	local roof = place ~= 2
	if roof then
		state.roof:Put(spot(0, 0, -0.55), V(1, 1, 0.35))
	else
		state.roof:Hide()
	end

	-- ─── She ───
	local x, up, z, turn = 0, 0, 0, 0
	local jerk = 0
	if t < BITE then
		up = -0.02
	elseif t < NOSE then
		-- Three pulls.
		local s = t - PULL
		jerk = if s > 0 then abs(sin(s * 11.1)) else 0.3 * sin((t - BITE) * 60) * 0.2
		x, up = -0.5 - 0.35 * jerk, 0.05 * jerk
		turn = -24
	elseif t < BORN then
		-- Nose to nose; and when nobody says a word, one step nearer.
		x, z, turn = -3.0, 1.1, -66
		x += 1.35 * soft(at(t, BOOP - 0.24, BOOP - 0.04)) - 0.7 * soft(at(t, BOOP + 0.16, BOOP + 0.4))
	elseif t < ROOF then
		local s = t - BORN
		local rise = out3(at(s, 0, 0.7))
		x, up, z = 0, 0.6 + 4.6 * rise, 0.35
	else
		x, turn = 0.3, 10
	end

	-- ─── The moon ───
	local body, face = state.moon.body, state.moon.face
	local mouth = nil -- where the string is tied to it
	if place == 1 then
		if t >= PULL and t < NOSE then
			-- Down it comes, in jerks, and it had other plans.
			local s = t - PULL
			local own = spot(7.2 - 1.2 * s, 19.5 - 9.6 * s - 0.9 * abs(sin(s * 11.1)), -5)
			local roll = 0.45 + 0.28 * sin(s * 11.1)
			Witch.putMoon(body, face, OH, own, 5.2, roll)
			mouth = (own * CFrame.new(0.72 * 5.2, -0.68 * 5.2, 0)).Position
		elseif t >= NOSE then
			local s = t - NOSE
			local come = min(pop(s + 0.02, 0.75), 1.1)
			local poke = if t > BOOP then exp(-(t - BOOP) * 7) * cos((t - BOOP) * 30) else 0
			local laugh = if t > BOOP + 0.16 then 0.12 * sin(t * 42) else 0
			local size = 5.2
			local own = spot(5.9 + 5 * (1 - come) + 0.5 * poke, 4.2 + 3.5 * (1 - come) + laugh, 0.3)
			Witch.putMoon(
				body,
				face,
				if t < BOOP then SULK elseif t < BOOP + 0.16 then OH else HAPPY,
				own,
				size,
				0.1 + 0.03 * sin(t * 2) + 0.4 * laugh,
				1 + 0.1 * poke
			)
			mouth = (own * CFrame.new(0.72 * size, -0.68 * size, 0)).Position
		else
			body:Hide()
			face:Hide()
		end
		putBells(state, ground, 0, 0, 0, 0)
	elseif place == 2 then
		-- A cradle.
		local s = t - BORN
		local size = 5.6 * (0.6 + 0.4 * min(pop(s, 0.6), 1.12))
		local rock = 0.13 * sin(s * 3.6) * at(s, 0.2, 0.6)
		local own = spot(0, up + 2.25, -0.75)
		Witch.putMoon(
			body,
			face,
			if s < 0.75 then HAPPY else (if s > 1.35 then BLISS else LOOK),
			own,
			size,
			pi / 2 + rock
		)
		putBells(state, own, size, pi / 2 + rock, 2.0 * at(s, 0.05, 0.4), 0.3 * sin(s * 6))
		-- She sits in it, and it rocks.
		x = 1.9 * sin(rock) * 1.2
	else
		-- Tied to the chimney, asleep.
		local s = t - ROOF
		local own = spot(4.9 + 0.35 * sin(s * 1.7), 6.5 + 0.16 * sin(s * 2.3), -1.2)
		Witch.putMoon(body, face, SLEEP, own, 2.35, 0.55 + 0.07 * sin(s * 1.7))
		putBells(state, own, 2.35, 0.55, 0.6, 0.2 * sin(s * 3))
		line(state.lines[1], Away.spot(ground, 4.55, 1.9, -0.5), (own * CFrame.new(1.35, -1.85, 0)).Position)
	end
	Away.walk(hero, x, up, z, turn)
	if place == 1 and t > BITE then
		local us = soft(at(t, BOOP + 0.2, BOOP + 0.4))
		Away.gaze(
			hero,
			eye,
			if t < PULL then 0.5 elseif t < NOSE then 0.7 else 0.85 * (1 - us),
			if t < NOSE then 18 else 3
		)
	else
		Away.gaze(hero, nil)
	end

	-- ─── The rod and what hangs on it ───
	if place == 1 then
		local hand = hero:At("leftwrist") * CFrame.new(0, -0.25, 0)
		local bend = if t < BITE then 0.62 + 0.03 * sin(t * 2) elseif t < NOSE then 0.75 + 0.3 * jerk else 1.05
		local own = CFrame.new(hand.Position + ground.LookVector * 0.3)
			* ground.Rotation
			* CFrame.Angles(0, 0, bend)
		local wide = if t > BITE and t < NOSE then 1 - 0.08 * jerk else 1
		if t < BOOP - 0.12 then
			state.rods[1]:Put(own, V(0.85, 0.85 * wide, 0.3))
			local tip = (own * CFrame.new(-0.22 * 0.85, 4.0 * 0.85 * wide, 0)).Position
			line(
				state.lines[1],
				tip,
				mouth
					or Away.spot(
						ground,
						5.6 + (if t > BITE then 0.15 * sin(t * 70) else 0.1 * sin(t * 2)),
						26,
						-5
					)
			)
		else
			state.rods[1]:Hide()
			state.lines[1]:Hide()
		end
	elseif place == 2 then
		state.rods[1]:Hide()
		state.lines[1]:Hide()
	else
		state.rods[1]:Hide()
	end

	-- ─── The frog, who fishes too ───
	if roof then
		local s = if place == 3 then t - ROOF else t - HALL
		local fx, fy, mood, size = -3.0, -0.55, 1, 0.62
		if place == 3 and t > ZIP then
			fy += 60 * (t - ZIP) ^ 1.6
			mood = 2
		elseif place == 3 and t > TUG then
			mood = if t > TUG + 0.12 then 4 else 1
			fy += 0.12 * abs(sin((t - TUG) * 22))
		elseif t > BITE and place == 1 then
			mood = if t < NOSE then 2 else 4
		elseif s % 1.5 > 1.36 then
			mood = 3
		end
		if place == 1 and t > NOSE then
			-- It would rather not be seen here.
			fx, fy = -6.2, -2.3
		end
		local own = spot(fx, fy, 0.5)
		state.frog:Show(mood, own, V(size, size, 0.3))
		local jig = if place == 3 and t > TUG then 0.12 * sin(t * 50) else 0
		local rod = own * CFrame.new(0.55, 0.45, -0.3) * CFrame.Angles(0, 0, -0.5 + jig)
		state.rods[2]:Put(rod, V(0.6, 0.6, 0.3))
		local tip = (rod * CFrame.new(-0.13, 2.4, 0)).Position
		if place == 1 then
			-- A small star has gone to sleep on its line.
			local swing = 0.18 * sin(t * 2.4)
			local low = tip + ground.RightVector * swing - V(0, 1.05, 0)
			line(state.lines[2], tip, low)
			state.catch:Put(
				CFrame.new(low - V(0, 0.26, 0)) * ground.Rotation * CFrame.Angles(0, 0, swing),
				V(0.34, 0.34, 0.3)
			)
		else
			line(state.lines[2], tip, tip + V(0, 24, 0) + ground.RightVector * 1.2)
			state.catch:Hide()
		end
	else
		state.frog:Hide()
		state.rods[2]:Hide()
		state.lines[2]:Hide()
		state.catch:Hide()
	end
	state.lines[3]:Hide()

	-- ─── The book ───
	do
		local own, size, page, flap = nil, 0.8, 1, 1
		if t < BITE then
			own = spot(2.6, 2.3 + 0.12 * sin(t * 3), 0.6)
			page = if t > 1.0 then 2 else 1
			flap = 1 - 0.06 * (1 + sin(t * 4))
		elseif t < NOSE then
			-- It pulls at her cape.
			own = spot(-2.7 - 0.5 * jerk, 2.7 + 0.2 * sin(t * 31), -0.4) * CFrame.Angles(0, 0, 0.35)
			flap = 0.45 + 0.55 * abs(cos(t * 21))
		elseif t < BORN then
			-- Behind her: only the corners look out.
			local h = soft(at(t, HIDE, HIDE + 0.16))
			own = spot(-3.9 - 0.8 * h, 4.6 - 1.7 * h, -0.9)
			flap = if h < 1 then 0.45 + 0.55 * abs(cos(t * 21)) else 1 + 0.03 * sin(t * 50)
		elseif t < ROOF then
			local s = t - BORN
			local a = s * 2.2 + 2
			own = spot(7.4 * cos(a), 6.5 + 1.6 * sin(a * 1.4), 2.2 * sin(a))
			flap = 0.45 + 0.55 * abs(cos(t * 13))
			size = 1.0
		else
			own = spot(1.0, 1.25, 1.5) * CFrame.Angles(0, 0, -0.08)
			size, page = 0.62, 3
		end
		state.book:Show(page, own, V(size * flap, size, 0.3))
	end

	-- ─── Pictures of stars, and stars ───
	for i, sign in state.signs do
		local row = SIGNS[i]
		local s = t - BORN - 0.32 - 0.13 * i
		if place == 2 and s > 0 then
			local big = row[4] * min(pop(s, 0.7), 1.15) * (1 + 0.02 * sin(t * 5 + i))
			sign:Put(
				spot(row[1], row[2] + 0.25 * sin(t * 2.2 + i), row[3])
					* CFrame.Angles(0, 0, 0.06 * sin(t * 3 + i * 2)),
				V(big, big, 0.2)
			)
		else
			sign:Hide()
		end
	end
	for i, star in state.rain do
		-- Out of the moon when it laughs.
		local s = t - BOOP - 0.1 - 0.035 * i
		if s > 0 and place == 1 then
			local side = ({ -3.4, -1.4, -5, 0.6, -2.4, -4.2 })[i]
			local big = (0.5 + 0.1 * (i % 3)) * min(1, s * 14)
			star:Put(
				spot(3.4 + side * s * 2, 5.4 + 0.5 * (i % 2) + (6 + 1.2 * (i % 4)) * s - 17 * s * s, 1.6)
					* CFrame.Angles(0, 0, -s * (5 + i)),
				V(big, big, 0.3)
			)
		else
			star:Hide()
		end
	end
	if place == 3 then
		state.gap:Put(spot(-7.6, 12.6, -20) * CFrame.Angles(0, 0, -0.4), V(3.7, 3.7, 0.2))
	else
		state.gap:Hide()
	end
	kit:Put(state.spot, spot(0, if place == 2 then up + 0.5 else 2, if place == 2 then -1.5 else 0))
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
			s.hero:Face("smirk")
			s:Duck(0.12, 7)
			s:Sound("slide")
			s:Aura(0)
		end,
	},
	sound(0.4, "poof"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "witch.fish", fish)
			s.hero:Pose("sit")
			s.hero:Face("smile")
			s:Sound("wind")
		end,
	},
	sound(HALL + 0.6, "yawn"),
	{
		BITE,
		function(s)
			s:Sound("bell")
			s.hero:Face("surprised")
			s.hero:Pose("ready")
		end,
	},
	{
		PULL,
		function(s)
			Away.camera(s, "witch.pull", pull)
			s.hero:Pose("brace")
			s.hero:Face("determined")
			s:Sound("effort")
			s:Sound("ratchet")
		end,
	},
	sound(PULL + 0.28, "creak"),
	sound(PULL + 0.56, "ratchet"),
	{
		NOSE,
		function(s)
			Away.camera(s, "witch.nose", nose)
			s.hero:Pose("stand")
			s.hero:Face("surprised")
			s:Sound("bounce")
			s:Shake(0.3)
			s:Duck(0, 0.7)
		end,
	},
	sound(HIDE, "gulp"),
	{
		BORN - 1,
		function(s)
			s:Sound("rise.moonwitch")
		end,
	},
	{
		BOOP - 0.12,
		function(s)
			s.hero:Pose("poke")
			s.hero:Face("tease")
		end,
	},
	sound(BOOP, "honk"),
	{
		BOOP + 0.16,
		function(s)
			s:Sound("giggle")
			s:Sound("coin")
			s.hero:Pose("clasp")
			s.hero:Face("laugh")
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("sit")
			s.hero:Face("happy")
			Away.camera(s, "witch.born", born)
			s:Flash(0xFFE3F4, 0.1, 0.35)
			s:Lift(0.6, 0.3)
			s:Sound("awake.moonwitch")
			s.state.stars:Burst(38)
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, ROOF - NAME - 0.05, 0.6)
			s.hero:Face("laugh")
			s:Sound("cheer")
		end,
	},
	{
		ROOF,
		function(s)
			Away.camera(s, "witch.home", home)
			s:Lift(0, 0.05)
			s:Sound("snore")
			s.hero:Pose("sit")
			s.hero:Face("sleepy")
		end,
	},
	sound(TUG, "bell"),
	{
		TUG + 0.14,
		function(s)
			s:Sound("asks")
			s.hero:Face("o")
		end,
	},
	{
		ZIP,
		function(s)
			s:Sound("burp")
			s:Sound("whoosh")
			s.hero:Face("surprised")
		end,
	},
	sound(SHUT, "poof"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh", 0.8)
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
				s.hero:Face("smirk")
				s:Sound("bell")
				s:Aura(0)
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("laugh", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.moonwitch")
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

piece.flight = { seconds = 1.6, rows = awake(0.35), budget = { particles = 40, parts = 12, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.55), budget = { particles = 24, parts = 12, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
