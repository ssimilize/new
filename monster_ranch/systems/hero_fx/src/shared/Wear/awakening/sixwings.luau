--!native
--[[
	Choir Practice. Before dawn, high above the clouds: a choir of fat birds has to sing the sun awake. One of them sings so
	wrong that the sun pulls the cloud over its ears. Silence; everybody looks at it. She turns round, lifts her hand, they
	all draw breath, and with every chord a pair of wings opens on her back, two, four, six, and with the third the sun is up.
	Then the small white one sits down on her crown and sings its note once more. Still wrong. This time everybody laughs.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Choir = require(Build.Choir)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, pi, clamp, exp, abs, floor =
	math.sin, math.cos, math.rad, math.pi, math.clamp, math.exp, math.abs, math.floor
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop

local HALL, WRONG, HUSH, HAND = 0.4, 1.3, 1.95, 2.6
local ONE, TWO, BORN = 3.15, 3.5, 3.85
local NAME, JOKE, SING, SHUT, DAY = 4.55, 5.6, 6.1, 6.95, 7.15
local STAND = 0.35
local LATE = { [3] = ONE, [2] = TWO, [1] = BORN } -- which pair opens when: from below to above

-- Where they sit: x, y, z, kind. The fifth is the one.
local BIRDS = {
	{ -12.6, 5.0, -7.4, 1 },
	{ -9.0, 4.1, -6.6, 2 },
	{ -5.4, 3.3, -5.8, 1 },
	{ 5.4, 3.3, -5.8, 2 },
	{ 9.0, 4.1, -6.6, 3 },
	{ 12.6, 5.0, -7.4, 1 },
}
local ODD, FAT = 5, 1.6
local MOODS = { "sing", "left", "right", "puff", "joy" }
local OWN = { "sing", "wrong", "shame", "puff", "joy", "shut" }

-- ─── The place ───────────────────────────────────────────────────────────────────────

local function hash(i: number, n: number): number
	local x = sin(i * 91.7 + n * 47.3) * 9631.137
	return x - floor(x)
end

local function sky(kit: any, lit: boolean): any
	return Toon.thing(kit, "sixwings.sky" .. tostring(lit), function(w, c)
		local mix, k = w.Colour.mix, Choir.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		local top = if lit then mix(k.blue, 0x1F5FC8, 0.45) else 0x16164A
		local low = if lit then mix(k.pale, k.gold, 0.35) else 0x7A6AC8
		room:Wall(if lit
			then {
				{ -20, low },
				{ 4, low },
				{ 14, mix(low, 0xFFFFFF, 0.35) },
				{ 24, mix(k.sky, 0xFFFFFF, 0.25) },
				{ 46, k.blue },
				{ 90, top },
			}
			else {
				{ -20, low },
				{ 3, low },
				{ 16, 0x4A4AA8 },
				{ 40, 0x26266E },
				{ 90, top },
			})
		if not lit then
			for i = 1, 26 do
				room:Draw(
					Toon.Brush.star(0, 0, 0.22 + 0.3 * hash(i, 2), 0.28, 4),
					180 + (hash(i, 3) - 0.5) * 170,
					16 + 40 * hash(i, 4),
					mix(0xFFFFFF, 0x8A8AE0, 0.6 * hash(i, 5)),
					0.4
				)
			end
		end
		-- Clouds along the edge of the world, three rows, the nearest lightest.
		for row = 1, 3 do
			local ball = if lit
				then ({ mix(k.gold, k.pink, 0.35), mix(k.pink, k.pale, 0.5), mix(k.sky, k.shade, 0.5) })[row]
				else mix(({ 0x5A54B4, 0x7F78D2, 0xA9A4EC })[row], 0x3A3A8A, 0.1)
			local rim = if lit then k.pale else 0xC9B8FF
			for i = 0, 26 do
				local turn = 180 + (i - 13) * 8.6 + row * 3
				local r = 3.4 + 2.6 * hash(i, row) - row * 0.35
				local up = 4.5 - row * 3.4
				if row == 1 then
					room:Draw(Toon.Brush.oval(0.15, up + 0.4, r, r), turn, 0, rim, 0.6 + row * 0.5)
				end
				room:Draw(Toon.Brush.oval(0, up, r, r), turn, 0, ball, 0.75 + row * 0.5)
			end
		end
		local ground = if lit then mix(k.sky, k.shade, 0.35) else 0x9A92E2
		room:Floor({
			{ 0, if lit then mix(k.pale, k.sky, 0.3) else 0xBDB6F4 },
			{ 7, ground },
			{ 44, if lit then mix(k.sky, k.blue, 0.25) else 0x8B85DA },
		})
		return room.shape
	end, Room.PLAIN)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function wide(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.2, 0, 1))
	return V(-2.2 + 1.8 * s, 7.4, 18.4 - 1.6 * s), V(0, 6.6, -6), 54
end
local function wrong(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 7)
	return V(7.2, 5.6, 6.0 - 3.0 * s), V(8.7, 6.2, -6.6), 52
end
local function hush(t: number): (Vector3, Vector3, number)
	return V(-1.4 + 0.4 * t, 7.2, 15.6), V(0.8, 6.7, -6), 54
end
local function hand(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 0.6, 0, 1))
	return V(-0.7, 3.4 - 0.4 * s, 9.4 - 1.2 * s), V(0, 4.1, 0), 46
