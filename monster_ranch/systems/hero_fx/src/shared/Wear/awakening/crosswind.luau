--!native
--[[
	You Dropped This. A ship over a sea of clouds. She lets the anchor go with a great gesture; far below it hits something, and
	that something has a head. The gull is awake now. Through the telescope: clouds, clouds, an eye. It comes up beside the ship
	and does not stop coming: a kraken with a bump, and on one arm hangs her anchor. It bends down to her. She has a plaster.
	That was all it wanted. It takes the whole ship on its head, a sail on every arm, up into the sun. Later it sits on board
	with a hat of its own and may hold the anchor. It holds it well, for a while. Far below, somebody else says ow.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Reel = require(Build.Reel)
local Ship = require(Build.Ship)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, rad, exp, abs, floor, min, max =
	math.sin, math.rad, math.exp, math.abs, math.floor, math.min, math.max
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, DROP, BONK, LOOK, LENS, EYE = 0.46, 0.82, 1.24, 1.5, 1.88, 2.14
local RISE, FACE, BEND, POKE = 2.62, 3.28, 3.5, 3.74
local BORN, NAME, HOME, SLIP, THUD, WHO, SHUT, DAY = 4.1, 4.75, 5.85, 6.36, 6.62, 6.8, 7.15, 7.3
local GRR, OH, SHY, HAPPY = 1, 2, 3, 4
local SLEEP, UP, SIDE = 1, 2, 3
-- Its arms when it flies: side, angle from straight up, size.
local WINGS = {
	{ -1, 30, 1.75 },
	{ 1, 30, 1.75 },
	{ -1, 62, 1.9 },
	{ 1, 62, 1.9 },
	{ -1, 96, 1.6 },
	{ 1, 96, 1.6 },
}

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function deck(t: number): (Vector3, Vector3, number)
	return V(2.6 + 0.8 * t, 1.6, 19 - 0.8 * t), V(2.2 + 0.7 * t, 2.7 - 0.8 * t, 0), 50
end
local function look(t: number): (Vector3, Vector3, number)
	return V(-0.6, 3.3, 10.6 - 1.2 * t), V(1.5, 3.0, 0), 46
end
local function lens(t: number): (Vector3, Vector3, number)
	return V(12, 1, 8), V(12 + 5 * soft(at(t, 0, 0.3)), -2.2 - 1.2 * at(t, 0, 0.3), -14), 38
end
local function rise(t: number): (Vector3, Vector3, number)
	return V(3.5, -2.2, 25), V(7.6, 6.6 + 3.4 * soft(at(t, 0, 0.5)), -3), 72
end
local function face(t: number): (Vector3, Vector3, number)
	return V(1.6 + 0.6 * t, 3.4, 13.6 - 0.9 * t), V(3.7, 3.6, 0), 52
end
local function born(t: number): (Vector3, Vector3, number)
	-- Mast, ship and all of the octopus, and under its chin room for the name: it must not lie over her.
	local far = soft(at(t, 0.4, 0.92))
	local s = 1 - exp(-t * 5)
	return V(-1.6 * (1 - s) + 0.4 * t, 2.2 - 7.7 * far, 6.4 + 3 * s + 26.6 * far),
		V(0, 3.9 - 11 * far, 0),
		58 + 10 * far
end
local function home(t: number): (Vector3, Vector3, number)
	return V(1.4, 2.4, 17.5 - 0.5 * t), V(2.7, 2.2 - 0.5 * soft(at(t, 0.5, 1)), 0), 52
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "crosswind",
	slot = "awakening",
	name = "You Dropped This",
	line = "You drop the anchor. The one it fell on brings it back.",
	set = "crosswind",
	tier = 5,
	seconds = 8.1,
	channels = { "main", "second", "metal" },
	budget = { particles = 90, parts = 90, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFF7A2E, 0.85), mix(c.tip, 0xFFD24A, 0.85)
	c.main, c.second = mix(c.main, 0xE8203C, 0.75), mix(c.second, 0xFFFFFF, 0.6)
	c.metal, c.glow = mix(c.metal, 0xFFD23C, 0.8), mix(c.glow, 0xFFF0B0, 0.5)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0x7A5AF0, 0xE0D0FF
	return new
end

local function moods(kit: any, list: { string }, fn: any): any
	local all = {}
	for i, mood in list do
		all[i] = fn(kit, mood)
	end
	Toon.rest()
	return Toon.flip(kit, all)
end

local function arm(kit: any, mirrored: boolean): any
	return Toon.flip(kit, { Ship.arm(kit, 1, mirrored), Ship.arm(kit, 2, mirrored) })
end

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if film then 12 else 3, 1, 2)
	state.stars = kit:Spray(state.spot, {
		sprite = "star",
		n = if film then 40 else 12,
		life = { 0.9, 1.6 },
		speed = if film then { 9, 22 } else { 4, 8 },
		size = { { 0, 0.2 }, { 0.25, if film then 1.2 else 0.5 }, { 1, 0 } },
		colour = { 0xFFD23C, 0xFFF3B0, 0xFFFFFF, 0xC3A6FF },
		from = "up",
		spread = 70,
		gravity = 12,
		drag = 0.9,
		spin = { -200, 200 },
		glow = 0.3,
	})
	state.puff = kit:Spray(state.spot, {
		sprite = "puff",
		n = if film then 30 else 8,
		life = { 0.4, 0.9 },
		speed = if film then { 5, 13 } else { 3, 6 },
		size = { { 0, 0.5 }, { 0.3, if film then 2.2 else 0.9 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xE4DAFF },
		from = "up",
		spread = 60,
		drag = 2,
	})
	state.arms, state.sails = {}, {}
	for i = 1, if film then #WINGS else 2 do
		state.arms[i] = arm(kit, i % 2 == 0)
		state.sails[i] = Ship.sail(kit)
		Toon.rest()
	end
	if not film then
		if as == "flight" then
			state.hull = Ship.hull(kit)
		else
			state.kraken = Ship.kraken(kit, "happy")
			state.plaster = Ship.plaster(kit)
		end
		return state
	end
	state.reel = Reel.new(kit, { HALL, BORN, HOME, { SHUT, DAY } })
	state.skies = Toon.flip(kit, { Ship.sky(kit, 1), Ship.sky(kit, 2) })
	Toon.rest()
	state.back, state.hull = Ship.back(kit), Ship.hull(kit)
	Toon.rest()
	state.kraken = moods(kit, { "grr", "oh", "shy", "happy" }, Ship.kraken)
	state.gull = moods(kit, { "sleep", "oh", "side" }, Ship.gull)
	state.near, state.far = {}, {}
	for i = 1, 2 do
		state.near[i] = Toon.flip(kit, { Ship.cloud(kit, 1), Ship.cloud(kit, 3) })
		state.far[i] = Toon.flip(kit, { Ship.cloud(kit, 2), Ship.cloud(kit, 4) })
		Toon.rest()
	end
	state.eye = Toon.flip(kit, { Ship.eye(kit, true), Ship.eye(kit, false) })
	state.anchor, state.chain = Ship.anchor(kit), Ship.chain(kit)
	state.lens, state.wipe, state.scope = Ship.lens(kit), Ship.wipe(kit), Ship.scope(kit)
	state.plaster, state.bonk, state.cap = Ship.plaster(kit), Ship.bonk(kit), Ship.cap(kit)
	-- Everything that is in the room, to be put away at once.
	state.all = {
		state.arms,
		state.sails,
		state.back,
		state.hull,
		state.kraken,
		state.gull,
		state.near,
		state.far,
		state.eye,
		state.anchor,
		state.chain,
		state.lens,
		state.scope,
		state.plaster,
		state.bonk,
		state.cap,
	}
	return state
end

-- One arm with its sail: from `own` up; the tip is on its side.
local function wing(state: any, i: number, own: CFrame, size: number, cloth: number, t: number)
	if size < 0.05 then
		state.arms[i]:Hide()
		state.sails[i]:Hide()
		return
	end
	local kind = 1 + floor(t * 3.4 + i * 0.4) % 2
	state.arms[i]:Show(kind, own, V(size, size, 0.3))
	if cloth < 0.05 then
		state.sails[i]:Hide()
		return
	end
	local u, v = Ship.tip(kind)
	local side = if i % 2 == 0 then -1 else 1
	local tip = (own * CFrame.new(-u * side * size, v * size, 0)).Position
	local flat = CFrame.new(tip) * state.flat * CFrame.Angles(0, 0, 0.08 * sin(t * 5 + i))
	state.sails[i]:Put(flat * CFrame.new(0, 0.2, 0.12), V(cloth, cloth * (0.94 + 0.06 * sin(t * 9 + i)), 0.3))
end

local function short(state: any, t: number)
	local kit = state.kit
	local feet = kit.hero:Feet()
	local flight = state.as == "flight"
	local from, last = if flight then 0.3 else 0.45, if flight then 1.25 else 1.5
	local s = t - from
	local shown = if s > 0 then min(pop(s, 0.5), 1.1) * (1 - into(at(t, last, last + 0.3))) else 0
	local own = Toon.upright(kit, feet.Position + V(0, if flight then 0.8 else 0, 0))
	state.flat = own.Rotation
	local size = max(shown, 0)
	kit:Put(state.spot, own * CFrame.new(0, 1.4, 0))
	if s > 0.05 and not state.done then
		state.done = true
		state.stars:Burst(12)
		state.puff:Burst(8)
	end
	for i = 1, 2 do
		local side = if i == 1 then -1 else 1
		local beat = 0.16 * sin(t * 9)
		local base = own * CFrame.new(-side * (if flight then 1.0 else 2.6), if flight then 0.6 else 0.4, 1.5)
		wing(
			state,
			i,
			base * CFrame.Angles(0, 0, side * (0.85 + beat)),
			size * (if flight then 0.36 else 0.6),
			size * (if flight then 0.72 else 1.0),
			t
		)
	end
	if flight then
		state.hull:Put(
			own * CFrame.new(0, -0.1 + 0.12 * sin(t * 7), -1.0) * CFrame.Angles(0, 0, 0.05 * sin(t * 6)),
			V(0.36, 0.36, 0.3) * size
		)
	else
		-- It looks round her, cheek to cheek.
		local big = 0.66 * size
		local head = own
			* CFrame.new(-3.0, 4.2 * shown - 0.9 + 0.2 * sin(t * 8), 1.2)
			* CFrame.Angles(0, 0, -0.2 + 0.05 * sin(t * 6))
		if big > 0.05 then
			state.kraken:Put(head, V(big, big, 0.3))
			state.plaster:Put(head * CFrame.new(2.5 * big, 5.7 * big, -0.2), V(0.9, 0.9, 0.3) * big)
		else
			state.kraken:Hide()
			state.plaster:Hide()
		end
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

	-- The sail that falls over the picture.
	local over = 1.4
	if t < HALL then
		over = 1.4 - 2.6 * into(at(t, 0.1, 0.4))
	elseif t < DROP then
		over = -1.2 + 2.6 * soft(at(t, HALL + 0.03, HALL + 0.36))
	elseif t > SHUT - 0.3 and t < DAY then
		over = 1.4 - 2.6 * into(at(t, SHUT - 0.28, SHUT))
	elseif t >= DAY then
		over = -1.2 + 2.6 * soft(at(t, DAY + 0.03, DAY + 0.38))
	end
	if over < 1.35 then
		reel:Over(state.wipe, 0.05 * sin(t * 11), over, 1, 0.03 * sin(t * 8), 3)
	else
		state.wipe:Hide()
	end

	local place = if t < BORN then 1 elseif t < HOME then 2 else 3
	state.skies:Show(if not inside then 0 elseif place == 2 then 2 else 1, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	state.flat = reel.ground.Rotation
	local s = t - BORN

	-- ─── The ship: it rides on the clouds, and it feels what is hit below it ───
	local jolt = if t > BONK and t < LOOK
		then exp(-(t - BONK) * 7) * sin((t - BONK) * 30)
		elseif t > THUD and place == 3 then 0.6 * exp(-(t - THUD) * 7) * sin((t - THUD) * 30)
		else 0
	local ride = 0.14 * sin(t * 2.6) + 0.5 * jolt
	if place == 2 then
		ride = 0.9 * exp(-s * 3) * sin(s * 9) + 0.35 * sin(s * 5)
	end
	local roll = 0.012 * sin(t * 2) + 0.05 * jolt + (if place == 3 then 0.035 else 0)
	local ship = spot(0, ride, 0) * CFrame.Angles(0, 0, roll)
	-- What is on board: x to the right, up from the deck, near.
	local function board(x: number, y: number, z: number): CFrame
		return ship * CFrame.new(-x, y, -z)
	end
	state.back:Put(ship * CFrame.new(0, 0, 0.7), V(1, 1, 0.3))
	state.hull:Put(ship * CFrame.new(0, 0, -0.75), V(1, 1, 0.3))

	-- ─── She ───
	local x, z, turn = 0, 0, 0
	if t < DROP then
		turn = -12
	elseif t < LOOK then
		x, turn = 0.6, -38
	elseif t < RISE then
		x, turn = 0, -58
	elseif t < BORN then
		turn = -62
		x = 1.0 * soft(at(t, POKE - 0.24, POKE - 0.04)) - 0.4 * soft(at(t, POKE + 0.1, POKE + 0.3))
	elseif t < HOME then
		x, turn = 0, 0
	else
		x, turn = 0.9, -38
	end
	local hers = board(x, 0, z)
	Away.walk(hero, x, ride + x * -sin(roll), z, turn)
	if t > LOOK and t < BORN then
		Away.gaze(hero, reel.eye, 0.85, if t > RISE and t < BEND then 22 else 0)
	elseif t > SLIP then
		Away.gaze(hero, reel.eye, 0.7, -14)
	else
		Away.gaze(hero, nil)
	end

	-- ─── Clouds ───
	do
		local day = if place == 2 then 2 else 1
		local fall = if place == 2 then 15 * out3(at(s, 0, 0.9)) else 0
		local drift = t * 1.3
		state.near[1]:Show(
			day,
			spot(-drift, -3.6 - 0.2 * sin(t * 1.7) + 9 * (if place == 2 then 1 else 0) - 1.8 * fall, 3.4),
			V(2, 1.15, 0.3)
		)
		state.near[2]:Show(
			day,
			spot(8 - 1.6 * drift, -5.4 + 9 * (if place == 2 then 1 else 0) - 1.75 * fall, 6),
			V(1.9, 1.15, 0.3)
		)
		state.far[1]:Show(day, spot(4 - 0.6 * drift, -1.6 - 1.2 * fall, -7), V(2.2, 1.2, 0.3))
		state.far[2]:Show(day, spot(-6 - 0.4 * drift, 1.0 - 1.1 * fall, -20), V(2.6, 1.6, 0.3))
	end

	-- ─── It ───
	local kraken = state.kraken
	local bump: CFrame? = nil -- where it hurts
	local big = 1
	if place == 1 and t > RISE then
		local own, mood, tilt
		if t < FACE then
			local up = out3(at(t, RISE, FACE - 0.1))
			own, big, tilt, mood = spot(18.5, -24 + 31 * up, -5), 2.7, 0.05 * sin(t * 6), GRR
		else
			-- It bends down to her; it has something to show.
			local b = soft(at(t, BEND - 0.12, BEND + 0.12))
			local hurt = if t > POKE then exp(-(t - POKE) * 8) * sin((t - POKE) * 34) else 0
			own = spot(8.6 - 0.3 * b, 4.4 - 1.9 * b + 0.1 * sin(t * 5) + 0.2 * hurt, -0.35)
			tilt = -0.56 * b - 0.05 * hurt
			big = 1.02
			mood = if t < BEND + 0.1 then GRR elseif t < POKE then SHY elseif t < POKE + 0.14 then OH else HAPPY
		end
		own *= CFrame.Angles(0, 0, tilt)
		kraken:Show(mood, own, V(big, big, 0.3))
		bump = own * CFrame.new(2.5 * big, 5.72 * big, -0.3)
	elseif place == 2 then
		big = 1.95
		local own = spot(0, -12.6 + ride - 9 * (1 - out3(at(s, 0.1, 0.6))), -2.4)
			* CFrame.Angles(0, 0, 0.03 * sin(s * 5))
		kraken:Show(HAPPY, own, V(big, big, 0.3))
	elseif place == 3 then
		big = 0.72
		local own = board(6.2, 3.1 + 0.08 * sin(t * 4), 0.1) * CFrame.Angles(0, 0, 0.06 * sin(t * 2.2))
		kraken:Show(if t > SLIP then (if t > THUD + 0.05 then SHY else OH) else HAPPY, own, V(big, big, 0.3))
		bump = own * CFrame.new(2.5 * big, 5.72 * big, -0.3)
		state.cap:Put(
			own * CFrame.new(-0.7 * big, 6.0 * big, -0.25) * CFrame.Angles(0, 0, -0.12),
			V(1.9, 1.9, 0.3)
		)
	else
		kraken:Hide()
	end
	if place ~= 3 then
		state.cap:Hide()
	end
	if bump and (t > POKE - 0.16 or place == 3) then
		-- She throws it, it sticks.
		local fly = if place == 3 then 1 else at(t, POKE - 0.16, POKE)
		local own = bump
		if fly < 1 then
			own = CFrame.new(board(2.0, 3.6, 0.6).Position:Lerp(bump.Position, fly))
				* state.flat
				* CFrame.Angles(0, 0, 7 * (1 - fly))
		end
		local p = if fly < 1 then 0.6 + 0.4 * fly elseif place == 3 then 1 else 1 + 0.5 * exp(-(t - POKE) * 9)
		state.plaster:Put(own, V(1.1, 1.1, 0.3) * big * p)
	else
		state.plaster:Hide()
	end

	-- ─── Its arms ───
	local hang: Vector3? = nil -- where the anchor hangs
	for i, row in WINGS do
		local side = row[1]
		if place == 2 then
			local open = min(pop(s - 0.04 * i, 0.75), 1.12)
			local beat = 0.13 * sin(s * 7.5 - i * 0.25)
			local own = spot(side * 6.4, -10.8 + ride, -3.4 - 0.4 * i)
				* CFrame.Angles(0, 0, side * (rad(row[2]) * open + beat))
			wing(state, i, own, row[3] * max(open, 0), 2.1 * at(s, 0.1, 0.35), t)
		elseif place == 1 and t > RISE and i <= 4 then
			state.sails[i]:Hide()
			local own, size
			if t < FACE then
				local up = out3(at(t, RISE + 0.05 * i, FACE))
				local where = ({ { -12, 1.9 }, { 35, 2.4 }, { -21, 2.3 }, { 6.5, 1.9 } })[i]
				own = spot(where[1], -24 + 20 * up, -8 - i) * CFrame.Angles(0, 0, 0.12 * sin(t * 4 + i))
				size = where[2]
			else
				local where = ({ { -5.6, 1.0, 1.2 }, { 14.5, 1.1, -3 }, { -9.5, 0.9, -3 }, { 19, 1.2, -4 } })[i]
				own = spot(where[1], -5.2, where[3]) * CFrame.Angles(0, 0, 0.07 * sin(t * 4 + i))
				size = where[2]
			end
			wing(state, i, own, size, 0, t)
			if i == 1 then
				local u, v = Ship.tip(1 + floor(t * 3.4 + 0.4) % 2)
				hang = (own * CFrame.new(-u * size, v * size - 0.2, -0.3)).Position
			end
		elseif place == 3 and i <= 2 then
			state.sails[i]:Hide()
			-- One holds the anchor over the rail, one is round the mast.
			local own = if i == 1
				then board(9.4, -1.6, 1.2) * CFrame.Angles(0, 0, 0.1 * sin(t * 3) + 0.05)
				else board(1.4, -0.6, -0.3) * CFrame.Angles(0, 0, -0.35)
			wing(state, i, own, if i == 1 then 0.55 else 0.42, 0, t)
			if i == 1 then
				hang = (own * CFrame.new(-0.7, 5.4, -0.3)).Position
			end
		else
			state.arms[i]:Hide()
			state.sails[i]:Hide()
		end
	end

	-- ─── The anchor ───
	local hawse = board(7.7, 1.0, 1.5).Position
	if place == 1 and t < LOOK then
		local f = max(t - DROP, 0)
		local low = 1.6 + 1.2 * f + 34 * f * f
		local swing = if f == 0 then 0.12 * sin(t * 4) else 0
		if low < 13 then
			local own = CFrame.new(hawse - V(0, low - 1.2, 0)) * state.flat * CFrame.Angles(0, 0, swing)
			state.anchor:Put(own, V(1.15, 1.15, 0.3))
			reel:Line(state.chain, hawse + V(0, 0.4, 0), own * V(0, -0.1, 0.1), 1.3)
		else
			state.anchor:Hide()
			reel:Line(
				state.chain,
				hawse + V(0, 0.4, 0),
				hawse - V(0.2 * sin(t * 40) * exp(-(t - BONK) * 5), 11, 0),
				1.3
			)
		end
	elseif hang then
		local f = if place == 3 then max(t - SLIP, 0) else 0
		local low = 40 * f * f
		if low < 16 then
			local much = if place == 1 and t < FACE then 2.0 else 1.1
			state.anchor:Put(
				CFrame.new(hang - V(0, low, 0)) * state.flat * CFrame.Angles(0, 0, 0.2 * sin(t * 5) + 2 * f),
				V(much, much, 0.3)
			)
		else
			state.anchor:Hide()
		end
		state.chain:Hide()
	else
		state.anchor:Hide()
		state.chain:Hide()
	end
	-- The star of the hit comes up out of the clouds.
	local hit = if place == 1 then t - BONK elseif place == 3 then t - THUD else -1
	if hit > 0 and hit < 0.3 then
		local much = 2.1 * min(pop(hit, 0.3), 1.2) * (1 - into(at(hit, 0.2, 0.3)))
		state.bonk:Put(
			spot(if place == 1 then 7.4 else 8.4, -2.7 + 2 * hit, 7) * CFrame.Angles(0, 0, 0.3 * hit),
			V(much, much, 0.3)
		)
	else
		state.bonk:Hide()
	end

	-- ─── The gull, who is on duty ───
	do
		local mood, gx, gy = SLEEP, 3.9, 0.62
		if place == 1 then
			if t > BONK then
				mood = if t < LOOK then UP elseif t < RISE then SIDE else UP
				gy += 1.5 * abs(jolt)
			end
			if t > FACE then
				-- It has seen enough.
				gx, gy = -3.4, 0.62 - 0.5 * soft(at(t, FACE + 0.1, FACE + 0.3))
			end
		elseif place == 2 then
			mood, gx, gy = UP, -3.2, 0.7 + 0.2 * abs(sin(s * 11))
		else
			mood, gx = if t > SLIP then UP else SIDE, -2.9
		end
		local breath = if mood == SLEEP then 0.04 * sin(t * 4) else 0
		state.gull:Show(mood, board(gx, gy, 0.95), V(1.45 - breath, 1.45 + breath, 0.3))
	end

	-- ─── The telescope ───
	if t > LOOK and t < LENS then
		local own = hers * CFrame.new(-0.95, 3.72, -0.9) * CFrame.Angles(0, 0, 0.34 - 0.05 * sin(t * 9))
		local long = 0.55 + 0.45 * out3(at(t, LOOK + 0.05, LOOK + 0.2))
		state.scope:Put(own, V(0.95 * long, 0.95, 0.3))
	else
		state.scope:Hide()
	end
	if t >= LENS and t < RISE then
		local shake = 0.012 * sin(t * 37)
		reel:Over(state.lens, shake, 0.012 * sin(t * 29), 1, 0, 2)
		local e = t - EYE
		if e > 0 then
			local up = -1.9 + 1.9 * min(pop(e + 0.02, 0.5), 1.08)
			local shut = e > 0.24 and e < 0.32
			reel:Over(
				state.eye.things[if shut then 2 else 1],
				shake * 2,
				up,
				if e > 0.32 then 0.86 else 0.78,
				0,
				0.6
			)
			state.eye.things[if shut then 1 else 2]:Hide()
		else
			state.eye:Hide()
		end
	elseif place == 3 and t > WHO then
		-- Whoever it was, it is larger.
		state.lens:Hide()
		local e = t - WHO
		state.eye:Show(
			if e < 0.12 then 2 else 1,
			spot(9.4, -8.2 + 5 * min(pop(e, 0.7), 1.1), 4.6),
			V(2.7, 2.7, 0.3)
		)
	else
		state.lens:Hide()
		state.eye:Hide()
	end
	kit:Put(
		state.spot,
		if place == 1 and t < LOOK
			then spot(7.8, -3.6, 5)
			elseif place == 1 and t < FACE then spot(14, -3, -2)
			elseif place == 1 then spot(3.2, 4.4, 0.8)
			elseif place == 2 then spot(0, 1 + ride, -4)
			else spot(9.6, -3.6, 5)
	)
	if state.want then
		-- (the sprays have to be where they burst: one step later)
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			state.puff:Burst(14)
			state.stars:Burst(38)
		end
	end
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("smirk")
			s:Duck(0.12, 7)
			s:Sound("gust")
			s:Aura(0)
		end,
	},
	Reel.sound(0.36, "flap"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "ship.deck", deck)
			s.hero:Pose("royal")
			s.hero:Face("smirk")
			s:Sound("wind")
		end,
	},
	{
		DROP,
		function(s)
			s.hero:Pose("arrow")
			s.hero:Face("smug")
			s:Sound("ratchet")
			s:Sound("clank")
		end,
	},
	{
		BONK,
		function(s)
			s:Sound("thud")
			s:Sound("squeak")
			s:Shake(0.35)
			s.hero:Pose("caught")
			s.hero:Face("o")
			s.state.puff:Burst(8)
		end,
	},
	{
		LOOK,
		function(s)
			Away.camera(s, "ship.look", look)
			s.hero:Pose("reach")
			s.hero:Face("o")
			s:Sound("slide")
		end,
	},
	{
		LENS,
		function(s)
			Away.camera(s, "ship.lens", lens)
			s:Duck(0, 0.7)
			s:Sound("clunk")
		end,
	},
	Reel.sound(EYE, "grow"),
	Reel.sound(EYE + 0.24, "blip"),
	{
		RISE,
		function(s)
			Away.camera(s, "ship.rise", rise)
			s.hero:Pose("hide")
			s.hero:Face("surprised")
			s:Sound("thunder")
			s:Sound("splash")
			s:Shake(0.7)
			s.state.puff:Burst(22)
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.crosswind")
		end,
	},
	{
		FACE,
		function(s)
			Away.camera(s, "ship.face", face)
			s.hero:Pose("clasp")
			s.hero:Face("shy")
			s:Sound("gulp")
			s:Sound("creak")
		end,
	},
	Reel.sound(BEND, "sad"),
	{
		POKE - 0.16,
		function(s)
			s.hero:Pose("poke")
			s.hero:Face("smile")
		end,
	},
	{
		POKE,
		function(s)
			s:Sound("sticker")
			s:Sound("heart")
			s.state.stars:Burst(6)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			Away.camera(s, "ship.born", born)
			s:Flash(0xFFF3C8, 0.1, 0.35)
			s:Lift(0.7, 0.2)
			s:Sound("awake.crosswind")
			s.state.want = 2
		end,
	},
	Reel.sound(BORN + 0.3, "flap"),
	Reel.sound(BORN + 0.55, "whoosh"),
	{
		NAME,
		function(s)
			Away.title(s, HOME - NAME - 0.05, -26)
			s:Sound("cheer")
		end,
	},
	Reel.sound(NAME + 0.4, "flap"),
	{
		HOME,
		function(s)
			Away.camera(s, "ship.home", home)
			s:Lift(0, 0.05)
			s.hero:Pose("wave")
			s.hero:Face("happy")
			s:Sound("purr")
			s:Sound("bell")
		end,
	},
	{
		SLIP,
		function(s)
			s:Sound("squeak")
			s:Sound("fall")
			s.hero:Pose("caught")
			s.hero:Face("o")
		end,
	},
	{
		THUD,
		function(s)
			s:Sound("thud")
			s:Shake(0.3)
			s.state.puff:Burst(8)
		end,
	},
	Reel.sound(WHO + 0.12, "blip"),
	Reel.sound(SHUT - 0.2, "flap"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("bell")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.35, { "gust", "awake.crosswind" }),
	budget = { particles = 40, parts = 12, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "gust", "awake.crosswind" }),
	budget = { particles = 24, parts = 12, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
