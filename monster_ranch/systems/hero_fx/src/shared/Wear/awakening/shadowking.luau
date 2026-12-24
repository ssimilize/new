--!native
--[[
	The King Wakes. She tiptoes past a cat as large as a house who sleeps in his hall of night; the bubble at his nose bursts;
	one eye opens, then both. He yawns, the yawn takes the whole picture with it, and when it is light again she stands on his
	paw, in his crown, which is so large that she stands in it like in a tower. The court bows. Then everybody falls asleep, the
	new bubble swallows the hall, and it bursts in the world.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
local Umbra = require(Build.Umbra)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, clamp = math.sin, math.cos, math.rad, math.clamp
local at, soft, out, pop, bump = Ease.at, Ease.soft, Ease.out, Ease.pop, Ease.bump

local HALL, POP, NEAR, PEEK, WIDE = 0.36, 1.75, 2.0, 2.3, 2.75
local YAWN, DARK, BORN, NAME = 3.05, 3.72, 3.98, 4.5
local DROOP, SLEEP, BIG, DAY = 5.95, 6.35, 6.6, 7.3

-- The court: x to the right of the picture, up, z nearer to us; how large, which coat.
local COURT = {
	{ 5.2, 0.4, 1.4, 1.0, 2 },
	{ 8.2, 1.7, -1.6, 1.2, 1 },
	{ -5.0, 0.2, 1.8, 0.95, 3 },
	{ 11.8, 3.6, -4.6, 1.4, 3 },
	{ -7.4, -0.9, 3.0, 0.9, 1 },
}

local function hall(kit: any): any
	return Toon.thing(kit, "shadowking.hall", function(w, c)
		local mix = w.Colour.mix
		local Brush = Toon.Brush
		local low, middle, high =
			mix(c.accent, 0xD9A0FF, 0.45), mix(c.second, 0x6A2BC0, 0.5), mix(c.main, 0x24105A, 0.6)
		local room = Room.new(w, { far = 40, sides = 40 })
		room:Wall({
			{ -30, low },
			{ 2, low },
			{ 13, mix(low, middle, 0.65) },
			{ 30, middle },
			{ 55, high },
			{ 90, mix(high, 0x0C0620, 0.4) },
		})
		-- Pillars that end in ears, one row behind the other.
		for row = 0, 1 do
			local colour = mix(middle, low, 0.55 - 0.4 * row)
			for i = 0, 11 do
				local turn = 15 + i * 30 + row * 15
				local tall, wide = 21 - row * 3, 2.1 + row * 0.5
				local path = {
					-wide,
					-14,
					wide,
					-14,
					wide * 0.86,
					tall - 3,
					wide * 1.35,
					tall - 1,
					wide * 1.3,
					tall + 2.4,
					wide * 0.5,
					tall + 0.7,
					-wide * 0.5,
					tall + 0.7,
					-wide * 1.3,
					tall + 2.4,
					-wide * 1.35,
					tall - 1,
					-wide * 0.86,
					tall - 3,
				}
				room:Draw(path, turn, 1, colour, 1.6 + row * 2)
			end
		end
		-- Stars that hang on threads.
		for i = 0, 25 do
			local turn, up = i * 27.7 % 360, 26 + i * 7.3 % 26
			local r = 0.8 + i * 0.37 % 0.9
			room:Draw({ -0.05, 0, 0.05, 0, 0.05, 30, -0.05, 30 }, turn, up, mix(middle, low, 0.5), 5)
			room:Draw(Brush.star(0, 0, r, 0.36, 4), turn, up, mix(c.accent, 0xFFFFFF, 0.72), 5.2)
		end
		-- A bright floor with a round carpet: the dark ones stand out on it.
		room:Floor({
			{ 0, mix(low, 0xFFFFFF, 0.2) },
			{ 9, low },
			{ 9, c.metal },
			{ 9.7, c.metal },
			{ 9.7, mix(low, middle, 0.5) },
			{ 22, mix(low, middle, 0.72) },
			{ 40, low },
		})
		return room.shape
	end, Room.PLAIN)
end

local function moon(kit: any): any
	return Toon.thing(kit, "shadowking.moon", function(w, c)
		local card = Toon.card(w)
		local mix = w.Colour.mix
		local pale = mix(c.accent, 0xFFFFFF, 0.82)
		card:Fill(Toon.Brush.oval(0, 0, 1.16, 1.16), mix(c.accent, pale, 0.25))
		card:Fill(Toon.Brush.oval(0, 0, 1.07, 1.07), mix(c.accent, pale, 0.55))
		card:Fill(Toon.Brush.oval(0, 0, 1, 1), pale)
		for _, r in { { 0.45, 0.4, 0.17 }, { -0.5, 0.1, 0.12 }, { 0.2, -0.55, 0.14 }, { -0.2, 0.62, 0.08 } } do
			card:Fill(Toon.Brush.oval(r[1], r[2], r[3], r[3]), mix(c.accent, pale, 0.76))
		end
		return card.shape
	end, { line = 0, tones = false })
end

-- What is left of a bubble: a ring of drops that fly apart.
local function burst(kit: any): any
	return Toon.thing(kit, "shadowking.burst", function(w, c)
		local card = Toon.card(w)
		local pale = w.Colour.mix(c.accent, 0xFFFFFF, 0.8)
		for i = 0, 11 do
			local a = i * 30 + i % 2 * 6
			local near, far = 0.6 + 0.1 * (i % 2), 1 - 0.14 * (i % 3)
			local x, y = cos(rad(a)), sin(rad(a))
			local points = {
				{ x * near, y * near },
				{ x * (near + far) / 2, y * (near + far) / 2 },
				{ x * far, y * far },
			}
			card:Line(points, { 0.05, 0.13, 0.16 }, c.second)
			card:Line(points, { 0.01, 0.07, 0.09 }, pale)
		end
		return card.shape
	end, { line = 0, tones = false })
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function first(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 0.4, 0, 1))
	return V(0.3, 4.1, 9.5 - 0.8 * s), V(0, 3.4, 0), 48
end
local function sneak(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.6, 0, 1))
	return V(4.0 - 2.4 * s, 6.4, 16.6 - 1.2 * s), V(0.9 - 0.9 * s, 7.6, -6), 58