end
-- One step back with every chord, so that the wings always just fit.
local function chords(t: number): (Vector3, Vector3, number)
	local s = 0.34 * (1 - exp(-t * 14))
		+ 0.33 * (if t > TWO - ONE then 1 - exp(-(t - TWO + ONE) * 14) else 0)
		+ 0.33 * (if t > BORN - ONE then 1 - exp(-(t - BORN + ONE) * 9) else 0)
	return V(-0.5 * (1 - s), 3.0 - 0.7 * s, 7.6 + 6.6 * s - 1.5 * soft(clamp((t - 0.9) / 1.6, 0, 1))),
		V(0, 3.9 + 1.25 * s, 0), -- low enough for the name under her feet
		50 + 13 * s
end
local function joke(t: number): (Vector3, Vector3, number)
	return V(1.9 - 0.4 * t, 5.6, 11.4 - 0.5 * t), V(0.2, 5.5, 0), 46
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "sixwings",
	slot = "awakening",
	name = "Choir Practice",
	line = "Lift your hand. Three chords, six wings, and the sun gets up.",
	set = "sixwings",
	tier = 5,
	seconds = 7.9,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 90, parts = 75, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xFFF6D0, 0.55), mix(c.tip, 0xFFC23A, 0.6)
	c.second, c.accent = mix(c.second, 0xFFCB45, 0.94), mix(c.accent, 0xF29A24, 0.95)
	c.glow, c.metal = mix(c.glow, 0xFFFFFF, 0.3), mix(c.metal, 0xFFD94A, 0.6)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xFFE27A
	return new
end

