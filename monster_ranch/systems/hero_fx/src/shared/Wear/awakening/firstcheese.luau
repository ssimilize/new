--!native
--[[
	One Small Bite. A moon, a flag, nobody for four hundred thousand kilometres. It is of cheese, so she takes a bite. While she
	chews, something rises behind the horizon as solemnly as an earth: two ears, then a mouse as big as a planet, and it has seen
	the bite. It is not angry; its stomach speaks. She gives it her piece. That is how a galaxy begins. Afterwards a crescent is
	left of the moon, and the mouse is asleep. Somewhere in all this floats a little one that never knows which way is up.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Cheese = require(Build.Cheese)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, exp, abs, min, max, pi, floor =
	math.sin, math.cos, math.exp, math.abs, math.min, math.max, math.pi, math.floor
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, PLANT, BITE, RISE, SEEN = 0.46, 0.72, 1.14, 1.7, 2.5
local BELLY, GIVE, EATEN, BORN, NAME = 2.78, 3.12, 3.55, 4.0, 4.75
local HOME, BURP, SHUT, DAY = 5.85, 6.38, 7.15, 7.3
local HILL, FAR = -10, -15.5 -- how far the horizon is, and who lives behind it

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function hall(t: number): (Vector3, Vector3, number)
	return V(-0.4 + 0.3 * t, 2.8, 13.6 - 0.7 * t), V(0.2, 4.4, 0), 50
end
local function bite(t: number): (Vector3, Vector3, number)
	return V(-1.7, 3.6, 7.6 - 0.5 * t), V(-1.4, 3.7, 0), 44
end
local function rise(t: number): (Vector3, Vector3, number)
	return V(0.2, 2.2, 14.4 + 0.5 * t), V(0.9, 5.2, 0), 52
end
local function seen(t: number): (Vector3, Vector3, number)
	local e = soft(at(t, GIVE - SEEN, EATEN - SEEN + 0.3))
	return V(-1.4 + 1.4 * e, 2.4 + 1.4 * e, 11.6 - 1.8 * e), V(0.9 + 0.7 * e, 4.8 + 1.0 * e, 0), 52
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.2)
	return V(-1.6 + 1.6 * s, 0.4 + 1.6 * s, 8.6 + 10.4 * s - 0.5 * t), V(0, 7.6 - 0.2 * s, 0), 60
end
local function home(t: number): (Vector3, Vector3, number)
	return V(0.8, 3.4, 15.2 - 0.6 * t), V(1.0, 3.5, 0), 52
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "firstcheese",
	slot = "awakening",
	name = "One Small Bite",
	line = "You take a bite of the moon. Behind the horizon, two ears go up.",
	set = "firstcheese",
	tier = 5,
	seconds = 8.1,
	channels = { "main", "hair" },
	budget = { particles = 110, parts = 95, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFFE27A, 0.8), mix(c.tip, 0xFF8AE0, 0.9)
	c.main, c.second = mix(c.main, 0xFFD65A, 0.75), mix(c.second, 0x7A54F0, 0.75)
	c.metal, c.glow = mix(c.metal, 0xFFF0C0, 0.6), mix(c.glow, 0xFF9AE8, 0.7)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0xF0A020, 0xFF9AE8
	return new
end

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
			{ 0.2, if film then 0.8 else 0.34 },
			{ 0.8, if film then 0.6 else 0.26 },
			{ 1, 0 },
		},
		colour = { 0xFFE58A, 0xFF9AE0, 0xFFFFFF, 0x9FD8FF },
		drag = 1.4,
		spin = { -160, 160 },
	})
	state.wings = { Cheese.wing(kit, 1), Cheese.wing(kit, -1) }
	Toon.rest()
	state.mate = Cheese.mate(kit, "happy", 0)
	Toon.rest()
	if not film then
		state.planet = Cheese.planet(kit, 1)
		return state
	end
	state.crumbs = kit:Spray(state.spot, {
		sprite = "crumb",
		n = 16,
		life = { 0.5, 1.1 },
		speed = { 2, 5 },
		size = { { 0, 0.1 }, { 0.2, 0.26 }, { 0.8, 0.22 }, { 1, 0 } },
		colour = { 0xFFCB3D, 0xFFE58A, 0xE8962A },
		from = "up",
		gravity = 3,
	})
	state.reel = Reel.new(kit, { HALL, BITE, RISE, SEEN, BORN, HOME, { SHUT, DAY } })
	local rooms = {}
	for i = 1, 3 do
		rooms[i] = Cheese.room(kit, i)
		Toon.rest()
	end
	state.rooms = Toon.flip(kit, rooms)
	local moods = {}
	for i, mood in { "look", "beg", "open", "love", "full", "oh" } do
		moods[i] = Cheese.giant(kit, mood)
		Toon.rest()
	end
	state.giant = Toon.flip(kit, moods)
	state.mitts, state.hill, state.flag = Cheese.mitts(kit), Cheese.hill(kit), Cheese.flag(kit)
	Toon.rest()
	state.holes = { Cheese.hole(kit), Cheese.hole(kit), Cheese.hole(kit) }
	state.piece, state.rest, state.earth = Cheese.piece(kit, 0), Cheese.rest(kit), Cheese.earth(kit)
	Toon.rest()
	state.galaxy = Cheese.galaxy(kit)
	state.ship = Toon.flip(kit, { Cheese.capsule(kit, "happy"), Cheese.capsule(kit, "oh") })
	Toon.rest()
	state.planets = { Cheese.planet(kit, 1), Cheese.planet(kit, 2), Cheese.planet(kit, 3) }
	Toon.rest()
	state.mates = {}
	for i = 1, 4 do
		state.mates[i] = Cheese.mate(kit, if i % 2 == 0 then "happy" else "open", 0)
	end
	state.nose = Cheese.nose(kit)
	state.all = {
		state.wings,
		state.mate,
		state.giant,
		state.mitts,
		state.hill,
		state.flag,
		state.holes,
		state.piece,
		state.rest,
		state.earth,
		state.ship,
		state.galaxy,
		state.planets,
		state.mates,
	}
	return state
