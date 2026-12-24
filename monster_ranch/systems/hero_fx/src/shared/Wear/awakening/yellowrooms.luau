--!native
--[[
	This Way Out. A yellow corridor without an end, and two signs that do not agree. Far behind a lamp goes out, then the next,
	then the next. Round the corner comes a shadow with horns and claws and far too many legs, and it squeaks. It is an office
	chair; it was alone. She gets on, and it is off through all the rooms at once, out of the last door into a sky full of doors.
	Then she is in the yellow corridor again. There comes a shadow. It is a very small chair.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Halls = require(Build.Halls)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, exp, abs, min, max, pi, floor =
	math.sin, math.cos, math.exp, math.abs, math.min, math.max, math.pi, math.floor
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, SHADE, CHAIR, BOW, UP, RIDE = 0.46, 1.86, 2.46, 2.76, 3.04, 3.3
local BORN, NAME = 4.0, 4.75
local HOME, AGAIN, SMALL, SHUT, DAY = 5.85, 6.12, 6.52, 7.15, 7.3
local OUTS = { 0.96, 1.26, 1.56 } -- the far lamp, the next, the next
local FIRST, STEP, ARCHES = -7, 12, 4 -- where the walls stand

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function hall(t: number): (Vector3, Vector3, number)
	return V(0.5 - 0.2 * t, 3.6, 13.8 - 0.9 * t), V(0.2, 4.3, 0), 52
end
local function shade(t: number): (Vector3, Vector3, number)
	return V(-0.8 + 0.3 * t, 3.0, 11.8), V(2.4 + 0.2 * t, 4.5, 0), 56
end
local function chair(t: number): (Vector3, Vector3, number)
	return V(0.6, 3.0, 11.2 - 0.8 * t), V(0.9, 3.2, 0), 48
end
local function ride(t: number): (Vector3, Vector3, number)
	return V(1.1 * sin(t * 7), 3.5 + 0.2 * sin(t * 11), 11.6 - 2.4 * t),
		V(0.2 * sin(t * 7), 5.0, 0),
		56 + 14 * t
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.2)
	return V(1.8 - 1.8 * s, 0.2 + 1.4 * s, 8 + 11 * s - 0.5 * t), V(0, 7.6 - 0.2 * s, 0), 60
end
local function home(t: number): (Vector3, Vector3, number)
	return V(0.8, 3.4, 13.2 - 0.6 * t), V(0.8, 3.9, 0), 50
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "yellowrooms",
	slot = "awakening",
	name = "This Way Out",
	line = "The lamps go out, one after the other. Something with horns comes round the corner. It squeaks.",
	set = "yellowrooms",
	tier = 5,
	seconds = 8.1,
	channels = { "main", "hair" },
	budget = { particles = 110, parts = 100, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFFE27A, 0.75), mix(c.tip, 0x5CE0E0, 0.9)
	c.main, c.second = mix(c.main, 0x45C8D8, 0.72), mix(c.second, 0xFF8CBC, 0.7)
	c.metal, c.glow = mix(c.metal, 0xFFE8A0, 0.6), mix(c.glow, 0xFFF0A0, 0.7)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0x1FA8BC, 0xFFE27A
	return new
end

local DOORS = {
	-- right, up, near, size, tone
	{ -12.5, 9.5, -7, 1.1, 1 },
	{ 12.8, 11.2, -8, 1.15, 2 },
	{ -9.4, 15.8, -12, 1.0, 3 },
	{ 9.8, 17.2, -13, 1.0, 5 },
	{ -15.8, 2.6, -6, 0.95, 6 },
	{ 15.6, 3.2, -6, 1.0, 4 },
}

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if film then 4 else 2, 1, 1)
	state.stars = kit:Spray(state.spot, {
		sprite = "star",
		n = if film then 44 else 12,
		life = if as == "flight" then { 0.3, 0.5 } else { 0.8, 1.7 },
		speed = if film then { 7, 20 } elseif as == "flight" then { 2, 5 } else { 4, 8 },
		size = {
			{ 0, 0 },
			{ 0.2, if film then 0.7 else 0.34 },
			{ 0.8, if film then 0.5 else 0.26 },
			{ 1, 0 },
		},
		colour = { 0xFFF6C0, 0xFFE27A, 0xFFFFFF, 0x9FE8F0 },
		drag = 1.4,
		spin = { -160, 160 },
	})
	state.wings = { Halls.wing(kit, 1), Halls.wing(kit, -1) }
	Toon.rest()
	if not film then
		state.door = Toon.flip(kit, { Halls.door(kit, 2, "shut"), Halls.door(kit, 2, "light") })
		return state
	end
	state.reel = Reel.new(kit, { HALL, SHADE, CHAIR, RIDE, BORN, HOME, { SHUT, DAY } })
	local rooms = {}
	for i = 1, 3 do
		rooms[i] = Halls.room(kit, i)
		Toon.rest()
	end
	state.rooms = Toon.flip(kit, rooms)
	state.walls = {}
	for i = 1, ARCHES do
		state.walls[i] = Toon.flip(kit, { Halls.arch(kit, true), Halls.arch(kit, false) })
		Toon.rest()
	end
	state.signs = { Halls.sign(kit, -1), Halls.sign(kit, 1) }
	state.shadow = Halls.shadow(kit)
	Toon.rest()
	local moods = {}
	for i, mood in { "smile", "happy", "oh", "open", "shy" } do
		moods[i] = Halls.chair(kit, mood)
		Toon.rest()
	end
	state.chair = Toon.flip(kit, moods)
	state.child = Toon.flip(kit, { Halls.chair(kit, "smile"), Halls.chair(kit, "happy") })
	state.speed = Halls.speed(kit)
	state.gate = Halls.gate(kit)
	Toon.rest()
	state.doors, state.riders = {}, {}
	for i, row in DOORS do
		state.doors[i] = Toon.flip(kit, {
			Halls.door(kit, row[5], "shut"),
			Halls.door(kit, row[5], "ajar"),
			Halls.door(kit, row[5], "light"),
		})
		Toon.rest()
	end
	for i = 1, 3 do
		state.riders[i] = Halls.rider(kit)
	end
	state.leaves = { Halls.leaf(kit, 1), Halls.leaf(kit, -1) }
	state.all = {
		state.wings,
		state.walls,
		state.signs,
		state.shadow,
		state.chair,
		state.child,
		state.speed,
		state.gate,
		state.doors,
		state.riders,
	}
	return state