local function moods(kit: any, kind: number, list: { string }): any
	local things = {}
	for i, mood in list do
		things[i] = Choir.bird(kit, kind, mood)
	end
	Toon.rest()
	return Toon.flip(kit, things)
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0, wings = {}, clouds = {}, birds = {}, notes = {} }
	state.spot = kit:Point()
	state.spot.Size = V(5, 3, 2)
	state.feathers = kit:Spray(state.spot, {
		sprite = "feather",
		n = if as == "film" then 22 else 12,
		life = { 1.0, 2.2 },
		speed = if as == "film" then { 6, 17 } else { 4, 8 },
		size = { { 0, 0 }, { 0.1, 0.75 }, { 0.85, 0.6 }, { 1, 0 } },
		colour = { 0xFFFFFF, c.second, c.glow },
		from = "ball",
		gravity = 2.4,
		drag = 2.2,
		turn = 150,
		glow = 0.1,
		behind = 1.5,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	for pair = 1, 3 do
		state.wings[pair] = Choir.wings(kit, pair)
		Toon.rest()
	end
	if as == "flight" then
		return state
	end
	state.odd = moods(kit, 3, if as == "film" then OWN else { "sing", "wrong" })
	state.flaps = { Choir.wing(kit, 3), Choir.wing(kit, 3, true) }
	state.notes[1] = Choir.note(kit, 3)
	if as ~= "film" then
		return state
	end
	state.banks = { Choir.bank(kit), Choir.bank(kit, true) }
	Toon.rest()
	state.skies = Toon.flip(kit, { sky(kit, false), sky(kit, true) })
	Toon.rest()
	for i, row in BIRDS do
		state.birds[i] = if i == ODD then state.odd else moods(kit, row[4], MOODS)
	end
	for i = 1, 6 do
		state.notes[i + 1] = Choir.note(kit, i % 2 + 1)
	end
	-- 1 and 2 carry the choir, 3 and 4 are the blanket of the sun, 5 is hers.
	state.clouds = {
		Choir.cloud(kit, 2),
		Choir.cloud(kit, 2),
		Choir.cloud(kit, 3),
		Choir.cloud(kit, 3),
		Choir.cloud(kit, 1),
	}
	Toon.rest()
	state.sun = Toon.flip(kit, { Choir.sun(kit, "sleep"), Choir.sun(kit, "peek"), Choir.sun(kit, "smile") })
	state.rays = Choir.rays(kit)
	return state
end

-- Her wings, each pair since its own moment.
local function wings(state: any, place: CFrame, t: number, late: { number }, size: number, flat: number)
	for pair, thing in state.wings do
		local s = t - late[pair]
		if s > -0.02 and size > 0.02 then
			local open = pop(s + 0.02, 0.62)
			local beat = 1 + 0.045 * sin(t * 3.4 + pair)
			-- They open like a fan: narrow first, then wide.
			thing:Put(
				place * CFrame.new(0, (pair - 2) * -0.35 * size, (pair - 2) * 0.35),
				V(size * math.max(open, 0.03) * beat, size * math.max(pop(s + 0.06, 0.8), 0.03) * flat, 0.3)
			)
		else
			thing:Hide()
		end
	end
end

-- The one: where it is, in which mood, with fluttering wings or without.
local function odd(state: any, place: CFrame, size: number, mood: number, flutter: boolean, t: number)
	state.odd:Show(mood, place, V(size, size, 0.4))
	for i, wing in state.flaps do
		local side = if i == 1 then 1 else -1
		if flutter then
			wing:Put(
				place
					* CFrame.new(-side * 0.8 * size, 0, 0.15)
					* CFrame.Angles(0, 0, side * 0.7 * sin(t * 32)),
				size * 1.35
			)
		else
			wing:Hide()
		end
	end
end

local function short(state: any, t: number)
	local kit = state.kit
	local hero = kit.hero
	local feet, middle, head = hero:Feet(), hero:Middle().Position, hero:Head().Position
	kit:Put(state.spot, CFrame.new(middle))
	if state.as == "flight" then
		local size = 0.62 * (1 - into(at(t, 1.25, 1.55)))
		wings(
			state,
			feet * CFrame.new(0, 0.5, -0.8) * CFrame.Angles(0, pi, 0),
			t,
			{ 0.62, 0.42, 0.22 },
			size,
			0.8 + 0.2 * cos(t * 9)
		)
	else
		local gone = 1 - into(at(t, 1.62, 1.85))
		wings(
			state,
			Toon.upright(kit, middle) * CFrame.new(0, 0.7, 1.3),
			t,
			{ 0.8, 0.55, 0.3 },
			0.95 * gone,
			1
		)
		-- And the small white one, who only wanted to help.
		local s = at(t, 0.55, 1.0)
		local place = Toon.upright(kit, head) * CFrame.new(-4.5 * (1 - out(s)), 3.2 + 1.6 * hop(s), -0.4)
		-- (over the halos of her aura he sits for herself only)
		if s > 0 and gone > 0.05 and (kit.own or not kit.stays) then
			odd(state, place, 0.72 * gone, if t > 1.12 then 2 else 1, t < 1.02, t)
		else
			state.odd:Hide()
			state.flaps[1]:Hide()
			state.flaps[2]:Hide()
		end
		local n = t - 1.12
		if n > 0 and gone > 0.05 then
			state.notes[1]:Put(
				place
					* CFrame.new(1.2 + 0.8 * n, 0.4 + 1.2 * n, -0.2)
					* CFrame.Angles(0, 0, 0.3 * sin(n * 20)),
				0.9 * pop(n) * gone
			)
		else
			state.notes[1]:Hide()
		end
	end
	if t > 0.62 and not state.done then
		state.done = true
		state.feathers:Burst(12)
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
	state.soft:Step(eye, t, { HALL, BORN, { SHUT, DAY } })
	local inside = t >= HALL and t < DAY
	local bright = t >= BORN
	local function spot(x: number, y: number, z: number): CFrame
		return CFrame.new(Away.spot(ground, x, y, z)) * ground.Rotation
	end
	local lens = if eye then math.tan(rad(eye.FieldOfView or 70) / 2) / 0.7 else 1

	-- Two halves of a cloud close before the picture and open again.
	for i, bank in state.banks do
		local side = if i == 1 then 1 else -1
		local shut = 0
		if t < HALL + 0.45 then
			shut = out(at(t, 0.08, HALL - 0.02)) - into(at(t, HALL + 0.03, HALL + 0.42))
		elseif t > SHUT - 0.3 then
			shut = out(at(t, SHUT - 0.3, SHUT + 0.02)) - into(at(t, DAY + 0.03, DAY + 0.42))
		end
		if eye and shut > 0.01 then
			-- The right one lies over the left, so nothing shows between them.
			bank:Put(
				eye.CFrame
					* CFrame.new(
						side * (2.75 * (1 - shut) - 0.32),
						0.02 * sin(t * 9 + i),
						(-1.75 + 0.05 * i) / lens
					)
					* CFrame.Angles(0, pi, 0),
				V(1, 1.1, 0.2)
			)
		else
			bank:Hide()
		end
	end
	state.skies:Show(if not inside then 0 elseif bright then 2 else 1, ground)
	if not inside then
		for _, list in
			{ state.birds, state.clouds, state.notes, state.flaps, state.wings, { state.sun, state.rays } }
		do
			for _, thing in list do
				thing:Hide()
			end
		end
		return
	end
	-- She has her back to us as long as she only listens.
	local turned = if t < HUSH then 180 else 180 * (1 - soft(at(t, HAND - 0.02, HAND + 0.22)))
	Away.walk(hero, 0, STAND + 0.3 * hop(at(t, HAND - 0.02, HAND + 0.2)), 0, turned)

	-- The choir.
	local beat = abs(sin(t * 7))
	local jokes = t > JOKE
	for i, bird in state.birds do
		local row = BIRDS[i]
		local mood, x, y, size = 1, row[1], row[2], FAT
		local lean = 0.07 * sin(t * 7 + i)
		local up = 0.16 * beat
		if i == ODD then
			mood = if t < WRONG
				then 1
				elseif t < HUSH - 0.1 then 2
				elseif t < HAND + 0.2 then 3
				elseif t < ONE then 4
				elseif t < SING then (if jokes then 1 else 5)
				else 2
			if t > WRONG and t < HUSH then
				size, lean = FAT * 1.12, 0.05 * sin(t * 47)
				up = 0
			elseif t >= HUSH and t < HAND + 0.2 then
				size, lean, up = FAT * 0.86, 0, 0
			end
		else
			local aside = if row[1] < BIRDS[ODD][1] then 3 else 2
			mood = if t < WRONG + 0.16
				then 1
				elseif t < HAND + 0.2 then aside
				elseif t < ONE then 4
				elseif t > SING + 0.12 and t < SING + 0.55 then (if row[1] < 0 then 3 else 2)
				else (if floor(t * 2.2 + i * 0.5) % 2 == 0 then 1 else 5)
			if mood == 2 or mood == 3 then
				lean, up = 0, 0
			end
		end
		if t >= HAND + 0.2 and t < ONE then
			size, lean, up = FAT * (1 + 0.16 * soft(at(t, HAND + 0.2, ONE))), 0, 0
		elseif t >= ONE and not (mood == 2 or mood == 3) then
			up = 0.45 * abs(sin(t * 8 + i * 0.7))
		end
		if i ~= ODD or not jokes then
			local place = spot(x, y + size + up, row[3]) * CFrame.Angles(0, 0, lean)
			if i == ODD then
				odd(state, place, size, mood, false, t)
			else
				bird:Show(mood, place, V(size, size * (1 - 0.05 * beat), 0.4))
			end
		else
			-- It flies to her and sits down on the highest thing there is.
			local s = soft(at(t, JOKE, JOKE + 0.4))
			local crown = V(0.05, STAND + 7.65, -0.1)
			local from = V(3.6, 9.4, -3)
			local p = from:Lerp(crown, s)
			local shake = if t > SING and t < SING + 0.5 then 0.06 * sin(t * 47) else 0
			odd(state, spot(p.X, p.Y + 0.9, p.Z) * CFrame.Angles(0, 0, shake), 0.92, mood, s < 1, t)
		end
	end
	for i = 1, 2 do
		local side = if i == 1 then -1 else 1
		state.clouds[i]:Put(
			spot(side * 9, 4.0 + 0.06 * sin(t * 1.5 + i), -7) * CFrame.Angles(0, 0, side * 0.24),
			V(6.6, 7, 0.4)
		)
	end
	state.clouds[5]:Put(spot(0, STAND + 0.12, 0.35), V(2.4, 1.7, 0.4))

	-- The sun: asleep, then gone under its blanket, then up.
	local high, face = 10.4 + 0.12 * sin(t * 1.8), 1
	high -= 9.5 * into(at(t, HUSH - 0.1, HUSH + 0.35))
	if t > TWO then
		high = 0.9 + 6.5 * soft(at(t, TWO, BORN))
		face = 2
	end
	local size = 5.6
	if bright then
		high = 7.4 + 15.4 * out(at(t, BORN, BORN + 0.75))
		face = if t > BORN + 0.12 then 3 else 2
		size = 5.6 + 1.9 * out(at(t, BORN, BORN + 0.75))
	end
	local aside = if jokes then -23 else 0
	if jokes then
		high = 16.5
	end
	local nod = 0.05 * sin(t * (if bright then 4 else 1.4))
	state.sun:Show(face, spot(aside, high, -25) * CFrame.Angles(0, 0, nod), V(size, size, 0.6))
	local grow = pop(t - BORN - 0.05, 0.6)
	if bright and grow > 0.03 then
		state.rays:Put(
			spot(aside, high, -25.6) * CFrame.Angles(0, 0, t * 0.35),
			V(size * 1.08 * grow, size * 1.08 * grow, 0.4)
		)
	else
		state.rays:Hide()
	end
	state.clouds[3]:Put(spot(-6.4, 1.6 + 0.1 * sin(t * 1.1), -21.5), V(11.5, 9, 0.5))
	state.clouds[4]:Put(spot(6.8, 0.9 + 0.1 * sin(t * 1.3), -20.5), V(12, 8.4, 0.5))

	-- The notes. While they practise, golden ones; then the one with a knot.
	for i = 2, #state.notes do
		local row = BIRDS[if i - 1 >= ODD then i - 1 else i - 1]
		local pace = 1.05
		local s = (t * pace + i * 0.37) % 1
		local born = t - s / pace
		local sings = (born > HALL - 0.6 and born < WRONG - 0.05) or (born > ONE - 0.02 and born < JOKE - 0.3)
		if sings and i - 1 ~= ODD and not jokes then
			state.notes[i]:Put(
				spot(row[1] + 0.9 * sin(s * 5 + i) + 1.0, row[2] + 3.6 + 4.2 * s, row[3] + 0.5)
					* CFrame.Angles(0, 0, 0.25 * sin(s * 8 + i)),
				1.0 * pop(s * 0.9) * (1 - into(at(s, 0.8, 1)))
			)
		else
			state.notes[i]:Hide()
		end
	end
	local when = if t < JOKE then WRONG + 0.05 else SING
	local n = t - when
	if n > 0 and n < 0.62 then
		local base = if jokes then V(1.5, STAND + 9.3, 0.2) else V(10.6, 7.9, -5.6)
		state.notes[1]:Put(
			spot(base.X + 0.9 * n, base.Y + 0.9 * n, base.Z) * CFrame.Angles(0, 0, 0.35 * sin(n * 21)),
			(if jokes then 0.95 else 1.25) * pop(n) * (1 - into(at(n, 0.5, 0.62)))
		)
	else
		state.notes[1]:Hide()
	end

	-- Six wings.
	wings(
		state,
		spot(0, STAND + 2.9, -1.5),
		t,
		LATE,
		if t >= ONE - 0.02 then (if bright then 1.22 else 1.05) else 0,
		1
	)
	kit:Put(state.spot, spot(0, STAND + 3.4, -0.6))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

local function chord(s: any) -- the choir itself is in rise.sixwings and awake.sixwings
	s:Sound("gust")
	s:Shake(0.3)
	s.state.feathers:Burst(9)
end

local rows: { any } = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s:Duck(0.1, 7)
			s:Sound("poof")
			s:Aura(0)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "choir.wide", wide)
			s.hero:Pose("stand")
			s.hero:Face("smile")
			s:Sound("duet")
		end,
	},
	{
		WRONG,
		function(s)
			Away.camera(s, "choir.wrong", wrong)
			s:Sound("miss")
			s:Sound("wobble")
		end,
	},
	{
		HUSH,
		function(s)
			Away.camera(s, "choir.hush", hush)
			s:Sound("rewind")
			s:Sound("slide")
		end,
	},
	{
		HAND,
		function(s)
			Away.camera(s, "choir.hand", hand)
			s.hero:Pose("wave")
			s.hero:Face("wink", 0.6)
			s:Sound("sniff")
			s:Sound("sweep")
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.sixwings")
		end,
	},
	{
		ONE,
		function(s)
			Away.camera(s, "choir.chords", chords)
			s.hero:Pose("gather")
			s.hero:Face("happy")
			s:Lift(0.35, 0.15)
			chord(s)
		end,
	},
	{
		TWO,
		function(s)
			s:Lift(0.7, 0.15)
			chord(s)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("star")
			s.hero:Face("joy")
			s:Flash(0xFFE9A0, 0.1, 0.45)
			s:Lift(1.1, 0.15)
			chord(s)
			s:Sound("awake.sixwings")
			s.state.feathers:Burst(13)
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, JOKE - NAME - 0.05, -0.4)
			s:Sound("cheer")
		end,
	},
	{
		JOKE,
		function(s)
			Away.camera(s, "choir.joke", joke)
			s.hero:Pose("stand")
			s.hero:Face("open")
			s:Lift(0, 0.2)
			s:Sound("flap")
		end,
	},
	{
		SING,
		function(s)
			s.hero:Face("surprised", 0.4)
			s:Sound("miss")
			s:Sound("wobble")
		end,
	},
	{
		SING + 0.42,
		function(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			s:Sound("giggle")
		end,
	},
	{
		SHUT - 0.25,
		function(s)
			s:Sound("poof")
		end,
	},
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("power")
			s.hero:Face("happy", 1)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
		end,
	},
}
piece.rows = rows

local function awake(first: number, when: number): { any }
	return {
		{
			0,
			function(s)
				s.hero:Face("smile")
				s:Aura(0)
			end,
		},
		{
			first,
			function(s)
				s:Sound("good")
			end,
		},
		{
			(first + when) / 2,
			function(s)
				s:Sound("great")
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("joy", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.sixwings")
				s:Shake(0.25)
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

piece.flight = { seconds = 1.6, rows = awake(0.22, 0.62), budget = { particles = 40, parts = 8, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.3, 0.8), budget = { particles = 24, parts = 16, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
