--!native
--[[
	Road of Gates. A mask is held before the picture and turns: behind it is night, and she runs, one red gate after the other
	rushing past, no light anywhere. She stops. A lantern goes on beside her, then the next, down the whole road, and where the
	light ends two eyes open. They come. The largest fox in the world puts its head through the gate and touches her with its
	nose, very lightly. Five tails open behind her like a fan, one flame after the other, and the sky is full of flowers. It
	lies down around her. A leaf falls on the picture: puff.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Fox = require(Build.Fox)
local Glory = require(Build.Glory)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, rad, pi, clamp, exp, floor = math.sin, math.rad, math.pi, math.clamp, math.exp, math.floor
local at, soft, out, into, pop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop
local Brush = Toon.Brush

local HALL, STOP, FIRST, EYES, COME, BOOP = 0.4, 1.5, 1.8, 2.7, 3.05, 3.6
local BORN, NAME, LIE, SHUT, DAY = 3.95, 4.5, 5.55, 6.8, 7.0
local LAMP, GATES, LAMPS, APART = 0.15, 5, 5, 8

-- ─── The place ───────────────────────────────────────────────────────────────────────

local function road(kit: any, lit: boolean): any
	return Toon.thing(kit, "foxlantern.road" .. tostring(lit), function(w, c)
		local mix, k = w.Colour.mix, Fox.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		local top = mix(k.night, 0x0C0A2A, 0.4)
		if lit then
			local warm = mix(k.light, k.red, 0.35)
			room:Wall({
				{ -20, warm },
				{ 3, warm },
				{ 9, mix(warm, 0x7A2A6A, 0.55) },
				{ 24, mix(0x3A2A78, k.night, 0.25) },
				{ 50, mix(0x2A2A78, k.night, 0.5) },
				{ 90, top },
			})
		else
			room:Wall({
				{ -20, top },
				{ 4, mix(top, 0x35306A, 0.35) },
				{ 14, mix(top, 0x2A2A5A, 0.5) },
				{ 45, top },
				{ 90, top },
			})
		end
		-- Roofs of the town, far away; when it is lit there is light in the windows.
		for i = -9, 9 do
			local turn = 180 + i * 10 + 3 * sin(i * 2.3)
			local wide, tall = 3 + 1.2 * sin(i * 1.7), 2.6 + 1.5 * math.abs(sin(i * 2.9))
			local dark = mix(top, k.wine, if lit then 0.3 else 0.12)
			room:Draw({
				-wide,
				-5,
				wide,
				-5,
				wide,
				tall,
				wide + 1.3,
				tall - 0.2,
				0.4,
				tall + 2.2,
				-0.4,
				tall + 2.2,
				-wide - 1.3,
				tall - 0.2,
				-wide,
				tall,
			}, turn, 2, dark, 0.6 + 0.1 * (i % 2))
			if lit and math.abs(i) > 1 then
				for n = -1, 1, 2 do
					room:Draw({
						n * wide * 0.5 - 0.35,
						0.8,
						n * wide * 0.5 + 0.35,
						0.8,
						n * wide * 0.5 + 0.35,
						1.7,
						n * wide * 0.5 - 0.35,
						1.7,
					}, turn, 2, k.light, 0.9)
				end
			end
		end
		-- Stars: small and few.
		for i = 1, 64 do
			local turn, up = 180 + 120 * sin(i * 5.3), 13 + 48 * math.abs(sin(i * 3.1))
			local r = 0.2 + 0.24 * math.abs(sin(i * 7.7)) ^ 3
			room:Draw(Brush.star(0, 0, r * 1.8, 0.3, 4), turn, up, mix(0xFFFFFF, k.light, 0.3), 0.5)
		end
		local grass = if lit then mix(0x2A2350, k.wine, 0.4) else mix(top, 0x000000, 0.25)
		room:Floor({ { 0, grass }, { 44, grass } })
		return room.shape
	end, Room.PLAIN)
end

-- The slabs of the road, 4 studs from one to the next.
local function slabs(kit: any, lit: boolean): any
	return Toon.thing(kit, "foxlantern.slabs" .. tostring(lit), function(w, c)
		local card, k, mix = Toon.card(w), Fox.colours(w, c), w.Colour.mix
		local stone = if lit then mix(k.cream, k.red, 0.35) else mix(k.night, 0x6A6AA0, 0.28)
		local edge = if lit then k.wine else mix(k.night, 0x000000, 0.3)
		card:Fill({ -3.6, -36, 3.6, -36, 3.6, 24, -3.6, 24 }, edge)
		for i = -9, 5 do
			for side = -1, 1 do
				local x, y = side * 2.35 - 1.05, i * 4 + (if side == 0 then 2 else 0)
				card.z = -0.02
				card:Fill(
					{ x, y + 0.2, x + 2.1, y + 0.2, x + 2.1, y + 3.8, x, y + 3.8 },
					if (i + side) % 2 == 0 then stone else mix(stone, edge, 0.14)
				)
			end
		end
		return card.shape:Turn(90, 0, 0)
	end, { line = 0, tones = false })
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function run(t: number): (Vector3, Vector3, number)
	return V(2.3 - 1.6 * t, 2.2 + 0.4 * t, 9.4 + 0.5 * t), V(0, 3.4, -2), 60
end
-- She has turned round: we look over her shoulder down the road.
local function lights(t: number): (Vector3, Vector3, number)
	local s = soft(clamp((t - 0.35) / 0.9, 0, 1))
	return V(0.9 - 4.6 * s, 3.1 + 1.1 * s, 10.4 - 0.4 * s),
		V(-0.2 - 1.6 * s, 3.9 + 0.5 * s, -8),
		56 - 16 * soft(clamp((t - 1.05) / 0.5, 0, 1))
end
local function nose(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 0.9, 0, 1))
	return V(-3.6 + 0.8 * s, 3.4 - 0.5 * s, 10.4 + 1.6 * s), V(-0.7 + 0.5 * s, 5.2 + 0.7 * s, -3), 58
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 5)
	return V(-1.0 + 0.5 * t, 2.0 + 0.2 * t, 7.4 + 10.0 * s), V(0, 4.6 + 3.7 * s, -3), 64