end

local function wings(state: any, own: CFrame, size: number, t: number)
	-- Doors swing on their hinges.
	local beat = 0.15 * sin(t * 6)
	for i, wing in state.wings do
		local side = if i == 1 then 1 else -1
		if size > 0.03 then
			wing:Put(
				own * CFrame.new(-side * 0.3 * size, 0, 0) * CFrame.Angles(0, 0, side * (beat + 0.04)),
				V(size * (0.94 + 0.06 * cos(t * 6)), size, 0.3)
			)
		else
			wing:Hide()
		end
	end
end

local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local from, last = if flight then 0.3 else 0.45, if flight then 1.25 else 1.5
	local s = t - from
	local gone = 1 - into(at(t, last, last + 0.3))
	local own = Toon.upright(kit, kit.hero:Feet().Position)
	local up = if flight then 2.7 else 2.4
	kit:Put(state.spot, own * CFrame.new(0, up, 0))
	if s > 0.05 and not state.done then
		state.done = true
		state.stars:Burst(12)
	end
	local open = if s > 0 then max(min(pop(s, 0.5), 1.15), 0) * gone else 0
	wings(state, own * CFrame.new(0, up, 0.8), (if flight then 0.55 else 0.85) * open, t)
	-- A door behind her, and it opens.
	local size = (if t > 0.12 then min(pop(t - 0.12, 0.3), 1.1) else 0)
		* gone
		* (if flight then 0.95 else 1.7)
	if size > 0.03 then
		state.door:Show(
			if s > 0 then 2 else 1,
			own * CFrame.new(0, if flight then -0.4 else 0, 1.6),
			V(size, size, 0.3)
		)
	else
		state.door:Hide()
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
	local inside = t >= HALL and t < DAY

	-- Two doors before the picture.
	local close, open = 0.14, HALL
	if t > 2 then
		close, open = SHUT - 0.3, DAY
	end
	if t > close and t < open + 0.34 then
		local gap = if t < open
			then 1 - into(at(t, close, (if t < 2 then HALL else SHUT) - 0.06))
			else out3(at(t, open, open + 0.32))
		for i, leaf in state.leaves do
			local side = if i == 1 then 1 else -1
			reel:Over(leaf, side * 1.98 * gap, 0, 1, 0, 3)
		end
	else
		Reel.hide(state.leaves)
	end

	local riding = t >= RIDE and t < BORN
	local sky = t >= BORN and t < HOME
	local again = t >= HOME
	local dark = t > OUTS[3] and t < BOW
	state.rooms:Show(if not inside then 0 elseif sky then 3 elseif dark then 2 else 1, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	local s = t - BORN

	-- ─── She ───
	local x, up, z, turn = -0.9, 0, 0, 0
	local back = 0
	if t < SHADE then
		x = -0.9
		turn = if t < OUTS[1] then 12 * sin((t - HALL) * 6) else 0
	elseif t < CHAIR then
		x = -2.6 - 0.5 * soft(at(t, SHADE, CHAIR))
		turn = 14
		up = 0.04 * abs(sin(t * 60))
	elseif t < RIDE then
		x, turn = -1.9, 14
		-- On it.
		local e = at(t, UP, UP + 0.2)
		x += (2.0 + 1.9) * e
		up = 2.45 * e + 1.3 * sin(e * pi)
		back = e
	elseif riding then
		local e = (t - RIDE) * 7
		x, up = 0.5 * sin(e), 2.45 + 0.3 * abs(sin((t - RIDE) * 13))
		turn = 8 * sin(e)
		back = 1
	elseif sky then
		x = 0
		up = -9 + 11.4 * out3(at(s, 0, 0.42)) + 0.22 * sin(s * 2.8)
	else
		x = -1.8 - 0.7 * soft(at(t, AGAIN + 0.1, AGAIN + 0.3)) + 0.9 * soft(at(t, SMALL + 0.16, SMALL + 0.4))
		turn = if t > AGAIN then 12 else 0
	end
	Away.walk(hero, x, up, z + 0.3 * back, turn)
	Away.gaze(hero, if riding or sky or (again and t < AGAIN) then reel.eye else nil, 0.6, 4)

	-- ─── The rooms ───
	if not sky then
		for i, wall in state.walls do
			local depth = FIRST - STEP * (i - 1)
			local lit = true
			if riding then
				-- One room after the other.
				local e = t - RIDE
				local gone = 30 * e + 52 * e * e
				depth = FIRST - STEP * (i - 1) + gone
				depth = (depth - 9) % (STEP * ARCHES) + 9 - STEP * ARCHES
			elseif t < CHAIR + 0.1 then
				local own = OUTS[ARCHES - i]
				lit = if own then t < own else (if i == 1 then t < OUTS[3] else t < OUTS[1])
			elseif t < BOW then
				lit = i == 1
			end
			wall:Show(if lit then 1 else 2, spot(0, 0, depth), V(1, 1, 0.12))
		end
	else
		Reel.hide(state.walls)
	end
	if (t < SHADE or again) and not riding then
		for i, sign in state.signs do
			local side = if i == 1 then -1 else 1
			local swing = 0.05 * sin(t * 2.4 + i)
			sign:Put(spot(side * 5.6, 10.4, -4) * CFrame.Angles(0, 0, swing), V(1.15, 1.15, 0.3))
		end
	else
		Reel.hide(state.signs)
	end

	-- ─── What comes round the corner ───
	if t > SHADE and t < CHAIR then
		local e = out3(at(t, SHADE, CHAIR - 0.1))
		local wob = 0.05 * sin(t * 24)
		state.shadow:Put(
			spot(15 - 7.6 * e, 0.1, FIRST + 1.6) * CFrame.Angles(0, 0, wob),
			V(1.0 + 0.16 * e, 0.8 + 0.34 * e, 0.3)
		)
	elseif t > AGAIN and t < SMALL + 0.1 then
		local e = out3(at(t, AGAIN, SMALL))
		state.shadow:Put(
			spot(16 - 7 * e, 0.1, FIRST + 1.6) * CFrame.Angles(0, 0, 0.05 * sin(t * 24)),
			V(1.1, 1.1, 0.3)
		)
	else
		state.shadow:Hide()
	end

	-- ─── The chair ───
	if t > CHAIR - 0.02 and t < BORN then
		local cx, cy, mood, roll = 2.0, 0, 5, 0
		local w, h = 1, 1
		if t < BOW then
			local e = out3(at(t, CHAIR - 0.02, BOW - 0.04))
			cx = 8.5 - 6.5 * e
			roll = -0.12 * sin(e * pi)
		elseif t < UP then
			-- It makes itself small: please.
			mood = 1
			w, h = 1 + 0.08 * sin(at(t, BOW, UP) * pi), 1 - 0.2 * sin(at(t, BOW, UP) * pi)
		elseif t < RIDE then
			mood = 4
			w, h = Ease.squash(t - UP - 0.2, if t > UP + 0.2 then 0.22 else 0)
		else
			cx, cy, mood = x, 0.3 * abs(sin((t - RIDE) * 13)), 2
			roll = 0.08 * sin((t - RIDE) * 7)
		end
		state.chair:Show(
			mood,
			spot(cx, cy + 0.03, -0.5) * CFrame.Angles(0, 0, roll),
			V(1.16 * w, 1.16 * h, 0.3)
		)
	elseif sky then
		state.chair:Show(
			2,
			spot(0, up - 2.5, -0.4) * CFrame.Angles(0, 0, 0.1 * sin(s * 5)),
			V(1.16, 1.16, 0.3)
		)
	elseif again then
		local cx, mood, roll = 2.6, 2, 0.05 * sin(t * 9)
		if t > AGAIN then
			-- Behind her, quickly.
			cx = 2.6
				- 7.6 * soft(at(t, AGAIN + 0.08, AGAIN + 0.34))
				+ 0.4 * soft(at(t, SMALL + 0.16, SMALL + 0.4))
			mood = if t < SMALL + 0.16 then 3 else 5
			roll = if t < SMALL then 0.03 * sin(t * 50) else 0
		end
		state.chair:Show(mood, spot(cx, 0.03, -0.9) * CFrame.Angles(0, 0, roll), V(1.1, 1.1, 0.3))
	else
		state.chair:Hide()
	end
	if again and t > SMALL then
		local e = out3(at(t, SMALL, SMALL + 0.3))
		local hop = 0.35 * abs(sin(max(t - SMALL - 0.3, 0) * 12))
		state.child:Show(
			if t > SMALL + 0.3 then 2 else 1,
			spot(8.2 - 5.4 * e, 0.03 + hop, 0.6),
			V(0.52, 0.52, 0.3)
		)
	else
		state.child:Hide()
	end

	-- ─── Fast ───
	if riding then
		local e = at(t, RIDE, RIDE + 0.2)
		reel:Over(
			state.speed,
			0,
			0.05,
			V(2.6 - 0.3 * (t * 9 % 1), 1.7 - 0.2 * (t * 9 % 1), 0.1) * (1.4 - 0.4 * e),
			floor(t * 14) * 1.7,
			2
		)
	else
		state.speed:Hide()
	end

	-- ─── Every door there is ───
	if sky then
		local grow = min(pop(s, 0.5), 1.1)
		state.gate:Put(spot(0, 5.2, -15), V(7.4, 6.8, 0.3) * grow)
		wings(state, spot(0, up + 2.9, -0.7), if s > 0.1 then 1.36 * min(pop(s - 0.1, 0.55), 1.16) else 0, t)
		for i, door in state.doors do
			local row = DOORS[i]
			local e = s - 0.12 * i
			if e > 0 then
				local size = row[4] * min(pop(e, 0.4), 1.15) * 1.25
				-- Knock, a crack, light.
				local which = if e < 0.3 then 1 elseif e < 0.44 then 2 else 3
				door:Show(
					which,
					spot(row[1], row[2] - 3 + 0.35 * sin(s * 2 + i), row[3])
						* CFrame.Angles(0, 0, 0.09 * sin(s * 2.2 + i * 1.3)),
					V(size, size, 0.3)
				)
			else
				door:Hide()
			end
		end
		for i, rider in state.riders do
			local a = s * 1.3 - 0.4 - i * 0.42
			rider:Put(
				spot(11.5 * sin(a), 0.2 + 1.2 * abs(sin(s * 5 + i)) + 0.5 * i, 2.4)
					* CFrame.Angles(0, 0, 0.16 * sin(s * 5 + i)),
				V(1.05, 1.05, 0.3)
			)
		end
	else
		Reel.hide({ state.gate, state.wings, state.doors, state.riders })
	end

	kit:Put(state.spot, if sky then spot(0, up + 2.6, 0.4) else spot(2.8, 1.6, 0.8))
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			state.stars:Burst(if sky then 44 else 8)
		end
	end
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("o")
			s:Duck(0.08, 7)
			s:Aura(0)
		end,
	},
	Reel.sound(0.14, "slide"),
	Reel.sound(0.38, "thud"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "halls.hall", hall)
			s.hero:Pose("tiptoe")
			s.hero:Face("o")
			s:Sound("creak")
		end,
	},
	Reel.sound(OUTS[1], "clank"),
	{
		OUTS[2],
		function(s)
			s:Sound("clank")
			s.hero:Pose("caught")
			s.hero:Face("surprised")
		end,
	},
	Reel.sound(OUTS[3], "clank"),
	{
		SHADE,
		function(s)
			Away.camera(s, "halls.shade", shade)
			s:Sound("squeak")
			s:Sound("thunder")
			s:Shake(0.3)
			s.hero:Pose("hug")
			s.hero:Face("cry")
		end,
	},
	Reel.sound(SHADE + 0.24, "squeak"),
	Reel.sound(SHADE + 0.44, "squeak"),
	{
		CHAIR,
		function(s)
			Away.camera(s, "halls.chair", chair)
			s:Sound("roll")
			s:Sound("poof")
			s.hero:Face("squint")
		end,
	},
	{
		BOW,
		function(s)
			s:Sound("squeak")
			s:Sound("heart")
			s.hero:Pose("stand")
			s.hero:Face("smile")
		end,
	},
	Reel.sound(BORN - 1, "rise.yellowrooms"),
	{
		UP,
		function(s)
			s:Sound("jump")
			s.hero:Pose("hop")
			s.hero:Face("laugh")
		end,
	},
	{
		RIDE,
		function(s)
			Away.camera(s, "halls.ride", ride)
			s:Sound("whoosh")
			s:Shake(0.4)
			s:Lift(0.7, 0.4)
			s.hero:Pose("flare")
			s.hero:Face("laugh")
		end,
	},
	Reel.sound(RIDE + 0.3, "whoosh"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("fly")
			s.hero:Face("laugh")
			Away.camera(s, "halls.born", born)
			s:Flash(0xFFF4C0, 0.1, 0.35)
			s:Shake(0.7)
			s:Sound("awake.yellowrooms")
			s.state.want = 3
		end,
	},
	{
		BORN + 0.32,
		function(s)
			s.hero:Pose("float")
			s:Sound("unlock")
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, HOME - NAME - 0.05, 0.3)
			s.hero:Face("joy")
			s:Sound("cheer")
		end,
	},
	{
		HOME,
		function(s)
			Away.camera(s, "halls.home", home)
			s:Lift(0, 0.05)
			s.hero:Pose("royal")
			s.hero:Face("smug")
			s:Sound("close")
			s:Duck(0, 0.6)
		end,
	},
	{
		AGAIN,
		function(s)
			s:Sound("squeak")
			s:Sound("thunder")
			s.hero:Pose("caught")
			s.hero:Face("surprised")
		end,
	},
	{
		SMALL,
		function(s)
			s:Sound("squeak")
			s:Sound("plink")
			s.hero:Face("o")
		end,
	},
	{
		SMALL + 0.24,
		function(s)
			s:Sound("heart")
			s.hero:Pose("clasp")
			s.hero:Face("love")
			s.state.want = 2
		end,
	},
	Reel.sound(SHUT - 0.3, "slide"),
	Reel.sound(SHUT - 0.05, "thud"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("toggle")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.35, { "creak", "awake.yellowrooms" }),
	budget = { particles = 40, parts = 8, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "creak", "awake.yellowrooms" }),
	budget = { particles = 24, parts = 8, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
