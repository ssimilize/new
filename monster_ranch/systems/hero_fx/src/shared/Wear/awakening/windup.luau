--!native
--[[
	Wound Up. The toy shop is closed, it is night. She stands on her drum like the others, and there is a key in her back. A
	mouse gives it one turn: she wakes, waves twice, tick, tick, and runs down. The mouse looks at us. Then it turns, and turns,
	and cannot stop; the needle climbs into the red, wheels begin to turn in the dark, and the needle falls off. Silence. A
	screw. Plink. Then the whole shop goes off: a merry-go-round comes out of the drum, with horses, with ducks, with the band,
	with confetti, and she is what it turns round. Until it has run down as well. The mouse has understood nothing: one more?
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)
local Tin = require(Build.Tin)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, exp, abs, floor, min, max, pi =
	math.sin, math.cos, math.rad, math.exp, math.abs, math.floor, math.min, math.max, math.pi
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, CLIMB, TURN, DOWN, IDEA, FAST = 0.46, 0.62, 0.95, 1.55, 1.72, 2.12
local RED, OFF, PING, BORN, NAME = 2.85, 3.12, 3.46, 4.0, 4.75
local SLOW, HOME, AGAIN, SHUT, DAY = 5.3, 5.85, 6.45, 7.15, 7.3
local TOP = 1.5 -- the drum she stands on
local BACK = V(-0.62, 2.35, 0.1) -- where the key goes in: right, up over the drum, near
local BEAT = 0.4 -- in the merry-go-round
local LIFT = 0.9 -- so much higher is the drum there

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function hall(t: number): (Vector3, Vector3, number)
	return V(-0.4 + 0.3 * t, 3.6, 13.4 - 0.7 * t), V(-0.4, 3.9, 0), 48
end
local function idea(t: number): (Vector3, Vector3, number)
	return V(-2.5, 4.4, 5.0 - 0.5 * t), V(-1.7, 4.2, 0), 46
end
local function fast(t: number): (Vector3, Vector3, number)
	return V(-0.2, 3.7, 12.6 - 2.4 * soft(at(t, 0, 1))), V(-0.1, 4.0, 0), 50
end
local function ping(t: number): (Vector3, Vector3, number)
	return V(0.9, 4.4, 7.6 - 1.2 * soft(at(t, 0, 0.55))), V(0.4, 4.3, 0), 46
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.4)
	return V(-1.6 + 1.0 * t, 3.4 - 0.6 * s, 7 + 11.4 * s - 0.6 * t), V(0, 4.4 + 2.1 * s, 0), 58
end
local function home(t: number): (Vector3, Vector3, number)
	return V(-0.4, 3.4, 13.8 - 0.5 * t), V(-0.4, 3.8, 0), 48
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "windup",
	slot = "awakening",
	name = "Wound Up",
	line = "A mouse finds the key in your back. One turn would have been enough.",
	set = "windup",
	tier = 5,
	seconds = 8.1,
	channels = { "main", "hair" },
	budget = { particles = 110, parts = 95, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFF7A4A, 0.7), mix(c.tip, 0xFFD25A, 0.85)
	c.main, c.second = mix(c.main, 0xF0484E, 0.75), mix(c.second, 0xFFF4DC, 0.7)
	c.metal, c.glow = mix(c.metal, 0xFFC23A, 0.85), mix(c.glow, 0xFFE27A, 0.7)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0x20B8C8, 0xFFD24A
	return new
end

