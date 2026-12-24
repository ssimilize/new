--!native
--[[
	The Other Sock. Socks rain down until there is nothing else in the picture. A cave, a mountain of them; she stands before it
	and does not know that two eyes have opened behind her. She feels the breath. She turns. The greatest dragon there is holds
	out his fist, opens it, and there it lies: the second one. The other sock. He has kept it all his life. He cries, she cries,
	and his joy is a wall of fire as wide as the cave. Then he puts the pair on his horns, one on each.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Room = require(Build.Room)
local Socks = require(Build.Socks)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, pi, clamp, exp = math.sin, math.cos, math.rad, math.pi, math.clamp, math.exp
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop
local Brush = Toon.Brush

local HALL, RISE, BREATH, TURN, FIST, GIFT = 0.4, 1.0, 1.75, 2.15, 2.65, 3.05
local BORN, NAME, LIE, SHUT, DAY = 3.95, 4.5, 5.6, 6.85, 7.05
local STAND = 0.72

-- ─── The place ───────────────────────────────────────────────────────────────────────

local function cave(kit: any, lit: boolean): any
	return Toon.thing(kit, "dragonlord.cave" .. tostring(lit), function(w, c)
		local mix, k = w.Colour.mix, Socks.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		local top = if lit then k.wine else mix(k.wine, 0x120820, 0.6)
		if lit then
			room:Wall({
				{ -20, mix(k.red, k.wine, 0.25) },
				{ 8, mix(k.red, k.wine, 0.3) },
				{ 30, mix(k.red, k.wine, 0.62) },
				{ 60, mix(k.wine, 0x1C0818, 0.3) },
				{ 90, top },
			})
		else
			room:Wall({
				{ -20, mix(top, k.red, 0.25) },
				{ 6, mix(top, k.red, 0.18) },
				{ 24, mix(top, 0x3A2060, 0.35) },
				{ 55, top },
				{ 90, top },
			})
		end
		local stone = if lit then mix(k.wine, k.red, 0.25) else mix(top, 0x000000, 0.35)
		local edge = if lit then mix(k.red, k.ember, 0.4) else mix(top, 0x4A3070, 0.4)
		-- Stone that hangs from the roof and stands on the ground, like teeth.
		for i = -9, 9 do
			local turn = 180 + i * 12 + 3 * sin(i * 2.3)
			local wide, long = 4.4 + 1.6 * sin(i * 1.7), 11 + 9 * math.abs(sin(i * 2.9)) + math.abs(i) * 0.9
			room:Draw({
				-wide,
				14,
				wide,
				14,
				wide * 0.4,
				14 - long * 0.6,
				0.2,
				10 - long,
				-wide * 0.5,
				14 - long * 0.5,
			}, turn, 32, stone, 1)
			room:Draw(
				{ -wide * 0.6, 14, -wide * 0.2, 14, 0.1, 10.4 - long, -wide * 0.3, 14 - long * 0.5 },
				turn,
				32,
				edge,
				1.1
			)
			if i % 2 == 0 and math.abs(i) > 2 then
				room:Draw({
					-wide * 0.9,
					-6,
					wide * 0.9,
					-6,
					wide * 0.3,
					3 + long * 0.35,
					-wide * 0.2,
					4 + long * 0.3,
				}, turn + 5, 1, stone, 0.8)
			end
		end
		if not lit then
			-- What glitters in a hoard.
			for i = 1, 22 do
				local turn, up = 180 + 75 * sin(i * 5.3), 3 + 16 * math.abs(sin(i * 3.1))
				room:Draw(
					Brush.star(0, 0, 0.3 + 0.3 * math.abs(sin(i * 7.7)), 0.25, 4),
					turn,
					up,
					mix(k.gold, k.wine, 0.35),
					0.5
				)
			end
		end
		local floor = if lit then mix(k.red, k.wine, 0.45) else mix(top, k.red, 0.12)
		room:Floor({
			{ 0, if lit then mix(k.ember, k.red, 0.4) else mix(floor, k.red, 0.12) },
			{ 9, floor },
			{ 44, floor },
		})
		return room.shape
	end, Room.PLAIN)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function wide(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.7, 0, 1))
	return V(2.6 - 1.4 * s, 3.4 - 0.8 * s, 17 - 2.6 * s), V(0, 5.4 + 1.1 * s, -6), 58
end
local function breath(t: number): (Vector3, Vector3, number)
	return V(-0.9 + 0.3 * t, 4.3, 8.8 - 0.6 * t), V(0.3, 6.3, 0), 54
end
local function gift(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.3, 0, 1))
	return V(4.9 - 0.5 * s, 4.1, 8.8 + 0.4 * s), V(1.5 + 0.7 * s, 5.8, -5), 60 - 8 * s
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 5)
	return V(-1.4 + 0.5 * t, 2.8 + 0.2 * t, 7.6 + 8.8 * s), V(1.3 * s, 5.0 + 4.4 * s, -3), 64
