--!native
--[[
	Take Two. The picture closes to a dot and opens in a street that is only fronts, all of it black and white. The front of a house
	falls on her; she stands where the window is, and looks at us. A piano comes down beside her. A cream pie comes; she steps
	aside; the piano does not. Then a locomotive. The film stops, slips, and runs back: locomotive, pie, piano, the house stands up again.
	Second take, and this time everything at once: she dances through the window, over the piano, under the pie, and up on the
	locomotive, and its lamp makes the whole street warm. The lamp goes out, one circle of light is left, it closes to a
	dot on her nose.
	What stays: a disc behind her with twelve cats on it. It turns one picture at a time, so they run.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Nitrate = require(Build.Nitrate)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, min, max, floor, pi =
	math.sin, math.cos, math.exp, math.min, math.max, math.floor, math.pi
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop

-- First take: when each of them comes.
local HALL, HOUSE, PIANO, PIE, TRAIN = 0.34, 0.62, 1.52, 2.0, 2.44
local STOP, BACK, AGAIN = 2.96, 3.28, 3.84
-- Second take.
local HOUSE2, PIANO2, PIE2, TRAIN2 = 3.96, 4.3, 4.62, 4.86
local BORN, NAME, SHUT, DOT, DAY, END = 5.4, 5.56, 6.62, 7.0, 7.3, 7.8
local HINGE = Nitrate.WINDOW[2]
local PIANOX, ASIDE = 5.4, -3.2
local ROOF = 6.7 -- where she stands on the locomotive
local TRAINX = 0

local function street(t: number): (Vector3, Vector3, number)
	return V(1.2 - 0.5 * t, 4.6, 21 - 0.5 * t), V(0.6, 5.2, 0), 54
end
-- She stands in the window and looks at us. She says nothing.
local function window(t: number): (Vector3, Vector3, number)
	return V(0.5, 4.2, 11.6 - 1.2 * t), V(0.2, 3.3, 0), 46
end
-- The film stands still, and we see who does not.
local function stands(t: number): (Vector3, Vector3, number)
	return V(-1.4, 4.4, 12.6 - 0.6 * t), V(-1.5, 3.9, 0), 50
end
local function again(t: number): (Vector3, Vector3, number)
	return V(-1.2 + 1.2 * t, 4.4, 20.5), V(0, 5.6, 0), 55
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 4)
	return V(-0.9 + 0.5 * t, 8.6 - 1.2 * s, 11.5 + 8 * s + 0.2 * t), V(0, 9.6 - 1.6 * s, 0), 55
end

local piece: any = {
	id = "taketwo",
	slot = "awakening",
	name = "Take Two",
	line = "A house, a piano, a pie, a train. The film runs back, and you do it again, all at once, dancing.",
	set = "taketwo",
	tier = 5,
	seconds = END,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 80, parts = 60, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	-- The lamp has got into everything that was grey.
	c.second, c.metal = mix(c.second, c.glow, 0.55), mix(c.metal, 0xFFC24A, 0.6)
	c.accent, c.tip = mix(c.accent, 0xFFB03A, 0.6), mix(c.tip, 0xFFD98A, 0.75)
	c.main, c.hair = mix(c.main, 0x5A3410, 0.22), mix(c.hair, 0x5A3410, 0.25)
	c.glow = mix(c.glow, 0xFFFFFF, 0.3)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xFFC84A
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	if film then
		state.reel = Reel.new(kit, { HALL, BORN, { SHUT, DAY } })
		state.stage, state.lit = Nitrate.stage(kit), Nitrate.lit(kit)
		Toon.rest()
		state.front, state.behind = Nitrate.front(kit), Nitrate.back(kit)
		Toon.rest()
		state.piano, state.pie = Nitrate.piano(kit), Nitrate.pie(kit)
		Toon.rest()
		state.train, state.cat = Nitrate.train(kit), Nitrate.cat(kit)
		Toon.rest()
		state.iris, state.slip = Nitrate.iris(kit), Nitrate.slip(kit)
		state.lines = {}
		for i = 1, 4 do
			state.lines[i] = Nitrate.scratch(kit)
		end
		state.shades = {}
		for i = 1, 3 do
			state.shades[i] = Toon.shade(kit)
		end
	else
		state.wheel = Nitrate.wheel(kit)
	end
	state.lamp = Nitrate.lamp(kit)
	state.spot = kit:Point()
	state.spot.Size = V(2, 1, 1)
	state.puff = kit:Spray(state.spot, {
		sprite = "puff",
		n = if film then 18 else 6,
		life = { 0.5, 1.0 },
		speed = if film then { 6, 14 } else { 3, 6 },
		size = { { 0, 0.6 }, { 0.4, 1.3 }, { 1, 0 } },
		colour = { c.second, c.metal },
		from = "ball",
		drag = 3,
		glow = 0,
	})
	state.sparks = kit:Spray(state.spot, {
		sprite = "star",
		n = if film then 26 else 8,
		life = { 0.6, 1.3 },
		speed = if film then { 8, 18 } else { 4, 8 },
		size = { { 0, 0.5 }, { 0.7, 0.4 }, { 1, 0 } },
		colour = { c.glow, 0xFFFFFF },
		from = "ball",
		drag = 1.6,
		gravity = 8,
		glow = 0,
	})
	if not film then
		return state
	end
	state.all = {
		state.stage,
		state.lit,
		state.front,
		state.behind,
		state.piano,
		state.pie,
		state.train,
		state.cat,
		state.lamp,
		state.slip,
		state.lines,
		state.shades,
	}
	return state
end

-- The disc comes rolling from the side, stops behind her, the lamp goes on, the cats run.
local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local own = Toon.upright(kit, kit.hero:Feet().Position)
	local size, y = 3.3, 3.5
	local come, full, last = 0.62, 0.84, 1.52
	if flight then
		size, y, come, full, last = 2.5, 2.6, 0.36, 0.54, 1.28
	end
	local s = out(at(t, 0.02, come))
	local gone = 1 - into(at(t, last, last + 0.24))
	local much = size
		* (0.35 + 0.65 * s)
		* gone
		* (1 + 0.1 * exp(-max(t - full, 0) * 6) * sin(max(t - full, 0) * 26))
	if much < 0.05 or t < 0.02 then
		state.wheel:Hide()
		state.lamp:Hide()
	else
		-- One picture, one twelfth of a turn: the cats stay where they are and run.
		local turn = -floor(kit.time * 12) / 12 * 2 * pi
		local roll = (1 - s) * 4.2 -- (it comes from the right: against the clock)
		local place = own * CFrame.new(-(1 - s) * 5, y * (0.5 + 0.5 * s), 1.9)
		state.wheel:Put(place * CFrame.Angles(0, 0, if t < come then roll else turn), V(much, much, 0.4))
		if t > full then
			local g = 1.75 * size / 3.3 * min(pop(t - full, 0.8), 1.15) * gone
			state.lamp:Put(
				place * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, 0, Nitrate.tick(t) * 1.2),
				V(g * 2.35, g * 2.35, 0.2)
			)
		else
			state.lamp:Hide()
		end
	end
	kit:Put(state.spot, own * CFrame.new(0, y, 1))
	if t >= full and not state.done then
		state.done = true
		state.sparks:Burst(8)
		state.puff:Burst(6)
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

	-- ─── The iris ───
	do
		local hole, x, y = 3, 0, 0
		if t < 0.9 then
			hole = if t < HALL
				then 2.3 * (1 - soft(at(t, 0.02, HALL - 0.04)))
				else 2.6 * into(at(t, HALL + 0.02, HALL + 0.5))
		elseif t > SHUT and t < DAY then
			-- It waits a moment round her face, then it is a dot, then nothing.
			local a, b = out(at(t, SHUT, SHUT + 0.2)), into(at(t, DOT - 0.06, DOT + 0.16))
			hole = (2.4 - 1.95 * a) * (1 - b)
			y = 0.29 * a
		elseif t >= DAY then
			hole = 2.6 * into(at(t, DAY + 0.02, DAY + 0.4))
		end
		if hole < 2.5 then
			reel:Over(state.iris, x, y, max(hole, 0) / Nitrate.HOLE + 0.72, 0, 0.12)
		else
			state.iris:Hide()
		end
	end
	if t < HALL or t >= DAY then
		Reel.hide(state.all)
		return
	end
	local bright = t >= BORN
	if bright then
		state.lit:Put(reel.ground)
		state.stage:Hide()
	else
		state.stage:Put(reel.ground)
		state.lit:Hide()
	end

	-- ─── Which moment of the first take the film shows ───
	local second = t >= AGAIN
	local take = if t < STOP
		then t
		elseif t < BACK then STOP
		else STOP - (STOP - HOUSE + 0.05) * at(t, BACK, AGAIN - 0.04)
	take = if second then t else take
	local tick = Nitrate.tick(take)
	local h0, p0, c0, l0 = HOUSE, PIANO, PIE, TRAIN
	if second then
		h0, p0, c0, l0 = HOUSE2, PIANO2, PIE2, TRAIN2
	end

	-- The front, upright, then not.
	local fell = into(at(take, h0, h0 + 0.42))
	do
		local bounce = if fell >= 1 then 0.05 * hop(at(take, h0 + 0.42, h0 + 0.6)) else 0
		local tilt = -(pi / 2) * (fell - bounce)
		local sink = if second then into(at(t, BORN - 0.12, BORN)) else 0
		local place = spot(0, 0.12 - 0.3 * sink, -HINGE) * CFrame.Angles(tilt, 0, 0)
		if bright then
			state.front:Hide()
			state.behind:Hide()
		else
			if fell < 0.8 then
				state.front:Put(place)
			else
				state.front:Hide()
			end
			state.behind:Put(place * CFrame.new(0, 0, 0.12) * CFrame.Angles(0, pi, 0))
		end
	end

	-- The piano.
	do
		local s = at(take, p0, p0 + 0.3)
		if s > 0 and t < BORN + 0.05 or bright then
			local since = take - p0 - 0.3
			local tall = if since > 0 then 1 - 0.34 * exp(-since * 8) * cos(since * 30) else 1.12
			local dirty = take > c0 + 0.42
			state.piano:Show(
				if dirty then 2 else 1,
				spot(PIANOX, 16 * (1 - s * s), -1.2) * CFrame.Angles(0, 0, if since > 0 then -0.05 else 0.12),
				V(1 / tall ^ 0.5, tall, 0.4)
			)
			state.shades[1]:Put(spot(PIANOX, 0.16, -1.2), V(3 * s + 0.1, 1, 1.4))
		else
			state.piano:Hide()
			state.shades[1]:Hide()
		end
	end

	-- The pie. It misses, and it does not.
	do
		local s = at(take, c0, c0 + 0.42)
		if s > 0 and s < 1 then
			state.pie:Put(
				spot(-19 + (19 + PIANOX - 1) * s, 3.4 + 1.6 * hop(s), 0.6)
					* CFrame.Angles(0, 0, 1.0 * s - 0.5),
				V(1.25, 1.25, 0.3)
			)
		else
			state.pie:Hide()
		end
	end

	-- The locomotive: from very far back until there is nothing else.
	do
		local s = at(take, l0, l0 + 0.54)
		if bright then
			s = 1
		end
		if s > 0 then
			local near = if second then -2.2 else 1.5
			local z = -40 + (40 + near) * s ^ 1.5
			local shake = 0.05 * ((floor(tick * 12)) % 2) * (if bright then 0.4 else 1)
			local stopped = if bright then 1 + 0.1 * exp(-(t - BORN) * 6) * sin((t - BORN) * 30) else 1
			state.train:Show(
				if bright then 2 else 1,
				spot(TRAINX, 0.1 + shake, z),
				V(1 / stopped, stopped, 0.4)
			)
			if bright then
				local g = 2.1 * min(pop(t - BORN, 0.8), 1.2) * (1 - into(at(t, SHUT + 0.1, SHUT + 0.2)))
				if g > 0.05 then
					state.lamp:Put(
						spot(TRAINX, 0.1 + 6.1 * stopped, z + 0.5)
							* CFrame.Angles(0, 0, Nitrate.tick(t) * 1.5),
						V(g, g, 0.2)
					)
				else
					state.lamp:Hide()
				end
			else
				state.lamp:Hide()
			end
		else
			state.train:Hide()
			state.lamp:Hide()
		end
	end

	-- A cat walks through the picture as cats do; when it runs back, so does she.
	do
		local x = -13 + 4.6 * (tick - HALL)
		local n = floor(tick * 12) % 4 + 1
		if bright then
			x, n = -5.2, 6
		elseif second then
			x, n = -13 + 7.4 * (t - AGAIN), n
		elseif take > h0 + 0.3 and take < h0 + 0.8 then
			n = 7
		end
		state.cat:Show(n, spot(x, 0.1, 3), V(1.25, 1.25, 0.3))
		state.shades[2]:Put(spot(x, 0.14, 3), V(1.4, 1, 0.5))
	end

	-- ─── She ───
	local x, up, turn, lean = 0, 0, 0, 0
	if not second then
		x = ASIDE * soft(at(take, PIE + 0.02, PIE + 0.26))
		if take > PIE and take < PIE + 0.26 then
			up = 0.5 * hop(at(take, PIE + 0.02, PIE + 0.26))
		end
	elseif t < BORN then
		-- Through the window, a turn, over the pie, and up.
		local a, b = at(t, HOUSE2 + 0.1, HOUSE2 + 0.62), at(t, PIANO2 + 0.22, PIE2 + 0.26)
		local d = at(t, TRAIN2 + 0.1, BORN)
		x = -2.6 * soft(a) + 1.4 * soft(b) + 1.2 * soft(d)
		up = 1.6 * hop(a) + 2.4 * hop(b) + ROOF * out(d) + 2.2 * hop(d)
		turn = 360 * soft(a) + 360 * soft(d)
		lean = 0.2 * sin(b * 2 * pi)
	else
		up = ROOF + 0.12 * ((floor(t * 12)) % 2) * (if t < BORN + 0.3 then 1 else 0)
	end
	Away.walk(hero, x, up, if bright or t > TRAIN2 + 0.3 then -1.4 else 0, turn % 360)
	if lean ~= 0 then
		hero.Shift *= CFrame.new(0, 2.6, 0) * CFrame.Angles(0, 0, lean) * CFrame.new(0, -2.6, 0)
	end
	Away.gaze(hero, reel.eye, 1, if t > HOUSE + 0.1 and t < HOUSE + 0.4 then 12 else 0)
	state.shades[3]:Put(spot(x, 0.13, 0), V(1.5, 1, 0.9) * (if bright then 0.01 else 1))

	-- ─── The film itself: it slips, stops, is scratched ───
	local beat = floor(t * 12)
	local slips = (t > STOP + 0.06 and t < STOP + 0.24) or (t > BACK and t < AGAIN and beat % 3 == 0)
	if slips then
		reel:Over(state.slip, 0, 0.75 - 1.5 * (((t - STOP) * 4.3) % 1), 1.04, 0, 0.06)
	else
		state.slip:Hide()
	end
	local wild = t > STOP and t < AGAIN
	for i, line in state.lines do
		local shown = if wild then (beat + i) % 2 == 0 else (i < 3 and (beat * 7 + i * 5) % 11 < 3)
		if shown and t < SHUT then
			reel:Over(line, 1.6 * sin(beat * 2.7 + i * 2.1), -1.05, V(1.1, 2.1, 0.1), 0, 0.05)
		else
			line:Hide()
		end
	end
	kit:Put(
		state.spot,
		if t < HOUSE + 1
			then spot(0, 0.6, 2.5)
			elseif t < STOP then spot(PIANOX, 1, 0.4)
			elseif t < BORN - 0.1 then spot(PIANOX, 1, 0.4)
			else spot(0, ROOF + 1.5, 0.4)
	)
end

function piece.stop(state: any)
	Reel.stop(state)
end

local function bump(when: number, sound: string, more: string?): any
	return {
		when,
		function(s)
			s:Sound(sound)
			if more then
				s:Sound(more)
			end
			s:Shake(0.5)
			s.state.puff:Burst(9)
		end,
	}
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
			s:Sound("ratchet")
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "taketwo.street", street)
			s.hero:Pose("stand")
			s.hero:Face("smile")
			s:Sound("creak")
		end,
	},
	bump(HOUSE + 0.42, "bang", "wood"),
	{
		HOUSE + 0.5,
		function(s)
			Away.camera(s, "taketwo.window", window)
			s.hero:Face("blink")
		end,
	},
	{
		HOUSE + 0.72,
		function(s)
			s.hero:Face("neutral")
		end,
	},
	{
		PIANO + 0.02,
		function(s)
			Away.camera(s, "taketwo.wide", street)
		end,
	},
	bump(PIANO + 0.3, "clank", "thunder"),
	{
		PIE,
		function(s)
			s:Sound("whoosh")
			s.hero:Face("smirk")
			s.hero:Pose("hop")
		end,
	},
	{
		PIE + 0.42,
		function(s)
			s:Sound("splat")
			s.hero:Pose("stand")
			s.hero:Face("surprised")
		end,
	},
	Reel.sound(TRAIN + 0.12, "chuff"),
	Reel.sound(TRAIN + 0.34, "honk"),
	{
		STOP,
		function(s)
			Away.camera(s, "taketwo.stands", stands)
			s:Sound("nope")
			s:Sound("rip")
			s.hero:Face("shout")
		end,
	},
	{
		BACK,
		function(s)
			Away.camera(s, "taketwo.back", street)
			s:Sound("rewind")
			s.hero:Face("dizzy")
		end,
	},
	{
		AGAIN,
		function(s)
			Away.camera(s, "taketwo.again", again)
			s:Sound("clunk")
			s.hero:Face("determined")
			s.hero:Pose("ready")
		end,
	},
	{
		HOUSE2 + 0.1,
		function(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			s:Sound("jump")
		end,
	},
	bump(HOUSE2 + 0.42, "bang"),
	bump(PIANO2 + 0.3, "clank"),
	{
		PIE2,
		function(s)
			s:Sound("whoosh")
			s.hero:Pose("fly")
		end,
	},
	Reel.sound(PIE2 + 0.42, "splat"),
	{
		TRAIN2,
		function(s)
			s:Sound("chuff")
			s:Sound("honk")
			s.hero:Pose("cheer")
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s:Flash(0xFFE9B0, 0.1, 0.35)
			s:Shake(0.6)
			Away.camera(s, "taketwo.born", born)
			s.hero:Pose("star")
			s.hero:Face("joy")
			s.state.sparks:Burst(26)
			s.state.puff:Burst(14)
			s:Sound("legendary")
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, SHUT - NAME - 0.05, 14.6)
			s:Sound("cheer")
		end,
	},
	{
		SHUT,
		function(s)
			s:Sound("toggle")
			s.hero:Face("wink")
		end,
	},
	Reel.sound(DOT, "pop"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("star")
			s.hero:Face("wink", 0.6)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Duck(0, 0.6)
			s:Sound("ratchet")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.54, { "ratchet", "legendary" }, "surprised"),
	budget = { particles = 24, parts = 12, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.84, { "ratchet", "legendary" }, "surprised"),
	budget = { particles = 20, parts = 12, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