end
local function near(t: number): (Vector3, Vector3, number)
	local s = out(clamp(t / 0.5, 0, 1))
	local pull = soft(clamp((t - 1.0) / 0.6, 0, 1))
	return V(-0.4 - 2.2 * s, 2.7, 10.4 - 1.5 * s + 1.6 * pull), V(0, 7.6, -5), 64
end
local function throne(t: number): (Vector3, Vector3, number)
	local s = 1 - math.exp(-t * 6)
	return V(2.6 - 0.35 * t, 2.6 + 0.2 * t, 7.6 + 5.0 * s), V(-1.3, 5.6 + 1.0 * s, -2), 58
end
local function doze(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.2, 0, 1))
	return V(1.4 - 0.5 * s, 4.4 + 0.4 * s, 12.4 - 0.8 * s), V(-1.7, 6.3, -2), 58
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "shadowking",
	slot = "awakening",
	name = "The King Wakes",
	line = "You tiptoe past a cat as big as a house. His bubble pops.",
	set = "shadowking",
	tier = 5,
	seconds = 7.8,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 90, parts = 60, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.tip, c.accent = mix(c.tip, 0xE07BFF, 0.6), mix(c.accent, 0xF0B8FF, 0.45)
	c.second, c.metal = mix(c.second, 0xA02CF0, 0.6), mix(c.metal, 0xFFFFFF, 0.4)
	c.glow, c.ink = mix(c.glow, 0xF0C8FF, 0.4), mix(c.main, 0x12082A, 0.6)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xF7DCFF
	new.face.glow = 0xE4A8FF
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, court = {}, t = 0 }
	state.spot = kit:Point()
	state.stars = kit:Spray(state.spot, {
		sprite = "star",
		n = if as == "film" then 34 else 14,
		life = { 0.6, 1.2 },
		speed = if as == "film" then { 5, 15 } else { 3, 7 },
		size = { { 0, 0.75 }, { 0.6, 0.5 }, { 1, 0 } },
		colour = { 0xFFFFFF, c.accent },
		from = "ball",
		drag = 2.6,
		turn = 90,
		glow = 0.7,
		behind = 1.8,
	})
	state.drops = kit:Spray(state.spot, {
		sprite = "drop",
		n = 16,
		life = { 0.35, 0.7 },
		speed = { 7, 15 },
		size = { { 0, 0.5 }, { 1, 0.05 } },
		colour = { 0xFFFFFF, c.accent },
		from = "ball",
		drag = 1.5,
		gravity = 22,
		glow = 0.5,
		behind = 1.8,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	if as ~= "film" then
		state.guard = Umbra.small(kit, 2)
		state.faces =
			Toon.flip(kit, { Umbra.face(kit, "nap"), Umbra.face(kit, "gulp"), Umbra.face(kit, "proud") })
		state.crown = Umbra.crown(kit)
		return state
	end
	state.hall = hall(kit)
	Toon.rest()
	state.moon, state.burst = moon(kit), burst(kit)
	state.back, state.head = Umbra.back(kit), Umbra.head(kit)
	Toon.rest()
	state.faces = Toon.flip(kit, {
		Umbra.face(kit, "nap"),
		Umbra.face(kit, "peek"),
		Umbra.face(kit, "wide"),
		Umbra.face(kit, "yawn"),
		Umbra.face(kit, "content"),
		Umbra.face(kit, "droop"),
	})
	Toon.rest()
	state.crown, state.bubble, state.maw = Umbra.crown(kit), Umbra.bubble(kit), Umbra.maw(kit)
	state.hand, state.ring = Umbra.hand(kit), Umbra.ring(kit)
	Toon.rest()
	state.cover, state.coverEyes = Umbra.small(kit, 1), Umbra.face(kit, "wide")
	for i, row in COURT do
		state.court[i] = {
			row = row,
			body = Umbra.small(kit, row[5]),
			face = Toon.flip(
				kit,
				{ Umbra.face(kit, "nap"), Umbra.face(kit, "gulp"), Umbra.face(kit, "proud") }
			),
		}
		Toon.rest()
	end
	return state
end

local function short(state: any, t: number)
	-- Her shadow stands up behind her: a cat, he looks who it is, is proud, puts his crown on her, sinks back.
	local kit = state.kit
	local hero = kit.hero
	local flight = state.as == "flight"
	local open = if flight then 0.55 else 0.8
	local middle = hero:Middle().Position
	local away = -kit:Facing(middle).LookVector
	local up = soft(at(t, 0.04, open)) * (1 - soft(at(t, open + 0.6, open + 1.02)))
	local wide, tall = Ease.squash(t - open, 0.4)
	local place, size
	if flight then
		-- Below her and ahead: she rides on his head, and he never stands in her way.
		size = 2.9 * (0.3 + 0.7 * up)
		place = middle + away * 1.2 + V(0, -3.3 - 6 * (1 - up), 0)
	else
		size = 2.1 * (0.35 + 0.65 * up)
		place = middle + away * 1.5 + V(0, -5 + 10.4 * up, 0)
	end
	if up > 0.02 then
		local own = Toon.upright(kit, place, V(0.05 * sin(t * 9), 1, 0))
		local scale = V(size * wide, size * tall, size * 0.3)
		state.guard:Put(own, scale)
		local mood = if t < open * 0.55 then 1 elseif t < open then 2 else 3
		state.faces:Show(mood, state.guard:On(own, scale), scale)
	else
		state.guard:Hide()
		state.faces:Hide()
	end
	-- The crown: from him to her.
	local fall = at(t, open, open + 0.2)
	if t > open * 0.4 and up > 0.02 then
		local his = place + V(-0.45 * size, 0.78 * size * tall, 0) - away * 0.4
		local hers = (hero:Head() * CFrame.new(0, 1.55, 0)).Position
		local spot = if flight then his else his:Lerp(hers, soft(fall)) + V(0, 1.6 * Ease.hop(fall), 0)
		local k = (if flight then 1.5 else 1.7) * math.min(1, up * 1.4)
		state.crown:Put(Toon.upright(kit, spot, V(-0.25 + 0.2 * fall, 1, 0)), V(k, k, 0.5))
	else
		state.crown:Hide()
	end
	kit:Put(state.spot, CFrame.new(middle))
	if t > open and not state.done then
		state.done = true
		state.stars:Burst(if flight then 14 else 10)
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
	state.soft:Step(eye, t, { HALL, BORN, DAY })
	local function spot(x: number, y: number, z: number): Vector3
		return Away.spot(ground, x, y, z)
	end
	local inside = t >= HALL and t < DAY
	local crowned = t >= BORN and inside

	-- Her shadow gets up, takes the picture with it, and goes on upwards: behind it lies his hall.
	if t < HALL + 0.4 and eye then
		-- For a moment there is nothing but his eyes.
		local rise = -3.1 + 3.15 * out(at(t, 0.04, 0.24)) + 4.6 * Ease.into(at(t, HALL + 0.02, HALL + 0.36))
		local own = eye.CFrame * CFrame.new(0, rise, -1.7) * CFrame.Angles(0, math.pi, 0)
		local scale = V(2.15, 2.15, 0.4)
		state.cover:Put(own, scale)
		state.coverEyes:Put(state.cover:On(own, scale), scale)
	else
		state.cover:Hide()
		state.coverEyes:Hide()
	end

	-- She creeps through the picture, and stands still when she hears it.
	if inside and t < DARK then
		local s = at(t, HALL, POP)
		local turned = 1 - out(at(t, NEAR, NEAR + 0.12))
		local x = 5.2 * (1 - s)
		local hop = 0.5 * Ease.hop(at(t, POP, POP + 0.16)) + 0.4 * Ease.hop(at(t, NEAR, NEAR + 0.14))
		Away.walk(hero, x, hop, 0, -68 * turned)
	elseif inside then
		-- On his paw, and the paw comes up.
		local lift = 3.2 * out(at(t, BORN, BORN + 0.4)) - 0.35 * soft(at(t, DROOP, DAY))
		Away.walk(hero, 0, lift + 0.07 * sin(t * 2.6), 0, 0)
		state.lift = lift + 0.07 * sin(t * 2.6)
	end

	if inside then
		state.hall:Put(ground)
	else
		state.hall:Hide()
	end

	-- The king.
	if inside then
		local breath = sin(t * 2.9)
		local size, place, lean = 7.4, V(0, 10.75, -9), 0.03
		local mood, scale = 1, V(1, 1, 1)
		if t < POP then
			scale = V(1 + 0.012 * breath, 1 + 0.028 * breath, 1)
		elseif t < PEEK then
			scale = V(1, 1 + 0.05 * Ease.wave(t - POP, 9) * math.exp(-(t - POP) * 9), 1)
		elseif t < WIDE then
			mood = 2
			place += V(0, 0.4 * soft(at(t, PEEK, WIDE)), 0)
		elseif t < YAWN then
			mood = 3
			local k = pop(t - WIDE, 1.1)
			place += V(0, 0.4 + 3.6 * k, 0.9 * k)
		elseif t < BORN then
			-- First he breathes in, then everything comes nearer.
			local s = soft(at(t, YAWN + 0.12, DARK))
			local back = bump(t, YAWN, YAWN + 0.24, 0.1)
			mood = 4
			place += V(0, 4.0 + 0.9 * back - 0.6 * s, 0.9 - 1.2 * back + 4.6 * s)
			size *= 1 + 0.28 * s
			scale = V(1 - 0.05 * back, 1 + 0.07 * back + 0.1 * s, 1)
		else
			local tired = soft(at(t, DROOP, SLEEP + 0.15))
			size = 6.6
			place = V(-13.2, 9.6 - 1.6 * tired, -8.5)
			lean = -0.1 - 0.12 * tired
			mood = if t < DROOP then 5 elseif t < SLEEP then 6 else 1
			local wide, tall = Ease.squash(t - BORN, 0.3)
			scale = V(wide * (1 + 0.01 * breath), tall * (1 + 0.022 * breath), 1)
		end
		local deep = 0.35
		local where = spot(place.X, place.Y, place.Z)
		local own = kit:Facing(where) * CFrame.Angles(0, 0, lean)
		local full = V(size * scale.X, size * scale.Y, size * deep)
		state.head:Put(own, full)
		local face = state.head:On(own, full)
		state.faces:Show(mood, face, full)
		-- The crown sits crooked and slides when he starts.
		if not crowned then
			local slip = if t > POP then 0.1 * Ease.wave(t - POP, 6) * math.exp(-(t - POP) * 5) else 0
			local k = size * 0.86
			state.crown:Put(
				own * CFrame.new(0.47 * full.X, 0.66 * full.Y, -1.3) * CFrame.Angles(0, 0, 0.3 + slip),
				V(k, k, 1)
			)
		else
			state.crown:Hide()
		end
		-- His back lies where it lies; only the head moves.
		local rest = if crowned then V(-14.4, 8.8, -10.5) else V(0, 10.75, -10.5)
		local bed = if crowned then 6.8 else 7.4
		-- He sits up when he sees her.
		local sat = if crowned then 0 else pop(t - WIDE, 1.1)
		rest += V(0, 2.4 * sat, 0)
		state.back:Put(
			kit:Facing(spot(rest.X, rest.Y, rest.Z)),
			V(bed * (1 + 0.01 * breath - 0.06 * sat), bed * (1 + 0.02 * breath + 0.23 * sat), bed * 0.2)
		)

		-- The bubble at his nose: it grows and shrinks with his breath. The last one does not stop.
		local nose = own * CFrame.new(-0.1 * full.X, -0.3 * full.Y, -1.9)
		if t < POP then
			local k = 2.9 + 1.5 * breath + 1.9 * soft(at(t, POP - 0.4, POP))
			state.bubble:Put(nose * CFrame.Angles(0, 0, 0.1 * sin(t * 2)), V(k, k, 0.6))
			state.nose = (nose * CFrame.new(-0.45 * k, 0.45 * k, 0)).Position
		elseif t > SLEEP and eye then
			local s = Ease.into(at(t, BIG, DAY - 0.08))
			local k = 2.6 * pop(t - SLEEP, 0.7)
			local place2 = (nose * CFrame.new(-0.45 * k, 0.45 * k, 0)).Position
			local there = eye.CFrame:PointToObjectSpace(place2)
			-- From his nose to the camera: the same size on the screen first, then larger than it.
			local flat = 1.6 / math.max(1.6, -there.Z)
			local small = there * flat
			local path = V(small.X * (1 - s), small.Y * (1 - s), -1.6)
			local wide = k * flat * (1 - s) + 6.2 * s
			state.bubble:Put(
				eye.CFrame
					* CFrame.new(path)
					* CFrame.Angles(0, math.pi, 0)
					* CFrame.new(0.46 * wide, -0.46 * wide, 0),
				V(wide, wide, 0.1)
			)
		else
			state.bubble:Hide()
		end

		-- The yawn: his mouth comes until there is nothing else.
		if t > YAWN + 0.2 and t < BORN and eye then
			local s = Ease.into(at(t, YAWN + 0.22, DARK))
			local mouth = (face * CFrame.new(0, -0.54 * full.Y, -0.1)).Position
			local there = eye.CFrame:PointToObjectSpace(mouth)
			local flat = 1.5 / math.max(1.5, -there.Z)
			local first2 = 0.33 * full.X * flat
			local wide = first2 * (1 - s) + 5.6 * s
			state.maw:Put(
				eye.CFrame
					* CFrame.new(there.X * flat * (1 - s), there.Y * flat * (1 - s) - 0.5 * s, -1.5)
					* CFrame.Angles(0, math.pi, 0),
				V(wide, wide * (0.72 + 0.28 * s), 0.2)
			)
		else
			state.maw:Hide()
		end
	else
		for _, one in { state.head, state.back, state.crown, state.maw, state.bubble } do
			one:Hide()
		end
		state.faces:Hide()
	end

	-- What is left of a bubble, small at his nose, large in the world.
	local popped = t - POP
	if popped > 0 and popped < 0.3 and state.nose then
		local s = popped / 0.3
		local k = 3.6 + 4.4 * out(s)
		state.burst:Put(
			kit:Facing(state.nose),
			V(k * (1 - 0.5 * Ease.into(s)), k * (1 - 0.5 * Ease.into(s)), 1)
		)
	elseif t >= DAY and t < DAY + 0.28 and eye then
		local s = (t - DAY) / 0.28
		local k = 1.1 + 2.6 * out(s)
		state.burst:Put(eye.CFrame * CFrame.new(0, 0, -1.5) * CFrame.Angles(0, math.pi, 0), V(k, k, 0.1))
	else
		state.burst:Hide()
	end

	-- She on his paw in his crown, before the moon.
	if crowned then
		local lift = state.lift or 0
		local size = 4.6
		local wide, tall = Ease.squash(t - BORN - 0.42, 0.16)
		state.hand:Put(
			kit:Facing(spot(0, lift + 0.1, 0.9)) * CFrame.new(0, 0.25, 0),
			V(size * wide, size * tall, 1)
		)
		-- It falls over her like a hoop, and dances until it lies.
		local s = at(t, BORN + 0.1, BORN + 0.42)
		local fall = 9 * (1 - s * s)
		local ring = t - BORN - 0.42
		local dance = if ring > 0 then math.exp(-ring * 5) else 0.6
		state.ring:Put(
			ground
				* CFrame.new(
					0,
					lift - 0.28 + fall + 0.35 * math.abs(sin(ring * 13)) * dance * (if ring > 0 then 1 else 0),
					0
				)
				* CFrame.Angles(
					rad(-7) + 0.2 * dance * sin(ring * 13),
					rad(11),
					rad(5) + 0.16 * dance * cos(ring * 13)
				)
		)
	else
		state.hand:Hide()
		state.ring:Hide()
	end
	-- Behind him while he sleeps, behind her when she wears his crown.
	if inside then
		local place = if crowned then spot(-3.4, 12, -26) else spot(0, 13.5, -21)
		local wide = if crowned then 11 * (0.8 + 0.2 * out(at(t, BORN, BORN + 0.5))) else 13.5
		state.moon:Put(kit:Facing(place), V(wide, wide, 1))
	else
		state.moon:Hide()
	end

	-- The court sleeps too, wakes at the sound, bows one after the other, and falls asleep again.
	for i, one in state.court do
		local row = one.row
		if not inside or (t > DARK and t < BORN) then
			one.body:Hide()
			one.face:Hide()
			continue
		end
		local x, y, z, size = row[1], row[2], row[3], row[4]
		local mood, turn, hop = 1, 0.08 * sin(t * 1.6 + i), 0
		if not crowned then
			-- They sleep in a row along his paws.
			x, y, z = ({ -7.4, 7.6, -11.2, 11.4, 15 })[i], 2.0, -4.2 - i % 2
			size = 1.35
			if t > POP then
				mood = 2
				hop = 1.1 * Ease.hop(at(t, POP + 0.02 * i, POP + 0.24 + 0.02 * i))
				-- And away, before he sees them.
				hop -= 6 * Ease.into(at(t, PEEK - 0.05 + 0.04 * i, PEEK + 0.35 + 0.04 * i))
				size *= 1
			end
		else
			y += state.lift or 0
			mood = 3
			local s = t - BORN - 0.7 - i * 0.12
			local bow = bump(s % 1.15, 0, 0.6, 0.2)
			if s > 0 and t < DROOP then
				turn += -0.34 * bow * (if x > 0 then -1 else 1)
				hop = -0.35 * bow
			end
			hop += 0.7 * Ease.hop(at(t, BORN + 0.1 + 0.05 * i, BORN + 0.45 + 0.05 * i))
			if t > DROOP + 0.12 * i then
				mood = 1
				hop, turn = -0.25, 0.22 * (if i % 2 == 0 then 1 else -1)
			end
		end
		local own = kit:Facing(spot(x, y + hop + 0.12 * sin(t * 2 + i * 1.7), z)) * CFrame.Angles(0, 0, turn)
		local breathe = 1 + 0.03 * sin(t * 3 + i)
		local scale = V(size, size * breathe, 0.5)
		if y + hop < -3 then
			one.body:Hide()
			one.face:Hide()
		else
			one.body:Put(own, scale)
			one.face:Show(mood, one.body:On(own, scale), scale)
		end
	end
	kit:Put(state.spot, CFrame.new(if t < NEAR and state.nose then state.nose else spot(0, 4.6, 0)))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

piece.rows = {
	{
		0,
		function(s)
			s.hero:Pose("stand")
			s.hero:Face("surprised")
			Away.camera(s, "shadowking.first", first)
			s:Duck(0.1, 7)
			s:Sound("whoosh")
			s:Aura(0)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			s.hero:Pose("tiptoe")
			s.hero:Face("sad")
			Away.camera(s, "shadowking.sneak", sneak)
			s:Sound("snore")
		end,
	},
	{
		POP,
		function(s)
			s.hero:Pose("caught")
			s.hero:Face("surprised")
			s:Sound("bubble")
			s:Sound("pop")
			s.state.drops:Burst(16)
		end,
	},
	{
		NEAR,
		function(s)
			Away.camera(s, "shadowking.near", near)
			s:Sound("squeak")
		end,
	},
	{
		PEEK,
		function(s)
			s:Sound("creak")
			s:Shake(0.15)
		end,
	},
	{
		WIDE,
		function(s)
			s.hero:Pose("hide")
			s:Sound("thunder")
			s:Shake(0.3)
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.shadowking")
		end,
	},
	{
		YAWN,
		function(s)
			s.hero:Pose("brace")
			s.hero:Face("surprised")
			s:Lift(0.9, 0.4)
			s:Sound("yawn")
		end,
	},
	{
		DARK,
		function(s)
			s:Sound("gulp")
			s:Lift(0, 0.1)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s:Rim(0.8, 0.1)
			s.hero:Pose("royal")
			s.hero:Face("surprised", 0.5)
			Away.camera(s, "shadowking.throne", throne)
			s:Flash(0xE9C8FF, 0.1, 0.35)
			s:Shake(0.5)
			s:Lift(0.7, 0.2)
			s:Sound("awake.shadowking")
			s.state.stars:Burst(34)
		end,
	},
	{
		BORN + 0.42,
		function(s)
			s.hero:Face("smirk")
			s:Sound("clunk")
			s:Shake(0.3)
			s:Lift(0.25, 0.4)
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, DROOP - NAME, 1.7)
			s:Sound("purr")
		end,
	},
	{
		DROOP,
		function(s)
			Away.camera(s, "shadowking.doze", doze)
			s.hero:Face("yawn", 0.5)
			s:Lift(0, 0.4)
			s:Sound("yawn")
		end,
	},
	{
		SLEEP,
		function(s)
			s.hero:Pose("nod")
			s.hero:Face("sleepy")
			s:Sound("snore")
		end,
	},
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("surprised", 0.35)
			s:Sound("bubble")
			s:Sound("pop")
			s.state.drops:Burst(16)
			s:Aura(0.8)
			s:Lift(0.25, 0.3)
		end,
	},
}

local function awake(when: number): { any }
	return {
		{
			0,
			function(s)
				s.hero:Face("determined")
				s:Sound("whoosh")
				s:Aura(0)
			end,
		},
		{
			when * 0.55,
			function(s)
				s:Sound("thunder")
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("joy", 1.2)
				s:Lift(0.7, 0.15)
				s:Sound("awake.shadowking")
				s:Shake(0.2)
			end,
		},
		{
			when + 0.7,
			function(s)
				s:Lift(0.25, 0.4)
				s:Aura(0.8)
			end,
		},
	}
end

piece.flight = { seconds = 1.6, rows = awake(0.55), budget = { particles = 40, parts = 12, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.8), budget = { particles = 24, parts = 10, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
