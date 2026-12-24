--!native
--[[
	All Systems Purr. Two gates with a paw on them slam shut. A dark hangar; before the start a board asks: heart, ears, fish,
	nap, star. Four lamps turn green, the fifth is red and cross. She looks at it, and knocks on it with her fist: green. Behind
	her, in the dark, two eyes open, each as large as she is. The light goes on: a giant of a cat. The roof is open, a comet
	goes by. Then the giant shuts its eyes and purrs, so that the whole hangar trembles and one helper loses its screw.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
local Unit = require(Build.Unit)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, pi, clamp, exp, abs, floor =
	math.sin, math.cos, math.rad, math.pi, math.clamp, math.exp, math.abs, math.floor
local at, soft, into, pop = Ease.at, Ease.soft, Ease.into, Ease.pop

local HALL, CHECK, RED, WALK, KNOCK, GREEN = 0.42, 1.0, 1.85, 2.25, 2.75, 2.95
local WAKE, BORN, NAME, PURR, SHUT, DAY = 3.3, 3.95, 4.6, 5.55, 6.95, 7.15
local STAND = 0.5
local BOTS = {
	{ -5.4, 3.6, 1.6, 1, 0.75 },
	{ 5.6, 2.4, 2.0, 3, 0.7 },
	{ 4.4, 7.2, -1.0, 2, 0.8 },
	{ -6.8, 7.6, -1.6, 3, 0.65 },
}

-- ─── The place ───────────────────────────────────────────────────────────────────────

local function hash(i: number, n: number): number
	local x = sin(i * 71.3 + n * 39.7) * 7331.77
	return x - floor(x)
end

local function hangar(kit: any, lit: boolean): any
	return Toon.thing(kit, "cometunit.hangar" .. tostring(lit), function(w, c)
		local mix, k = w.Colour.mix, Unit.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		local dark = if lit then k.glass else 0x0E0C22
		if lit then
			-- The roof is open: night, and a band of light in it.
			room:Wall({
				{ -20, mix(k.plum, k.glass, 0.35) },
				{ 9, mix(k.plum, k.glass, 0.45) },
				{ 9, mix(k.lilac, k.cyan, 0.25) },
				{ 24, mix(0x3A3A9A, k.lilac, 0.35) },
				{ 48, 0x20205E },
				{ 90, 0x14143E },
			})
			for i = 1, 40 do
				room:Draw(
					Toon.Brush.star(0, 0, 0.16 + 0.42 * hash(i, 2) ^ 2, 0.25, 4),
					180 + (hash(i, 3) - 0.5) * 190,
					14 + 48 * hash(i, 4),
					mix(0xFFFFFF, k.cyan, 0.7 * hash(i, 5)),
					0.3
				)
			end
		else
			room:Wall({
				{ -20, mix(dark, k.plum, 0.75) },
				{ 5, mix(dark, k.plum, 0.6) },
				{ 30, mix(dark, k.plum, 0.25) },
				{ 90, dark },
			})
		end
		-- Ribs of the hall, left and right; behind the giant it is empty. The dome is round, so each is drawn in short pieces.
		local rib = if lit then k.plum else mix(dark, k.plum, 0.5)
		local edge = if lit then k.lilac else mix(dark, k.lilac, 0.55)
		local rim = if lit then k.ink else mix(dark, 0x000000, 0.35)
		local function post(
			turn: number,
			wide: number,
			low: number,
			high: number,
			colour: number,
			depth: number
		)
			for up = low, high - 1, 4 do
				room:Draw({ -wide, -1.7, wide, -1.7, wide, 1.7, -wide, 1.7 }, turn, up, colour, depth)
			end
		end
		for s = -1, 1, 2 do
			for i = 0, 4 do
				local turn = 180 + s * (31 + i * 15)
				local tall = 26 + i * 7
				post(turn, 2.5, 0, tall, rim, 0.7)
				post(turn, 2.1, 0, tall, rib, 0.9)
				post(turn - s * 2.1, 0.35, 0, tall, edge, 1.0)
				for n = 0, (tall - 6) // 8 do
					local up = 5 + n * 8
					room:Draw(Toon.Brush.oval(0, 0, 1.2, 0.62, 0, 4), turn, up, rim, 1.2)
					room:Draw(
						Toon.Brush.oval(0, 0, 0.95, 0.4, 0, 4),
						turn,
						up,
						if lit then k.cyan elseif (n + i) % 3 == 0 then k.orange else mix(k.cyan, dark, 0.45),
						1.3
					)
				end
			end
			-- A gallery between them, with a rail and small lit windows.
			for i = 0, 15 do
				local turn = 180 + s * (24 + i * 4.6)
				room:Draw({ -1.9, -0.5, 1.9, -0.5, 1.9, 0.5, -1.9, 0.5 }, turn, 13, rim, 1.4)
				room:Draw(
					{ -1.9, 0.1, 1.9, 0.1, 1.9, 0.5, -1.9, 0.5 },
					turn,
					13,
					if i % 2 == 0 then k.orange else k.cream,
					1.5
				)
				if not lit and i % 2 == 1 then
					room:Draw(
						{ -0.7, -0.5, 0.7, -0.5, 0.7, 0.5, -0.7, 0.5 },
						turn,
						17.5 + 7 * hash(i, 9) // 1,
						mix(dark, k.orange, 0.8),
						1.0
					)
				end
			end
		end
		local floor2 = if lit then mix(k.lilac, k.glass, 0.45) else mix(dark, k.plum, 0.55)
		room:Floor({
			{ 0, if lit then mix(k.cream, k.lilac, 0.3) else mix(k.cream, k.lilac, 0.35) },
			{ 4.4, if lit then mix(k.cream, k.lilac, 0.45) else mix(k.lilac, floor2, 0.3) },
			{ 4.4, k.orange },
			{ 4.9, k.orange },
			{ 4.9, floor2 },
			{ 44, mix(floor2, dark, 0.4) },
		})
		return room.shape
	end, Room.PLAIN)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function wide(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 0.7, 0, 1))
	return V(-1.6 + 1.2 * s, 3.2, 15.5 - 1.2 * s), V(0, 5.6, -3), 56
end
local function check(t: number): (Vector3, Vector3, number)
	return V(-0.5 + 0.4 * t, 7.2, 8.6 - 0.5 * t), V(0, 9.1, -1.5), 50
end
local function red(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 4)
	return V(2.2, 7.4, 9.2 - 1.0 * s), V(4.3, 7.7, -1), 46
end
local function wake(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 0.6, 0, 1))
	return V(0.2, 1.3, 11.5 + 1.5 * s), V(0, 6.4 + 1.8 * s, -4), 64
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 6)
	return V(-0.8 + 0.35 * t, 2.2, 8 + 7.2 * s - 0.9 * soft(clamp((t - 0.6) / 1.2, 0, 1))),
		V(0, 4.6 + 2.5 * s, -4), -- low enough for the name under her feet
		64