end

local function wings(state: any, own: CFrame, size: number, t: number)
	-- They unfold: first narrow, then wide.
	local beat = 0.09 * sin(t * 4)
	for i, wing in state.wings do
		local side = if i == 1 then 1 else -1
		if size > 0.03 then
			wing:Put(
				own * CFrame.new(-side * 0.3 * size, 0, 0) * CFrame.Angles(0, 0, side * (beat + 0.05)),
				V(size, size, 0.3)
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
	-- A planet and the little one go round her.
	local size = (if s > 0.1 then min(pop(s - 0.1, 0.4), 1.12) else 0) * gone * (if flight then 0.6 else 1)
	local a = s * 4.2 + 0.6
	if size > 0.03 then
		local wide = if flight then 2.4 else 3.8
		state.planet:Put(
			own * CFrame.new(wide * cos(a), up + 1.4 + 0.9 * sin(a), -1.6 * sin(a)),
			V(0.8, 0.8, 0.3) * size
		)
		state.mate:Put(
			own
				* CFrame.new(-wide * cos(a), up + 1.4 - 0.9 * sin(a), 1.6 * sin(a))
				* CFrame.Angles(0, 0, pi + 0.3 * sin(t * 4))
				* CFrame.new(0, -1, 0),
			V(0.7, 0.7, 0.3) * size
		)
	else
		state.planet:Hide()
		state.mate:Hide()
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

	-- A nose comes to the glass.
	local touch = if t < 2 then { 0.12, HALL } else { SHUT - 0.34, DAY }
	if t > touch[1] and t < touch[2] + 0.26 then
		local e = at(t, touch[1], if t < 2 then HALL - 0.06 else SHUT)
		local size = 2.75 * out3(e)
		if t > touch[2] then
			size = 2.75 * (1 - into(at(t, touch[2], touch[2] + 0.26)))
		end
		reel:Over(state.nose, 0.05 * sin(t * 9), -0.2 * (1 - e), max(size, 0.02), 0.08 * sin(t * 7), 3)
	else
		state.nose:Hide()
	end

	local place = if t < BORN then 1 elseif t < HOME then 2 else 3
	state.rooms:Show(if inside then place else 0, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	local s = t - BORN

	-- ─── She ───
	local x, up, z, turn = -1.7, 0, 0, 0
	if t < BITE then
		up = 0.9 * max(0, sin(at(t, PLANT + 0.02, PLANT + 0.4) * pi)) * 0.35
		turn = 10
	elseif t < SEEN then
		x = -1.7
	elseif t < BORN then
		turn = 16
	elseif place == 2 then
		x = 0
		up = -8 + 10.2 * out3(at(s, 0, 0.42)) + 0.24 * sin(s * 2.6)
	else
		x, up, turn = -1.7, 0.16 * sin(t * 2) + 0.1, 6
	end
	Away.walk(hero, x, up, z, turn)
	Away.gaze(hero, if t < BORN and (t < BITE or t > SEEN) then nil else reel.eye, 0.6, 4)

	-- ─── The moon ───
	if place == 1 then
		state.hill:Put(spot(0, 2.1, HILL), V(1, 1, 0.3))
		for i, p in { { 4.4, 1.6, 1.3 }, { -6.2, -2.0, 1.7 }, { 1.4, -4.6, 0.9 } } do
			state.holes[i]:Put(
				reel.ground * CFrame.new(-p[1], 0.05, -p[2]) * CFrame.Angles(pi / 2, 0, 0),
				V(p[3], p[3], 0.3)
			)
		end
		state.earth:Put(spot(-9.4, 11.6, -13), V(1.7, 1.7, 0.3))
		state.ship:Show(if t < RISE + 0.35 then 1 else 2, spot(-8.6, 0.1, -4.4), V(1.0, 1.0, 0.3))
		-- The flag goes in; cheese gives a little.
		local e = at(t, PLANT - 0.2, PLANT)
		local wob = 0.2 * exp(-(t - PLANT) * 5) * sin((t - PLANT) * 26)
		state.flag:Put(
			spot(-5.3, 1.7 * (1 - e * e) - 0.25, 0.2)
				* CFrame.Angles(0, 0, if t > PLANT then wob else 0.12 * (1 - e)),
			V(1.12, 1.12, 0.3)
		)
	else
		Reel.hide({ state.hill, state.holes, state.earth, state.ship })
		if place == 3 then
			state.rest:Put(spot(0, 0.15 + 0.12 * sin(t * 2), -0.6), V(1.12, 1.12, 0.3))
			state.flag:Put(
				spot(-4.7, 1.5 + 0.12 * sin(t * 2), 0.1) * CFrame.Angles(0, 0, -0.12),
				V(0.9, 0.9, 0.3)
			)
		else
			state.rest:Hide()
			state.flag:Hide()
		end
	end

	-- ─── Her piece ───
	if t > BITE - 0.05 and t < EATEN then
		local px, py, pz, size, roll = x + 0.1, 2.55, 1.5, 0.62, 0.1 * sin(t * 5)
		if t < RISE then
			-- To the mouth and back, twice.
			py += 0.42 * abs(sin(at(t, BITE + 0.06, RISE - 0.06) * 2 * pi))
		elseif t > GIVE then
			local e = at(t, GIVE, EATEN)
			local q = soft(e)
			px, py, pz = px + (4.0 - px) * q, py + (5.3 - py) * q + 2.2 * sin(e * pi), 1.5 - 5.6 * q
			roll = 5 * e
			size = 0.8
		elseif t > SEEN then
			-- "This? Oh, this."
			px += 0.25 * at(t, BELLY, GIVE)
			py += 0.9 * soft(at(t, BELLY + 0.1, GIVE))
		end
		state.piece:Put(spot(px, py, pz) * CFrame.Angles(0, 0, roll), V(size, size, 0.3))
	else
		state.piece:Hide()
	end

	-- ─── The one behind the horizon ───
	if place == 1 and t > RISE then
		if t < SEEN then
			local e = soft(at(t, RISE, SEEN - 0.05))
			state.giant:Show(1, spot(4.2, -11 + 16.4 * e, FAR), V(4.3, 4.3, 0.3))
			state.mitts:Hide()
		else
			local which = 1
			local shake, low = 0, 0
			if t > BELLY and t < GIVE + 0.1 then
				which = 2
				shake = 0.12 * exp(-(t - BELLY) * 4) * sin((t - BELLY) * 60)
				low = 0.4 * soft(at(t, BELLY, GIVE))
			elseif t > GIVE + 0.1 and t < EATEN then
				which = 3
			elseif t > EATEN then
				which = if t < EATEN + 0.1 then 6 else 4
				low = -0.7 * abs(sin((t - EATEN) * 13))
			end
			local w, h = Ease.squash(t - EATEN, if t > EATEN then 0.12 else 0)
			state.giant:Show(
				which,
				spot(4.2 + shake, 6.6 - low, -5.4) * CFrame.Angles(0, 0, 0.05 * sin(t * 3)),
				V(2.75 * w, 2.75 * h, 0.3)
			)
			state.mitts:Put(spot(4.2, 2.0, -4.6), V(1.2, 1.2, 0.3))
		end
	elseif place == 2 then
		local e = min(pop(s - 0.12, 0.7), 1.1)
		if s > 0.12 then
			state.giant:Show(
				4,
				spot(0, 13.2 + 0.4 * sin(s * 6), -9) * CFrame.Angles(0, 0, 0.09 * sin(s * 6)),
				V(3.5 * e, 3.5 * e, 0.3)
			)
		else
			state.giant:Hide()
		end
		state.mitts:Hide()
	elseif place == 3 then
		local which = if t > BURP and t < BURP + 0.34 then 6 else 5
		local w, h = Ease.squash(t - BURP, if t > BURP then 0.2 else 0)
		if t < BURP then
			w = 1 + 0.03 * sin(t * 6)
			h = 1 + 0.03 * sin(t * 6)
		end
		state.giant:Show(
			which,
			spot(6.4, 5.2 + 0.2 * sin(t * 2 + 1), -7) * CFrame.Angles(0, 0, 0.22),
			V(2.5 * w, 2.5 * h, 0.3)
		)
		state.mitts:Hide()
	else
		state.giant:Hide()
		state.mitts:Hide()
	end

	-- ─── Heaven ───
	if place == 2 then
		local grow = out3(at(s, 0, 0.8))
		state.galaxy:Put(
			spot(0, 17.5, -30) * CFrame.Angles(0, 0, -s * 0.8 - 2.5 * grow),
			V(33, 33, 0.3) * (0.3 + 0.7 * grow)
		)
		wings(state, spot(0, up + 2.9, -0.7), if s > 0.1 then 1.36 * min(pop(s - 0.1, 0.55), 1.16) else 0, t)
		for i, planet in state.planets do
			local a = s * 1.5 + i * 2 * pi / 3
			local e = if s > 0.12 * i then min(pop(s - 0.12 * i, 0.5), 1.1) else 0
			if e > 0.03 then
				planet:Put(
					spot(12.6 * cos(a), 7.0 + 3.6 * sin(a), -2.5 - 4 * sin(a))
						* CFrame.Angles(0, 0, 0.16 * sin(s * 3 + i)),
					V(1.7, 1.7, 0.3) * e
				)
			else
				planet:Hide()
			end
		end
		-- Hand in hand, and the last one the wrong way up.
		for i, mate in state.mates do
			local a = s * 1.1 - 0.5 - i * 0.24
			local beat = abs(sin(s * 7 + i * 0.8))
			mate:Put(
				spot(9.4 * sin(a), 1.4 + 0.7 * beat - 1.6 * cos(a) * 0.4, 2.6)
					* CFrame.Angles(0, 0, if i == 4 then pi else 0.14 * sin(s * 7 + i))
					* CFrame.new(0, -1, 0),
				V(0.95, 0.95, 0.3)
			)
		end
	else
		Reel.hide({ state.galaxy, state.wings, state.planets, state.mates })
	end

	-- ─── Which way is up ───
	if place == 1 then
		local e = t - HALL
		state.mate:Put(
			spot(7.4 - 3.6 * e, 7.8 + 0.5 * sin(e * 1.6), -2.4)
				* CFrame.Angles(0, 0, pi - 0.5 + 0.55 * e)
				* CFrame.new(0, -1, 0),
			V(0.72, 0.72, 0.3)
		)
	elseif place == 3 and t > BURP then
		local e = t - BURP
		local size = min(pop(e, 0.2), 1.1)
		state.mate:Put(
			spot(5.4 - 4.6 * out3(at(e, 0, 0.7)), 4.4 + 2.8 * out3(at(e, 0, 0.7)) + 0.2 * sin(e * 5), 1.4)
				* CFrame.Angles(0, 0, pi + 5 * (1 - out3(at(e, 0, 0.7))))
				* CFrame.new(0, -1, 0),
			V(0.9, 0.9, 0.3) * size
		)
	else
		state.mate:Hide()
	end

	-- ─── Crumbs and stars ───
	kit:Put(
		state.spot,
		if t < RISE
			then spot(x + 0.1, 2.9, 1.6)
			elseif t < BORN then spot(4.0, 5.0, -4)
			elseif place == 2 then spot(0, up + 2.6, 0.4)
			else spot(5.0, 4.6, 0)
	)
	local beat = floor(at(t, BITE + 0.1, BITE + 0.62) * 2)
	if beat ~= state.beat then
		state.beat = beat
		if beat > 0 then
			state.crumbs:Burst(5)
		end
	end
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			state.stars:Burst(if place == 2 then 44 else 10)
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
	Reel.sound(0.14, "sniff"),
	Reel.sound(0.36, "honk"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "cheese.hall", hall)
			s.hero:Pose("reach")
			s.hero:Face("determined")
			s:Sound("breath")
		end,
	},
	{
		PLANT,
		function(s)
			s:Sound("thud")
			s:Sound("squeak")
			s:Shake(0.2)
			s.hero:Pose("royal")
			s.hero:Face("smug")
		end,
	},
	{
		BITE,
		function(s)
			Away.camera(s, "cheese.bite", bite)
			s.hero:Pose("clasp")
			s.hero:Face("happy")
		end,
	},
	Reel.sound(BITE + 0.14, "eat"),
	Reel.sound(BITE + 0.4, "eat"),
	{
		RISE,
		function(s)
			Away.camera(s, "cheese.rise", rise)
			s:Sound("proud")
			s:Lift(0.35, 0.5)
			s.hero:Face("joy")
		end,
	},
	{
		SEEN,
		function(s)
			Away.camera(s, "cheese.seen", seen)
			s:Lift(0, 0.05)
			s:Sound("surprised")
			s:Shake(0.25)
			s.hero:Pose("caught")
			s.hero:Face("surprised")
		end,
	},
	{
		BELLY,
		function(s)
			s:Sound("thunder")
			s:Shake(0.4)
			s.hero:Face("o")
		end,
	},
	Reel.sound(BORN - 1, "rise.firstcheese"),
	{
		GIVE,
		function(s)
			s:Sound("whoosh")
			s.hero:Pose("reach")
			s.hero:Face("smile")
		end,
	},
	{
		EATEN,
		function(s)
			s:Sound("gulp")
			s:Sound("heart")
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			s:Lift(0.8, 0.4)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("fly")
			s.hero:Face("laugh")
			Away.camera(s, "cheese.born", born)
			s:Flash(0xFFD8F8, 0.1, 0.35)
			s:Shake(0.7)
			s:Sound("awake.firstcheese")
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
			Away.title(s, HOME - NAME - 0.05, 0.4)
			s.hero:Face("joy")
			s:Sound("cheer")
		end,
	},
	{
		HOME,
		function(s)
			Away.camera(s, "cheese.home", home)
			s:Lift(0, 0.05)
			s.hero:Pose("royal")
			s.hero:Face("smug")
			s:Sound("snore")
		end,
	},
	{
		BURP,
		function(s)
			s:Sound("burp")
			s:Sound("pop")
			s:Shake(0.3)
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			s.state.want = 2
		end,
	},
	Reel.sound(SHUT - 0.34, "sniff"),
	Reel.sound(SHUT - 0.04, "honk"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("wave")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("land")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.35, { "unlock", "awake.firstcheese" }),
	budget = { particles = 40, parts = 8, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "unlock", "awake.firstcheese" }),
	budget = { particles = 24, parts = 8, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