end
local function lie(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.2, 0, 1))
	return V(0.8 + 0.5 * s, 3.4, 13.0 - 1.2 * s), V(1.0, 4.4, -1), 58
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "foxlantern",
	slot = "awakening",
	name = "Road of Gates",
	line = "The lanterns light up one by one, and at the end of the road two eyes open.",
	set = "foxlantern",
	tier = 5,
	seconds = 7.7,
	channels = { "main", "second", "accent", "glow", "metal" },
	budget = { particles = 90, parts = 75, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xFFFFFF, 0.6), mix(c.tip, 0xFF4A1E, 0.6)
	c.main, c.accent = mix(c.main, 0xFFFFFF, 0.5), mix(c.accent, 0xFF4A2A, 0.5)
	c.glow, c.ink = mix(c.glow, 0xFFE28A, 0.5), mix(c.second, 0x1C0A22, 0.6)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xFFF08A
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0, gates = {}, lamps = {}, tails = {}, fires = {} }
	state.spot = kit:Point()
	state.bits = kit:Spray(state.spot, {
		sprite = "petal",
		n = if as == "film" then 34 elseif as == "flight" then 16 else 12,
		life = { 0.9, 1.9 },
		speed = if as == "film" then { 7, 18 } else { 4, 9 },
		size = { { 0, 0.5 }, { 0.85, 0.42 }, { 1, 0 } },
		colour = { c.accent, 0xFFFFFF, c.glow },
		from = "ball",
		gravity = 5,
		drag = 2,
		turn = 260,
		glow = 0.1,
		behind = 1.5,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	if as == "flight" then
		for i = 1, 3 do
			state.gates[i] = Fox.gate(kit, true)
		end
		return state
	end
	state.head, state.body = Fox.head(kit), Fox.body(kit)
	state.puff = Toon.flip(kit, { Fox.puff(kit, 1), Fox.puff(kit, 2), Fox.puff(kit, 3) })
	for i = 1, if as == "film" then 6 else 5 do
		state.tails[i] = Fox.tail(kit)
	end
	if as ~= "film" then
		state.face = Toon.flip(kit, { Fox.face(kit, "open"), Fox.face(kit, "happy") })
		return state
	end
	Toon.rest()
	state.face = Toon.flip(
		kit,
		{ Fox.face(kit, "open"), Fox.face(kit, "shut"), Fox.face(kit, "happy"), Fox.face(kit, "wink") }
	)
	state.roads = Toon.flip(kit, { road(kit, false), road(kit, true) })
	Toon.rest()
	state.slabs = Toon.flip(kit, { slabs(kit, false), slabs(kit, true) })
	for i = 1, GATES do
		state.gates[i] = Toon.flip(kit, { Fox.gate(kit, false), Fox.gate(kit, true) })
	end
	Toon.rest()
	for i = 1, LAMPS do
		state.lamps[i] = Toon.flip(kit, { Fox.lamps(kit, false), Fox.lamps(kit, true) })
	end
	state.eyes, state.mask, state.leaf = Fox.eyes(kit), Fox.mask(kit, 1), Fox.leaf(kit)
	Toon.rest()
	for i = 1, 4 do
		state.fires[i] =
			Toon.flip(kit, { Fox.flower(kit, i % 3 + 1, false), Fox.flower(kit, i % 3 + 1, true) })
	end
	return state
end

local function short(state: any, t: number)
	local kit = state.kit
	local hero = kit.hero
	local feet = hero:Feet()
	local middle = hero:Middle().Position
	kit:Put(state.spot, CFrame.new(middle))
	if state.as == "flight" then
		-- Three gates stand in the air before her, and she flies through them.
		for i, gate in state.gates do
			local s = t - 0.02 - (i - 1) * 0.27
			local go = at(s, 0, 0.72)
			if go > 0 and go < 1 then
				local size = 0.95 * out(clamp(s / 0.16, 0, 1)) * (1 - into(clamp((go - 0.86) / 0.14, 0, 1)))
				local far = -30 + 31 * go
				gate:Put(
					feet * CFrame.new(0, 3.3 - 4.6 * size, far) * CFrame.Angles(0, pi, 0),
					V(size, size, 0.6)
				)
			else
				gate:Hide()
			end
		end
	else
		local open = 0.72
		local ground = feet.Position
		local face = Toon.upright(kit, ground)
		local s = t - open
		local size = 1.22 * pop(s + 0.1, 0.65) * (1 - into(at(t, 1.6, 1.82)))
		-- It sits behind her, and its tails open.
		if size > 0.05 then
			state.body:Put(face * CFrame.new(0, 0, 1.6), V(size, size, 0.4))
			local own = face
				* CFrame.new(0, 5.9 * size + 0.12 * sin(t * 6), 1.3)
				* CFrame.Angles(0, 0, 0.06 * sin(t * 5))
			local scale = V(1.5 * size, 1.5 * size, 0.4)
			state.head:Put(own, scale)
			state.face:Show(if s < 0.35 then 1 else 2, state.head:On(own, scale), scale)
			for i, tail in state.tails do
				local a = (i - 3) * rad(33) * soft(at(s, -0.05, 0.3))
				tail:Put(
					face
						* CFrame.new(0, 1.2 * size, 2 + 0.05 * i)
						* CFrame.Angles(0, 0, a + 0.05 * sin(t * 6 + i)),
					V(1.9 * size, 1.9 * size * math.max(pop(s - 0.03 * i, 0.7), 0.01), 0.3)
				)
			end
		else
			state.body:Hide()
			state.head:Hide()
			state.face:Hide()
			for _, tail in state.tails do
				tail:Hide()
			end
		end
		local since = if t > 1.55 then t - 1.55 else t - open + 0.14
		if since > 0 and since < 0.42 then
			local stage = if since < 0.14 then 1 elseif since < 0.26 then 2 else 3
			local wide = 3.4 * (0.6 + 0.5 * out(at(since, 0, 0.12)) + 0.2 * at(since, 0.12, 0.42))
			state.puff:Show(stage, face * CFrame.new(0, 3, 0.9), V(wide, wide, 0.4))
		else
			state.puff:Hide()
		end
	end
	if t > (if state.as == "flight" then 0.5 else 0.72) and not state.done then
		state.done = true
		state.bits:Burst(if state.as == "flight" then 16 else 12)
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
	local wide = if eye then math.tan(rad(eye.FieldOfView or 70) / 2) / 0.7 else 1

	-- The mask before the picture; it turns away like a door.
	if eye and t < HALL + 0.34 then
		local come, near = out(at(t, 0.0, 0.1)), into(at(t, 0.13, 0.32))
		local turn = into(at(t, HALL + 0.02, HALL + 0.32))
		local size = 0.95 + 0.12 * come + 4.6 * near
		state.mask:Put(
			eye.CFrame
				* CFrame.new(3.4 * turn, -0.24 * near - 2.2 * (1 - come), -1.7 / wide)
				* CFrame.Angles(0, pi, 0.5 * (1 - come)),
			V(size * math.max(1 - turn, 0.01), size, 0.3)
		)
	else
		state.mask:Hide()
	end

	if inside then
		-- She hears the click behind her and turns; when it is bright she is with us again.
		local turned = if bright then 0 else soft(at(t, FIRST + 0.06, FIRST + 0.3))
		Away.walk(hero, 0, 0.35 * Ease.hop(at(t, FIRST + 0.02, FIRST + 0.2)), 0, 180 * turned)
	end

	-- How far she has come: she runs on the spot, the road runs under her.
	local gone = 25 * (math.min(t, STOP) - HALL)
	if t > STOP then
		gone += 25 * 0.12 * (1 - exp(-(t - STOP) / 0.12))
	end
	state.roads:Show(if not inside then 0 elseif bright then 2 else 1, ground)
	state.slabs:Show(if not inside then 0 elseif bright then 2 else 1, spot(0, 0.06, -(gone % 8)))
	local stopped = 25 * (STOP - HALL) + 3
	for i, gate in state.gates do
		-- At the end the first stands 6 behind her, the next 8 further each.
		local z = -6 - (i - 1) * APART + (stopped - gone)
		z = (z + 38) % (GATES * APART + 14) - 38
		local lit = t > FIRST + (i - 0.5) * LAMP
		if not inside or z > 9 then
			gate:Hide()
		elseif bright then
			-- The first is the frame, the others go up into the sky.
			local up = if i == 1 then 0 else 60 * into(at(t, BORN, BORN + 0.35))
			if up < 45 then
				gate:Show(2, spot(0, up, (if i == 1 then -11 else z)), if i == 1 then 1.5 else 1)
			else
				gate:Hide()
			end
		else
			gate:Show(
				if lit then 2 else 1,
				spot(0, 0, z),
				if lit then 1 + 0.03 * exp(-(t - FIRST - (i - 0.5) * LAMP) * 9) else 1
			)
		end
	end
	for i, lamp in state.lamps do
		local z = -1.6 - (i - 1) * APART + (stopped - gone)
		z = (z + 38) % (LAMPS * APART + 14) - 38
		local when = FIRST + (i - 1) * LAMP
		local lit = t > when
		if not inside or z > 7 then
			lamp:Hide()
		else
			local jump = if lit then 1 + 0.12 * exp(-(t - when) * 9) else 1
			local out2 = if bright then 1.12 else 1
			if t >= LIE and i == 1 then
				z -= 7
			end
			lamp:Show(if lit then 2 else 1, spot(0, 0, z), V(out2 * jump, jump, 1))
		end
	end

	-- The eyes at the end of the road, then the head.
	if inside and t > EYES and t < COME + 0.12 then
		local open = out(at(t, EYES, EYES + 0.1)) * (if t > EYES + 0.17 and t < EYES + 0.23 then 0.1 else 1)
		local size = 3.3 + 2.4 * into(at(t, COME - 0.1, COME + 0.12))
		state.eyes:Put(
			spot(0, 4.4, -37 + 14 * into(at(t, COME - 0.12, COME + 0.12))),
			V(size, size * math.max(open, 0.05), 1)
		)
	else
		state.eyes:Hide()
	end
	if inside and t > COME + 0.08 then
		local x, y, z, size, face, lean = 0, 0, 0, 0, 1, 0
		if t < BORN then
			-- Through the gate: far, near, and down to her.
			local near = out(at(t, COME + 0.08, COME + 0.38))
			local down = soft(at(t, BOOP - 0.14, BOOP)) - 0.35 * soft(at(t, BOOP + 0.06, BOOP + 0.24))
			x, y, z = 0, 4.6 + 3.0 * near - 0.5 * down, -30 + 25.6 * near + 2.2 * down
			size = 2.5
			face = if t > BOOP - 0.12 then 2 else 1
			lean = 0.1 * sin(t * 5) * (1 - down)
		else
			local s = t - BORN
			local lies = soft(at(t, LIE, LIE + 0.5))
			x, y, z = 4.9 * lies, 8.6 - 4.8 * lies + 0.15 * sin(s * 3), -4.6 + 2.2 * lies
			size = 2.35 * (1 + 0.1 * exp(-s * 6) * sin(s * 20)) - 0.25 * lies
			face = if t < LIE then 3 elseif t > LIE + 0.75 then 4 else 2
			lean = 0.07 * sin(s * 4) * (1 - lies) + 0.2 * lies
		end
		local own = spot(x, y, z) * CFrame.Angles(0, 0, lean)
		local scale = V(size, size, 0.6)
		state.head:Put(own, scale)
		state.face:Show(face, state.head:On(own, scale), scale)
	else
		state.head:Hide()
		state.face:Hide()
	end
	-- Five tails like a fan, one after the other; the sixth is the blanket.
	local lies = soft(at(t, LIE, LIE + 0.5))
	for i, tail in state.tails do
		if not inside or not bright then
			tail:Hide()
		elseif i == 6 then
			if lies > 0.02 then
				tail:Put(
					spot(-6.6 + 0.4 * (1 - lies), 0.75 + 0.1 * sin(t * 3), 1.5)
						* CFrame.Angles(0, 0, rad(82 + 40 * (1 - lies))),
					V(1.55, 2.5 * lies, 0.4)
				)
			else
				tail:Hide()
			end
		else
			-- From the middle outwards.
			local order = ({ 5, 3, 1, 2, 4 })[i]
			local s = t - BORN - (order - 1) * 0.07
			local a = (i - 3) * rad(35) + 0.05 * sin(t * 2.6 + i)
			local grow = pop(s, 0.6)
			tail:Put(
				spot(0.4 * (i - 3), 1.6 - 0.4 * lies, -6.4 - 0.1 * order) * CFrame.Angles(0, 0, a),
				V(4.3 * math.max(grow, 0.01), 4.3 * math.max(grow, 0.01), 0.5)
			)
		end
	end
	if inside and bright then
		local s = pop(t - BORN - 0.05, 0.6)
		state.body:Put(spot(0.6 * lies, 0, -3.6), V(1.55, 1.6 * math.max(s, 0.01) * (1 - 0.12 * lies), 0.5))
	else
		state.body:Hide()
	end

	-- Flowers of fire.
	for i, fire in state.fires do
		local s = t - BORN - 0.12 - (i - 1) * 0.42
		if inside and s > 0 then
			local round = floor(s / 1.7)
			local r = s % 1.7
			local x = ({ -17, 16, -11, 22 })[i] + 3 * sin(round * 2 + i)
			local y = ({ 19, 21.5, 27.5, 14 })[i]
			if r < 0.75 then
				fire:Show(1, spot(x, y, -27), 8.2 * pop(r, 0.62))
			elseif r < 1.25 then
				fire:Show(2, spot(x, y - 1.6 * (r - 0.75), -27), 8.8 * (1 - 0.3 * (r - 0.75)))
			else
				fire:Hide()
			end
		else
			fire:Hide()
		end
	end

	-- A leaf falls on the picture; and it was all a trick.
	if eye and t > SHUT - 0.34 and t < SHUT + 0.02 then
		local s = at(t, SHUT - 0.34, SHUT)
		state.leaf:Put(
			eye.CFrame
				* CFrame.new(0.5 * sin(s * 8) * (1 - s), 1.2 * (1 - s), -1.6 / wide)
				* CFrame.Angles(0, pi, 0.6 * sin(s * 7)),
			0.5 + 0.5 * s
		)
	elseif t > DAY + 0.3 and t < 7.68 then
		local s = at(t, DAY + 0.3, 7.66)
		local head = hero:Head().Position
		state.leaf:Put(
			Toon.upright(kit, head)
				* CFrame.new(-1.6 * sin(s * 5), 1.9 - 3.6 * s, -1.2)
				* CFrame.Angles(0, 0, 0.8 * sin(s * 7)),
			0.95 * (1 - into(at(t, 7.5, 7.66)))
		)
	else
		state.leaf:Hide()
	end
	if eye and t > SHUT - 0.02 and t < DAY + 0.42 then
		local since = t - SHUT + 0.02
		local open = t - DAY
		local stage = if open < 0.04 then 1 elseif open < 0.18 then 2 else 3
		local size = if stage == 1
			then 0.5 + 3.9 * out(clamp(since / 0.15, 0, 1))
			else 2.3 + 2.2 * clamp(open / 0.4, 0, 1)
		state.puff:Show(
			stage,
			eye.CFrame * CFrame.new(0, 0, -1.5 / wide) * CFrame.Angles(0, pi, 0.4 * since),
			V(size, size, 0.3)
		)
	else
		state.puff:Hide()
	end
	kit:Put(state.spot, spot(0, 4, -0.5))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

local rows: { any } = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s:Duck(0.1, 7)
			s:Sound("whoosh")
			s:Aura(0)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "fox.run", run)
			s.hero:Pose("run")
			s.hero:Face("determined")
			s:Lift(0.4, 0.1)
		end,
	},
	{
		STOP,
		function(s)
			Away.camera(s, "fox.lights", lights)
			s.hero:Pose("brace")
			s.hero:Face("surprised")
			s:Lift(0, 0.3)
			s:Sound("floor")
		end,
	},
	{
		STOP + 0.22,
		function(s)
			s.hero:Pose("stand")
		end,
	},
	{
		EYES,
		function(s)
			s.hero:Pose("tiptoe")
			s.hero:Face("o")
			s:Sound("bend")
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.foxlantern")
		end,
	},
	{
		COME,
		function(s)
			Away.camera(s, "fox.nose", nose)
			s.hero:Pose("stand")
			s:Lift(0.7, 0.2)
			s:Sound("thunder")
		end,
	},
	{
		BOOP - 0.1,
		function(s)
			s.hero:Pose("patted")
			s.hero:Face("blink")
			s:Lift(0, 0.2)
			s:Sound("sniff")
		end,
	},
	{
		BOOP,
		function(s)
			s:Sound("plink")
			s:Slow(0.6, 0.3)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("cheer")
			s.hero:Face("joy")
			Away.camera(s, "fox.born", born)
			s:Flash(0xFFF0D0, 0.1, 0.4)
			s:Shake(0.5)
			s:Lift(1, 0.15)
			s:Sound("awake.foxlantern")
			s.state.bits:Burst(34)
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, LIE - NAME - 0.05, -0.4)
			s:Sound("cheer")
		end,
	},
	{
		LIE,
		function(s)
			Away.camera(s, "fox.lie", lie)
			s.hero:Pose("sit")
			s.hero:Face("happy")
			s:Lift(0.15, 0.4)
			s:Sound("purr")
			s:Sound("thud")
		end,
	},
	{
		LIE + 0.75,
		function(s)
			s.hero:Face("tease")
			s:Sound("giggle")
		end,
	},
	{
		SHUT,
		function(s)
			s:Sound("poof")
		end,
	},
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("star")
			s.hero:Face("wink", 1)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
		end,
	},
}
-- The posts beat as they fly past; then every lantern has its own click.
for i = 1, 3 do
	table.insert(rows, {
		HALL + i * 0.32,
		function(s)
			s:Sound("whoosh")
			s:Shake(0.08)
		end,
	})
end
for i = 1, LAMPS do
	table.insert(rows, {
		FIRST + (i - 1) * LAMP,
		function(s)
			s:Sound(if i == LAMPS then "star" else "tick")
		end,
	})
end
for i = 1, 4 do
	table.insert(rows, {
		BORN + 0.12 + (i - 1) * 0.42,
		function(s)
			s:Sound("pop")
		end,
	})
end
table.sort(rows, function(a, b)
	return a[1] < b[1]
end)
piece.rows = rows

local function awake(when: number): { any }
	return {
		{
			0,
			function(s)
				s.hero:Face("determined")
				s:Sound("whoosh")
				s:Aura(0)
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("joy", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.foxlantern")
				s:Shake(0.2)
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
