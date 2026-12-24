--!native
--[[
	After Closing Time. A museum by night: she stands on a plinth between a cat, a bear and a duck, all of marble, all very
	dignified. The guard goes by with his torch. The light is gone, and the hats come on. The light is back! Everybody stands as
	he stood last. The guard comes close, nose to nose. Of all moments, a pigeon sits down on her head. She must not. She does:
	the sneeze blows the roof off. There is gold in all the cracks, a lion wakes up, a hand lifts her out of the house.
	Afterwards a second torch goes by, and there is one statue more than before. It has a moustache.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Marble = require(Build.Marble)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, exp, abs, min, max, pi, floor =
	math.sin, math.cos, math.exp, math.abs, math.min, math.max, math.pi, math.floor
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, DARK, BACK, NOSE, BIRD = 0.46, 1.16, 1.86, 2.3, 2.62
local MUST, ACHOO = 3.04, 3.56
local BORN, NAME = 4.0, 4.75
local HOME, LIGHT, PAST, SHUT, DAY = 5.85, 6.0, 6.62, 7.15, 7.3
local HIGH = 1.5 -- the plinth

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function hall(t: number): (Vector3, Vector3, number)
	return V(0.6 - 0.3 * t, 3.8, 18.4 - 1.0 * t), V(0.2, 4.7, 0), 50
end
local function nose(t: number): (Vector3, Vector3, number)
	return V(1.1, 4.5, 9.6 - 0.9 * t), V(1.1, 5.0, 0), 46
end
local function must(t: number): (Vector3, Vector3, number)
	return V(0.7, 4.6, 8.4 - 1.6 * t), V(0.7, 5.3, 0), 44
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.2)
	return V(1.8 - 1.8 * s, 0.2 + 1.3 * s, 8 + 11 * s - 0.5 * t), V(0, 7.6 - 0.2 * s, 0), 60
end
local function home(t: number): (Vector3, Vector3, number)
	return V(0.6, 3.8, 18.2 - 0.6 * t), V(0.4, 4.6, 0), 50
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "laurel",
	slot = "awakening",
	name = "After Closing Time",
	line = "When the guard has gone by, the statues put their hats on. Then he comes back. Do not sneeze now.",
	set = "laurel",
	tier = 5,
	seconds = 8.1,
	channels = { "main", "hair" },
	budget = { particles = 120, parts = 100, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFFC83A, 0.85), mix(c.tip, 0xFFF2C0, 0.9)
	c.main, c.second = mix(c.main, 0xFFF6E8, 0.6), mix(c.second, 0xFFB82E, 0.75)
	c.metal, c.glow = mix(c.metal, 0xFFD86A, 0.7), mix(c.glow, 0xFFE27A, 0.8)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0xE89A12, 0xFFF0A0
	return new
end

local WHO = { { "cat", -4.9, -0.6 }, { "bear", 6.6, -0.8 }, { "duck", 11, -1.6 } }
-- In the dark, before the picture: across, up, kind, how large, when they blink.
local EYES = {
	{ -1.1, 0.34, 1, 1.0, 0 },
	{ 0.9, 0.46, 2, 1.2, 0.05 },
	{ 0.2, -0.36, 3, 0.8, 0.1 },
	{ -0.5, -0.62, 1, 0.6, 0.16 },
	{ 1.36, -0.44, 1, 1.5, 0.12 },
}
local BIRDS = { { -9, 12.6, 0.4 }, { 8.6, 14.2, 1.3 }, { -5, 16.4, 2.1 }, { 12.4, 9.4, 3.0 } }

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if film then 4 else 2, 1, 1)
	state.leaves = kit:Spray(state.spot, {
		sprite = "petal",
		n = if film then 44 else 12,
		life = if as == "flight" then { 0.3, 0.5 } else { 0.9, 1.8 },
		speed = if film then { 7, 20 } elseif as == "flight" then { 2, 5 } else { 4, 8 },
		size = {
			{ 0, 0 },
			{ 0.2, if film then 0.8 else 0.34 },
			{ 0.8, if film then 0.6 else 0.26 },
			{ 1, 0 },
		},
		colour = { 0xFFC83A, 0xFFEB9A, 0xC4851C, 0xFFFFFF },
		drag = 1.4,
		spin = { -200, 200 },
	})
	state.wings = {
		Toon.flip(kit, { Marble.wing(kit, 1, 1), Marble.wing(kit, 1, 2) }),
		Toon.flip(kit, { Marble.wing(kit, -1, 1), Marble.wing(kit, -1, 2) }),
	}
	Toon.rest()
	if not film then
		state.wreath = Marble.wreath(kit)
		return state
	end
	state.shards = kit:Spray(state.spot, {
		sprite = "shard",
		n = 24,
		life = { 0.5, 1.0 },
		speed = { 8, 20 },
		size = { { 0, 0.8 }, { 0.7, 0.6 }, { 1, 0 } },
		colour = { 0xF3F0EE, 0xD2CEDC, 0xFFC83A },
		gravity = 18,
		drag = 0.8,
		spin = { -300, 300 },
	})
	state.reel = Reel.new(kit, { HALL, NOSE, MUST, BORN, HOME, { SHUT, DAY } })
	state.rooms = Toon.flip(kit, { Marble.room(kit, 1), Marble.room(kit, 2) })
	Toon.rest()
	state.beam = Marble.beam(kit)
	state.ball = Marble.ball(kit)
	state.glints = {}
	for i = 1, 8 do
		state.glints[i] = Marble.glint(kit, 1 + i % 4)
	end
	state.plinths = { Marble.plinth(kit), Marble.plinth(kit) }
	state.statues = {}
	for i, row in WHO do
		local poses = {}
		for q, pose in { "noble", "dance", "dance2", "caught" } do
			poses[q] = Marble.statue(kit, row[1], pose)
			Toon.rest()
		end
		state.statues[i] = Toon.flip(kit, poses)
	end
	local ways = {}
	for i, how in { 1, 2, "nose", "still", "party", "party2" } do
		ways[i] = Marble.guard(kit, how)
		Toon.rest()
	end
	state.guard = Toon.flip(kit, ways)
	state.lion = Toon.flip(kit, { Marble.lion(kit, false), Marble.lion(kit, true) })
	Toon.rest()
	state.hands = { Marble.hand(kit, "back"), Marble.hand(kit, "front") }
	state.bird = Toon.flip(kit, {
		Marble.pigeon(kit, "fly"),
		Marble.pigeon(kit, "fly2"),
		Marble.pigeon(kit, "sit"),
		Marble.pigeon(kit, "oh"),
	})
	state.birds = {}
	for i = 1, #BIRDS do
		state.birds[i] = Toon.flip(kit, { Marble.pigeon(kit, "fly"), Marble.pigeon(kit, "fly2") })
	end
	Toon.rest()
	state.night = Marble.night(kit)
	state.eyes = {}
	for i, row in EYES do
		state.eyes[i] = { Marble.eyes(kit, row[3], true), Marble.eyes(kit, row[3], false) }
	end
	state.all = {
		state.wings,
		state.ball,
		state.glints,
		state.beam,
		state.plinths,
		state.statues,
		state.guard,
		state.lion,
		state.hands,
		state.bird,
		state.birds,
	}
	return state
