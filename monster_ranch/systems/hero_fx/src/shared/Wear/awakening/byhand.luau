--!native
--[[
	Mended with Gold. Somebody shuts the door of an oven. She stands on a potter's wheel, it begins to turn, and the heat is too
	much: cracks run over the wheel, up to her feet, and over her armour. They stop. It is quiet; she looks down at herself. Then
	light comes out of every crack. The wheel spins, out of the ground the Big Hands rise, larger than houses, and lift her like an
	egg. Where the cracks were runs gold. They put her down, clap the dust off, and small animals fall out of it and land on their
	feet; and they hold up behind her what they have mended. A rolling pin rolls out a slab: her name. The door again; she is done.
	Page: design/hero/lands/clay.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
require(Build.Moves)
local Reel = require(Build.Reel)
local Thumb = require(Build.Thumb)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, abs, min, max, pi, floor =
	math.sin, math.exp, math.abs, math.min, math.max, math.pi, math.floor
local at, soft, into, out3, hop, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.hop, Ease.pop

local HALL, WHEEL, CRACK, HUSH, GOLD, SPIN = 0.46, 1.0, 1.72, 2.32, 2.9, 3.6
local BORN, DOWN, CLAP, NAME = 4.6, 5.02, 5.4, 6.2
local AGAIN, SHUT, DAY = 6.94, 7.2, 7.36
local HIGH = Thumb.HIGH -- the wheel, and so her feet

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function wheel(t: number): (Vector3, Vector3, number)
	return V(1.2 - 0.5 * t, 4.4, 15 - 0.8 * t), V(0, 3.6, 0), 48
end
local function close(t: number): (Vector3, Vector3, number)
	return V(1.0 - 0.2 * t, 4.9, 10.6 - 0.7 * t), V(0, 2.7, 0), 47
end
local function gold(t: number): (Vector3, Vector3, number)
	return V(-0.4 + 0.4 * t, 3.4, 9.2 - 0.6 * t), V(0, 3.0, 0), 47
end
local function rise(t: number): (Vector3, Vector3, number)
	return V(-1 + 0.6 * t, 2.6, 15 + 3 * t), V(0, 5.2 + 0.8 * t, 0), 58
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.4)
	return V(-1.0 + s, 3.0 + 1.0 * s, 9.6 + 6.0 * s - 0.25 * t), V(0, 5.4 - 1.2 * s, 0), 58
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "byhand",
	slot = "awakening",
	name = "Mended with Gold",
	line = "You crack a little in the oven. The Big Hands mend you, and they do not use glue.",
	set = "byhand",
	tier = 5,
	seconds = 8.0,
	channels = { "main", "second", "accent", "metal", "hair", "tip", "glow" },
	budget = { particles = 90, parts = 56, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	-- Fired and glazed: deeper, and every edge is gold.
	c.main, c.second = mix(c.main, 0xC2401E, 0.55), mix(c.second, 0x2456C8, 0.5)
	c.accent, c.metal = mix(c.accent, 0xFFD84A, 0.8), mix(c.metal, 0xFFE08A, 0.7)
	c.hair, c.tip = mix(c.hair, 0xFFD24A, 0.75), mix(c.tip, 0xFFF6C0, 0.8)
	c.glow = mix(c.glow, 0xFFF3B0, 0.5)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0xE08A1C, 0xFFF0A0
	return new
end

-- Where the animals land: right, near, which, size, seconds after the clap.
local FALL = {
	{ -5.0, -1.4, 2, 1.7, 0.02 },
	{ 5.1, -1.6, 1, 1.75, 0.08 },
	{ -8.2, -0.8, 3, 1.75, 0.14 },
	{ 8.4, -1.0, 2, 1.7, 0.2 },
	{ -11.4, -1.6, 1, 1.7, 0.27 },
	{ 11.6, -1.4, 3, 1.75, 0.32 },
	{ -3.4, -5.0, 3, 1.5, 0.36 },
	{ 3.6, -5.2, 1, 1.5, 0.4 },
}

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.dust = kit:Spray(state.spot, {
		sprite = "puff",
		n = if film then 46 else 12,
		life = if film then { 0.5, 1.3 } else { 0.4, 0.8 },
		speed = if film then { 9, 22 } else { 3, 7 },
		size = {
			{ 0, if film then 0.6 else 0.2 },
			{ 0.3, if film then 1.4 else 0.5 },
			{ 1, 0 },
		},
		colour = { kit.colours.metal, 0xFFFFFF, kit.colours.main },
		drag = 2.2,
	})
	state.palms = { Thumb.palm(kit), Thumb.palm(kit, true) }
	Toon.rest()
	state.plate = Thumb.plate(kit)
	if not film then
		return state
	end
	state.reel = Reel.new(kit, { HALL, BORN, { SHUT, DAY } })
	state.door = Thumb.door(kit)
	state.rooms = Toon.flip(kit, { Thumb.room(kit, 1), Thumb.room(kit, 2) })
	Toon.rest()
	state.wheel = {}
	for i, how in { "new", "half", "all", "gold" } do
		state.wheel[i] = Thumb.wheel(kit, how)
		Toon.rest()
	end
	state.wheel = Toon.flip(kit, state.wheel)
	Toon.rest()
	state.cracks = Toon.flip(
		kit,
		{ Thumb.crack(kit, 1), Thumb.crack(kit, 2), Thumb.crack(kit, 3), Thumb.crack(kit, "gold") }
	)
	state.cups = { Thumb.cup(kit), Thumb.cup(kit, true) }
	state.claps = { Thumb.clap(kit), Thumb.clap(kit, true) }
	Toon.rest()
	state.ring, state.slab, state.pin = Thumb.ring(kit), Thumb.slab(kit), Thumb.pin(kit)
	Toon.rest()
	state.sit = {}
	for i, row in FALL do
		local left = row[1] > 0
		state.sit[i] = Toon.flip(kit, {
			Thumb.animal(kit, row[3], "stand", nil, left),
			Thumb.animal(kit, row[3], "bow", nil, left),
		})
	end
	state.all = {
		state.wheel,
		state.cracks,
		state.palms,
		state.plate,
		state.cups,
		state.claps,
		state.ring,
		state.slab,
		state.pin,
		state.sit,
	}
	return state
end

local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local from, last = if flight then 0.2 else 0.42, if flight then 1.22 else 1.5
	local s, gone = t - from, 1 - into(at(t, last, last + 0.3))
	local twos = Thumb.twos(s)
	local own = Toon.upright(kit, kit.hero:Feet().Position) * CFrame.new(0, 0, 2.0)
	local size = if flight then 0.46 else 0.86
	-- The hands come first and hold up what they have mended.
	local high = min(pop(twos - 0.14, 0.7), 1.12) * gone
	if high > 0.04 then
		state.plate:Put(
			own
				* CFrame.new(0, 4.9 * size * min(high, 1), 0.4)
				* CFrame.Angles(0, 0, 0.35 * Thumb.twos(kit.time)),
			V(size, size, 0.3) * high
		)
	else
		state.plate:Hide()
	end
	for i, palm in state.palms do
		local side = if i == 1 then 1 else -1
		local up = min(pop(twos - 0.04 * i, 0.7), 1.12) * gone
		if up > 0.04 then
			palm:Put(
				own
					* CFrame.new(-side * 5.4 * size, 0, 0)
					* CFrame.Angles(0, 0, side * (0.1 + 0.05 * sin(Thumb.twos(kit.time) * 4)))
					* Thumb.nudge(kit.time, i, 0.5),
				V(size, size * up, 0.3) * 0.9
			)
		else
			palm:Hide()
		end
	end
	kit:Put(state.spot, own * CFrame.new(0, 0.4, 0))
	if s > 0.1 and not state.done then
		state.done = true
		state.dust:Burst(12)
	end
end

function piece.step(state: any, dt: number)
	local kit = state.kit
	local hero, t = kit.hero, state.t
	state.t = t + dt
	if state.as ~= "film" then
		return short(state, t)
	end
	local reel = state.reel
	reel:Step(t)
	local p = Thumb.twos(t) -- everything of clay lives in eight pictures a second
	local function spot(x: number, y: number, z: number): CFrame
		return reel:Spot(x, y, z)
	end

	-- The door of the oven: in from the right, with a bang; out to the left.
	local way = if t < 2
		then 1 - into(at(t, 0.04, 0.27)) - into(at(t, HALL + 0.02, HALL + 0.32))
		else 1 - into(at(t, SHUT - 0.24, SHUT)) - into(at(t, DAY + 0.02, DAY + 0.32))
	if abs(way) < 1 then
		local bang = if t < 2 then t - 0.27 else t - SHUT
		local shake = if bang > 0 then 0.05 * exp(-bang * 14) * sin(bang * 60) else 0
		reel:Over(state.door, 4.4 * way + shake, shake, 1, 0.12 * way, 4)
	else
		state.door:Hide()
	end
	local inside = t >= HALL and t < DAY
	state.rooms:Show(if not inside then 0 elseif t < BORN then 1 else 2, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	local c = t - CLAP

	-- ─── The wheel, and she on it ───
	local spin = 0
	if p > WHEEL then
		-- Once round until the cracks come, then it stands; at the end as fast as it can.
		spin = 2 * pi * soft(at(p, WHEEL, CRACK))
		if p > SPIN then
			spin += (p - SPIN) ^ 2 * 9
		end
	end
	local golden = t >= GOLD
	state.wheel:Show(
		if golden then 4 elseif p < CRACK then 1 elseif p < CRACK + 0.24 then 2 else 3,
		reel.ground * CFrame.Angles(0, -spin, 0)
	)
	local up, turn = HIGH, 0
	if p < GOLD then
		turn = 360 * soft(at(p, WHEEL, CRACK))
	end
	if p > CRACK and p < HUSH then
		turn += 5 * (if floor(p * 8) % 2 == 0 then 1 else -1)
	end
	local lifted = 0
	if t >= SPIN then
		lifted = 4.0 * soft(at(t, SPIN + 0.5, BORN + 0.1)) * (1 - into(at(t, DOWN - 0.16, DOWN + 0.16)))
		up += lifted
	end
	if t > DOWN + 0.16 then
		up += 0.9 * hop(at(t, CLAP, CLAP + 0.4))
	end
	Away.walk(hero, 0, up, 0, turn)
	Away.gaze(hero, if t >= GOLD + 0.35 then reel.eye else nil, 0.6, 3)

	-- ─── The cracks on her ───
	if p >= CRACK and t < BORN - 0.35 then
		local which = if t >= GOLD then 4 else min(1 + floor((p - CRACK) / 0.2), 3)
		local glow = if t >= GOLD then 1 + 0.04 * sin(t * 30) else 1
		-- (before her body, on the side of the camera)
		state.cracks:Show(which, spot(0, up + 0.52, 0.8), V(glow, 1, 0.1))
	else
		state.cracks:Hide()
	end

	-- ─── The Big Hands ───
	for i = 1, 2 do
		local side = if i == 1 then 1 else -1
		local nudge = Thumb.nudge(t, i + 2, 0.4)
		-- Out of the ground, left and right.
		if t >= SPIN and t < BORN - 0.42 then
			local e = out3(at(p, SPIN, SPIN + 0.5))
			state.palms[i]:Put(
				spot(side * (8.4 - 1.2 * e), -11 + 11.4 * e, -3.4) * CFrame.Angles(0, 0, -side * 0.2) * nudge,
				V(1.25, 1.25, 0.3)
			)
		elseif c > 0.42 then
			-- At the end they stand behind her, as if nothing had happened.
			local e = out3(at(p, CLAP + 0.42, CLAP + 0.8))
			state.palms[i]:Put(
				spot(side * 7.6, -9 + 9.4 * e, -5.4)
					* CFrame.Angles(0, 0, -side * (0.2 + 0.08 * sin(p * 9)))
					* nudge,
				V(1.2, 1.2, 0.3)
			)
		else
			state.palms[i]:Hide()
		end
		-- Like an egg.
		if t >= BORN - 0.42 and t < DOWN + 0.34 then
			local e = out3(at(p, BORN - 0.42, BORN - 0.14))
			local off = into(at(t, DOWN + 0.1, DOWN + 0.34))
			state.cups[i]:Put(
				spot(side * (6 * (1 - e) + 10 * off), HIGH + lifted - 0.25 - 3 * (1 - e), 0.9) * nudge,
				V(1, 1, 0.3)
			)
		else
			state.cups[i]:Hide()
		end
		-- And that is that: the dust off the hands.
		if c > -0.34 and c < 0.5 then
			local e = into(at(t, CLAP - 0.3, CLAP))
			local off = soft(at(c, 0.14, 0.46))
			local x = 9 * (1 - e) + 0.06 + 11 * off
			state.claps[i]:Put(
				spot(side * x, 9.0 + 1.5 * off, -2.6) * CFrame.Angles(0, 0, side * 0.5 * (1 - e)) * nudge,
				V(if c > 0 and c < 0.1 then 0.88 else 1, 1.05, 0.3) * 1.35
			)
		else
			state.claps[i]:Hide()
		end
	end

	if c > 0.42 then
		-- And between them what they have mended.
		local e = min(pop(p - CLAP - 0.5, 0.7), 1.12)
		state.plate:Put(
			spot(0, 0.6 + 5.2 * min(e, 1), -5.8) * CFrame.Angles(0, 0, 0.35 * p),
			V(1.1, 1.1, 0.3) * max(e, 0.01)
		)
	else
		state.plate:Hide()
	end

	-- ─── Dust, and who falls out of it ───
	if c > 0 and c < 0.7 then
		local e = Thumb.twos(c) / 0.7
		local r = 4 + 18 * out3(e)
		state.ring:Put(reel.ground * CFrame.new(0, 0.1, 0), V(r, 1, r))
		state.ring.part.Transparency = 0.15 + 0.85 * e * e
	else
		state.ring:Hide()
	end
	for i, one in state.sit do
		local row = FALL[i]
		local e = at(c, row[5], row[5] + 0.42)
		if e > 0 then
			local r = c - row[5] - 0.42
			local w, h = 1, 1
			if r > 0 then
				w, h = Ease.squash(Thumb.twos(r), 0.5)
			end
			-- All of them bow when her name is there.
			local bows = p > NAME + 0.12 + 0.03 * i and p < AGAIN - 0.1
			local size = row[4] * min(e * 4, 1)
			local jump = if r > 0.3 and not bows then 0.4 * abs(sin((p + i * 0.3) * 6.6)) else 0
			local x = row[1] * (0.3 + 0.7 * e)
			one:Show(
				if bows then 2 else 1,
				spot(x, 0.05 + 9.4 * (1 - e * e) + jump, -2 + (row[2] + 2) * e)
					* CFrame.new(0, 0.8 * size, 0)
					* CFrame.Angles(0, 0, (if row[1] > 0 then 1 else -1) * 2 * pi * (1 - e))
					* CFrame.new(0, -0.8 * size, 0)
					* Thumb.nudge(t, i + 5),
				V(size * w, size * h, 0.3)
			)
		else
			one:Hide()
		end
	end

	-- ─── What her name is pressed into ───
	if t > NAME - 0.3 and t < SHUT then
		local e = soft(at(p, NAME - 0.3, NAME + 0.12))
		local wide = e * 1.0
		local from = -Thumb.SLAB / 2
		if wide > 0.03 then
			reel:Over(state.slab, from, -0.735, V(wide, 1, 0.05), 0, 1)
		else
			state.slab:Hide()
		end
		local x = from + Thumb.SLAB * wide + 1.6 * into(at(t, NAME + 0.16, NAME + 0.5))
		reel:Over(state.pin, x, -0.735 + 0.01 * sin(p * 40), 1, 0.04 * sin(p * 30), 3)
	else
		state.slab:Hide()
		state.pin:Hide()
	end

	kit:Put(state.spot, if c < 0 then spot(0, HIGH + lifted, 1) else spot(0, 9.6, -1.6))
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			state.dust:Burst(state.many or 20)
		end
	end
end

local function sounds(when: number, list: { string }): any
	return {
		when,
		function(s)
			for _, name in list do
				s:Sound(name)
			end
		end,
	}
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("smile")
			s:Duck(0.08, 7.2)
			s:Aura(0)
			s:Sound("slide")
		end,
	},
	sounds(0.27, { "thud" }),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "clay.wheel", wheel)
			s.hero:Pose("royal")
			s.hero:Face("smug")
		end,
	},
	sounds(WHEEL, { "ratchet" }),
	{
		CRACK,
		function(s)
			Away.camera(s, "clay.close", close)
			s.hero:Pose("caught")
			s.hero:Face("surprised")
			s:Sound("creak")
			s:Shake(0.25)
		end,
	},
	sounds(CRACK + 0.2, { "tick" }),
	sounds(CRACK + 0.4, { "tick" }),
	{
		HUSH,
		function(s)
			s.hero:Pose("mended")
			s.hero:Face("sad")
			s:Sound("breath")
		end,
	},
	{
		GOLD,
		function(s)
			Away.camera(s, "clay.gold", gold)
			s.hero:Pose("star")
			s.hero:Face("o")
			s:Sound("grow")
			s:Sound("plink")
		end,
	},
	{
		SPIN,
		function(s)
			Away.camera(s, "clay.rise", rise)
			s.hero:Pose("float")
			s.hero:Face("open")
			s:Sound("whoosh")
			s:Sound("ratchet")
			s:Shake(0.5)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("star")
			s.hero:Face("laugh")
			Away.camera(s, "clay.born", born)
			s:Flash(0xFFE9A8, 0.1, 0.35)
			s:Sound("legendary")
			s.state.want, s.state.many = 2, 14
		end,
	},
	{
		DOWN + 0.16,
		function(s)
			s.hero:Pose("stand")
			s:Sound("bump")
		end,
	},
	{
		CLAP,
		function(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			s:Shake(0.7)
			s:Sound("poof")
			s:Sound("thud")
			s.state.want, s.state.many = 2, 46
		end,
	},
	sounds(CLAP + 0.46, { "squeak", "cheer" }),
	{
		NAME,
		function(s)
			Away.title(s, SHUT - NAME - 0.02, -1.2)
			s.hero:Pose("royal")
			s.hero:Face("happy")
			s:Sound("perfect")
		end,
	},
	sounds(AGAIN + 0.02, { "slide" }),
	sounds(SHUT, { "thud" }),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("ding")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.3, { "creak", "legendary", "poof" }),
	budget = { particles = 24, parts = 4, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "creak", "legendary", "poof" }),
	budget = { particles = 20, parts = 4, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