end
local function lie(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.2, 0, 1))
	return V(1.6 + 0.6 * s, 4.0, 14.6 - 1.4 * s), V(2.1, 4.9, -1), 54
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "dragonlord",
	slot = "awakening",
	name = "The Other Sock",
	line = "Two eyes open in a mountain of socks. He has kept the second one for you.",
	set = "dragonlord",
	tier = 5,
	seconds = 7.8,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 90, parts = 75, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xFF2A3A, 0.45), mix(c.tip, 0xFF9A2E, 0.75)
	c.main, c.accent = mix(c.main, 0x180C1C, 0.6), mix(c.accent, 0xFFF6DC, 0.5)
	c.glow, c.metal = mix(c.glow, 0xFFB03A, 0.6), mix(c.metal, 0xFFD24A, 0.6)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xFFF08A
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0, heaps = {}, fire = {}, pair = {} }
	state.spot, state.mouth = kit:Point(), kit:Point()
	state.bits = kit:Spray(state.spot, {
		sprite = "flame",
		n = if as == "film" then 34 elseif as == "flight" then 16 else 12,
		life = { 0.5, 1.2 },
		speed = if as == "film" then { 8, 20 } else { 4, 9 },
		size = { { 0, 0.7 }, { 0.6, 0.5 }, { 1, 0 } },
		colour = { c.glow, 0xFFD24A, c.second },
		from = "ball",
		gravity = -4,
		drag = 2,
		glow = 0.7,
		behind = 1.5,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	state.head = Toon.flip(
		kit,
		if as == "film" then { Socks.head(kit), Socks.head(kit, true) } else { Socks.head(kit) }
	)
	state.wings = Socks.wings(kit)
	if as == "flight" then
		return state
	end
	Toon.rest()
	if as ~= "film" then
		state.face = Toon.flip(kit, { Socks.face(kit, "cross"), Socks.face(kit, "joy") })
		state.heaps[1] = Socks.heap(kit, 3)
		state.pair = { Socks.sock(kit, 0), Socks.sock(kit, 0) }
		return state
	end
	-- One sprinkle of sparks around the thing that matters most.
	state.shine = kit:Spray(state.mouth, {
		sprite = "star",
		rate = 14,
		n = 12,
		life = { 0.4, 0.8 },
		speed = { 1, 4 },
		size = { { 0, 0 }, { 0.3, 0.7 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xBFF6F2, c.metal },
		from = "ball",
		drag = 2,
		glow = 0.8,
	})
	state.shine:Rate(0)
	state.flood = Socks.flood(kit)
	Toon.rest()
	state.caves = Toon.flip(kit, { cave(kit, false), cave(kit, true) })
	Toon.rest()
	state.heaps =
		{ Socks.heap(kit, 2), Socks.heap(kit, 1), Socks.heap(kit, 1), Socks.heap(kit, 3), Socks.heap(kit, 3) }
	Toon.rest()
	state.face = Toon.flip(kit, {
		Socks.gleam(kit),
		Socks.face(kit, "cross"),
		Socks.face(kit, "wet"),
		Socks.face(kit, "cry"),
		Socks.face(kit, "joy"),
		Socks.face(kit, "wink"),
	})
	Toon.rest()
	state.chest = Socks.chest(kit)
	state.claw = Toon.flip(kit, { Socks.claw(kit, false), Socks.claw(kit, true) })
	state.tears = Toon.flip(kit, { Socks.tears(kit, 1), Socks.tears(kit, 2) })
	state.pair = { Socks.sock(kit, 0), Socks.sock(kit, 0) }
	Toon.rest()
	state.fire = { Socks.fire(kit, 1), Socks.fire(kit, 2), Socks.fire(kit, 3) }
	state.near = { Socks.fire(kit, 2), Socks.fire(kit, 3) }
	return state
end

local function short(state: any, t: number)
	local kit = state.kit
	local hero = kit.hero
	local feet = hero:Feet()
	local middle = hero:Middle().Position
	kit:Put(state.spot, CFrame.new(middle))
	if state.as == "flight" then
		-- The great wings open under her and beat twice; the way before her stays free.
		local s = t - 0.42
		local size = 1.25 * pop(s, 0.62) * (1 - into(at(t, 1.25, 1.55)))
		if size > 0.05 then
			local beat = 0.62 + 0.4 * cos(s * 9.5)
			state.wings:Put(
				feet * CFrame.new(0, 0.6 - 0.8 * beat, -0.9) * CFrame.Angles(0, pi, 0),
				V(size, size * beat, 0.4)
			)
		else
			state.wings:Hide()
		end
		state.head:Hide()
	else
		local open = 0.7
		local ground = feet.Position
		local face = Toon.upright(kit, ground)
		local s = t - open
		local leave = 1 - into(at(t, 1.62, 1.84))
		local up = pop(s + 0.08, 0.65) * leave
		if up > 0.04 then
			local own = face
				* CFrame.new(-2.5, -1.6 + 9.6 * up + 0.12 * sin(t * 6), 1.7)
				* CFrame.Angles(0, 0, 0.14 + 0.07 * sin(t * 5))
			local scale = V(1.75, 1.75, 0.4)
			state.head:Show(1, own, scale)
			state.face:Show(if s < 0.32 then 1 else 2, state.head.things[1]:On(own, scale), scale)
			state.wings:Put(
				face * CFrame.new(0, 1.0, 2.2),
				V(1.2 * up, 1.35 * up * (0.85 + 0.15 * sin(t * 8)), 0.3)
			)
			for i, one in state.pair do
				local side = if i == 1 then -1 else 1
				-- On its horns.
				one:Put(
					own
						* CFrame.new(-side * 1.62, 1.96, -0.4)
						* CFrame.Angles(0, 0, pi - 0.12 * side + 0.06 * sin(t * 7 + i)),
					1.6 * pop(s - 0.3, 0.6)
				)
			end
		else
			state.head:Hide()
			state.face:Hide()
			state.wings:Hide()
			for _, one in state.pair do
				one:Hide()
			end
		end
		local grow = pop(t - 0.3, 0.6) * leave
		if t > 0.3 and grow > 0.04 then
			state.heaps[1]:Put(face * CFrame.new(0, -0.1, -0.9 + 1.7), V(3.6 * grow, 5.4 * grow, 0.4))
		else
			state.heaps[1]:Hide()
		end
	end
	if t > (if state.as == "flight" then 0.45 else 0.72) and not state.done then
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
	local lens = if eye then math.tan(rad(eye.FieldOfView or 70) / 2) / 0.7 else 1

	-- Socks rain down, fill the picture, and fall on.
	if eye and t < HALL + 0.36 then
		local fall = 3.4 * (1 - into(at(t, 0.0, 0.32))) - 3.6 * into(at(t, HALL + 0.02, HALL + 0.34))
		state.flood:Put(
			eye.CFrame * CFrame.new(0, fall, -1.7 / lens) * CFrame.Angles(0, pi, 0.05 * sin(t * 40)),
			V(1, 1, 0.3)
		)
	else
		state.flood:Hide()
	end
	state.caves:Show(if not inside then 0 elseif bright then 2 else 1, ground)

	if inside then
		-- She stands on what is left of the last avalanche.
		local turned = if bright then 0 else soft(at(t, TURN, TURN + 0.2))
		Away.walk(hero, 0, STAND + 0.5 * hop(at(t, TURN - 0.04, TURN + 0.2)), 0, 180 * turned)
	end

	-- The mountain. It trembles before it has eyes.
	local shake = if t > RISE and t < BREATH then 0.12 * sin(t * 53) else 0
	local rows = {
		{ -1 + shake, -0.4, -15, 14, if bright then 5.5 else 6.6 },
		{ -11.5 - (if bright then 5 else 0), -0.3, -10.5, 9.5, if bright then 7 else 9 },
		{ 12.5 + (if bright then 4 else 0), -0.3, -11.5, 10, if bright then 7 else 10 },
		{ 0.2, -0.05, 0.75, 3.4, 3.9 },
		{ if t < BREATH then -5.5 else -7, -0.4, 5.2, 3.6, 4.0 },
	}
	for i, heap in state.heaps do
		local row = rows[i]
		if inside and not (i == 5 and t > BREATH) then
			heap:Put(spot(row[1], row[2], row[3]), V(row[4], row[5], 0.7))
		else
			heap:Hide()
		end
	end

	-- He.
	if inside and t > RISE then
		local x, y, z, size, face, lean, dark = 0, 0, 0, 4.4, 1, 0, 2
		local cry = false
		if t < BREATH then
			local up = soft(at(t, RISE + 0.1, BREATH - 0.05))
			x, y, z = 0.4, -2 + 14.0 * up, -17 + 1.0 * up
			face = if t > RISE + 0.42 and not (t > RISE + 0.6 and t < RISE + 0.66) then 1 else 0
		elseif t < TURN then
			-- Close behind her; one sees only what looks at her.
			local s = at(t, BREATH, TURN)
			x, y, z, size = 0.5, 10.6 - 0.5 * s, -8.5 + 0.9 * s, 3.9
		elseif t < BORN then
			local near = out(at(t, TURN + 0.05, TURN + 0.4))
			x, y, z, size, dark = 5.2, 9.2 - 0.6 * near, -9 + 1.4 * near, 3.5, 1
			face = if t < GIFT + 0.22 then 2 else 3
			lean = 0.06 * sin(t * 4) + (if t > GIFT + 0.22 then 0.1 else 0)
		else
			local s = t - BORN
			local lies = soft(at(t, LIE, LIE + 0.4))
			dark, cry = 1, t < LIE - 0.25
			x, y, z = 4.7 + 1.2 * lies, 15.0 - 11.3 * lies + 0.16 * sin(s * 9) * (1 - lies), -8 + 4.8 * lies
			size = 4.6 * (1 + 0.08 * exp(-s * 6) * sin(s * 20)) - 1.6 * lies
			face = if cry then 4 elseif t < LIE + 0.85 then 5 else 6
			lean = 0.14 + 0.06 * sin(s * 6) * (1 - lies)
		end
		local own = spot(x, y, z) * CFrame.Angles(0, 0, lean)
		local scale = V(size, size, 0.6)
		state.head:Show(dark, own, scale)
		state.face:Show(face, state.head.things[dark]:On(own, scale), scale)
		if cry then
			state.tears:Show(
				math.floor(t * 7) % 2 + 1,
				state.head.things[dark]:On(own * CFrame.new(0, 0, -0.2), scale),
				scale
			)
		else
			state.tears:Hide()
		end
		state.nose = own.Position
		-- The pair on its horns.
		if t > LIE - 0.05 then
			for i, one in state.pair do
				local side = if i == 1 then -1 else 1
				one:Put(
					own
						* CFrame.new(-side * 0.93 * size, 1.12 * size, -0.62)
						* CFrame.Angles(0, 0, pi - 0.12 * side + 0.05 * sin(t * 5 + i)),
					2.75 * pop(t - LIE + 0.05 - 0.1 * i, 0.55)
				)
			end
		end
		if bright then
			local grow = pop(t - BORN - 0.03, 0.6)
			if t < LIE then
				state.chest:Put(spot(x, -0.3, z - 1.0), V(size * 1.0, size * 1.5, 0.5))
			else
				state.chest:Hide()
			end
			state.wings:Put(
				spot(x * 0.4, if t < LIE then 6.2 else 2.4, z - 1.6),
				V(
					size * 0.98 * math.max(grow, 0.01),
					size * 0.92 * math.max(grow, 0.01) * (1 + 0.07 * sin(t * 6)),
					0.5
				)
			)
		else
			state.chest:Hide()
			state.wings:Hide()
		end
	else
		for _, thing in { state.head, state.face, state.tears, state.chest, state.wings } do
			thing:Hide()
		end
	end

	-- His hand, and in it the only thing that matters.
	local shine = 0
	if inside and t > FIST - 0.1 and t < BORN then
		local open = t > GIFT
		local up = out(at(t, FIST - 0.1, FIST + 0.2))
		local kick = if open then exp(-(t - GIFT) * 9) * sin((t - GIFT) * 30) else 0
		local own = spot(3.9, -4.6 + 7.6 * up, -2.2) * CFrame.Angles(0, 0, 0.06)
		local size = 1.75 * (1 + 0.12 * kick)
		state.claw:Show(if open then 2 else 1, own, V(size, size, 0.5))
		if open then
			local rise = pop(t - GIFT, 0.55)
			state.pair[1]:Put(
				own * CFrame.new(0.25, 0.5 + 1.9 * rise, -0.5) * CFrame.Angles(0, 0, 0.12 * sin(t * 5)),
				2.3 * math.max(rise, 0.05)
			)
			kit:Put(state.mouth, own * CFrame.new(0, 1.3, -0.9))
			shine = 1
		else
			state.pair[1]:Hide()
		end
		state.pair[2]:Hide()
	else
		state.claw:Hide()
	end
	state.shine:Rate(shine)
	if t > GIFT and not state.shone then
		state.shone = true
		state.shine:Burst(12)
	end
	-- One in each hand, held up for the whole cave to see.
	if inside and bright and t < LIE - 0.05 then
		local s = t - BORN
		for i, one in state.pair do
			local side = if i == 1 then -1 else 1
			one:Put(
				spot(side * 2.25, STAND + 6.0 + 0.2 * sin(s * 9), 0.6)
					* CFrame.Angles(0, 0, side * 0.12 + 0.3 * sin(s * 9 + i)),
				2.0 * pop(s + 0.06, 0.6)
			)
		end
	elseif not inside or t < FIST then
		state.pair[1]:Hide()
		state.pair[2]:Hide()
	end

	-- Joy, as wide as the cave.
	for i, fire in state.fire do
		if inside and bright then
			local s = t - BORN - 0.04 * i
			local up = pop(s, 0.7) * (if t > LIE then 0.72 else 1)
			fire:Put(
				spot(1.1 * sin(t * (3 + i) + i), -0.5, ({ -17.6, -16.2, if t < LIE then -2.6 else -13 })[i]),
				V(
					({ 2.6, 2.5, 1.25 })[i],
					({ 3.1, 1.9, if t < LIE then 3.1 else 2 })[i]
						* math.max(up, 0.01)
						* (1 + 0.09 * sin(t * (9 + i * 2))),
					1
				)
			)
		else
			fire:Hide()
		end
	end
	-- And at the end it fills the picture.
	if eye and t > SHUT - 0.26 and t < DAY + 0.42 then
		for i, fire in state.near do
			local up = out(at(t, SHUT - 0.26 + 0.05 * (2 - i), SHUT + 0.02))
				- into(at(t, DAY + 0.05 * i, DAY + 0.38))
			fire:Put(
				eye.CFrame
					* CFrame.new(0.12 * sin(t * 13 + i), -3.1 + 3.5 * up, (-1.75 + 0.06 * i) / lens)
					* CFrame.Angles(0, pi, 0),
				V(0.42, 0.5 + 0.05 * sin(t * 17 + i), 0.2)
			)
		end
	else
		state.near[1]:Hide()
		state.near[2]:Hide()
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
			s:Sound("rustle")
			s:Sound("slide")
			s:Aura(0)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "sock.wide", wide)
			s.hero:Pose("ready")
			s.hero:Face("smirk")
			s:Sound("wind")
		end,
	},
	{
		RISE,
		function(s)
			s:Shake(0.35)
			s:Sound("floor")
			s:Sound("rustle")
		end,
	},
	{
		RISE + 0.42,
		function(s)
			s:Sound("bend")
		end,
	},
	{
		BREATH,
		function(s)
			Away.camera(s, "sock.breath", breath)
			s.hero:Pose("stand")
			s.hero:Face("wobble")
			s:Lift(0.9, 0.15)
			s:Sound("gust")
			s:Sound("purr")
		end,
	},
	{
		TURN,
		function(s)
			Away.camera(s, "sock.gift", gift)
			s.hero:Pose("tiptoe")
			s:Lift(0.3, 0.3)
			s:Sound("jump")
		end,
	},
	{
		FIST,
		function(s)
			s.hero:Pose("brace")
			s:Shake(0.3)
			s:Sound("thud")
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.dragonlord")
		end,
	},
	{
		GIFT,
		function(s)
			s.hero:Pose("tiptoe")
			s:Sound("rare")
			s:Lift(0.1, 0.3)
		end,
	},
	{
		GIFT + 0.45,
		function(s)
			s:Sound("sad")
			s:Sound("sniff")
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("cheer")
			s.hero:Face("joy")
			Away.camera(s, "sock.born", born)
			s:Flash(0xFFC46A, 0.1, 0.4)
			s:Shake(0.9)
			s:Lift(1, 0.15)
			s:Sound("awake.dragonlord")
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
			Away.camera(s, "sock.lie", lie)
			s.hero:Pose("proud")
			s.hero:Face("happy")
			s:Lift(0.3, 0.4)
			s:Sound("purr")
			s:Sound("thud")
			s:Shake(0.3)
		end,
	},
	{
		LIE + 0.85,
		function(s)
			s.hero:Face("tease")
			s:Sound("giggle")
		end,
	},
	{
		SHUT - 0.2,
		function(s)
			s:Sound("fire")
			s:Sound("whoosh")
		end,
	},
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
				s:Sound("rustle")
				s:Aura(0)
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("joy", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.dragonlord")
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

piece.flight = { seconds = 1.6, rows = awake(0.45), budget = { particles = 40, parts = 8, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.72), budget = { particles = 24, parts = 16, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
