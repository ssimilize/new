--!native
--[[
	One Cut. The picture closes like an eye and opens on a meadow at night. She stands there with both hands on a wooden sword; a
	moth sits down on them. No music. Her eyes open. She is on the left, then she is on the right, and nothing has happened: one
	thin line goes through the whole picture. Even the moth hangs in the air. She shuts her eyes, there is a click, and the night
	slides apart. It was only painted on paper. Behind it hangs the moon, and the moon is a lantern, asleep. The wings that open
	behind her are as wide as the sky, and the eyes on them open one after the other. At the end she takes a deep breath and
	blows the moon out. Nothing is left in the dark but eyes.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Moths = require(Build.Moths)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, pi, exp, abs, floor, min, max =
	math.sin, math.cos, math.rad, math.pi, math.exp, math.abs, math.floor, math.min, math.max
local at, soft, into, out3, pop, bump = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop, Ease.bump

local HALL, EYES, DRAW, LINE, CLICK, PART = 0.46, 1.5, 2.15, 2.36, 3.02, 3.12
local BORN, NAME, MOON, BLOW, DARK, SHUT, DAY = 3.95, 4.55, 5.5, 6.12, 6.3, 7.05, 7.2
local SLANT = Moths.SLANT
-- The painted night: its middle, and how far behind her it hangs.
local MIDDLE, WALL = 5.8, -9
local GRASS = {
	{ -4.6, 4.3, 0.95 },
	{ 5.2, 4.0, 1.0 },
	{ -7.5, -3.2, 1.25 },
	{ 6.8, -4.2, 1.3 },
	{ -0.5, -6.2, 1.25 },
}
-- Moths in the air: turn round, far, up, pace, size, coat.
local FLY = {
	{ 0.0, 5.2, 7.2, 0.9, 0.8, 1 },
	{ 1.4, 7.0, 4.4, -0.7, 0.95, 3 },
	{ 2.7, 6.0, 9.4, 0.8, 0.7, 2 },
	{ 4.0, 8.2, 6.6, -0.6, 0.9, 1 },
	{ 5.2, 4.6, 10.8, 1.0, 0.65, 3 },
}
-- Eyes in the dark: right, up, near, size, when they open.
local EYE = {
	{ -9.4, 8.2, -1, 0.62, 0.12 },
	{ -7.9, 8.4, -1, 0.62, 0.14 },
	{ -0.2, 9.9, -2, 0.5, 0.26 },
	{ 1.0, 9.8, -2, 0.5, 0.28 },
	{ 9.0, 8.0, -1, 0.75, 0.36 },
	{ 10.8, 7.8, -1, 0.75, 0.37 },
	{ -8.6, 1.9, 0, 0.42, 0.44 },
	{ -7.6, 2.0, 0, 0.42, 0.45 },
}

-- ─── The places ──────────────────────────────────────────────────────────────────────

local function hash(i: number, n: number): number
	local x = sin(i * 57.1 + n * 183.9) * 6151.23
	return x - floor(x)
end

local function wall(room: any, fn: (number) -> number)
	local rows: { any } = { { -20, fn(0) } }
	for up = 0, 72, 6 do
		table.insert(rows, { up, fn(up / 72) })
	end
	table.insert(rows, { 90, fn(1) })
	room:Wall(rows)
end

-- 1 the night as one takes it for real, 2 what is behind it, 3 the same without a moon
local function hall(kit: any, kind: number): any
	return Toon.thing(kit, "lanternmoth.hall" .. kind, function(w, c)
		local mix, k = w.Colour.mix, Moths.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		if kind == 1 then
			wall(room, function(s)
				return if s < 0.25
					then mix(k.dusk, k.night, s * 4)
					else mix(k.night, k.deep, min((s - 0.25) * 2.4, 1))
			end)
			room:Floor({ { 0, k.night }, { 12, k.night }, { 44, k.deep } })
			return room.shape
		end
		local dark = kind == 3
		local function lit(colour: number): number
			return if dark then mix(colour, 0x12122E, 0.86) else colour
		end
		wall(room, function(s)
			return lit(
				if s < 0.16
					then mix(0xFFD27A, 0x7CC3A8, s / 0.16)
					elseif s < 0.45 then mix(0x7CC3A8, 0x1F6C92, (s - 0.16) / 0.29)
					else mix(0x1F6C92, 0x182E68, min((s - 0.45) / 0.35, 1))
			)
		end)
		-- Lanterns, near and far, as many as there are stars.
		for i = 1, 74 do
			local turn, up = 180 + (hash(i, 1) - 0.5) * 210, 3 + 52 * hash(i, 2) ^ 1.2
			local r = 0.5 + 1.0 * hash(i, 3) ^ 2
			if not dark then
				room:Draw(Toon.oval(0, 0, r * 1.7, r * 1.7), turn, up, mix(0x3E9BA0, 0xFFD98A, 0.25), 0.3)
			end
			room:Draw(
				{ -r * 0.5, r * 1.25, r * 0.5, r * 1.25, r * 0.5, -r * 1.25, -r * 0.5, -r * 1.25 },
				turn,
				up,
				lit(k.ink),
				0.5
			)
			room:Draw(Toon.oval(0, 0, r * 1.12, r * 1.08), turn, up, lit(k.ink), 0.6)
			room:Draw(
				Toon.oval(0, 0, r * 0.94, r * 0.9),
				turn,
				up,
				lit(if i % 3 == 0 then k.amber else k.paper),
				0.7
			)
			if not dark then
				room:Draw(Toon.oval(0, 0, r * 0.5, r * 0.5), turn, up, k.pale, 0.8)
			end
		end
		-- Hills with a light rim.
		for layer, own in
			{ { 5.5, 1.6, 0x3E8F96, 0.075 }, { 3.0, 1.2, 0x2A6480, 0.12 }, { 1.0, 0.7, 0x24446E, 0.2 } }
		do
			for i = 0, 59 do
				local a, b = 60 + i * 4, 64 + i * 4
				local function tall(x: number): number
					return own[1]
						+ own[2] * sin(x * own[4] + layer * 2)
						+ 0.5 * own[2] * sin(x * own[4] * 2.7 + layer)
				end
				local half = 44 * math.tan(rad(2.06))
				room:Draw(
					{ -half, -3, half, -3, half, tall(b), -half, tall(a) },
					62 + i * 4,
					0,
					lit(own[3]),
					0.9 + layer * 0.25
				)
			end
		end
		room:Floor(
			if dark
				then { { 0, 0x23224C }, { 44, 0x181838 } }
				else { { 0, 0xF6D489 }, { 9, 0xE7B45C }, { 44, 0xC98A44 } }
		)
		return room.shape
	end, Room.PLAIN)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function field(t: number): (Vector3, Vector3, number)
	local s = t / 1.1
	return V(-2.6 + 1.2 * s, 1.5 + 0.3 * s, 13.6 - 2.6 * s), V(0, 3.5, 0), 48
end
local function eyes(t: number): (Vector3, Vector3, number)
	return V(0.35 - 0.1 * t, 4.0, 5.3 - 0.35 * t), V(0, 4.0, 0), 34
end
local function line(t: number): (Vector3, Vector3, number)
	-- Quite still: that is the point of it. It comes nearer only when the night falls apart.
	local s = into(at(t, PART - DRAW, BORN - DRAW))
	return V(0, 2.5 + 0.4 * s, 15.2 - 2 * s), V(0, 4.0 + 1.0 * s, 0), 52
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 4.5)
	return V(-1.8 + 0.8 * t, 1.5 + 0.9 * s, 9.5 + 8.6 * s - 0.5 * t), V(0, 5.0 + 4.6 * s, -3), 65
end
local function moon(t: number): (Vector3, Vector3, number)
	return V(-0.8 + 0.3 * t, 3.6, 13.6 - 0.5 * t), V(0.5, 5.3, -2), 52
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "lanternmoth",
	slot = "awakening",
	name = "One Cut",
	line = "Silence. One line through the night. It was only painted on paper.",
	set = "lanternmoth",
	tier = 5,
	seconds = 8.0,
	channels = { "main", "second", "accent", "glow" },
	budget = { particles = 90, parts = 110, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xEDEBFF, 0.88), mix(c.tip, 0xFFC95A, 0.8)
	c.main, c.second = mix(c.main, 0x4B3BD6, 0.8), mix(c.second, 0xFFE9A8, 0.7)
	c.accent, c.glow = mix(c.accent, 0xE8963A, 0.6), mix(c.glow, 0xFFF6C8, 0.4)
	c.metal = mix(c.metal, 0xFFC95A, 0.7)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye, new.face.eye2 = 0xF2A81C, 0xFFF0A0
	return new
end

local function fly(kit: any, coat: number): any
	return { wings = Moths.wings(kit, coat), body = Moths.body(kit) }
end

local function putFly(moth: any, own: CFrame, size: number, flap: number)
	if size < 0.04 then
		moth.wings:Hide()
		moth.body:Hide()
		return
	end
	moth.wings:Put(own, V(size * flap, size, 0.3))
	moth.body:Put(moth.wings:On(own, V(size, size, 0.3)), V(size, size, 0.3))
end

local function sail(kit: any): any
	local set: any = { wings = {}, eyes = {} }
	for i, one in { { true, false }, { true, true }, { false, false }, { false, true } } do
		set.wings[i] = Moths.great(kit, one[1], one[2])
		set.eyes[i] =
			Toon.flip(kit, { Moths.eye(kit, "open"), Moths.eye(kit, "half"), Moths.eye(kit, "shut") })
	end
	return set
end

-- open 0..1, beat in radians, look(i) -> which eye
local function putSail(
	set: any,
	own: CFrame,
	size: number,
	open: number,
	beat: number,
	look: (number) -> number
)
	for i, wing in set.wings do
		local lower = i <= 2
		local way = if i % 2 == 0 then -1 else 1
		if open < 0.02 then
			wing:Hide()
			set.eyes[i]:Hide()
			continue
		end
		local turn = way * ((if lower then 0.75 else -0.95) * (1 - open) + beat * (if lower then -0.7 else 1))
		local wide = size * (0.12 + 0.88 * open)
		local cf = own
			* CFrame.new(0, if lower then -0.35 * size else 0, if lower then 0.25 else 0)
			* CFrame.Angles(0, 0, turn)
		local scale = V(wide, size, 0.35)
		wing:Put(cf, scale)
		local spot = if lower then Moths.LOW else Moths.EYE
		set.eyes[i]:Show(
			look(i),
			wing:On(cf, scale) * CFrame.new(-way * spot[1] * wide, spot[2] * size, 0),
			V(spot[3] * wide, spot[3] * size, 0.3)
		)
	end
end

local function noSail(set: any)
	for i, wing in set.wings do
		wing:Hide()
		set.eyes[i]:Hide()
	end
end

function piece.start(kit: any): any
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot, state.mouth = kit:Point(), kit:Point()
	state.spot.Size = V(if as == "film" then 14 else 3, 1, 3)
	state.motes = kit:Spray(state.spot, {
		sprite = if as == "film" then "petal" else "spark",
		n = if as == "film" then 34 else 14,
		life = { 1.0, 2.0 },
		speed = if as == "film" then { 8, 20 } else { 3, 7 },
		size = { { 0, 0.1 }, { 0.25, if as == "film" then 0.9 else 0.45 }, { 1, 0 } },
		colour = { 0xFFF6D0, 0xFCE98B, 0xF7B255 },
		from = "up",
		spread = 70,
		gravity = -2,
		drag = 1.2,
		spin = { -160, 160 },
		glow = 0.4,
		behind = 1.5,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	state.sail = sail(kit)
	Toon.rest()
	if as == "flight" then
		return state
	end
	state.line = Moths.line(kit)
	if as == "far" then
		return state
	end
	state.breath = kit:Spray(state.mouth, {
		sprite = "puff",
		n = 9,
		life = { 0.3, 0.55 },
		speed = { 10, 15 },
		size = { { 0, 0.2 }, { 0.5, 0.75 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xDCEBFF },
		from = "up",
		spread = 8,
		drag = 2,
		glow = 0.2,
	})
	state.lids = { Moths.lid(kit), Moths.lid(kit) }
	state.halls = Toon.flip(kit, { hall(kit, 1), hall(kit, 2), hall(kit, 3) })
	Toon.rest()
	state.halves = { Moths.half(kit, true), Moths.half(kit) }
	Toon.rest()
	state.meadow = Toon.thing(kit, "lanternmoth.meadow", function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		card:Fill({ -26, -14, 26, -14, 26, 9, -26, 9 }, k.night)
		return card.shape
	end, { line = 0, tones = false })
	state.grass = {}
	for i in GRASS do
		state.grass[i] = Toon.flip(kit, { Moths.grass(kit, "night"), Moths.grass(kit, "gold") })
	end
	Toon.rest()
	state.moon = Toon.flip(kit, {
		Moths.lantern(kit, "sleep"),
		Moths.lantern(kit, "wake"),
		Moths.lantern(kit, "out"),
		Moths.lantern(kit, "peek"),
	})
	Toon.rest()
	state.flies = {}
	for i, row in FLY do
		state.flies[i] = fly(kit, row[6])
	end
	state.sword, state.disc = Moths.sword(kit), Moths.disc(kit)
	state.clouds = { Moths.cloud(kit), Moths.cloud(kit), Moths.cloud(kit) }
	Toon.rest()
	state.dark = {}
	for i = 1, #EYE do
		state.dark[i] = Toon.flip(kit, { Moths.eye(kit, "open"), Moths.eye(kit, "half") })
	end
	return state
end

local function short(state: any, t: number)
	local kit = state.kit
	local feet = kit.hero:Feet()
	local flight = state.as == "flight"
	local from = if flight then 0.3 else 0.62
	local last = if flight then 1.25 else 1.5
	local s = t - from
	local open = math.min(pop(s, 0.55), 1.15) * (1 - into(at(t, last, last + 0.3)))
	local size = if flight then 0.27 else 0.36
	local own = if flight
		then Toon.upright(kit, (feet * CFrame.new(0, 1.7, -0.9)).Position)
		else Toon.upright(kit, feet.Position) * CFrame.new(0, 3.1, 1.5)
	putSail(state.sail, own, size, max(open, 0), 0.16 * sin(s * 9) * (if s > 0.3 then 1 else 0), function(i)
		local when = 0.28 + 0.07 * i
		return if s < when then 3 elseif s < when + 0.07 then 2 else 1
	end)
	if state.line then
		-- First the cut; then nothing; then what was behind it.
		local long = out3(at(t, 0.22, 0.32)) * (1 - into(at(t, from, from + 0.12)))
		if long > 0.02 then
			state.line:Put(
				Toon.upright(kit, feet.Position) * CFrame.new(0, 3, 0.9) * CFrame.Angles(0, 0, -SLANT),
				V(6.5 * long, 9, 0.2)
			)
		else
			state.line:Hide()
		end
	end
	kit:Put(state.spot, if flight then feet else CFrame.new(feet.Position + V(0, 1.5, 0)))
	if s > 0.05 and not state.done then
		state.done = true
		state.motes:Burst(14)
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
	state.soft:Step(eye, t, { HALL, DARK, { SHUT, DAY } })
	local inside = t >= HALL and t < DAY
	local function spot(x: number, y: number, z: number): CFrame
		return CFrame.new(Away.spot(ground, x, y, z)) * ground.Rotation
	end
	local lens = if eye then math.tan(rad(eye.FieldOfView or 70) / 2) / 0.7 else 1

	-- Lids: the picture is an eye.
	local gap = 1.5
	if t < HALL then
		gap = 1.5 * (1 - soft(at(t, 0.1, 0.4)))
	elseif t < EYES then
		gap = 1.5 * soft(at(t, HALL + 0.04, HALL + 0.6))
	elseif t < DRAW then
		-- Only her eyes.
		gap = 0.46 + 0.05 * sin(t * 3) - 0.1 * bump(t, DRAW - 0.12, DRAW + 0.2, 0.1)
	elseif t > SHUT - 0.3 and t < DAY then
		gap = 1.5 * (1 - soft(at(t, SHUT - 0.3, SHUT - 0.02)))
	elseif t >= DAY then
		gap = 1.5 * soft(at(t, DAY + 0.02, DAY + 0.34))
	end
	for i, lid in state.lids do
		if eye and gap < 1.45 then
			local up = if i == 1 then 1 else -1
			lid:Put(
				eye.CFrame
					* CFrame.new(0, up * (gap - 0.05), -1.5 / lens)
					* CFrame.Angles(0, pi, if up > 0 then 0 else pi),
				V(1, 1, 0.2)
			)
		else
			lid:Hide()
		end
	end

	local place = if t < PART then 1 elseif t < DARK then 2 else 3
	state.halls:Show(if inside then place else 0, ground)
	if not inside then
		noSail(state.sail)
		for _, list in
			{
				state.halves,
				state.grass,
				state.clouds,
				state.dark,
				{ state.meadow, state.moon, state.line, state.sword, state.disc },
			}
		do
			for _, thing in list do
				thing:Hide()
			end
		end
		for _, moth in state.flies do
			putFly(moth, ground, 0, 1)
		end
		return
	end

	-- ─── The night ───
	local night = t < BORN
	local still = t >= DRAW and t < PART -- nothing moves
	local clock = if still then DRAW else t
	if night then
		local s = t - PART
		local r = if s > 0 then 0.55 * out3(at(s, 0, 0.16)) + 21 * at(s, 0.14, BORN - PART) ^ 2.2 else 0
		local along, across = V(-cos(SLANT), sin(SLANT), 0), V(sin(SLANT), cos(SLANT), 0)
		for i, half in state.halves do
			local way = if i == 1 then 1 else -1
			local off = along * (way * r) + across * (way * (0.16 * r + 0.012 * r * r))
			half:Put(
				spot(0, MIDDLE, WALL) * CFrame.new(off) * CFrame.Angles(0, 0, -way * 0.006 * r),
				V(1, 1, 0.3)
			)
		end
		state.meadow:Put(spot(0, 0.14, 0) * CFrame.Angles(pi / 2, 0, 0), V(1, 1, 0.1))
		local long = out3(at(t, LINE - 0.1, LINE + 0.02))
		if long > 0.02 and t < PART + 0.1 then
			state.line:Put(spot(0, MIDDLE, WALL + 0.35) * CFrame.Angles(0, 0, -SLANT), V(25 * long, 11, 0.2))
		else
			state.line:Hide()
		end
	else
		state.halves[1]:Hide()
		state.halves[2]:Hide()
		state.meadow:Hide()
		state.line:Hide()
	end
	-- Grass in the wind. The wind holds its breath with everybody else.
	for i, grass in state.grass do
		local row = GRASS[i]
		local blow = 0.05 * sin(clock * 2.6 + row[1] * 0.5)
		if t > PART and night then
			blow = 0.32 * bump(t, PART + 0.05, BORN + 0.3, 0.2) + 0.05 * sin(t * 24 + i)
		elseif not night then
			blow = 0.1 * sin(t * 5 + i)
		end
		grass:Show(
			if night or t >= DARK then 1 else 2,
			spot(row[1] * (if night then 1 else 1.25), 0, row[2]) * CFrame.Angles(0, 0, blow),
			V(row[3], row[3] * (1 - 0.2 * abs(blow)), 0.3)
		)
	end

	-- ─── The moon ───
	if t >= PART then
		local own, size, face
		if t < MOON then
			size, face = 9.4, if t < NAME + 0.25 then 1 else 2
			own = spot(0, (if night then 23.5 else 33) + 0.3 * sin(t * 1.8), -20)
				* CFrame.Angles(0, 0, 0.05 * sin(t * 2.2))
		else
			size = 2.75
			local push = 0.2 * exp(-max(t - BLOW, 0) * 1.6) * sin(max(t - BLOW, 0) * 8)
			own = spot(4.1, 10.4, -2.5) * CFrame.Angles(0, 0, 0.03 * sin(t * 3) + push)
			face = if t < DARK then 2 elseif t < DARK + 0.52 then 3 else 4
			if t > BLOW and t < DARK then
				size *= 1 + 0.02 * sin(t * 50)
			end
		end
		state.moon:Show(face, own, V(size, size, 0.4))
	else
		state.moon:Hide()
	end
	for i, cloud in state.clouds do
		if t >= BORN and t < MOON then
			local s = t - BORN
			local x = ({ -11, 12, 7 })[i] * (1 + 0.12 * s)
			cloud:Put(
				spot(x, ({ 3.6, 5.4, 15.5 })[i], ({ -7, -9, -14 })[i]),
				V(1, 1, 0.3) * ({ 1.25, 1.5, 1.3 })[i]
			)
		else
			cloud:Hide()
		end
	end

	-- ─── She ───
	local x, up, z, turn = 0, 0, 0, 0
	if t >= DRAW and t < BORN then
		-- One step, too quick to see.
		local s = soft(at(t, LINE - 0.1, LINE))
		x = -4.6 + 9.2 * s
	elseif t >= BORN and t < MOON then
		local s = t - BORN
		up = 3.6 * soft(at(s, 0, 0.5)) + 0.18 * sin(s * 3)
	elseif t >= MOON then
		x, up, z = -3.5, 2.9 + 0.14 * sin(t * 3), 0.6
		x -= 0.25 * soft(at(t, MOON + 0.1, BLOW - 0.05)) - 0.5 * soft(at(t, BLOW - 0.05, BLOW + 0.05)) * (1 - at(
			t,
			DARK + 0.1,
			DARK + 0.4
		))
		turn = -52 * (1 - 0.75 * soft(at(t, DARK + 0.3, DARK + 0.5)))
	end
	Away.walk(hero, x, up, z, turn)
	-- The sword: on the ground before her, then out, then away.
	if t < DRAW then
		state.sword:Put(spot(0, 2.0, 0.95) * CFrame.Angles(0, 0, pi), V(0.62, 0.62, 0.5))
	elseif t < CLICK + 0.05 then
		local hand = hero:At("leftwrist") * CFrame.new(0, -0.25, 0)
		local swung = at(t, LINE - 0.1, LINE)
		-- Before the cut it points back and down, after it along the line.
		local lean = if swung < 1 then rad(-128) + rad(200) * soft(swung) else rad(90) - SLANT
		state.sword:Put(
			CFrame.new(hand.Position + ground.LookVector * 0.35) * ground.Rotation * CFrame.Angles(0, 0, lean),
			V(0.8, 0.8, 0.5)
		)
	else
		state.sword:Hide()
	end

	-- ─── Wings ───
	if t >= BORN and t < MOON then
		local s = t - BORN
		local open = min(pop(s - 0.02, 0.42), 1.12)
		local size = 1.5 * (0.5 + 0.5 * min(open, 1))
		putSail(
			state.sail,
			spot(0, 3.2 + up, -4.4),
			size,
			max(open, 0),
			0.07 * sin(s * 4.2) * at(s, 0.3, 0.7),
			function(i)
				local when = 0.45 + 0.13 * ({ 3, 4, 1, 2 })[i]
				local blink = s > 1.18 and s < 1.27
				return if s < when or blink then 3 elseif s < when + 0.07 then 2 else 1
			end
		)
		-- What is left of the night, on a hoop: she stands before it.
		local round = 2.9 * min(pop(s - 0.1, 0.6), 1.15)
		state.disc:Put(spot(0, 3.3 + up, -1.7) * CFrame.Angles(0, 0, 0.3 * s), V(round, round, 0.3))
	else
		noSail(state.sail)
		state.disc:Hide()
	end

	-- ─── Moths ───
	for i, moth in state.flies do
		local row = FLY[i]
		if night then
			if i > 1 then
				putFly(moth, ground, 0, 1)
			else
				-- One comes over the meadow and sits down on her hands. When she is gone it hangs there.
				local s = soft(at(t, HALL + 0.1, EYES - 0.25))
				local from, to = V(6.5, 5.6, 2.6), V(0.05, 2.35, 1.35)
				local p = from:Lerp(to, s) + V(0, 0.9 * sin(s * pi * 3) * (1 - s), 0)
				local flap = if s >= 1 then 0.75 + 0.25 * sin(t * 3) else 0.3 + 0.7 * abs(cos(t * 14))
				local own = spot(p.X, p.Y, p.Z) * CFrame.Angles(0, 0, -0.45 * (1 - s))
				if t >= DRAW then
					-- Up in the air, wings wide, not knowing yet.
					local lift = out3(at(t, DRAW, LINE))
					flap = 1
					local fear = if t > PART then t - PART else 0
					own = spot(0.05 + 3 * fear, 2.35 + 0.9 * lift + 6 * fear, 1.35)
						* CFrame.Angles(0, 0, 0.12 - 0.5 * fear)
					if fear > 0 then
						flap = 0.3 + 0.7 * abs(cos(t * 22))
					end
				end
				putFly(moth, own, 0.5, flap)
			end
		elseif t < DARK then
			local s = t - BORN
			local a = row[1] + row[4] * s * 1.6
			local grown = pop(s - 0.12 - 0.06 * i, 0.6)
			local p = V(row[2] * cos(a) * 1.25, row[3] + 0.8 * sin(s * 2 + i), 1.2 + 2.6 * sin(a))
			if t >= MOON then
				-- They have found the larger lamp.
				local b = t * (1.6 + 0.2 * i) + i * 1.3
				p = V(4.1 + 3.7 * cos(b), 6.4 + 2.2 * sin(b * 1.3 + i), -1.4 + 1.6 * sin(b))
				grown = 0.75
			end
			putFly(
				moth,
				spot(p.X, p.Y, p.Z) * CFrame.Angles(0, 0, 0.35 * sin(a * 2)),
				row[5] * grown,
				0.3 + 0.7 * abs(cos(t * 12 + i))
			)
		else
			putFly(moth, ground, 0, 1)
		end
	end

	-- ─── Eyes in the dark ───
	for i, flip in state.dark do
		local row = EYE[i]
		local s = t - DARK - row[5]
		if s > 0 then
			local blink = s > 0.26 + 0.05 * (i // 2.1) and s < 0.35 + 0.05 * (i // 2.1)
			flip:Show(
				if s < 0.05 or blink then 2 else 1,
				spot(row[1], row[2] + 0.05 * sin(t * 4 + i // 2.1), row[3]),
				row[4]
			)
		else
			flip:Hide()
		end
	end
	kit:Put(state.spot, spot(0, 1, -1))
	-- Her breath goes to the moon: what it leaves by is the upper side of the point.
	local head = hero:Head()
	local mouth = head.Position + V(0, -0.35, 0) + head.LookVector * 1.0
	kit:Put(
		state.mouth,
		CFrame.lookAt(mouth, Away.spot(ground, 4.1, 6.4, -2.0)) * CFrame.Angles(-pi / 2, 0, 0)
	)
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
			s.hero:Pose("still")
			s.hero:Face("sleepy")
			s:Duck(0.02, 3.1)
			s:Sound("breath")
			s:Aura(0)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "moth.field", field)
			s:Sound("wind")
		end,
	},
	sound(HALL + 0.45, "flap"),
	{
		EYES,
		function(s)
			Away.camera(s, "moth.eyes", eyes)
		end,
	},
	{
		EYES + 0.3,
		function(s)
			s.hero:Face("determined")
			s:Sound("ding")
		end,
	},
	{
		DRAW,
		function(s)
			Away.camera(s, "moth.line", line)
			s.hero:Pose("draw")
			s.hero:Face("determined")
		end,
	},
	{
		LINE - 0.1,
		function(s)
			s.hero:Pose("cut")
			s.hero:Face("neutral")
			s:Sound("whoosh")
			s:Sound("shatter")
		end,
	},
	{
		CLICK - 0.22,
		function(s)
			s.hero:Pose("stand")
			s.hero:Face("sleepy")
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.lanternmoth")
		end,
	},
	sound(CLICK, "clunk"),
	{
		PART,
		function(s)
			s:Sound("rip")
			s:Shake(0.35)
		end,
	},
	sound(PART + 0.3, "slide"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("float")
			s.hero:Face("neutral")
			Away.camera(s, "moth.born", born)
			s:Shake(0.5)
			s:Lift(1, 0.3)
			s:Sound("awake.lanternmoth")
			s.state.motes:Burst(34)
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, MOON - NAME - 0.05, 0.3)
			s.hero:Face("smile")
			s:Sound("star")
		end,
	},
	{
		MOON,
		function(s)
			Away.camera(s, "moth.moon", moon)
			s.hero:Face("o")
			s:Sound("breath")
		end,
	},
	{
		BLOW,
		function(s)
			s.hero:Face("tease")
			s:Sound("poof")
			s.state.breath:Burst(9)
		end,
	},
	{
		DARK,
		function(s)
			s:Sound("press")
			s.hero:Face("surprised")
			s:Duck(0.1, 0.8)
		end,
	},
	sound(DARK + 0.13, "pop"),
	sound(DARK + 0.27, "pop"),
	sound(DARK + 0.4, "squeak"),
	{
		DARK + 0.5,
		function(s)
			s.hero:Face("smile")
			s:Sound("giggle")
		end,
	},
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("stand")
			s.hero:Face("smile", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("star")
		end,
	},
}

local function awake(cut: number?, when: number): { any }
	local rows: { any } = {
		{
			0,
			function(s)
				s.hero:Face("sleepy")
				s:Sound("breath")
				s:Aura(0)
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("neutral", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.lanternmoth")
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
	if cut then
		table.insert(rows, 2, {
			cut,
			function(s)
				s:Sound("whoosh")
			end,
		})
	end
	return rows
end

piece.flight = { seconds = 1.6, rows = awake(nil, 0.32), budget = { particles = 40, parts = 20, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.22, 0.64), budget = { particles = 24, parts = 20, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