end

local function wings(state: any, own: CFrame, size: number, t: number)
	local step = 1 + floor(t * 5) % 2
	for i, wing in state.wings do
		local side = if i == 1 then 1 else -1
		if size > 0.03 then
			local beat = 0.1 * sin(t * 4.4)
			wing:Show(
				step,
				own * CFrame.new(-side * 0.3 * size, 0, 0) * CFrame.Angles(0, 0, side * beat),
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
	local up = if flight then 2.6 else 2.4
	kit:Put(state.spot, own * CFrame.new(0, up, 0))
	if s > 0.05 and not state.done then
		state.done = true
		state.leaves:Burst(12)
	end
	local open = if s > 0 then max(min(pop(s, 0.5), 1.15), 0) * gone else 0
	wings(state, own * CFrame.new(0, up + 0.1, 0.8), (if flight then 0.5 else 0.8) * open, t)
	-- And a wreath round all of it.
	local size = (if s > -0.14 then min(pop(s + 0.14, 0.35), 1.12) else 0)
		* gone
		* (if flight then 2.0 else 3.4)
	if size > 0.03 then
		state.wreath:Put(
			own * CFrame.new(0, up + 0.5, 1.5) * CFrame.Angles(0, 0, 0.06 * sin(t * 5)),
			V(size, size, 0.3)
		)
	else
		state.wreath:Hide()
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

	-- The light goes out. Somebody is there.
	local start, stop = if t < 2 then 0.14 else SHUT - 0.02, if t < 2 then HALL + 0.1 else DAY + 0.12
	if t > start and t < stop then
		reel:Over(state.night, 0, 0, 1, 0, 2)
		for i, eyes in state.eyes do
			local row = EYES[i]
			local e = t - start - 0.04 - row[5] * 0.6
			local size = 1.7 * row[4] * min(pop(e, 1.6), 1.1)
			local blink = (e > 0.17 and e < 0.22) or t > stop - 0.05
			for q, thing in eyes do
				if e > 0 and size > 0.05 and (q == 2) == blink then
					reel:Over(thing, row[1], row[2], size, 0, 3)
				else
					thing:Hide()
				end
			end
		end
	else
		state.night:Hide()
		Reel.hide(state.eyes)
	end

	local sky = t >= BORN and t < HOME
	local after = t >= HOME
	state.rooms:Show(if not inside then 0 elseif sky then 2 else 1, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	local s = t - BORN
	-- Between two rounds.
	local party = (t >= DARK and t < BACK) or (after and (t < LIGHT + 0.06 or t > PAST))
	local step = 1 + floor(t * 7) % 2

	-- ─── She ───
	local up, turn = HIGH, 0
	if sky then
		up = -9 + 11.6 * out3(at(s, 0, 0.42)) + 0.24 * sin(s * 2.8)
	elseif party then
		up = HIGH + 0.3 * abs(sin(t * 11))
		turn = 14 * sin(t * 11)
	elseif t > MUST and t < ACHOO then
		up = HIGH + 0.03 * sin(t * 70)
	end
	Away.walk(hero, 0, up, 0, turn)
	Away.gaze(hero, if sky then reel.eye else nil, 0.6, 4)
	if not sky then
		state.plinths[1]:Put(spot(0, 0, 0.2), V(1, 1, 0.3))
	else
		state.plinths[1]:Hide()
	end

	-- ─── The others ───
	for i, statue in state.statues do
		local row = WHO[i]
		if sky then
			-- They have come along.
			local e = s - 0.18 - 0.1 * i
			local x = ({ -7.6, 7.8, 12.6 })[i]
			if e > 0 then
				statue:Show(
					2 + floor(s * 7 + i) % 2,
					spot(x, -5 + 4.4 * out3(at(e, 0, 0.35)) + 0.5 * abs(sin(s * 6 + i)), 0.6),
					V(1.1, 1.1, 0.3)
				)
			else
				statue:Hide()
			end
		else
			local how, y, roll = 1, 0, 0
			if party then
				how = 2 + (step + i) % 2
				roll = 0.05 * sin(t * 11 + i)
			elseif t >= BACK and t < BORN or after then
				how = 4
				-- Almost.
				local e = t - (if after then LIGHT else BACK)
				roll = if e > 0 and e < 0.4 then 0.07 * exp(-e * 8) * sin(e * 44) else 0
			end
			if t > MUST and t < BORN then
				y = 0.05 * abs(sin(t * 50 + i))
			end
			statue:Show(how, spot(row[2], y, row[3]) * CFrame.Angles(0, 0, roll), V(1.04, 1.04, 0.3))
		end
	end

	-- ─── He with the light ───
	local gx, gz, how, lit = 0, 1.4, 1, true
	if t < BACK then
		-- From right to left, and out.
		gx = 12.5 - 25 * at(t, HALL - 0.16, DARK + 0.12)
		how = step
	elseif t < NOSE then
		-- He heard something.
		gx = 10.4 - 6.4 * soft(at(t, BACK - 0.02, NOSE - 0.04))
		how = step
	elseif t < BORN then
		gx, gz, how = 3.5 - 0.35 * soft(at(t, NOSE, NOSE + 0.24)), 1.2, 3
		if t > ACHOO then
			gx += 14 * into(at(t, ACHOO + 0.04, BORN))
		end
	elseif sky then
		gx, gz, how, lit = -11.8, 1.4, 4 + step, false
	else
		-- One more than before.
		gx, gz, lit = -9.6, -0.8, false
		how = if party then 4 + step else 4
	end
	local gy = 0
	if after then
		state.plinths[2]:Put(spot(gx, 0, gz - 0.1), V(0.86, 1, 0.3))
		gy = 1.5
	else
		state.plinths[2]:Hide()
	end
	if sky then
		gy = -5 + 5 * out3(at(s, 0.3, 0.65)) + 0.6 * abs(sin(s * 6))
	end
	if t < DARK + 0.12 or t > BACK - 0.02 then
		local spin = if t > ACHOO and t < BORN then -7 * (t - ACHOO) else 0
		local tall = 1.5
		if t >= NOSE and t < BORN then
			-- On his toes: she stands higher.
			gy = 1.0
		end
		state.guard:Show(how, spot(gx, gy, gz) * CFrame.Angles(0, 0, spin), V(tall, tall, 0.3))
	else
		state.guard:Hide()
	end
	if after and t > LIGHT and t < PAST then
		-- The next one is on duty: one sees only the light.
		local e = at(t, LIGHT, PAST)
		state.beam:Put(spot(24 - 24 * e, 2.6, -2.4), V(1.3, 1.5, 0.2))
	elseif lit and t < ACHOO and (t < DARK + 0.06 or t > BACK - 0.02) then
		state.beam:Put(
			spot(gx - 2.2, 2.3 + gy, -2.4) * CFrame.Angles(0, 0, 0.03 * sin(t * 7)),
			V(1.1, 1.3, 0.2)
		)
	else
		state.beam:Hide()
	end

	-- ─── Of all moments ───
	if t > BIRD - 0.3 and t < BORN then
		local e = at(t, BIRD - 0.3, BIRD)
		local which = if t < BIRD then 1 + floor(t * 16) % 2 elseif t < MUST + 0.1 then 3 else 4
		local bx, by = -3.4 * (1 - e), HIGH + 5.5 + 2.4 * (1 - e) ^ 2
		if t > MUST then
			by += 0.05 * sin(t * 70)
		end
		if t > ACHOO then
			local q = at(t, ACHOO, BORN)
			which, bx, by = 1 + floor(t * 20) % 2, -6 * q, by + 4 * q
		end
		state.bird:Show(which, spot(bx, by, 0.7), V(1.0, 1.0, 0.3))
	else
		state.bird:Hide()
	end

	-- ─── Music ───
	local ball = if t < 2
		then out3(at(t, DARK, DARK + 0.2)) * (1 - into(at(t, BACK - 0.06, BACK + 0.06)))
		elseif t < HOME then 0
		elseif t < PAST then 1 - into(at(t, LIGHT - 0.02, LIGHT + 0.1))
		else out3(at(t, PAST, PAST + 0.2))
	if ball > 0.02 then
		state.ball:Put(
			spot(0.2, 16.4 - 6.2 * ball, -2) * CFrame.Angles(0, 0, 0.08 * sin(t * 6)),
			V(1.5, 1.5, 0.3)
		)
	else
		state.ball:Hide()
	end
	for i, glint in state.glints do
		if ball > 0.5 then
			local a = t * 2.6 + i * pi / 4
			glint:Put(
				spot(19 * sin(a), 6.6 + 4.6 * sin(a * 1.7 + i), -11) * CFrame.Angles(0, 0, 0.4 * sin(a)),
				V(2.0 + 0.5 * (i % 3), 2.0 + 0.5 * (i % 3), 0.1)
			)
		else
			glint:Hide()
		end
	end

	-- ─── Gold ───
	if sky then
		wings(state, spot(0, up + 2.9, -0.8), if s > 0.08 then 1.7 * min(pop(s - 0.08, 0.55), 1.16) else 0, t)
		local grow = min(pop(s, 0.5), 1.1)
		state.lion:Show(
			if s < 0.34 then 1 else 2,
			spot(0, 20.4, -14) * CFrame.Angles(0, 0, 0.02 * sin(s * 5)),
			V(3.7, 3.7, 0.2) * grow
		)

		state.hands[1]:Put(spot(0, up - 0.3, -0.9), V(1.05, 1.05, 0.3))
		state.hands[2]:Put(spot(0, up - 0.1, 1.2), V(1.05, 1.05, 0.3))
		for i, bird in state.birds do
			local row = BIRDS[i]
			local e = s - 0.2 - 0.1 * i
			if e > 0 then
				local a = s * 1.6 + row[3]
				bird:Show(
					1 + floor(s * 11 + i) % 2,
					spot(row[1] + 1.6 * sin(a), row[2] + 1.0 * cos(a * 1.3), -2)
						* CFrame.Angles(0, 0, 0.14 * sin(a)),
					V(1.5, 1.5, 0.3) * min(pop(e, 0.3), 1.1)
				)
			else
				bird:Hide()
			end
		end
	else
		Reel.hide({ state.wings, state.lion, state.hands, state.birds })
	end

	kit:Put(state.spot, if sky then spot(0, up + 2.6, 0.4) else spot(0, HIGH + 3.4, 1.2))
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			if sky then
				state.leaves:Burst(44)
			else
				state.shards:Burst(20)
			end
		end
	end
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("smile")
			s:Duck(0.08, 7)
			s:Aura(0)
		end,
	},
	Reel.sound(0.14, "toggle"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "marble.hall", hall)
			s.hero:Pose("royal")
			s.hero:Face("calm")
			s:Sound("wind")
		end,
	},
	{
		DARK,
		function(s)
			s:Sound("cheer")
			s:Sound("pop")
			s.hero:Pose("cheer")
			s.hero:Face("joy")
		end,
	},
	{
		BACK,
		function(s)
			s:Sound("record")
			s.hero:Pose("still")
			s.hero:Face("surprised")
		end,
	},
	{
		NOSE,
		function(s)
			Away.camera(s, "marble.nose", nose)
			s:Sound("near")
			s.hero:Pose("still")
			s.hero:Face("neutral")
		end,
	},
	Reel.sound(BIRD - 0.2, "flap"),
	{
		BIRD,
		function(s)
			s:Sound("purr")
			s.hero:Face("o")
		end,
	},
	Reel.sound(BORN - 1, "rise.laurel"),
	{
		MUST,
		function(s)
			Away.camera(s, "marble.must", must)
			s:Sound("sniff")
			s:Shake(0.1)
			s.hero:Face("squint")
		end,
	},
	{
		MUST + 0.26,
		function(s)
			s.hero:Face("effort")
		end,
	},
	{
		ACHOO,
		function(s)
			s:Sound("sneeze")
			s:Sound("crack")
			s:Shake(0.8)
			s:Lift(0.6, 0.3)
			s.hero:Pose("dive")
			s.hero:Face("shout")
			s.state.want = 1
		end,
	},
	Reel.sound(ACHOO + 0.2, "shatter"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("float")
			s.hero:Face("laugh")
			Away.camera(s, "marble.born", born)
			s:Flash(0xFFE8A0, 0.1, 0.35)
			s:Shake(0.7)
			s:Sound("awake.laurel")
			s.state.want = 3
		end,
	},
	Reel.sound(BORN + 0.34, "thunder"),
	{
		NAME,
		function(s)
			Away.title(s, HOME - NAME - 0.05, 0.3)
			s.hero:Pose("onward")
			s.hero:Face("joy")
			s:Sound("cheer")
		end,
	},
	{
		HOME,
		function(s)
			Away.camera(s, "marble.home", home)
			s:Lift(0, 0.05)
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			s:Sound("cheer")
			s:Duck(0, 0.6)
		end,
	},
	{
		LIGHT + 0.06,
		function(s)
			s:Sound("record")
			s.hero:Pose("still")
			s.hero:Face("neutral")
		end,
	},
	{
		PAST,
		function(s)
			s:Sound("giggle")
			s.hero:Pose("cheer")
			s.hero:Face("wink")
		end,
	},
	Reel.sound(SHUT, "toggle"),
	{
		DAY + 0.02,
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
	rows = Reel.short(0.35, { "crack", "awake.laurel" }),
	budget = { particles = 40, parts = 8, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "crack", "awake.laurel" }),
	budget = { particles = 24, parts = 8, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