local KINDS = { "bear", "duck", "cat" }

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0, gears = {}, rides = {}, band = {} }
	state.spot = kit:Point()
	state.spot.Size = V(if film then 5 else 2, 1, 2)
	state.paper = kit:Spray(state.spot, {
		sprite = "paper",
		n = if film then 60 else 14,
		life = if as == "flight" then { 0.3, 0.6 } else { 1.0, 1.9 },
		speed = if film then { 10, 24 } elseif as == "flight" then { 3, 6 } else { 5, 10 },
		size = {
			{ 0, 0.1 },
			{ 0.15, if film then 0.8 else 0.4 },
			{ 0.85, if film then 0.7 else 0.35 },
			{ 1, 0 },
		},
		colour = { 0xF0484E, 0x35C4CC, 0xFFC23A, 0xFFFFFF, 0xFF8AB0 },
		from = "up",
		gravity = 9,
		drag = 1.4,
		spin = { -260, 260 },
	})
	for i = 1, 3 do
		state.gears[i] = Tin.gear(kit, i)
	end
	for i = 1, if film then 6 else 2 do
		local kind = if i % 2 == 1 then "horse" else "duck"
		state.rides[i] = Toon.flip(kit, { Tin.ride(kit, kind, 1), Tin.ride(kit, kind, -1) })
		Toon.rest()
	end
	state.roof = Toon.flip(kit, { Tin.roof(kit, 1), Tin.roof(kit, 2) })
	Toon.rest()
	state.key = Tin.key(kit)
	if not film then
		return state
	end
	state.puff = kit:Spray(state.spot, {
		sprite = "puff",
		n = 20,
		life = { 0.4, 0.8 },
		speed = { 4, 10 },
		size = { { 0, 0.4 }, { 0.3, 1.5 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xCFE8FF },
		from = "ball",
		drag = 2.5,
	})
	state.reel = Reel.new(kit, { HALL, BORN, HOME, { SHUT, DAY } })
	state.rooms = Toon.flip(kit, { Tin.room(kit, 1), Tin.room(kit, 2) })
	Toon.rest()
	state.drum = Tin.drum(kit)
	for i, kind in KINDS do
		state.band[i] = Toon.flip(kit, {
			Tin.band(kit, kind, 1, "sleep"),
			Tin.band(kit, kind, 1, "oh"),
			Tin.band(kit, kind, 1, "happy"),
			Tin.band(kit, kind, 2, "happy"),
		})
		Toon.rest()
	end
	state.mouse = Toon.flip(kit, {
		Tin.mouse(kit, "stand"),
		Tin.mouse(kit, "push"),
		Tin.mouse(kit, "idea"),
		Tin.mouse(kit, "tired"),
	})
	state.gauge, state.needle, state.screw, state.spring =
		Tin.gauge(kit), Tin.needle(kit), Tin.screw(kit), Tin.spring(kit)
	state.sign = { Tin.sign(kit, "open"), Tin.sign(kit, "sleep") }
	state.all = {
		state.gears,
		state.rides,
		state.roof,
		state.key,
		state.drum,
		state.band,
		state.mouse,
		state.gauge,
		state.needle,
		state.screw,
		state.spring,
	}
	return state
end

-- The merry-go-round round a place: riders on an oval, the roof over them.
local function ride(state: any, own: CFrame, o: any)
	local many = #state.rides
	for i, one in state.rides do
		local a = i / many * 2 * pi + o.turn
		local x, z = o.wide * cos(a), o.deep * sin(a)
		-- In front they go to the right, behind her to the left.
		local side = if z > 0 then 1 else 2
		local bob = o.bob * sin(o.turn * 3 + i * 2.1)
		local s = o.size * (if i % 2 == 0 then 0.95 else 1.05)
		if s > 0.03 then
			-- The ring leans: low before her, high behind her, or they would hide her.
			one:Show(side, own * CFrame.new(-x, o.up + bob - o.lean * sin(a), -z), V(s, s, 0.3))
		else
			one:Hide()
		end
	end
	if o.roof > 0.03 then
		state.roof:Show(
			1 + floor(o.t * 4) % 2,
			own * CFrame.new(0, o.roofUp, o.roofBack or 0) * CFrame.Angles(0, 0, o.tilt or 0),
			V(o.roof, o.roof * (o.flat or 1), 0.3)
		)
	else
		state.roof:Hide()
	end
end

local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local from, last = if flight then 0.3 else 0.45, if flight then 1.25 else 1.5
	local s = t - from
	local gone = 1 - into(at(t, last, last + 0.3))
	local own = Toon.upright(kit, kit.hero:Feet().Position)
	kit:Put(state.spot, own * CFrame.new(0, 3.4, 0))
	if s > 0.05 and not state.done then
		state.done = true
		state.paper:Burst(14)
	end
	local up = if flight then 0.4 else 0
	local open = max(min(pop(s, 0.5), 1.15), 0) * gone
	if s <= 0 then
		open = 0
	end
	ride(state, own, {
		turn = t * 3.4,
		wide = if flight then 2.5 else 3.3,
		deep = if flight then 1.0 else 1.6,
		up = up + 1.7,
		bob = 0.3,
		lean = 0.9,
		size = (if flight then 0.55 else 0.8) * open,
		roof = (if flight then 0.55 else 0.82) * open,
		roofUp = up + (if flight then 4.9 else 5.0),
		t = t,
	})
	for i, gear in state.gears do
		local size = open * (if flight then 0.9 else 1.35) * (1.15 - 0.15 * i)
		if size > 0.03 then
			local x = if flight then (i - 2) * 1.5 else (i - 2) * 2.2
			gear:Put(
				own
					* CFrame.new(-x, up + (if i == 2 then 3.1 else 2.0), 2.2)
					* CFrame.Angles(0, 0, t * (if i == 2 then -5 else 4)),
				V(size, size, 0.3)
			)
		else
			gear:Hide()
		end
	end
	state.key:Hide()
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

	-- The board in the door falls over the picture, and shuts its eyes.
	local v
	if t < HALL then
		v = 3.4 * (1 - into(at(t, 0.1, 0.3))) + 0.12 * sin(min(at(t, 0.3, 0.4), 1) * pi)
	elseif t < CLIMB + 0.2 then
		v = 3.6 * into(at(t, HALL + 0.04, HALL + 0.32))
	elseif t > SHUT - 0.34 and t < DAY then
		v = 3.4 * (1 - into(at(t, SHUT - 0.32, SHUT - 0.12)))
			+ 0.12 * sin(min(at(t, SHUT - 0.12, SHUT - 0.02), 1) * pi)
	elseif t >= DAY then
		v = 3.6 * into(at(t, DAY + 0.06, DAY + 0.36))
	end
	if v and v < 3.35 then
		-- It shuts them when it has come, and at the end it wakes.
		local asleep = if t < 3 then t > 0.36 else t < SHUT + 0.08
		reel:Over(state.sign[if asleep then 2 else 1], 0, v, 1, 0, 3)
		state.sign[if asleep then 1 else 2]:Hide()
	else
		Reel.hide(state.sign)
	end

	local place = if t < BORN then 1 elseif t < HOME then 2 else 3
	state.rooms:Show(if not inside then 0 elseif place == 2 then 2 else 1, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	local s = t - BORN
	-- How fast the merry-go-round goes, and how far it is.
	local slow = max(s - (SLOW - BORN), 0)
	local pace = if slow > 0 then max(1 - slow / 0.62, 0) else 1
	local turned = if slow > 0 then (SLOW - BORN) + slow - slow * slow / 1.24 else max(s, 0)
	local beat = turned / BEAT
	local hit = exp(-(beat % 1) * 5) * (if s > 0.1 then pace else 0)

	-- ─── She ───
	local x, up, z, turn = 0, TOP, 0, -62
	if place == 1 then
		if t > TURN + 0.1 and t < DOWN then
			-- Tick, tick: a toy moves in steps.
			turn = -62 + 9 * (floor((t - TURN) * 11) % 3)
		elseif t > FAST and t < OFF then
			local wild = at(t, FAST, RED)
			turn = -62 + 7 * wild * sin(t * 70)
			x = 0.05 * wild * sin(t * 93)
			up = TOP + 0.09 * wild * abs(sin(t * 57))
		elseif t > OFF then
			turn = if t > PING - 0.1 then -20 else -62
		end
	elseif place == 2 then
		up = TOP + LIFT * min(out3(at(s, 0, 0.3)), 1) + 0.75 * abs(sin(beat * pi)) * pace
		turn = 26 * sin(beat * pi / 2) * pace
		x = 0
	else
		turn = -30
	end
	Away.walk(hero, x, up, z, turn)
	if place == 1 and t > OFF then
		Away.gaze(hero, if t > PING then reel.eye else nil, 0.6, 3.4)
	else
		Away.gaze(hero, nil)
	end

	-- ─── The drum ───
	local dw, dh = 1 + 0.05 * hit, 1 - 0.09 * hit
	if place == 2 then
		local grow = min(pop(s, 0.5), 1.1)
		state.drum:Put(
			spot(0, TOP + LIFT * out3(at(s, 0, 0.3)), -0.2),
			V((0.55 + 0.55 * grow) * dw, 0.55 + 0.45 * grow * dh, 0.3)
		)
	else
		state.drum:Put(spot(0, TOP, -0.2), V(0.55, 0.55, 0.3))
	end

	-- ─── The key and who turns it ───
	local wind = 0
	if place == 1 then
		wind = 2 * soft(at(t, TURN, TURN + 0.22)) * pi - 1.2 * at(t, TURN + 0.3, DOWN) * pi
		if t > FAST then
			local e = min(t, OFF) - FAST
			wind += 2 * pi * (1.5 * e + 5.2 * e * e)
		end
	elseif place == 3 then
		wind = pi * soft(at(t, AGAIN, AGAIN + 0.2))
	end
	local hole = spot(BACK.X, TOP + BACK.Y, BACK.Z)
	if place ~= 2 then
		local high = cos(wind)
		if abs(high) < 0.16 then
			high = 0.16
		end
		state.key:Put(hole, V(0.8, 0.8 * abs(high), 0.3))
	else
		state.key:Hide()
	end
	local tail = TOP + BACK.Y -- the height of the shaft
	if place == 1 and t > CLIMB then
		local which, mx, my, mz, roll = 1, -1.75, tail, 0.4, 0
		if t < TURN then
			-- Up, from behind the drum.
			local e = at(t, CLIMB, TURN - 0.04)
			mx, my = -3.6 + 1.85 * e, 0.4 + (tail - 0.4) * e + 1.1 * sin(e * pi)
			roll = -0.5 * (1 - e)
		elseif t < TURN + 0.26 then
			which, my = 2, tail - 0.9 + 0.45 * abs(cos(wind))
		elseif t < DOWN then
			which = 1
			my = tail + 0.12
		elseif t < FAST then
			which = 3
			my = tail + 0.12 + 0.3 * sin(min(at(t, IDEA + 0.05, IDEA + 0.22), 1) * pi)
		elseif t < OFF then
			-- It goes round with it.
			which = 2
			my = tail - 0.75 + 1.25 * sin(wind)
			mz = 0.4 + 0.9 * cos(wind)
			roll = -wind
		else
			local e = t - OFF
			which = 1
			my = tail + 0.12
			roll = 0.22 * exp(-e * 2) * sin(e * 13) -- it sees stars
		end
		local size = 0.72
		state.mouse:Show(which, spot(mx, my, mz) * CFrame.Angles(0, 0, roll), V(size, size, 0.3))
	elseif place == 2 then
		-- Dragged along by the last horse, waving.
		local a = turned * 2.6 + 0.6
		state.mouse:Show(
			3,
			spot(7.4 * cos(a) * 0.55, TOP + 0.4 + 0.5 * abs(sin(beat * pi)), 3.4)
				* CFrame.Angles(0, 0, 0.25 * sin(beat * pi)),
			V(1, 1, 0.3)
		)
	elseif place == 3 then
		local tired = t < AGAIN - 0.16
		local which = if tired then 4 elseif t > AGAIN + 0.24 then 3 else 2
		state.mouse:Show(
			which,
			spot(-1.8, tail + (if tired then 0.1 elseif which == 2 then -0.6 else 0.12), 0.4),
			V(0.72, 0.72, 0.3)
		)
	else
		state.mouse:Hide()
	end

	-- ─── How far it is wound up ───
	if place == 1 and t > FAST - 0.05 and t < BORN then
		local e = t - FAST
		local inn = min(pop(e + 0.05, 0.35), 1.12)
		local much = at(t, FAST + 0.05, OFF)
		local shake = 0.02 * much * sin(t * 88)
		reel:Over(state.gauge, 1.22 + shake, 0.42 + shake, 0.46 * inn, 0.05 * much * sin(t * 71), 1)
		if t < OFF then
			-- Card angles run with the clock.
			reel:Over(
				state.needle,
				1.22 + shake,
				0.42 + shake,
				0.46 * inn,
				rad(-120 + 245 * much ^ 1.35 + 5 * much * sin(t * 97)),
				2
			)
			state.spring:Hide()
		else
			local n = t - OFF
			-- The needle has had enough.
			reel:Over(state.needle, 1.22 + 0.5 * n, 0.42 + 1.5 * n - 5.2 * n * n, 0.46, 2.2 + 9 * n, 3)
			reel:Over(
				state.spring,
				1.22,
				0.42,
				0.34 * (1 + 0.4 * exp(-n * 5) * sin(n * 40)),
				0.35 + 0.2 * exp(-n * 4) * sin(n * 30),
				2
			)
		end
	else
		state.gauge:Hide()
		state.needle:Hide()
		state.spring:Hide()
	end

	-- ─── Wheels ───
	for i, gear in state.gears do
		local gx, gy, gz, size, spin = 0, 0, 0, 0, 0
		if place == 1 and t > FAST then
			local e = min(t, OFF) - FAST
			gx, gy = ({ 3.4, 5.6, 0.4 })[i], ({ 5.4, 2.6, 7.6 })[i]
			gz = -3.2
			size = ({ 2.3, 1.7, 1.8 })[i] * min(pop(t - FAST - 0.12 * i, 0.4), 1.1)
			spin = (if i == 1 then 1 else -1.35) * (1.2 * e + 5 * e * e)
		elseif place == 2 then
			gx = ({ 0, -7.2, 7.2 })[i]
			gy = ({ 5.4, 3.0, 3.0 })[i]
			gz = -7 + 0.4 * i
			size = ({ 5.6, 3.4, 3.4 })[i] * min(pop(s - 0.05 * i, 0.6), 1.12)
			spin = (if i == 1 then 1 else -1.6) * turned * 1.5
		end
		if size > 0.03 then
			gear:Put(spot(gx, gy, gz) * CFrame.Angles(0, 0, spin), V(size, size, 0.3))
		else
			gear:Hide()
		end
	end

	-- ─── Round and round ───
	if place == 2 then
		local open = min(pop(s - 0.06, 0.55), 1.12)
		ride(state, spot(0, 0, 0), {
			turn = turned * 2.6,
			wide = 7.8,
			deep = 4.6,
			up = 2.7,
			bob = 0.6 * pace,
			lean = 2.7,
			size = if s > 0.06 then 1.3 * open else 0,
			roof = if s > 0.02 then 1.62 * open else 0.02,
			roofUp = 1.6 + 7.4 * out3(at(s, 0, 0.4)) + 0.25 * hit,
			roofBack = 1,
			t = t,
		})
	elseif place == 3 then
		-- What is left of it: a roof that hangs askew, one horse on its side.
		Reel.hide({ state.rides })
		state.roof:Show(
			1,
			spot(0.15, TOP + 4.6, 0.9) * CFrame.Angles(0, 0, 0.2 + 0.03 * sin(t * 3)),
			V(0.4, 0.4, 0.3)
		)
		local one = state.rides[1]
		one:Show(1, spot(4.9, 0.9, -0.5) * CFrame.Angles(0, 0, 1.35), V(0.8, 0.8, 0.3))
	else
		Reel.hide({ state.rides, state.roof })
	end

	-- ─── The others ───
	for i, one in state.band do
		local bx, by, bz, size = ({ -5.6, 4.1, 6.3 })[i], 0, -0.6, 1.3
		local which, roll = 1, 0
		if place == 1 then
			if t > OFF then
				which = 2
			elseif t > FAST + 0.3 then
				by = 0.09 * abs(sin(t * 40 + i))
			end
		elseif place == 2 then
			bx, bz, size = ({ -4.4, 0, 4.4 })[i], 5.2, 1.35
			which = 3 + floor(beat * 2) % 2
			by = 0.35 * abs(sin(beat * pi + i * 0.4)) * pace
			local come = min(pop(s - 0.25 - 0.08 * i, 0.4), 1.15)
			size *= if s > 0.25 + 0.08 * i then come else 0.01
		else
			which = if t > AGAIN + 0.1 then 2 else 1
			-- They lie where they fell.
			bx, by, roll = ({ -6.0, 3.0, 6.6 })[i], ({ 0, 0.75, 0 })[i], ({ -0.12, -1.5, 0.1 })[i]
			bz = 0.6
		end
		one:Show(which, spot(bx, by, bz) * CFrame.Angles(0, 0, roll), V(size, size, 0.3))
	end

	-- ─── Ping ───
	if place == 1 and t > PING then
		local e = t - PING
		local px, py = 0.55 + 1.5 * e, TOP + 4.1 + 5.2 * e - 15 * e * e
		if e > 0.42 then
			py = TOP + 4.1 + 5.2 * 0.42 - 15 * 0.42 * 0.42 + 1.4 * (e - 0.42) - 9 * (e - 0.42) ^ 2
		end
		state.screw:Put(spot(px, py, 1) * CFrame.Angles(0, 0, e * 15), V(0.75, 0.75, 0.3))
	else
		state.screw:Hide()
	end

	kit:Put(state.spot, if place == 2 then spot(0, TOP + 1, 0) else spot(-1.4, tail, 0.6))
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			state.paper:Burst(60)
			state.puff:Burst(20)
		end
	end
end

local function pose(when: number, name: string, face: string?): any
	return {
		when,
		function(s)
			s.hero:Pose(name)
			if face then
				s.hero:Face(face)
			end
		end,
	}
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("wave")
			s.hero:Face("smile")
			s:Duck(0.12, 7)
			s:Sound("whoosh")
			s:Aura(0)
		end,
	},
	Reel.sound(0.3, "wood"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "tin.hall", hall)
			s.hero:Pose("still")
			s.hero:Face("sleepy")
			s:Sound("whoosh")
		end,
	},
	Reel.sound(CLIMB, "squeak"),
	{
		TURN,
		function(s)
			s:Sound("ratchet")
			s:Sound("creak")
			s.hero:Face("surprised")
		end,
	},
	pose(TURN + 0.22, "wave", "smile"),
	Reel.sound(TURN + 0.24, "tick"),
	Reel.sound(TURN + 0.36, "tick"),
	Reel.sound(TURN + 0.48, "tick"),
	{
		DOWN,
		function(s)
			s:Sound("deflate")
			s.hero:Pose("still")
			s.hero:Face("sleepy")
		end,
	},
	{
		IDEA,
		function(s)
			Away.camera(s, "tin.idea", idea)
			s:Sound("ding")
			s:Sound("giggle")
		end,
	},
	{
		FAST,
		function(s)
			Away.camera(s, "tin.fast", fast)
			s:Sound("ratchet")
			s:Sound("rewind")
			s.hero:Pose("brace")
			s.hero:Face("surprised")
		end,
	},
	Reel.sound(FAST + 0.3, "ratchet"),
	{
		RED - 0.2,
		function(s)
			s:Sound("ratchet")
			s:Sound("alarm")
			s:Shake(0.4)
			s.hero:Face("squeeze")
		end,
	},
	Reel.sound(BORN - 1, "rise.windup"),
	{
		OFF,
		function(s)
			s:Sound("bump")
			s:Duck(0, 0.8)
			s.hero:Pose("stand")
			s.hero:Face("o")
		end,
	},
	{
		PING - 0.12,
		function(s)
			Away.camera(s, "tin.ping", ping)
		end,
	},
	{
		PING,
		function(s)
			s:Sound("plink")
			s.hero:Face("surprised")
		end,
	},
	Reel.sound(PING + 0.42, "plink"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			Away.camera(s, "tin.born", born)
			s:Flash(0xFFF4DC, 0.1, 0.35)
			s:Shake(0.7)
			s:Lift(0.7, 0.2)
			s:Sound("awake.windup")
			s.state.want = 2
		end,
	},
	Reel.sound(BORN + BEAT, "thud"),
	Reel.sound(BORN + BEAT * 1.5, "bell"),
	{
		NAME,
		function(s)
			Away.title(s, HOME - NAME - 0.05, 0.4)
			s.hero:Pose("royal")
			s:Sound("cheer")
			s:Sound("thud")
		end,
	},
	pose(NAME + 0.3, "cheer", "joy"),
	{
		SLOW,
		function(s)
			s:Sound("deflate")
			s.hero:Face("dizzy")
		end,
	},
	{
		HOME,
		function(s)
			Away.camera(s, "tin.home", home)
			s:Lift(0, 0.05)
			s.hero:Pose("still")
			s.hero:Face("dizzy")
			s:Sound("clank")
		end,
	},
	Reel.sound(HOME + 0.16, "wood"),
	{
		AGAIN,
		function(s)
			s:Sound("ratchet")
			s.hero:Pose("caught")
			s.hero:Face("surprised")
		end,
	},
	Reel.sound(AGAIN + 0.22, "giggle"),
	Reel.sound(SHUT - 0.14, "wood"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("wave")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("bell")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.35, { "ratchet", "awake.windup" }),
	budget = { particles = 40, parts = 20, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "ratchet", "awake.windup" }),
	budget = { particles = 24, parts = 20, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
