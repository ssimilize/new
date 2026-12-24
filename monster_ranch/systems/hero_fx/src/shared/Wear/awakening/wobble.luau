--!native
--[[
	Second Helping. The door of a fridge; it opens, and there she stands on a plate among the other desserts, very small, and
	wobbles. Somebody knocks with a spoon: the plate jumps, she jumps, and at the top she stays a beat too long. Where she comes
	down there is no fridge any more but a lagoon of jelly, and it throws her up again, higher. The third time somebody comes up under
	her, bell first: a jellyfish as large as a village lifts her on its forehead. It opens its eyes and looks at what it has got
	there; to do that it has to squint. Then the lights in its arms go on, one after the other, each a note, and with the last one
	hers. The door is shut: enough for today.
	What stays: a smaller one comes along behind her and lights her way.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Mould = require(Build.Mould)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, min, max, abs, floor, pi, clamp =
	math.sin, math.cos, math.exp, math.min, math.max, math.abs, math.floor, math.pi, math.clamp
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop

local HALL, KNOCK, LAGOON, UNDER, EYES = 0.28, 1.55, 2.36, 3.28, 4.3
local LIGHTS, NOTE, BORN, NAME, SHUT, DAY, END = 4.85, 0.13, 5.72, 5.9, 7.16, 7.42, 8.0
local FISH, HEM, ARMS = 9, 5.4, 7 -- how large it is, how high its hem comes, how many arms it has
local WAIST = CFrame.new(0, 2.6, 0)

local function first(t: number): (Vector3, Vector3, number)
	return V(1.4 - 0.7 * t, 4.4, 20 - 1.5 * t), V(0, 4.6, 0), 50
end
local function throw(t: number): (Vector3, Vector3, number)
	return V(-0.8, 2.6 + 0.4 * t, 18.5 + 0.6 * t), V(0, 7, 0), 62
end
local function rise(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.1, 0, 1))
	return V(-1.4 + 1.4 * s, 3.2 + 6 * s, 19.5 + 4 * s - 0.35 * t), V(0, 6.2 + 4 * s, 0), 60
end
-- (Its forehead is nine studs nearer to us than she is: from above, or one sees no eyes.)
local function meet(t: number): (Vector3, Vector3, number)
	return V(-1.6 + 0.8 * t, 15.5, 20 - 0.5 * t), V(0, 12.6, 0), 56
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.4)
	return V(0.9 - 0.5 * t, 15.6, 10.5 + 9 * s + 0.2 * t), V(0, 16 - 3.2 * s, 0), 56
end

