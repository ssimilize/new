--!native
--[[
	Loose Ends. A click: a ring of lamps, and inside it the fair at night. She is tied to two weights. She looks down: one bow is
	open. That weight stays, she tips; the other one goes too, and up she goes, past the lamps, past the big wheel, past a bear who
	waves. Up there she swells, creaking, until her gown is a hill over the whole fair and four crews of small folk hang on the ropes
	as at a parade. Her nose touches the bell of the high striker, very softly. Ding. Nobody moves. A squeak: the last knot. She
	whizzes off in loops through all of the picture, and what the loops have drawn stands over her name. Both weights are on again,
	one of them the wrong way round. Page: design/hero/lands/foil.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Balloon = require(Build.Balloon)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
require(Build.Moves)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, abs, min, max, pi, floor =
	math.sin, math.cos, math.exp, math.abs, math.min, math.max, math.pi, math.floor
local at, soft, into, out3, hop, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.hop, Ease.pop

local HALL, LOOK, ONE, TWO, HIGH = 0.46, 1.0, 1.5, 2.1, 3.3
local BORN, SQUEAK, FLY, NAME = 4.6, 5.06, 5.3, 6.2
local SHUT, DAY = 7.2, 7.36
local PUFFS = { 3.42, 3.76, 4.1 }
local SIDES = { 1, -1 }

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function fair(t: number): (Vector3, Vector3, number)
	return V(1.4 - 0.6 * t, 3.0, 14.4 - 1.2 * t), V(0, 3.2, 0), 48
end
local function feet(t: number): (Vector3, Vector3, number)
	return V(1.9 - 0.3 * t, 2.5, 8.6 - 0.5 * t), V(0.2, 1.7, 0), 44
end
local function rise(t: number): (Vector3, Vector3, number)
	local y = 1.4 + 17 * soft(min(t / 1.25, 1))
	return V(-1.2 + 0.8 * t, y + 1.6, 14.5), V(0, y + 2.9, 0), 56
end
local function above(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 2.2)
	return V(-1 + 0.8 * s, 5.4, 11 + 8.5 * s), V(0, 4.9 - 0.4 * s, 0), 56
end
local function whole(t: number): (Vector3, Vector3, number)
	local s = soft(at(t, FLY - BORN, FLY - BORN + 0.5))
	return V(0.2 * s, 5.0 - 0.4 * s, 19.4 - 1.4 * s), V(0, 4.6 + 0.5 * s, 0), 56
end

-- ─── Where she flies ─────────────────────────────────────────────────────────────────

-- Four loops from the left to the right, as somebody writes who has never let the pen go.
local MANY = 26
local function pen(s: number): (number, number)
	local a = s * 4 * 2 * pi
	return -8.2 + 16.4 * s + 1.7 * sin(a), 9.4 - 1.5 * cos(a) + 0.5 * sin(s * pi)
end
-- 0..1 to where the writing begins, 1..2 the writing, 2..3 home.
local function flight(t: number): (number, number)
	local from, to, last = FLY + 0.16, NAME - 0.2, NAME + 0.06
	local ax, ay = pen(0)
	if t < from then
		local e = into(at(t, FLY, from))
		return ax * e, 3 + (ay - 3) * e
	elseif t < to then
		return pen(at(t, from, to))
	end
	local bx, by = pen(1)
	local e = at(t, to, last)
	return bx * (1 - e), by * (1 - e * e)
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "dontletgo",
	slot = "awakening",
	name = "Loose Ends",
	line = "Both knots come undone. You grow as large as a hill, and then you whizz off.",
	set = "dontletgo",
	tier = 5,
	seconds = 8.0,
	channels = { "main", "second", "accent", "metal", "hair", "tip", "glow" },
	budget = { particles = 80, parts = 70, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	-- The gown has turned to gold foil, the hair to sky, and all of it shines more.
	c.main, c.second = mix(c.main, 0xFFC21F, 0.82), mix(c.second, 0xFFF3C4, 0.6)
	c.accent, c.metal = mix(c.accent, 0xFF4FA0, 0.7), mix(c.metal, 0xFFFFFF, 0.6)
	c.hair, c.tip = mix(c.hair, 0x4CC8FF, 0.85), mix(c.tip, 0xD6F4FF, 0.8)
	c.glow = mix(c.glow, 0xFFFFFF, 0.4)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0x1E8BE8, 0xBDF3FF
	return new
end

-- The crews at their ropes: right, near, size, which.
local CREWS = {
	{ -8.6, 2.4, 0.86, 1 },
	{ 8.8, 2.2, 0.86, 2 },
	{ -10.6, -2.4, 0.8, 3 },
	{ 10.8, -2.6, 0.8, 4 },
}

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.stars = kit:Spray(state.spot, {
		sprite = if film then "star" else "spark",
		n = if film then 34 else 10,
		life = if film then { 0.5, 1.2 } else { 0.3, 0.7 },
		speed = if film then { 8, 20 } else { 4, 9 },
		size = { { 0, 0.2 }, { 0.3, if film then 0.8 else 0.4 }, { 1, 0 } },
		colour = { kit.colours.second, 0xFFFFFF, kit.colours.accent },
		drag = 2,
	})
	if not film then
		state.heart = Balloon.heart(kit)
		Toon.rest()
		state.dogs = { Balloon.dog(kit, true), Balloon.dog(kit) }
		state.ropes = { Balloon.rope(kit), Balloon.rope(kit) }
		return state
	end
	state.reel = Reel.new(kit, { HALL, BORN, { SHUT, DAY } })
	state.iris = Balloon.iris(kit)
	state.rooms = {}
	for i = 1, 3 do
		state.rooms[i] = Balloon.room(kit, i)
		Toon.rest()
	end
	state.rooms = Toon.flip(kit, state.rooms)
	state.weights, state.strings, state.bows = {}, {}, {}
	for i = 1, 2 do
		state.weights[i], state.strings[i] = Balloon.weight(kit), Balloon.rope(kit)
		state.bows[i] = Toon.flip(kit, { Balloon.bow(kit, "tied"), Balloon.bow(kit, "open") })
	end
	Toon.rest()
	state.lamps = { Balloon.garland(kit), Balloon.garland(kit), Balloon.garland(kit) }
	Toon.rest()
	state.wheel, state.cars = Balloon.wheel(kit), {}
	Toon.rest()
	for i = 1, 6 do
		state.cars[i] = Balloon.car(kit, i)
		Toon.rest()
	end
	-- Two of them have seen her.
	state.cars[1] = Toon.flip(kit, { state.cars[1], Balloon.car(kit, 1, true) })
	state.cars[2] = Toon.flip(kit, { state.cars[2], Balloon.car(kit, 2, true) })
	Toon.rest()
	state.gown = Balloon.gown(kit)
	Toon.rest()
	state.crews, state.ropes = {}, {}
	for i, row in CREWS do
		state.crews[i], state.ropes[i] = Balloon.crew(kit, row[4], row[1] > 0), Balloon.rope(kit)
		Toon.rest()
	end
	state.tower, state.bell, state.spark = Balloon.tower(kit), Balloon.bell(kit), Balloon.spark(kit)
	state.line = {}
	for i = 1, MANY do
		state.line[i] = Balloon.ribbon(kit)
	end
	state.all = {
		state.weights,
		state.strings,
		state.bows,
		state.lamps,
		state.wheel,
		state.cars,
		state.gown,
		state.crews,
		state.ropes,
		state.tower,
		state.bell,
		state.spark,
		state.line,
	}
	return state
end

-- A heart as large as a house, and two dogs who hold it. They hold it very tight.
local function short(state: any, t: number)
	local kit = state.kit
	local flight2 = state.as == "flight"
	local from, last = if flight2 then 0.2 else 0.42, if flight2 then 1.22 else 1.5
	local s, gone = t - from, 1 - into(at(t, last, last + 0.3))
	local own = Toon.upright(kit, kit.hero:Feet().Position) * CFrame.new(0, 0, 2.0)
	local size = if flight2 then 0.5 else 0.92
	-- Two breaths and it is full.
	local full = (0.45 * pop(s, 0.8) + 0.55 * pop(s - 0.24, 0.7)) * gone
	local clock = kit.time
	if full < 0.04 then
		state.heart:Hide()
		for i = 1, 2 do
			state.dogs[i]:Hide()
			state.ropes[i]:Hide()
		end
		return
	end
	local sway = 0.06 * sin(clock * 2.3)
	local lift = (5.3 + 0.35 * sin(clock * 3.1)) * size
	local middle = own * CFrame.new(0.4 * sin(clock * 1.7) * size, lift, 0.4) * CFrame.Angles(0, 0, sway)
	local much = 4.7 * size * full
	state.heart:Put(middle, V(much * (1 + 0.02 * sin(clock * 5)), much, 0.3))
	for i, dog in state.dogs do
		local side = SIDES[i]
		-- It is stronger than they are: one after the other loses the ground.
		local up = max(0, 1.5 * sin(clock * 3.1 + i * 2.4)) * size
		local e = min(pop(s - 0.1 * i, 0.8), 1.1) * gone
		local place = own * CFrame.new(-side * 5.3 * size, up, -0.2)
		dog:Put(place * CFrame.Angles(0, 0, side * 0.18 * sin(clock * 9) * min(up, 1)), V(e, e, 0.3) * size)
		local mouth = (place * CFrame.new(side * 1.7 * size * e, 2.1 * size * e, -0.1)).Position
		local knot = (middle * CFrame.new(-side * 0.5 * much, -0.66 * much, 0.1)).Position
		state.ropes[i]:Put(Toon.along(kit, knot, mouth), V(0.9 * size, (knot - mouth).Magnitude, 0.3))
	end
	kit:Put(state.spot, middle)
	if s > 0.24 and not state.done then
		state.done = true
		state.stars:Burst(10)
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
	local function spot(x: number, y: number, z: number): CFrame
		return reel:Spot(x, y, z)
	end

	-- The ring of lamps shuts and opens.
	local open = if t < 2
		then 1 - soft(at(t, 0.04, 0.27)) + into(at(t, HALL + 0.02, HALL + 0.36))
		else 1 - soft(at(t, SHUT - 0.26, SHUT)) + into(at(t, DAY + 0.02, DAY + 0.36))
	if open < 0.999 or t > 0.27 and t < HALL or t > SHUT and t < DAY then
		reel:Over(state.iris, 0, 0, 0.028 + 2.2 * open, 0.5 * open, 4)
	else
		state.iris:Hide()
	end
	local inside = t >= HALL and t < DAY
	state.rooms:Show(if not inside then 0 elseif t < HIGH then 1 elseif t < BORN then 2 else 3, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end

	-- ─── Where she is ───
	local x, up, turn, roll = 0, 0, 0, 0
	if t < TWO then
		-- One end is loose: that side of her goes up as far as the other string lets it.
		local e = soft(at(t, ONE, ONE + 0.4))
		up, x = 1.1 * e + 0.08 * sin(t * 7) * e, -0.7 * e
		roll = -0.3 * e
	elseif t < HIGH then
		local s = t - TWO - 0.1
		up = 1.1 + 17 * soft(at(s, 0, 1.25))
		x = -0.7 + 0.7 * at(s, 0, 0.3) + 0.5 * sin(s * 5) * at(s, 0, 0.3)
		roll = -0.3 * (1 - at(s, 0, 0.3)) + 0.12 * sin(s * 6)
		turn = 24 * sin(s * 4)
	elseif t < FLY then
		-- A very large thing moves very little. Then the bell: she comes to it with her nose.
		local e = soft(at(t, BORN - 0.4, BORN))
		up, x = 3.0 + 0.12 * sin(t * 3), 0.42 * e
		roll, turn = 0.05 * e, 26 * e
		if t > BORN then
			local s = t - BORN
			x -= 0.2 * min(s * 6, 1)
			up = 3.0
			if t > SQUEAK then
				roll += 0.05 * sin(t * 80)
			end
		end
	elseif t < NAME + 0.06 then
		x, up = flight(t)
		local x2, up2 = flight(t + 0.03)
		roll = math.atan2(x2 - x, up2 - up) -- head first
		if t > NAME - 0.2 then
			roll *= 1 - at(t, NAME - 0.2, NAME)
		end
	else
		up = 0.8 * hop(at(t, NAME + 0.2, NAME + 0.55))
	end
	-- (round her middle; more than 0 = with the clock, as one sees it)
	hero.Shift = Away.UP
		* CFrame.new(-x, up + 2.4, 0)
		* CFrame.Angles(0, -math.rad(turn), 0)
		* CFrame.Angles(0, 0, roll)
		* CFrame.new(0, -2.4, 0)
	Away.gaze(hero, if t > BORN - 0.3 and t < FLY or t > NAME then reel.eye else nil, 0.6, 3)

	-- ─── What holds her ───
	local tied = t < HIGH or t > NAME - 0.1
	for i, side in SIDES do
		local first = side == 1 -- on the right of the picture: this one opens first
		local free = if first then ONE else TWO
		local wx, down, w, h, over = side * 1.9, 0, 1, 1, 0
		if t > NAME - 0.1 then
			-- Both are on again. One of them hangs with its foot up.
			local s = t - NAME - 0.05 * i
			down = 10 * (1 - at(s, -0.1, 0.1) ^ 2)
			w, h = Ease.squash(s - 0.1, 0.45)
			over = if first then pi else 0
		end
		if not tied then
			state.weights[i]:Hide()
			state.strings[i]:Hide()
			state.bows[i]:Hide()
			continue
		end
		local ground = if over > 0 then 1 else 0
		state.weights[i]:Put(spot(wx, 0.02 + down + ground, 1.2) * CFrame.Angles(0, 0, over), V(w, h, 0.3))
		local ankle = spot(x + side * 0.5, up + 0.75, 0.75)
		local eye = spot(wx, 0.95 + down - (if over > 0 then 0.1 else 0), 1.15)
		if t > NAME or t < free then
			reel:Line(state.strings[i], ankle, eye, 0.7)
		else
			-- It slides to the ground beside its weight.
			local s = t - free
			local fall = 1 - into(at(s, 0, 0.35))
			reel:Line(
				state.strings[i],
				spot(wx - side * (0.4 + 1.0 * fall), 0.12 + 1.6 * fall, 1.15),
				eye,
				0.7
			)
		end
		-- The bow before her ankle.
		local slack = if first then at(t, LOOK + 0.1, ONE) else at(t, ONE + 0.3, TWO)
		if t < free then
			local much = 0.62
			state.bows[i]:Show(
				if slack > 0.35 then 2 else 1,
				spot(x + side * 0.62, up + 0.72, 1.05)
					* CFrame.Angles(0, 0, side * (0.2 + 0.14 * sin(t * 26) * slack * (1 - slack) * 4)),
				V(much * (1 + 0.3 * slack), much, 0.3)
			)
		else
			state.bows[i]:Hide()
		end
	end

	-- ─── What she passes ───
	local passing = t < HIGH
	for i, lamps in state.lamps do
		if passing then
			lamps:Put(
				spot(if i == 2 then 1.4 else -1, ({ 9.4, 14.6, 25 })[i], ({ -3, -4.6, -4 })[i])
					* CFrame.Angles(0, 0, 0.03 * sin(t * 2 + i)),
				V(1, 1, 0.3)
			)
		else
			lamps:Hide()
		end
	end
	if passing then
		local angle = 0.35 * t
		local cx, cy, cz = -8.4, 15, -9
		state.wheel:Put(spot(cx, cy, cz) * CFrame.Angles(0, 0, angle), V(1, 1, 0.3))
		for i, car in state.cars do
			local a = angle + i / 6 * 2 * pi
			-- (the picture's right is the drawing's left)
			local place = spot(cx - Balloon.WHEEL * cos(a), cy + Balloon.WHEEL * sin(a), cz + 0.4)
				* CFrame.Angles(0, 0, 0.12 * sin(t * 4 + i))
			if i <= 2 then
				car:Show(if t > TWO + 0.3 and floor(t * 6) % 2 == 0 then 2 else 1, place, V(1.15, 1.15, 0.3))
			else
				car:Put(place, V(1.15, 1.15, 0.3))
			end
		end
	else
		state.wheel:Hide()
		Reel.hide(state.cars)
	end

	-- ─── As large as a hill ───
	local big = 0
	if t >= HIGH and t < FLY + 0.5 then
		big = 0.34
		for i, when in PUFFS do
			big += ({ 0.2, 0.22, 0.24 })[i] * pop(t - when, 0.6)
		end
		if t > FLY then
			big *= 1 - out3(at(t, FLY, FLY + 0.4))
		end
	end
	if big > 0.04 then
		local shiver = if t > SQUEAK then 0.03 * sin(t * 90) else 0.012 * sin(t * 9)
		local wide, tall = 6.6 * big * (1 + shiver), 4.4 * big * (1 - shiver)
		-- Her waist stays where it is; the gown grows down and out of it.
		state.gown:Put(
			spot(x, up + 2.05 - 1.1 * tall, 0.95) * CFrame.Angles(0, 0, roll * 0.6),
			V(wide, tall, 0.3)
		)
	else
		state.gown:Hide()
	end
	for i, crew in state.crews do
		if t < HIGH then
			crew:Hide()
			state.ropes[i]:Hide()
			continue
		end
		local row = CREWS[i]
		local side = if row[1] > 0 then 1 else -1
		local size = row[3]
		local cx, cy, lean = row[1], 0.05, 0
		if t < BORN then
			-- Heave.
			cx += side * 0.3 * abs(sin(t * 6 + i))
		elseif t < FLY then
			cx += side * 0.2
		elseif t < NAME then
			-- The other end is suddenly free.
			local e = at(t, FLY, FLY + 0.35)
			cx += side * 1.2 * out3(e)
			cy, lean = 0.05 + 0.8 * hop(e), side * 0.34 * out3(e)
		else
			cx += side * 1.2
			cy = 0.05 + 0.7 * abs(sin(t * 8 + i * 0.8))
		end
		crew:Put(spot(cx, cy, row[2]) * CFrame.Angles(0, 0, lean), V(size, size, 0.3) * 1.25)
		if t < FLY then
			local hem = spot(x + side * 6.0 * big * (0.8 + 0.1 * (i // 3)), up + 2.05 - 3.2 * big, 0.8)
			reel:Line(state.ropes[i], hem, spot(cx, cy + 0.62 * size, row[2]), 0.62)
		else
			state.ropes[i]:Hide()
		end
	end

	-- ─── The bell ───
	if t >= HIGH then
		local s = t - BORN
		state.tower:Put(spot(2.7, 0, -0.6), V(1.05, 1.06, 0.3))
		local swing = if s > 0 then 0.5 * exp(-s * 2.6) * sin(s * 24) else 0
		state.bell:Put(spot(2.7, 7.5, -0.4) * CFrame.Angles(0, 0, swing), V(1.15, 1.15, 0.3))
		if s > 0 and s < 0.34 then
			local e = out3(at(s, 0, 0.12)) * (1 - at(s, 0.2, 0.34))
			state.spark:Put(spot(1.9, 6.6, 0.3) * CFrame.Angles(0, 0, s * 3), V(1.0, 1.0, 0.3) * e)
		else
			state.spark:Hide()
		end
	else
		state.tower:Hide()
		state.bell:Hide()
		state.spark:Hide()
	end

	-- ─── What the loops have drawn ───
	local drawn = at(t, FLY + 0.16, NAME - 0.2) * MANY
	for i, bit in state.line do
		if i - 1 < drawn and t > FLY then
			local ax, ay = pen((i - 1) / MANY)
			local bx, by = pen(min(i, drawn) / MANY)
			local wave = 0.12 * sin(t * 7 - i * 0.5)
			reel:Line(bit, spot(ax, ay + wave, -1.4 + 0.02 * i), spot(bx, by + wave, -1.4 + 0.02 * i), 1.15)
		else
			bit:Hide()
		end
	end

	kit:Put(state.spot, spot(if t < FLY then 1.9 else x, if t < FLY then 6.6 else up + 2.4, 0.6))
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			state.stars:Burst(state.many or 14)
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
			s:Sound("toggle")
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "foil.fair", fair)
			s.hero:Pose("wave")
			s.hero:Face("happy")
			s:Sound("ding")
		end,
	},
	{
		LOOK,
		function(s)
			Away.camera(s, "foil.feet", feet)
			s.hero:Pose("untied")
			s.hero:Face("o")
			s:Sound("slide")
		end,
	},
	{
		ONE,
		function(s)
			s.hero:Pose("caught")
			s.hero:Face("surprised")
			s:Sound("pop")
			s:Sound("squeak")
		end,
	},
	{
		TWO,
		function(s)
			Away.camera(s, "foil.rise", rise)
			s.hero:Pose("float")
			s.hero:Face("open")
			s:Sound("pop")
			s:Sound("whoosh")
		end,
	},
	sounds(TWO + 0.6, { "cheer" }),
	{
		HIGH,
		function(s)
			Away.camera(s, "foil.above", above)
			s.hero:Pose("star")
			s.hero:Face("surprised")
			s:Sound("creak")
		end,
	},
	sounds(PUFFS[1], { "grow" }),
	sounds(PUFFS[2], { "creak" }),
	sounds(PUFFS[3], { "creak" }),
	{
		BORN,
		function(s)
			s:Awake()
			Away.camera(s, "foil.whole", whole)
			s.hero:Face("o")
			s:Flash(0xFFF6D8, 0.1, 0.35)
			s:Sound("ding")
			s:Sound("legendary")
			s.state.want, s.state.many = 2, 16
		end,
	},
	sounds(SQUEAK, { "squeak" }),
	{
		FLY,
		function(s)
			s.hero:Pose("reach")
			s.hero:Face("laugh")
			s:Sound("deflate")
			s:Sound("whoosh")
			s:Shake(0.4)
			s.state.want, s.state.many = 2, 20
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, SHUT - NAME - 0.02, -1.2)
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			s:Shake(0.3)
			s:Sound("clunk")
			s:Sound("perfect")
			s.state.want, s.state.many = 2, 34
		end,
	},
	{
		NAME + 0.55,
		function(s)
			s.hero:Pose("royal")
			s.hero:Face("smug")
			s:Sound("cheer")
		end,
	},
	sounds(SHUT - 0.04, { "toggle" }),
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
	rows = Reel.short(0.3, { "creak", "legendary", "grow" }),
	budget = { particles = 14, parts = 6, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "creak", "legendary", "grow" }),
	budget = { particles = 14, parts = 6, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