end
local function purr(t: number): (Vector3, Vector3, number)
	return V(3.2 - 0.5 * t, 4.2, 12.4 - 0.5 * t), V(0.2, 6.4, -3), 56
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "cometunit",
	slot = "awakening",
	name = "All Systems Purr",
	line = "Four lamps are green, one is cross. Knock on it, and something enormous wakes up.",
	set = "cometunit",
	tier = 5,
	seconds = 7.9,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 90, parts = 75, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xFFB03A, 0.45), mix(c.tip, 0x1BF3F3, 0.85)
	c.main, c.second = mix(c.main, 0xFFFFFF, 0.75), mix(c.second, 0x3A2FA8, 0.6)
	c.accent, c.glow = mix(c.accent, 0x1BF3F3, 0.85), mix(c.glow, 0xFFFFFF, 0.35)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xC8FFFF
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0, bots = {}, lamps = {} }
	state.spot, state.lampAt = kit:Point(), kit:Point()
	state.spot.Size = V(6, 1, 2)
	state.sparks = kit:Spray(state.spot, {
		sprite = "spark",
		n = if as == "film" then 34 elseif as == "flight" then 16 else 12,
		life = { 0.5, 1.1 },
		speed = if as == "film" then { 8, 20 } else { 4, 9 },
		size = { { 0, 0.8 }, { 0.6, 0.5 }, { 1, 0 } },
		colour = { 0xFFFFFF, c.glow, c.accent },
		from = "up",
		spread = 70,
		gravity = 14,
		drag = 1.2,
		glow = 0.8,
		behind = 1.5,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	state.jets = { Unit.jet(kit, 1), Unit.jet(kit, 2) }
	if as == "flight" then
		state.wings = { Unit.part(kit, "wing"), Unit.part(kit, "wing", true) }
		return state
	end
	state.cats = Toon.flip(
		kit,
		if as == "film" then { Unit.cat(kit, false), Unit.cat(kit, true) } else { Unit.cat(kit, true) }
	)
	Toon.rest()
	state.eyes = Toon.flip(
		kit,
		{ Unit.eyes(kit, "slit"), Unit.eyes(kit, "open"), Unit.eyes(kit, "low"), Unit.eyes(kit, "happy") }
	)
	Toon.rest()
	if as ~= "film" then
		return state
	end
	state.stars = kit:Spray(state.lampAt, {
		sprite = "star",
		n = 10,
		life = { 0.3, 0.6 },
		speed = { 4, 10 },
		size = { { 0, 0.7 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0x4BE38A, c.glow },
		from = "ball",
		drag = 4,
		glow = 0.7,
		behind = 1,
	})
	state.gates = { Unit.gate(kit), Unit.gate(kit, true) }
	Toon.rest()
	state.halls = Toon.flip(kit, { hangar(kit, false), hangar(kit, true) })
	Toon.rest()
	state.board = Unit.board(kit)
	for i = 1, 5 do
		state.lamps[i] = Toon.flip(
			kit,
			if i == 5
				then { Unit.lamp(kit, "off"), Unit.lamp(kit, "red"), Unit.lamp(kit, "green") }
				else { Unit.lamp(kit, "off"), Unit.lamp(kit, "green") }
		)
	end
	Toon.rest()
	for i, row in BOTS do
		local kind = row[4]
		state.bots[i] = Toon.flip(kit, {
			Unit.bot(kit, kind, "look"),
			Unit.bot(kit, kind, "oh"),
			Unit.bot(kit, kind, "joy"),
			Unit.bot(kit, kind, "off"),
		})
		Toon.rest()
	end
	state.flames = {}
	for i = 1, #BOTS do
		state.flames[i] = Unit.jet(kit, i % 2 + 1)
	end
	state.paws = { Unit.paw(kit), Unit.paw(kit) }
	state.comet, state.screw = Unit.comet(kit), Unit.screw(kit)
	return state
end

local function short(state: any, t: number)
	local kit = state.kit
	local hero = kit.hero
	local feet, middle = hero:Feet(), hero:Middle().Position
	if state.as == "flight" then
		-- A pair of wings with six nozzles snaps on behind her and fires.
		local size = 1.5 * pop(t - 0.3, 0.7) * (1 - into(at(t, 1.25, 1.55)))
		local own = feet * CFrame.new(0, 0.9, -0.5) * CFrame.Angles(0, pi, 0)
		for i, wing in state.wings do
			if size > 0.05 then
				local side = if i == 1 then 1 else -1
				wing:Put(
					own * CFrame.new(-side * 0.35, 0, 0.1) * CFrame.Angles(0, 0, -side * 0.5),
					V(size, size, 0.3)
				)
				local jet = state.jets[i]
				local fire = size * 1.1 * pop(t - 0.5, 0.8) * (1 + 0.15 * sin(t * 40 + i))
				jet:Put(
					own * CFrame.new(-side * 0.9, -0.6, 0.15) * CFrame.Angles(0, 0, side * 0.5),
					V(fire * 0.8, fire, 0.3)
				)
			else
				wing:Hide()
				state.jets[i]:Hide()
			end
		end
		kit:Put(state.spot, own)
	else
		local face = Toon.upright(kit, feet.Position)
		local gone = 1 - into(at(t, 1.6, 1.84))
		local up = pop(t - 0.35, 0.65) * gone
		if t > 0.35 and up > 0.04 then
			local own = face
				* CFrame.new(0, 0.6 + 8.0 * up + (if t > 1.15 then 0.05 * sin(t * 60) else 0), 2.0)
				* CFrame.Angles(0, 0, 0.03 * sin(t * 5))
			local scale = V(3.1 * (0.6 + 0.4 * up), 3.1 * (0.6 + 0.4 * up), 0.35)
			state.cats:Show(1, own, scale)
			state.eyes:Show(
				if t < 0.68 then 1 elseif t < 1.15 then 2 else 4,
				state.cats.things[1]:On(own, scale),
				scale
			)
		else
			state.cats:Hide()
			state.eyes:Hide()
		end
		state.jets[1]:Hide()
		state.jets[2]:Hide()
		kit:Put(state.spot, CFrame.new(middle))
	end
	if t > (if state.as == "flight" then 0.5 else 0.72) and not state.done then
		state.done = true
		state.sparks:Burst(if state.as == "flight" then 16 else 12)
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
	state.soft:Step(eye, t, { HALL, BORN, { SHUT, DAY } })
	local inside = t >= HALL and t < DAY
	local bright = t >= BORN
	local function spot(x: number, y: number, z: number): CFrame
		return CFrame.new(Away.spot(ground, x, y, z)) * ground.Rotation
	end
	local lens = if eye then math.tan(rad(eye.FieldOfView or 70) / 2) / 0.7 else 1

	-- The gates slam, and part again.
	for i, gate in state.gates do
		local side = if i == 1 then 1 else -1
		local shut = 0
		if t < HALL + 0.5 then
			shut = into(at(t, 0.04, 0.26)) - soft(at(t, HALL + 0.02, HALL + 0.4))
		elseif t > SHUT - 0.24 then
			shut = into(at(t, SHUT - 0.24, SHUT)) - soft(at(t, DAY + 0.02, DAY + 0.4))
		end
		if eye and shut > 0.01 then
			local since = if t < 1 then t - 0.26 else t - SHUT
			local jolt = if since > 0 then 0.04 * exp(-since * 18) * sin(since * 70) else 0
			gate:Put(
				eye.CFrame
					* CFrame.new(side * (2.4 * (1 - shut) + jolt), 0, -1.7 / lens)
					* CFrame.Angles(0, pi, 0),
				V(1, 1, 0.2)
			)
		else
			gate:Hide()
		end
	end
	state.halls:Show(if not inside then 0 elseif bright then 2 else 1, ground)
	if not inside then
		for _, list in
			{
				state.bots,
				state.flames,
				state.lamps,
				state.paws,
				{ state.board, state.cats, state.eyes, state.comet, state.screw },
			}
		do
			for _, thing in list do
				thing:Hide()
			end
		end
		return
	end

	-- What the purring does to everything.
	local hum = if t > PURR + 0.25 then 0.055 * math.min((t - PURR - 0.25) * 4, 1) else 0
	local shiver = hum * sin(t * 71)

	-- The board comes down from the roof; it is gone when the light goes on.
	local low = 8.9 + 7 * (1 - pop(t - HALL - 0.1, 0.5)) + 12 * into(at(t, WAKE - 0.05, WAKE + 0.35))
	local knock = t - KNOCK
	local swing = if knock > 0 then 0.09 * exp(-knock * 4) * sin(knock * 22) else 0
	if t < WAKE + 0.35 then
		local own = spot(0, low, -1.2) * CFrame.Angles(0, 0, swing)
		local scale = V(1.15, 1.15, 0.4)
		state.board:Put(own, scale)
		local near = state.board:On(own, scale)
		for i, lamp in state.lamps do
			local when = CHECK + 0.13 + (i - 1) * 0.15
			local since = t - when
			local size = 0.46 * (1 + (if since > 0 then 0.45 * exp(-since * 9) * cos(since * 24) else 0))
			local face = if since < 0 then 1 else 2
			if i == 5 then
				if t > GREEN then
					face = 3
					size = 0.46 * (1 + 0.8 * exp(-(t - GREEN) * 6) * cos((t - GREEN) * 22))
				elseif since > 0 then
					-- It glows and ebbs, twice a second at most.
					size = 0.5 + 0.05 * sin(t * 11)
					if knock > 0 then
						face = if knock < 0.09 then 1 else 2
					end
				end
			end
			local place = near * CFrame.new(-Unit.LAMPS[i] * 1.15, 0.4, 0)
			lamp:Show(face, place, V(size, size, 0.2))
			if i == 5 then
				kit:Put(state.lampAt, place)
			end
		end
	else
		state.board:Hide()
		for _, lamp in state.lamps do
			lamp:Hide()
		end
	end

	-- She: on her place, then up to the lamp on her jets, a knock, and back.
	local x, up, turn = 0, STAND, 0
	if t > RED and t < WAKE then
		local s = soft(at(t, WALK, WALK + 0.35))
		x, up = 6.5 * s, STAND + 5.4 * s + 0.1 * sin(t * 6)
		turn = 180 - 78 * s
		-- She swings back and hits it with all of herself.
		x += 0.7 * soft(at(t, KNOCK - 0.3, KNOCK - 0.08)) - 1.1 * into(at(t, KNOCK - 0.08, KNOCK)) + 0.4 * soft(
			at(t, KNOCK, KNOCK + 0.2)
		)
	end
	Away.walk(hero, x + shiver, up, if t > RED and t < WAKE then -0.6 * at(t, WALK, WALK + 0.35) else 0, turn)
	for i, jet in state.jets do
		if t > WALK and t < WAKE then
			local side = if i == 1 then -1 else 1
			local size = 1.0 + 0.2 * sin(t * 37 + i)
			jet:Put(spot(x + side * 0.42, up + 0.1, -0.1), V(size * 0.9, size * 1.2, 0.3))
		else
			jet:Hide()
		end
	end

	-- The giant.
	if t > WAKE - 0.5 or bright then
		local s = t - BORN
		local size, high, z = 11, 13.2, -14
		local lean = 0.02 * sin(t * 1.6)
		local mood = 0
		if t >= PURR then
			local near = soft(at(t, PURR, PURR + 0.45))
			high, z, size = 13.2 - 3.9 * near, -14 + 4.5 * near, 11 - 2.8 * near
			lean = 0.12 * near + 0.015 * sin(t * 2)
			mood = if t < PURR + 0.3 then 3 else 4
		elseif bright then
			mood = if s > 0.75 and s < 0.88 then 1 else 2
			size *= 1 + 0.05 * exp(-s * 6) * sin(s * 22)
		elseif t > WAKE + 0.12 then
			mood = if t < WAKE + 0.3 then 1 elseif t < WAKE + 0.38 then 3 else 2
		end
		local own = spot(shiver * 2.2, high, z) * CFrame.Angles(0, 0, lean)
		local which = if bright then 2 else 1
		local scale = V(size, size, 0.5)
		state.cats:Show(which, own, scale)
		state.eyes:Show(mood, state.cats.things[which]:On(own, scale), scale)
		-- Its paws, left and right of her place.
		for i, paw in state.paws do
			local side = if i == 1 then -1 else 1
			if bright then
				local down = pop(s - 0.1 - 0.12 * i, 0.55)
				-- It treads, as cats do.
				local tread = if t > PURR then 0.55 * math.max(sin((t - PURR) * 7 + i * pi), 0) else 0
				paw:Put(
					spot(side * 7 + shiver, 0.1 + 9 * (1 - math.min(down, 1)) + tread, -4.6),
					V(2.7, 2.7, 0.5)
				)
			else
				paw:Hide()
			end
		end
	else
		state.cats:Hide()
		state.eyes:Hide()
		state.paws[1]:Hide()
		state.paws[2]:Hide()
	end

	-- A comet, once across the open roof.
	if bright and t < PURR then
		local s = at(t, BORN + 0.1, PURR)
		state.comet:Put(spot(-21 + 38 * s, 34 - 3 * s, -18) * CFrame.Angles(0, 0, 0.35), V(2, 2, 0.5))
	else
		state.comet:Hide()
	end

	-- The crew.
	for i, bot in state.bots do
		local row = BOTS[i]
		local mood = 1
		local bx, by = row[1] + 0.35 * sin(t * 1.3 + i * 2), row[2] + 0.3 * sin(t * 1.9 + i)
		local lean = 0.1 * sin(t * 1.7 + i)
		if bright and i == 3 then
			bx += 5
		end
		if t > RED and t < GREEN then
			mood = if i == 3 then 4 else 2
		elseif t > GREEN and t < WAKE then
			mood = 3
		elseif t >= WAKE and not bright then
			mood = 2
			by -= 1.2 * soft(at(t, WAKE + 0.15, WAKE + 0.5))
		elseif bright then
			mood = 3
			by += 0.5 * abs(sin(t * 5 + i))
			if t > PURR + 0.6 and i == 2 then
				mood = 4
				lean = 0.4
				by -= 1.0 * soft(at(t, PURR + 0.6, PURR + 0.9))
			end
		end
		local hidden = (t > CHECK and t < RED) or (t >= RED and t < WAKE and i ~= 3)
		if hidden then
			bot:Hide()
			state.flames[i]:Hide()
		else
			local size = row[5]
			local own = spot(bx + shiver * 3, by, row[3]) * CFrame.Angles(0, 0, lean)
			bot:Show(mood, own, V(size, size, 0.4))
			state.flames[i]:Put(
				own * CFrame.new(0, -0.9 * size, 0.1),
				V(size * 0.8, size * (0.9 + 0.2 * sin(t * 31 + i)), 0.3)
			)
			if i == 2 then
				state.home = own * CFrame.new(0, -0.8 * size, -0.4)
			end
		end
	end
	-- Always the same one.
	local s = t - PURR - 0.55
	if s > 0 and state.home then
		local p = state.home.Position
		local fall = math.min(5 * s * s * 3, p.Y - Away.spot(ground, 0, 0.6, 0).Y)
		state.screw:Put(
			CFrame.new(p - V(0, fall, 0)) * ground.Rotation * CFrame.Angles(0, 0, 7 * math.min(s, 0.7)),
			0.95
		)
	else
		state.screw:Hide()
	end
	kit:Put(state.spot, spot(0, 1.2, -1.5))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

local function ding(when: number, sound: string): any
	return {
		when,
		function(s)
			s:Sound(sound)
		end,
	}
end

local rows: { any } = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s:Duck(0.1, 7)
			s:Sound("slide")
			s:Aura(0)
		end,
	},
	{
		0.26,
		function(s)
			s:Sound("bang")
			s:Shake(0.4)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "unit.wide", wide)
			s.hero:Pose("ready")
			s.hero:Face("smirk")
			s:Sound("ratchet")
		end,
	},
	{
		CHECK,
		function(s)
			Away.camera(s, "unit.check", check)
		end,
	},
	ding(CHECK + 0.13, "ding"),
	ding(CHECK + 0.28, "ding"),
	ding(CHECK + 0.43, "ding"),
	ding(CHECK + 0.58, "ding"),
	ding(CHECK + 0.73, "error"),
	{
		RED,
		function(s)
			Away.camera(s, "unit.red", red)
			s.hero:Pose("fly")
			s.hero:Face("neutral")
			s:Sound("alarm")
		end,
	},
	ding(WALK, "gust"),
	{
		KNOCK - 0.1,
		function(s)
			s.hero:Pose("knock")
		end,
	},
	{
		KNOCK,
		function(s)
			s:Sound("clank")
			s:Shake(0.35)
		end,
	},
	{
		GREEN,
		function(s)
			s:Sound("ding")
			s:Sound("good")
			s.hero:Face("smirk")
			s.state.stars:Burst(10)
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.cometunit")
		end,
	},
	{
		WAKE,
		function(s)
			Away.camera(s, "unit.wake", wake)
			s.hero:Pose("stand")
			s.hero:Face("smile")
		end,
	},
	{
		WAKE + 0.38,
		function(s)
			s.hero:Face("surprised")
			s:Sound("creak")
			s:Lift(0.6, 0.2)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("power")
			s.hero:Face("determined")
			Away.camera(s, "unit.born", born)
			s:Flash(0x9AF6F6, 0.1, 0.45)
			s:Shake(0.9)
			s:Lift(1, 0.15)
			s:Sound("awake.cometunit")
			s.state.sparks:Burst(34)
		end,
	},
	ding(BORN + 0.34, "thud"),
	{
		NAME,
		function(s)
			Away.title(s, PURR - NAME - 0.05, -0.4)
			s:Sound("cheer")
		end,
	},
	{
		PURR,
		function(s)
			Away.camera(s, "unit.purr", purr)
			s.hero:Pose("sit")
			s.hero:Face("joy")
			s:Lift(0.2, 0.3)
			s:Sound("purr")
		end,
	},
	{
		PURR + 0.6,
		function(s)
			s:Sound("plink")
			s:Shake(0.25)
			s.hero:Face("laugh")
		end,
	},
	ding(SHUT - 0.24, "slide"),
	ding(SHUT, "bang"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("power")
			s.hero:Face("smirk", 1)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
		end,
	},
}
piece.rows = rows

local function awake(when: number): { any }
	return {
		{
			0,
			function(s)
				s.hero:Face("determined")
				s:Sound("charge")
				s:Aura(0)
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("joy", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.cometunit")
				s:Shake(0.25)
			end,
		},
		{
			when + 0.8,
			function(s)
				s:Lift(0.3, 0.4)
				s:Aura(0.8)
			end,
		},
	}
end

piece.flight = { seconds = 1.6, rows = awake(0.5), budget = { particles = 40, parts = 8, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.72), budget = { particles = 24, parts = 16, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