local piece: any = {
	id = "wobble",
	slot = "awakening",
	name = "Second Helping",
	line = "Somebody knocks on the plate. The third time you come down, somebody is under you.",
	set = "wobble",
	tier = 5,
	seconds = END,
	channels = { "main", "second", "accent", "metal", "glow", "tip" },
	budget = { particles = 80, parts = 70, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	-- The light in the edge of every jelly has gone through all of it.
	c.main, c.glow = mix(c.main, 0xFF9AD0, 0.45), mix(c.glow, 0xD8FFF4, 0.55)
	c.hair, c.tip = mix(c.hair, 0xB6FFF2, 0.5), mix(c.tip, 0xFFE24D, 0.55)
	c.second = mix(c.second, 0x8C4DFF, 0.5)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xFFF6B0
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0, lean = {}, tall = {}, own = {} }
	state.spot = kit:Point()
	state.spot.Size = V(2, 0.4, 2)
	state.drops = {}
	for i, colour in { c.main, c.glow, c.accent } do
		state.drops[i] = kit:Spray(state.spot, {
			sprite = "drop",
			n = if film then 14 else 4,
			life = { 0.6, 1.1 },
			speed = if film then { 12, 24 } else { 5, 10 },
			size = { { 0, 0.6 }, { 0.7, 0.5 }, { 1, 0 } },
			colour = colour,
			from = "up",
			spread = 60,
			gravity = 34,
			glow = 0,
		})
	end
	state.bubbles = kit:Spray(state.spot, {
		sprite = "bubble",
		n = if film then 24 else 6,
		life = { 0.9, 1.7 },
		speed = if film then { 4, 10 } else { 2, 4 },
		size = { { 0, 0.1 }, { 0.3, 0.6 }, { 0.9, 0.7 }, { 1, 0 } },
		colour = { c.glow, 0xFFFFFF, c.accent },
		from = "ball",
		drag = 1.4,
		glow = 0,
	})
	if film then
		state.reel = Reel.new(kit, { HALL, LAGOON, { SHUT, DAY } })
		state.fridge, state.lagoon = Mould.fridge(kit), Mould.lagoon(kit)
		Toon.rest()
	end
	-- (After the rooms: tools/film paints in this order, and one sees the lagoon through a jellyfish.)
	state.fish = Mould.fish(kit)
	Toon.rest()
	state.arms = Mould.arms(kit, if film then ARMS else 5)
	if not film then
		return state
	end
	state.door, state.spoon, state.plate = Mould.door(kit), Mould.spoon(kit), Mould.plate(kit)
	state.cubes, state.rings = {}, {}
	for i = 1, 4 do
		state.cubes[i] = Mould.cube(kit, i, { "smile", "oh" })
		state.rings[i] = Mould.ring(kit)
		Toon.rest()
	end
	state.all = {
		state.fridge,
		state.lagoon,
		state.spoon,
		state.plate,
		state.cubes,
		state.rings,
		state.fish,
		state.arms,
	}
	return state
end

-- Behind her, out of the ground: asleep; what has it got there; ah.
local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local own = Toon.upright(kit, kit.hero:Feet().Position)
	local size, hem = 3.1, 5.0
	local up, eyes, lit, full, last = 0.1, 0.56, 0.62, 0.86, 1.52
	if flight then
		size, hem = 2.6, 3.7
		up, eyes, lit, full, last = 0.02, 0.3, 0.32, 0.55, 1.28
	end
	local s = pop(t - up, 0.62)
	local gone = 1 - into(at(t, last, last + 0.24))
	local much = min(s, 1.14) * gone
	if much < 0.05 then
		state.fish:Hide()
		state.arms:Hide()
		return
	end
	local bob = 0.12 * sin(t * 5.5)
	local beat = 0.05 * sin(t * 5.5 - 1)
	local place = own * CFrame.new(0, hem * much + bob, 2.2) * CFrame.Angles(0, 0, 0.05 * sin(t * 4))
	local tall = size * much * (1 - beat)
	state.fish:Show(
		if t < eyes then "sleep" elseif t < full then "up" else "happy",
		place,
		V(size * much * (1 + beat * 0.6), tall, size * much)
	)
	state.arms:Put(place, size * much, t * 1.6, floor(at(t, lit, full) * 5 + 0.01), 0.78)
	kit:Put(state.spot, own * CFrame.new(0, hem, 1.5))
	if t > up + 0.08 and not state.done then
		state.done = true
		state.drops[2]:Burst(4)
	end
	if t >= full and state.done == true then
		state.done = "all"
		if not flight then -- (in the flight they would come at the camera)
			state.bubbles:Burst(6)
		end
		state.drops[1]:Burst(4)
		state.drops[3]:Burst(4)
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

	-- ─── The door: shut over the picture, opened; at the end once more ───
	local eye = reel.eye
	local over = if t < 2 then 0 else 1
	local from, till = if over == 0 then 0.02 else SHUT, if over == 0 then 0.2 else DAY - 0.06
	local open, wide = if over == 0 then HALL + 0.06 else DAY + 0.04, if over == 0 then 0.62 else 0.4
	if eye and t >= from and t < open + wide then
		local shut = into(at(t, from, till))
		local turn = 1.62 * (1 - shut) + 1.62 * soft(at(t, open, open + wide))
		state.door:Put(
			eye.CFrame
				* CFrame.new(-2.2, 0, -1.5 / reel.lens)
				* CFrame.Angles(0, turn, 0)
				* CFrame.Angles(0, pi, 0),
			V(1, 1, 0.1)
		)
	else
		state.door:Hide()
	end
	if t < HALL or t >= DAY then
		Reel.hide(state.all)
		return
	end

	local fridge = t < LAGOON
	if fridge then
		state.fridge:Put(reel.ground)
		state.lagoon:Hide()
	else
		state.fridge:Hide()
		state.lagoon:Put(reel.ground)
	end

	-- ─── How high she is ───
	local since = t - KNOCK
	local up, lean = 0.12, 0
	local top = 0
	if t < KNOCK then
		lean = 0.09 * sin(t * 9.5)
	elseif fridge then
		-- Up in no time, and at the top she has forgotten to come down.
		local s = at(t, KNOCK, LAGOON)
		up += 5.6 * (1 - abs(2 * s - 1) ^ 3.4)
		lean = 0.16 * sin(s * 9)
	elseif t < UNDER then
		local s = at(t, LAGOON + 0.1, UNDER)
		up = if s <= 0
			then -0.9 * hop(at(t, LAGOON, LAGOON + 0.1) * 0.5)
			else -0.9 * (1 - at(s, 0, 0.1)) + 9.6 * (1 - abs(2 * s - 1) ^ 2.6)
		lean = 2 * pi * soft(at(s, 0.12, 0.88)) -- once round, because there is time
	else
		up = -0.5 * hop(at(t, UNDER, UNDER + 0.3) * 0.7)
	end

	-- ─── The plate, the spoon, the neighbours ───
	if fridge then
		local jump = if since > 0 then 0.9 * hop(at(since, 0, 0.34)) + 0.25 * hop(at(since, 0.34, 0.5)) else 0
		local tilt = if since > 0 then 0.16 * exp(-since * 5) * sin(since * 24) else 0
		state.plate:Put(spot(0, 0.06 + jump, 0) * CFrame.Angles(0, 0, tilt), V(4.4, 1, 4.4))
		for i, cube in state.cubes do
			local x, z, size =
				({ -7.6, 7.4, -13.2, 12.6 })[i], ({ -3.4, -2.6, -7, -8 })[i], ({ 1.9, 1.6, 2.3, 2.5 })[i]
			local late = since - 0.06 * i
			local hopped = if late > 0 then 1.5 * hop(at(late, 0, 0.4)) else 0
			local fell = late - 0.4
			local tall = 1
				+ 0.03 * sin(t * 8 + i * 2)
				+ (if fell > 0 then -0.3 * exp(-fell * 5) * cos(fell * 24) elseif late > 0 then 0.14 else 0)
			cube:Show(
				if since > 0 and since < 0.62 then "oh" else "smile",
				spot(x, hopped, z) * CFrame.Angles(0, 0, 0.05 * sin(t * 7 + i)),
				V(size / tall ^ 0.5, size * tall, size)
			)
		end
		if t > KNOCK - 0.5 and since < 0.5 then
			local swing = if since < 0
				then 0.75 * soft(at(t, KNOCK - 0.5, KNOCK - 0.16)) * (1 - into(at(t, KNOCK - 0.15, KNOCK)))
				else 0.5 * out(at(since, 0.04, 0.4))
			local away = 1 - out(at(t, KNOCK - 0.5, KNOCK - 0.2)) + into(at(since, 0.15, 0.5))
			state.spoon:Put(
				spot(13.6 + 12 * away, 9.2, 3.2) * CFrame.Angles(0, 0, 0.88 - swing) * CFrame.new(0, -11.1, 0),
				V(1.5, 1.5, 0.3)
			)
		else
			state.spoon:Hide()
		end
	else
		state.plate:Hide()
		state.spoon:Hide()
		Reel.hide(state.cubes)
	end

	-- ─── The lagoon: rings run out from where she fell ───
	for i, ring in state.rings do
		local when = ({ LAGOON, LAGOON + 0.16, UNDER, UNDER + 0.26 })[i]
		local s = (t - when) / 1.5
		if not fridge and s > 0 and s < 1 then
			local size = 1.5 + 20 * out(s)
			ring:Fade(s * s)
			ring:Put(spot(0, 0.06 + 0.01 * i, 0), V(size, 1, size))
		else
			ring:Hide()
		end
	end

	-- ─── Who lives in it ───
	local came = t - UNDER - 0.14
	if came > 0 then
		local s = min(pop(came, 0.46), 1.2)
		local bob = 0.22 * sin(t * 2.6) * at(came, 0.8, 1.6)
		local hem = -FISH * 0.95 - 1.2 + (HEM + FISH * 0.95 + 1.2) * s + bob
		-- She sits down on it, it gives.
		local tall = 1 + 0.09 * exp(-came * 2) * sin(came * 11) + 0.02 * sin(t * 2.6 - 0.8)
		local happy = t > BORN
		if happy then
			local k = t - BORN
			tall += 0.1 * exp(-k * 3) * sin(k * 16)
		end
		local broad = 1 / tall ^ 0.5
		local place = spot(0, hem, -0.8) * CFrame.Angles(0, 0, 0.03 * sin(t * 1.9))
		local mood = if t < EYES then "sleep" elseif not happy then "up" else "happy"
		if t > 6.6 and t < 6.78 then
			mood = "up"
		end
		state.fish:Show(mood, place, V(FISH * broad, FISH * tall, FISH * broad))
		local lit = clamp(floor((t - LIGHTS) / NOTE) + 1, 0, ARMS)
		state.arms:Put(place, FISH, t, lit, 1.02)
		top = hem + 0.95 * FISH * tall - 0.2
		up = max(up, top)
		lean = if top >= up then 0.05 * sin(t * 5) * exp(-max(0, came - 0.6)) else lean
		if happy then
			lean = 0
		end
	else
		state.fish:Hide()
		state.arms:Hide()
	end
	Away.walk(hero, 0, up, 0, 0)
	if abs(lean) > 0.001 then
		hero.Shift *= WAIST * CFrame.Angles(0, 0, lean) * WAIST:Inverse()
	end

	kit:Put(
		state.spot,
		if t < UNDER + 0.5 then spot(0, 0.4, 1) elseif t < BORN then spot(0, 1, 5) else spot(0, top + 2.5, 1)
	)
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
		end,
	},
	Reel.sound(0.14, "clunk"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "wobble.first", first)
			s.hero:Pose("stand")
			s.hero:Face("wobble")
			s:Sound("creak")
		end,
	},
	Reel.sound(0.8, "wobble"),
	{
		KNOCK - 0.4,
		function(s)
			s:Sound("whoosh")
			s.hero:Face("o")
		end,
	},
	{
		KNOCK,
		function(s)
			s:Sound("clank")
			s:Sound("jump")
			s:Shake(0.5)
			s.hero:Pose("hop")
			s.hero:Face("surprised")
		end,
	},
	Reel.sound(KNOCK + 0.36, "ding"),
	{
		LAGOON,
		function(s)
			s:Sound("splash")
			s:Sound("bounce")
			s:Shake(0.5)
			Away.camera(s, "wobble.throw", throw)
			s.state.drops[2]:Burst(14)
			s.state.drops[1]:Burst(10)
			s.hero:Pose("float")
			s.hero:Face("laugh")
		end,
	},
	Reel.sound(LAGOON + 0.2, "whoosh"),
	{
		UNDER,
		function(s)
			s:Sound("bounce")
			s:Sound("splash")
			s:Shake(0.4)
			Away.camera(s, "wobble.rise", rise)
			s.state.drops[2]:Burst(14)
			s.state.drops[3]:Burst(8)
			s.hero:Pose("caught")
			s.hero:Face("surprised")
		end,
	},
	{
		UNDER + 0.3,
		function(s)
			s:Sound("grow")
			s:Sound("gulp")
			s.state.bubbles:Burst(20)
			s.hero:Pose("caught")
		end,
	},
	{
		EYES,
		function(s)
			s:Sound("blip")
			Away.camera(s, "wobble.meet", meet)
			s.hero:Face("o")
			s.hero:Pose("stand")
		end,
	},
	Reel.sound(LIGHTS - 0.1, "charge"),
	Reel.sound(LIGHTS, "plink"),
	Reel.sound(LIGHTS + NOTE, "plink"),
	Reel.sound(LIGHTS + 2 * NOTE, "plink"),
	Reel.sound(LIGHTS + 3 * NOTE, "plink"),
	Reel.sound(LIGHTS + 4 * NOTE, "plink"),
	Reel.sound(LIGHTS + 5 * NOTE, "plink"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("star")
			s.hero:Face("joy")
			Away.camera(s, "wobble.born", born)
			s:Flash(0xFFF0F8, 0.1, 0.3)
			s:Shake(0.6)
			s:Sound("legendary")
			for _, drops in s.state.drops do
				drops:Burst(12)
			end
			s.state.bubbles:Burst(24)
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, SHUT - NAME - 0.04, 20.8)
			s:Sound("cheer")
		end,
	},
	Reel.sound(6.6, "giggle"),
	Reel.sound(DAY - 0.08, "clunk"),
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
	rows = Reel.short(0.55, { "bubble", "legendary" }, "surprised"),
	budget = { particles = 30, parts = 20, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.86, { "bubble", "legendary" }, "surprised"),
	budget = { particles = 24, parts = 20, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
