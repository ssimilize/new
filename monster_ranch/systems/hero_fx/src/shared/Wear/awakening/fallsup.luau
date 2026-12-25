--!native
--[[
	Total Eclipse. Something dark and round slides over the picture, from the right to the left: day goes out. A ring of light is
	left, as large as the screen, and she stands in it. Then everything gets up from the ground and rises, stones, flowers, a
	pebble, she too; up here that is no trouble. The moon comes up beside her, much too large, asleep, and smells of biscuits.
	She takes a bite. It wakes up; the ring bursts open at one place, a diamond, and the light comes back from the other side:
	now day is where night was, on the hills, on the moon, on her. Then all of it falls down again, softly, a little to the
	left of where it stood.
	What stays: the moon looks over her shoulder. Its bite shines.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Biscuit = require(Build.Biscuit)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, min = math.sin, math.exp, math.min
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop

local HALL, RISE, MOON, BITE, BORN = 0.36, 1.36, 2.36, 3.62, 4.3
local NAME, FALL, SHUT, DAY, END = 4.5, 5.6, 6.6, 6.9, 7.5
local FLOAT = 5.0 -- how high she is up there
local MOONS = Biscuit.MOONS
local LARGE, MOONX, MOONY, BACK = 7.2, -9.1, 7.95, -5
local WAIST = CFrame.new(0, 2.6, 0)

-- What gets up: right, near, how high, how large, what.
local THINGS = {
	{ x = 4.6, z = 1.5, up = 6.2, size = 1.0, what = "flower" },
	{ x = -4.4, z = 2.6, up = 3.0, size = 1.2, what = "stone" },
	{ x = 7.6, z = -2, up = 9.4, size = 1.25, what = "flower" },
	{ x = 2.9, z = 3.4, up = 2.2, size = 1.3, what = "pebble" },
	{ x = 9.8, z = 1, up = 4.6, size = 1.8, what = "stone" },
	{ x = -7.4, z = 1.6, up = 1.2, size = 0.9, what = "flower" },
	{ x = 6.0, z = 3.6, up = 7.6, size = 0.9, what = "crumb" },
	{ x = -2.6, z = 3.8, up = 0.9, size = 0.7, what = "stone" },
}

local function ring(t: number): (Vector3, Vector3, number)
	return V(0.6 - 0.6 * t, 3.4, 20.5 - 1.2 * t), V(0, 6, 0), 57
end
local function lifted(t: number): (Vector3, Vector3, number)
	return V(2.6 - 1.6 * t, 1.6 + 2 * t, 15.5 + 1.2 * t), V(0.8, 5.8 + 1.1 * t, 0), 58
end
local function rises(t: number): (Vector3, Vector3, number)
	local s = soft(min(t / 0.9, 1))
	return V(1 - 0.5 * s, 5.4 + 1.9 * s, 20.5 - 0.4 * t), V(-3.2, 7.6, 0), 56
end
local function bite(t: number): (Vector3, Vector3, number)
	return V(1.4, 8.4, 12.4 - 0.7 * t), V(-1.9, 8.3, 0), 48
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 5)
	return V(-1.4 + 0.5 * t, 8.0, 12.5 + 7 * s + 0.3 * t), V(-2.6 * s, 7.9 + 0.3 * s, 0), 57
end

local piece: any = {
	id = "fallsup",
	slot = "awakening",
	name = "Total Eclipse",
	line = "Day goes out. Everything rises. You take a bite of the moon, and the light comes back on the other side.",
	set = "fallsup",
	tier = 5,
	seconds = END,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 80, parts = 60, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	-- Day is where night was, and what is broken shines.
	c.main, c.second = mix(c.second, c.metal, 0.3), mix(c.main, 0xFFFFFF, 0.3)
	c.hair, c.tip = mix(c.hair, 0xFFF3B8, 0.4), mix(c.tip, 0xFFE27A, 0.6)
	c.accent, c.glow = mix(c.accent, 0xFFD23A, 0.4), mix(c.glow, 0xFFFFFF, 0.4)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xFFF6C0
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0, things = {} }
	if film then
		state.reel = Reel.new(kit, { HALL, BORN, { SHUT, DAY } })
		state.night, state.day = Biscuit.night(kit), Biscuit.day(kit)
		Toon.rest()
		state.sun, state.cover = Biscuit.sun(kit), Biscuit.cover(kit)
		Toon.rest()
	end
	state.moon, state.gleam = Biscuit.moon(kit), Biscuit.gleam(kit)
	Toon.rest()
	if film then
		for i, row in THINGS do
			state.things[i] = if row.what == "flower"
				then Biscuit.flower(kit)
				elseif row.what == "pebble" then Biscuit.pebble(kit)
				else Biscuit.crumb(kit, if row.what == "crumb" then 3 else 2)
		end
	else
		for i = 1, 4 do
			state.things[i] = Biscuit.crumb(kit, 1 + i % 3)
		end
	end
	state.spot = kit:Point()
	state.spot.Size = V(0.6, 0.6, 0.6)
	state.crumbs = kit:Spray(state.spot, {
		sprite = "crumb",
		n = if film then 26 else 10,
		life = { 0.8, 1.5 },
		speed = if film then { 4, 11 } else { 3, 7 },
		size = { { 0, 0.55 }, { 0.8, 0.4 }, { 1, 0 } },
		colour = { c.accent, c.glow },
		from = "ball",
		drag = 1.5,
		gravity = -3,
		glow = 0,
	})
	state.floor = kit:Point()
	state.floor.Size = V(if film then 20 else 4, 0.2, if film then 8 else 2)
	state.dust = kit:Spray(state.floor, {
		sprite = "glow",
		n = if film then 40 else 8,
		life = { 1.2, 2.4 },
		speed = { 3, 9 },
		size = { { 0, 0 }, { 0.2, 0.4 }, { 0.8, 0.3 }, { 1, 0 } },
		colour = { c.main, c.glow, c.metal },
		from = "up",
		spread = 8,
		glow = 0,
	})
	if not film then
		return state
	end
	state.shades = { Toon.shade(kit), Toon.shade(kit) }
	state.all = { state.night, state.day, state.sun, state.moon, state.gleam, state.things, state.shades }
	return state
end

local function put(thing: any, what: string, mood: number, place: CFrame, size: number)
	if size < 0.03 then
		thing:Hide()
	elseif what == "pebble" then
		thing:Show(mood, place, V(size, size, 0.3))
	else
		thing:Put(place, V(size, size, 0.3))
	end
end

-- The moon comes up behind her shoulder; somebody has bitten it; that is where the light comes from.
local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local own = Toon.upright(kit, kit.hero:Feet().Position)
	local size, x, y = 2.7, -2.0, 5.0
	local up, bitten, full, last = 0.08, 0.6, 0.84, 1.52
	if flight then
		size, x, y = 2.0, -1.5, 3.8
		up, bitten, full, last = 0.02, 0.32, 0.54, 1.28
	end
	local s = pop(t - up, 0.6)
	local gone = 1 - into(at(t, last, last + 0.24))
	local much = min(s, 1.12) * gone
	if much < 0.05 then
		state.moon:Hide()
		state.gleam:Hide()
	else
		local place = own
			* CFrame.new(x, y * min(s, 1) - (1 - gone) * 2 + 0.1 * sin(t * 4), 2.0)
			* CFrame.Angles(0, 0, 0.05 * sin(t * 3))
		-- (Right in the picture is -X of what looks at us.)
		local jump = if t > bitten then 0.12 * exp(-(t - bitten) * 5) * sin((t - bitten) * 30) else 0
		local r = size * much
		state.moon:Show(
			if t < bitten then MOONS.sleep elseif t < full then MOONS.bitten else MOONS.after,
			place,
			V(r * (1 + jump), r * (1 - jump), 0.3)
		)
		if t > full then
			local g = 0.85 * size * min(pop(t - full, 0.8), 1.15) * gone * (1 + 0.06 * sin(t * 11))
			state.gleam:Put(
				place
					* CFrame.new(-Biscuit.BITE.X * r * 0.9, Biscuit.BITE.Y * r, -0.3)
					* CFrame.Angles(0, 0, 0.5 * t),
				V(g, g, 0.2)
			)
		else
			state.gleam:Hide()
		end
	end
	for i, thing in state.things do
		local side = if i % 2 == 0 then 1 else -1
		local go = at(t, up + 0.07 * i, last + 0.2)
		local own0 = 0.5 * size / 2.7 * min(pop(t - up - 0.07 * i, 0.8), 1.1) * gone
		put(
			thing,
			"stone",
			1,
			own
				* CFrame.new(side * (1.9 + 0.35 * i), 0.4 + (3.2 + 0.5 * i) * out(go) * size / 2.7, 0.4)
				* CFrame.Angles(0, 0, side * t * 1.8),
			own0
		)
	end
	kit:Put(state.spot, own * CFrame.new(x - size * 0.7, y, 1.4))
	kit:Put(state.floor, own * CFrame.new(0, 0.2, 0.5))
	if t >= up and not state.up then
		state.up = true
		state.dust:Burst(8)
	elseif t >= bitten and not state.done then
		state.done = true
		state.crumbs:Burst(10)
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
	local function spot(x: number, up: number, near: number?): CFrame
		return reel:Spot(x, up, near)
	end

	-- ─── What slides over the picture ───
	if t < HALL + 0.4 then
		-- It comes from the right, covers all of it, and goes away behind her, where it stays as the black middle of the ring.
		reel:Over(state.cover, 4.6 * (1 - soft(at(t, 0.02, HALL - 0.05))), 0, 2.6, 0, 0.1)
		if t >= HALL then
			state.cover:Hide()
		end
	elseif t > SHUT - 0.02 and t < DAY + 0.34 then
		reel:Over(
			state.cover,
			4.6 * (1 - soft(at(t, SHUT, DAY - 0.05))) - 4.8 * into(at(t, DAY, DAY + 0.32)),
			0,
			2.6,
			0,
			0.1
		)
	else
		state.cover:Hide()
	end
	if t < HALL or t >= DAY then
		Reel.hide(state.all)
		return
	end

	local bright = t >= BORN
	if bright then
		state.day:Put(reel.ground)
		state.night:Hide()
	else
		state.night:Put(reel.ground)
		state.day:Hide()
	end

	-- ─── The ring ───
	do
		-- As large as the screen; then it goes up and becomes what it is: far away.
		local far = soft(at(t, RISE, MOON))
		local size = 7.6 - 4.4 * far
		local breath = 1 + 0.02 * sin(t * 7)
		local place = spot(0, 6, -3.5):Lerp(spot(12.4, 18.5, -18), far)
		if bright then
			local s = pop(t - BORN, 0.7)
			size *= 1 + 0.35 * min(s, 1.2)
			state.sun:Show(
				2,
				place * CFrame.Angles(0, 0, 0.08 * sin(t)),
				V(size * breath, size * breath, 0.3)
			)
		else
			size *= 0.4 + 0.6 * out(at(t, HALL, HALL + 0.4)) + 2.2 * (1 - out(at(t, HALL, HALL + 0.34)))
			state.sun:Show(1, place * CFrame.Angles(0, 0, 0.12 * t), V(size * breath, size * breath, 0.3))
		end
	end

	-- ─── How high everything is ───
	local high = soft(at(t, RISE, RISE + 1.7))
	local down = at(t, FALL, FALL + 0.75)
	local up = FLOAT * high + 0.22 * sin(t * 2.2) * high
	local left = 0
	if t > FALL then
		-- Slow at first, and nothing here lands only once.
		up = FLOAT * (1 - down * down)
		if down >= 1 then
			up = 0.9 * hop(at(t, FALL + 0.75, FALL + 1.2))
		end
		left = -1.1 * soft(down)
	end
	local lean = 0.12 * sin(t * 1.7) * high * (1 - down)
	Away.walk(hero, left, up, 0, 0)
	hero.Shift *= WAIST * CFrame.Angles(0, 0, lean) * WAIST:Inverse()
	local near = t > MOON + 0.5 and t < BORN
	Away.gaze(hero, reel.eye, if near then 0.7 else 1, if t < RISE then 8 else 0)

	for i, thing in state.things do
		local row = THINGS[i]
		local late = 0.09 * ((i * 3) % 8)
		local s = soft(at(t, RISE + late, RISE + late + 1.9))
		local y = row.up * s + 0.25 * sin(t * 1.9 + i * 2) * s
		local x, turn = row.x, s * (0.5 * sin(t * 1.1 + i) + 0.35 * (if i % 2 == 0 then 1 else -1))
		if t < RISE + late then
			turn = 0.07 * sin(t * 40) * at(t, RISE + late - 0.3, RISE + late)
		end
		if t > FALL then
			local d = at(t, FALL + 0.4 * late, FALL + 0.4 * late + 0.62)
			y = y * (1 - d * d)
			if d >= 1 then
				y = 0.7 * hop(at(t, FALL + 0.4 * late + 0.62, FALL + 0.4 * late + 0.95))
			end
			x -= 1.3 * soft(d)
			turn *= 1 - d
		end
		local foot = if row.what == "stone" or row.what == "crumb" then 0.35 * row.size else 0
		put(
			thing,
			row.what,
			if t < RISE + late then 1 elseif t < MOON + 0.6 then 2 else 3,
			spot(x, foot + y, row.z) * CFrame.Angles(0, 0, turn),
			row.size
		)
	end

	-- ─── The moon ───
	local came = t - MOON
	if came > 0 then
		local s = 1 - (1 - at(came, 0, 1.05)) ^ 3
		local y = MOONY - 18 * (1 - s) + 0.15 * sin(t * 1.6)
		local mood = if t < BITE then MOONS.sleep elseif t < BORN then MOONS.bitten else MOONS.after
		local jump = 0
		if t > BITE then
			jump = 0.05 * exp(-(t - BITE) * 4) * sin((t - BITE) * 26)
		end
		if t > FALL then
			-- It has not far to fall: it sets itself down, and one sees how heavy it is.
			local set = at(t, FALL + 0.1, FALL + 0.7)
			y -= (MOONY - LARGE) * set * set
			jump += 0.045 * hop(at(t, FALL + 0.7, FALL + 0.95))
			y -= 0.045 * LARGE * hop(at(t, FALL + 0.7, FALL + 0.95))
		end
		local x = MOONX + (if t < FALL then 12 * jump else 0) - 0.5 * at(t, BITE, BITE + 0.2)
		local place = spot(x, y, BACK) * CFrame.Angles(0, 0, 0.03 * sin(t * 1.3))
		state.moon:Show(mood, place, V(LARGE * (1 + jump), LARGE * (1 - jump), 0.4))
		state.shades[1]:Put(
			spot(x, 0.14, BACK),
			V(1, 1, 0.5) * LARGE * (0.5 + 0.35 * s) * (if t > FALL then 1.1 else 1)
		)
		if bright then
			local g = 3.4
				* min(pop(t - BORN, 0.8), 1.2)
				* (1 + 0.07 * sin(t * 9))
				* (1 - 0.5 * at(t, FALL, FALL + 0.6))
			state.gleam:Put(
				place
					* CFrame.new(-Biscuit.BITE.X * LARGE * 0.93, Biscuit.BITE.Y * LARGE, -0.3)
					* CFrame.Angles(0, 0, 0.35 * (t - BORN)),
				V(g, g, 0.2)
			)
		else
			state.gleam:Hide()
		end
	else
		state.moon:Hide()
		state.gleam:Hide()
		state.shades[1]:Hide()
	end
	state.shades[2]:Put(spot(left, 0.13, 0), V(1.5, 1, 1.1) * (1 - 0.07 * up))
	kit:Put(state.spot, spot(-1.6, FLOAT + 3.6, 0.6))
	kit:Put(state.floor, spot(0, 0.2, 0))
end

function piece.stop(state: any)
	Reel.stop(state)
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("surprised")
			s:Duck(0.08, 8)
			s:Aura(0)
			s:Sound("slide")
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "fallsup.ring", ring)
			s.hero:Pose("stand")
			s.hero:Face("o")
			s:Sound("bell")
		end,
	},
	{
		RISE,
		function(s)
			Away.camera(s, "fallsup.lifted", lifted)
			s:Sound("weather")
			s.state.dust:Burst(40)
			s.hero:Pose("float")
			s.hero:Face("surprised")
		end,
	},
	Reel.sound(RISE + 0.3, "wind"),
	{
		MOON,
		function(s)
			Away.camera(s, "fallsup.rises", rises)
			s:Sound("bend")
			s:Sound("grow")
			s.hero:Face("open")
		end,
	},
	Reel.sound(MOON + 0.8, "snore"),
	{
		BITE - 0.42,
		function(s)
			Away.camera(s, "fallsup.bite", bite)
			s.hero:Pose("reach")
			s.hero:Face("yawn")
			s:Sound("sniff")
		end,
	},
	{
		BITE,
		function(s)
			s:Sound("eat")
			s:Sound("crack")
			s:Shake(0.4)
			s.state.crumbs:Burst(26)
			s.hero:Face("squeeze")
		end,
	},
	Reel.sound(BITE + 0.3, "gulp"),
	{
		BORN,
		function(s)
			s:Awake()
			s:Flash(0xFFF3C4, 0.1, 0.4)
			s:Shake(0.6)
			Away.camera(s, "fallsup.born", born)
			s.hero:Pose("star")
			s.hero:Face("joy")
			s.state.crumbs:Burst(20)
			s.state.dust:Burst(20)
			s:Sound("legendary")
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, SHUT - NAME - 0.5, 15.4)
			s:Sound("cheer")
		end,
	},
	{
		FALL,
		function(s)
			s:Sound("fall")
			s.hero:Pose("fall")
			s.hero:Face("laugh")
		end,
	},
	Reel.sound(FALL + 0.62, "clunk"),
	{
		FALL + 0.75,
		function(s)
			s:Sound("bounce")
			s:Sound("thud")
			s.hero:Pose("land")
			s.hero:Face("joy")
		end,
	},
	Reel.sound(SHUT, "slide"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("star")
			s.hero:Face("wink", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Duck(0, 0.6)
			s:Sound("pop")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.54, { "eat", "legendary" }, "surprised"),
	budget = { particles = 30, parts = 20, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.84, { "eat", "legendary" }, "surprised"),
	budget = { particles = 24, parts = 20, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
