--!native
--[[
	Needs a Hug. Night, a nursery, two eyes under the bed. She bends down to have a look; the eyes grow very wide, and out comes
	a small white flag. It is afraid of her. Then the bed goes up, and there is an awful lot of it, with teeth. It roars so hard
	that an ear comes off. That is the end of the roaring. She has a needle. Three stitches, and what comes then has very long
	arms and is soft everywhere. The sky is a quilt and the moon is a button.
	Afterwards there are eyes under the bed again. It has a little brother.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Plush = require(Build.Plush)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, exp, abs, min, max, floor =
	math.sin, math.cos, math.exp, math.abs, math.min, math.max, math.floor
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, PEEK, FLAG, RISE = 0.46, 1.1, 1.46, 1.98
local PLOP, SEW, STITCH, WHOLE, HUG = 2.5, 2.84, { 2.98, 3.12, 3.26 }, 3.3, 3.5
local BORN, NAME = 4.0, 4.75
local HOME, AGAIN, OUT, LOVE, SHUT, DAY = 5.85, 6.0, 6.24, 6.54, 7.15, 7.3
local BED = 3.0

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function hall(t: number): (Vector3, Vector3, number)
	return V(-0.4 + 0.3 * t, 3.4, 15.8 - 1.2 * t), V(-0.4, 3.7, 0), 50
end
local function peek(t: number): (Vector3, Vector3, number)
	return V(-1.2, 1.9, 10.4 - 0.6 * t), V(-0.4, 2.5, 0), 50
end
local function rise(t: number): (Vector3, Vector3, number)
	return V(-3.4 + 0.5 * t, 1.1, 14.4 + 1.2 * t), V(0.9, 7.4, 0), 64
end
local function sew(t: number): (Vector3, Vector3, number)
	return V(0.2 + 0.8 * t, 6.2, 12.6 - t), V(1.2, 7.0, 0), 50
end
local function hug(t: number): (Vector3, Vector3, number)
	return V(0.6, 4.8, 12.6 - 3 * t), V(0.6, 5.5, 0), 50
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.2)
	return V(-1.8 + 1.8 * s, 0.2 + 1.3 * s, 8 + 10.8 * s - 0.5 * t), V(0, 7.5 - 0.2 * s, 0), 60
end
local function home(t: number): (Vector3, Vector3, number)
	return V(0.2, 3.6, 16.2 - 0.9 * t), V(0.2, 4.3, 0), 50
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "stitches",
	slot = "awakening",
	name = "Needs a Hug",
	line = "There is something under the bed. It is large, it has teeth, and it is afraid of you.",
	set = "stitches",
	tier = 5,
	seconds = 8.1,
	channels = { "main", "hair" },
	budget = { particles = 120, parts = 90, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFF9AD0, 0.85), mix(c.tip, 0x9FF0D8, 0.95)
	c.main, c.second = mix(c.main, 0xBFA0EE, 0.72), mix(c.second, 0xFFD674, 0.75)
	c.metal, c.glow = mix(c.metal, 0xFFF0B8, 0.6), mix(c.glow, 0xE8FF9A, 0.8)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0xB45AE8, 0xE8FF9A
	return new
end

-- Cushions on threads: right, up, near, size, tone.
local STARS = {
	{ -11, 11, -5, 1.4, 1 },
	{ 10.4, 12.6, -6, 1.6, 2 },
	{ -14.6, 5.4, -4, 1.2, 3 },
	{ 14.6, 6.4, -5, 1.3, 4 },
	{ -6.6, 17, -8, 1.4, 4 },
	{ 7, 18, -8, 1.3, 3 },
}
local CLOUDS = {
	{ -13, 1.0, -3, 2.6 },
	{ 13.6, 0.4, -3, 2.9 },
	{ -7.4, -1.0, 1, 2.2 },
	{ 8, -1.2, 1, 2.3 },
	{ 0, -2.0, 2, 2.8 },
}

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if film then 4 else 2, 1, 1)
	state.hearts = kit:Spray(state.spot, {
		sprite = "heart",
		n = if film then 44 else 12,
		life = if as == "flight" then { 0.3, 0.5 } else { 0.8, 1.7 },
		speed = if film then { 7, 19 } elseif as == "flight" then { 2, 5 } else { 4, 8 },
		size = {
			{ 0, 0 },
			{ 0.2, if film then 0.8 else 0.34 },
			{ 0.8, if film then 0.6 else 0.26 },
			{ 1, 0 },
		},
		colour = { 0xFF7AB0, 0xFFD674, 0x9FE2C8, 0xFFFFFF },
		drag = 1.4,
		spin = { -60, 60 },
	})
	state.wings = {
		Toon.flip(kit, { Plush.wing(kit, 1, 1), Plush.wing(kit, 1, 2) }),
		Toon.flip(kit, { Plush.wing(kit, -1, 1), Plush.wing(kit, -1, 2) }),
	}
	Toon.rest()
	state.moon = Plush.button(kit, 1)
	if not film then
		return state
	end
	state.puffs = kit:Spray(state.spot, {
		sprite = "puff",
		n = 20,
		life = { 0.4, 0.9 },
		speed = { 5, 12 },
		size = { { 0, 0.5 }, { 0.4, 1.6 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xF0ECF8 },
		drag = 2.6,
	})
	state.reel = Reel.new(kit, { HALL, PEEK, RISE, SEW, HUG, BORN, HOME, { SHUT, DAY } })
	state.rooms = Toon.flip(kit, { Plush.room(kit, 1), Plush.room(kit, 2) })
	Toon.rest()
	state.bed = Plush.bed(kit)
	state.eyes =
		Toon.flip(kit, { Plush.under(kit, "look"), Plush.under(kit, "wide"), Plush.under(kit, "blink") })
	state.flag = Plush.flag(kit)
	Toon.rest()
	local moods = {}
	for i, row in { { "roar", 2 }, { "oh", 1 }, { "sad", 1 }, { "oh", 2 }, { "happy", 2 }, { "sleep", 2 } } do
		moods[i] = Plush.giant(kit, row[1], row[2])
		Toon.rest()
	end
	state.giant = Toon.flip(kit, moods)
	state.ear = Plush.ear(kit)
	state.needle = Plush.needle(kit)
	state.seam = Plush.seam(kit)
	state.arms = { Plush.arm(kit, 1), Plush.arm(kit, -1) }
	state.small = Toon.flip(kit, { Plush.small(kit, "shy"), Plush.small(kit, "happy") })
	Toon.rest()
	state.stars, state.clouds, state.dolls = {}, {}, {}
	for i, row in STARS do
		state.stars[i] = Plush.star(kit, row[5])
	end
	for i = 1, #CLOUDS do
		state.clouds[i] = Plush.cotton(kit)
	end
	Toon.rest()
	for i, kind in { "bunny", "bear", "bunny", "bear" } do
		state.dolls[i] = Plush.doll(kit, kind, if kind == "bunny" then "sees" else "happy")
	end
	state.blanket = Plush.blanket(kit)
	state.all = {
		state.wings,
		state.moon,
		state.bed,
		state.eyes,
		state.flag,
		state.giant,
		state.ear,
		state.needle,
		state.seam,
		state.arms,
		state.small,
		state.stars,
		state.clouds,
		state.dolls,
	}
	return state
end

local function wings(state: any, own: CFrame, size: number, t: number)
	local step = 1 + floor(t * 5) % 2
	for i, wing in state.wings do
		local side = if i == 1 then 1 else -1
		if size > 0.03 then
			local beat = 0.16 * sin(t * 6)
			wing:Show(
				step,
				own * CFrame.new(-side * 0.3 * size, 0, 0) * CFrame.Angles(0, 0, side * beat),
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
	local up = if flight then 2.6 else 2.4
	kit:Put(state.spot, own * CFrame.new(0, up, 0))
	if s > 0.05 and not state.done then
		state.done = true
		state.hearts:Burst(12)
	end
	local open = if s > 0 then max(min(pop(s, 0.5), 1.15), 0) * gone else 0
	wings(state, own * CFrame.new(0, up + 0.1, 0.8), (if flight then 0.5 else 0.82) * open, t)
	-- The moon is a button, and it turns.
	local size = (if s > -0.14 then min(pop(s + 0.14, 0.6), 1.12) else 0)
		* gone
		* (if flight then 1.8 else 3.0)
	if size > 0.03 then
		state.moon:Put(own * CFrame.new(0, up + 0.7, 1.5) * CFrame.Angles(0, 0, t * 2), V(size, size, 0.3))
	else
		state.moon:Hide()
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

	-- A blanket falls through the picture.
	local drop = if t < 2 then at(t, 0.08, 0.76) else at(t, SHUT - 0.3, DAY + 0.32)
	if drop > 0 and drop < 1 then
		local mid = if t < 2 then (HALL - 0.08) / 0.68 else (DAY - 0.03 - SHUT + 0.3) / (0.62 + DAY - SHUT)
		local fall = (drop - mid) / (1 - mid)
		local y = if drop < mid then 2.7 * (1 - out3(drop / mid)) else -3.0 * fall * (0.4 + 0.6 * fall)
		reel:Over(state.blanket, 0, y - 0.06, V(1, 1, 0.1), 0.03 * sin(t * 9), 3)
	else
		state.blanket:Hide()
	end

	local sky = t >= BORN and t < HOME
	local after = t >= HOME
	state.rooms:Show(if not inside then 0 elseif sky then 2 else 1, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	local s = t - BORN

	-- ─── She ───
	local x, up, z, turn = -5.2, 0, 0, 0
	if t < PEEK then
		x = -5.6 + 0.8 * soft(at(t, HALL, PEEK))
		turn = 16
	elseif t < RISE then
		x, turn = -4.0, 26
	elseif t < SEW then
		x = -4.0 - 0.9 * out3(at(t, RISE, RISE + 0.2))
		turn = 14
	elseif t < HUG then
		-- Up there, with the needle.
		local e = soft(at(t, SEW - 0.02, SEW + 0.16))
		x, up = -4.9 + 3.5 * e, 4.4 * e + 0.12 * sin(t * 20)
		turn = 20
	elseif t < BORN then
		local e = soft(at(t, HUG, HUG + 0.2))
		x, up = -1.4 + 2.0 * e, 4.4 - 3.7 * e
	elseif sky then
		x, up = 0, -9 + 11.4 * out3(at(s, 0, 0.42)) + 0.24 * sin(s * 2.8)
	else
		x = -4.6 + 0.6 * soft(at(t, LOVE, LOVE + 0.2))
		turn = if t > AGAIN then 14 else 0
	end
	Away.walk(hero, x, up, z, turn)
	Away.gaze(hero, if sky or (after and t < AGAIN) then reel.eye else nil, 0.6, 4)

	-- ─── The bed ───
	if t < RISE or after then
		-- Whoever is under it trembles.
		local shake = if t > PEEK + 0.1 and t < RISE then 0.02 * sin(t * 64) else 0
		local sag = if after then 0.84 + 0.05 * sin(t * 7) else 1
		state.bed:Put(spot(BED + shake, 0, -2.4), V(1.25 * (2 - sag), 1.25 * sag, 0.3))
	elseif t < SEW then
		local e = out3(at(t, RISE, RISE + 0.26))
		local fall = at(t, PLOP - 0.06, PLOP + 0.3)
		state.bed:Put(
			spot(BED + 0.3 + 11 * fall, 13 * e - 0.6 - 13 * fall * fall, -4.6)
				* CFrame.Angles(0, 0, 0.1 * sin(t * 13) + 1.6 * fall),
			V(1.1, 1.1, 0.3)
		)
	else
		state.bed:Hide()
	end
	if (t > 0.62 and t < RISE) or (after and t > AGAIN - 0.1 and t < OUT + 0.1) then
		local which = 1
		if t > PEEK + 0.1 and t < RISE then
			which = 2
		elseif (t > 0.8 and t < 0.88) or (after and t > AGAIN + 0.08 and t < AGAIN + 0.14) then
			which = 3
		end
		local size = if after then 1.05 else 1.5
		local tremble = if which == 2 then 0.05 * sin(t * 70) else 0
		state.eyes:Show(
			which,
			spot((if after then 0.4 else BED - 1.2) + tremble, 1.05, -2.1),
			V(size, size, 0.2) * min(pop(t - (if after then AGAIN - 0.1 else 0.62), 1), 1.1)
		)
	else
		state.eyes:Hide()
	end
	if t > FLAG and t < RISE then
		local e = out3(at(t, FLAG, FLAG + 0.16))
		state.flag:Put(
			spot(BED - 5.4 + 0.6 * (1 - e), 0.6 - 1.4 * (1 - e), -1.4)
				* CFrame.Angles(0, 0, 0.36 * sin(t * 17)),
			V(1.25, 1.25, 0.3)
		)
	else
		state.flag:Hide()
	end

	-- ─── What was under it ───
	if t >= RISE and t < HOME then
		local gx, gy, gz, size, mood, roll, w, h = BED, 0, -3, 1.15, 1, 0, 1, 1
		if t < SEW then
			gy = -12 * (1 - out3(at(t, RISE, RISE + 0.28)))
			-- It is as large as it can make itself; afterwards it is as large as it is.
			size = 1.55 - 0.4 * out3(at(t, PLOP + 0.04, PLOP + 0.3))
			if t < PLOP then
				roll = 0.03 * sin(t * 60)
				h = 1 + 0.05 * at(t, RISE + 0.2, PLOP)
			else
				mood = if t < PLOP + 0.16 then 2 else 3
				w, h = Ease.squash(t - PLOP, 0.12)
			end
		elseif t < HUG then
			mood = if t < SEW + 0.12 then 3 elseif t < WHOLE then 4 else 5
			gy = if t > WHOLE then 0.5 * abs(sin((t - WHOLE) * 14)) else 0
		elseif t < BORN then
			local e = soft(at(t, HUG, HUG + 0.24))
			gx, gz, mood = BED - 2.4 * e, -3 + 1.2 * e, 6
			gy = 0.9 * e
			roll = 0.05 * sin((t - HUG) * 7) * e
		else
			gx, gy, gz, size, mood = 0, 5.4 + 0.3 * sin(s * 3), -9, 1.7 * min(pop(s, 0.5), 1.1), 5
			roll = 0.05 * sin(s * 4)
		end
		state.giant:Show(mood, spot(gx, gy, gz) * CFrame.Angles(0, 0, roll), V(size * w, size * h, 0.2))
	elseif after then
		-- It sits on the bed now. The bed does not like it.
		state.giant:Show(
			if t < AGAIN + 0.1 then 5 elseif t < LOVE then 4 else 5,
			spot(BED + 1.8, 2.2 + 0.1 * sin(t * 7), -3.4),
			V(0.86, 0.86, 0.2)
		)
	else
		state.giant:Hide()
	end
	if t >= PLOP and t < SEW + 0.12 then
		-- Down, and once more.
		local e = at(t, PLOP, PLOP + 0.26)
		local ex, ey, roll = BED - 2.6 - 1.7 * e, 12.2 * (1 - e * e), 5.4 * e
		if t > PLOP + 0.26 and t < SEW then
			ex, ey, roll =
				BED - 4.3, 0.7 * abs(sin((t - PLOP - 0.26) * 14)) * exp(-(t - PLOP - 0.26) * 7), 5.4
		elseif t >= SEW then
			local q = soft(at(t, SEW, SEW + 0.12))
			ex, ey, roll = BED - 4.3 + 2.3 * q, 8.4 * q, 5.4 + 0.88 * q
		end
		state.ear:Put(spot(ex, ey + 0.4, -1.8) * CFrame.Angles(0, 0, -roll), V(1.15, 1.15, 0.3))
	else
		state.ear:Hide()
	end

	-- ─── Three stitches ───
	if t > SEW and t < HUG then
		local q = 0
		for _, when in STITCH do
			if t > when then
				q += 1
			end
		end
		local on = (t * 7.14) % 1
		local nx, ny, roll =
			BED - 2.6 + 0.9 * at(t, STITCH[1] - 0.06, WHOLE),
			8.8 + 0.6 * cos(on * 6.28),
			-2.4 + 0.3 * sin(on * 6.28)
		if t > WHOLE then
			-- Over her shoulder with it.
			local e = t - WHOLE
			nx, ny, roll = nx - 24 * e, ny + 9 * e - 30 * e * e, roll - 16 * e
		end
		state.needle:Put(spot(nx, ny, -0.6) * CFrame.Angles(0, 0, roll), V(1.2, 1.2, 0.3))
		if q > 0 then
			state.seam:Put(
				spot(BED - 1.75 - 0.25 * (3 - q), 8.75, -1.9) * CFrame.Angles(0, 0, -0.46),
				V(q / 3, 1.0, 0.2) * 1.1
			)
		else
			state.seam:Hide()
		end
	else
		state.needle:Hide()
		state.seam:Hide()
	end
	if t >= HUG and t < BORN then
		local e = out3(at(t, HUG + 0.02, HUG + 0.26))
		local tight = 0.12 * sin((t - HUG) * 9)
		state.arms[1]:Put(spot(12 - 7.4 * e + tight, 2.5, 1.6) * CFrame.Angles(0, 0, 0.12), V(1.2, 1.2, 0.3))
		state.arms[2]:Put(
			spot(-10.8 + 7.4 * e - tight, 1.3, 2.0) * CFrame.Angles(0, 0, -0.1),
			V(1.2, 1.2, 0.3)
		)
	else
		Reel.hide(state.arms)
	end

	-- ─── The other side of the quilt ───
	if sky then
		wings(state, spot(0, up + 2.9, -0.8), if s > 0.08 then 1.5 * min(pop(s - 0.08, 0.55), 1.16) else 0, t)
		local grow = min(pop(s, 0.4), 1.08)
		state.moon:Put(spot(0, 18.0, -13) * CFrame.Angles(0, 0, s * 0.5), V(11, 11, 0.2) * grow)
		for i, star in state.stars do
			local row = STARS[i]
			local e = out3(at(s, 0.06 * i, 0.06 * i + 0.4))
			local swing = 0.16 * sin(s * 2.6 + i * 1.7)
			star:Put(
				spot(row[1], row[2] + 14 * (1 - e) + 12, row[3])
					* CFrame.Angles(0, 0, swing)
					* CFrame.new(0, -12, 0),
				V(row[4], row[4], 0.2)
			)
		end
		for i, cloud in state.clouds do
			local row = CLOUDS[i]
			local e = out3(at(s, 0.05 * i, 0.05 * i + 0.36))
			cloud:Put(
				spot(row[1], row[2] - 5 * (1 - e) + 0.3 * sin(s * 2 + i), row[3]),
				V(row[4] * 1.2, row[4], 0.2)
			)
		end
		for i, doll in state.dolls do
			local e = out3(at(s, 0.2 + 0.08 * i, 0.55 + 0.08 * i))
			local hop = abs(sin(s * 6.4 + i * 0.9))
			doll:Put(
				spot(({ -5.6, 5.9, -10.4, 10.8 })[i], -5 + 5.6 * e + 1.1 * hop, 2)
					* CFrame.Angles(0, 0, 0.14 * sin(s * 6.4 + i)),
				V(1.55, 1.55 * (0.94 + 0.08 * hop), 0.3)
			)
		end
	else
		Reel.hide({ state.wings, state.moon, state.stars, state.clouds, state.dolls })
	end

	-- ─── The little brother ───
	if after and t > OUT then
		local e = out3(at(t, OUT, OUT + 0.24))
		local hop = if t > LOVE then 0.5 * abs(sin((t - LOVE) * 12)) else 0
		state.small:Show(
			if t > LOVE then 2 else 1,
			spot(0.4 - 2.2 * e, 0.03 + hop, -0.8 + 1.2 * e),
			V(1.35, 1.35, 0.3) * (0.6 + 0.4 * e)
		)
	else
		state.small:Hide()
	end

	kit:Put(
		state.spot,
		if sky then spot(0, up + 2.6, 0.4) elseif after then spot(-1.8, 2.4, 0.8) else spot(BED - 1.9, 8.4, -1)
	)
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			if t < SEW then
				state.puffs:Burst(12)
			else
				state.hearts:Burst(if sky then 44 else 10)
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
			s.hero:Face("sleepy")
			s:Duck(0.08, 7)
			s:Aura(0)
		end,
	},
	Reel.sound(0.1, "rustle"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "plush.hall", hall)
			s.hero:Pose("tiptoe")
			s.hero:Face("o")
			s:Sound("creak")
		end,
	},
	Reel.sound(0.64, "plink"),
	{
		PEEK,
		function(s)
			Away.camera(s, "plush.peek", peek)
			s:Sound("near")
			s.hero:Pose("poke")
			s.hero:Face("squint")
		end,
	},
	Reel.sound(PEEK + 0.1, "squeak"),
	{
		FLAG,
		function(s)
			s:Sound("flap")
			s:Sound("sad")
			s.hero:Face("smile")
		end,
	},
	{
		RISE,
		function(s)
			Away.camera(s, "plush.rise", rise)
			s:Sound("thunder")
			s:Sound("weather")
			s:Shake(0.8)
			s.hero:Pose("caught")
			s.hero:Face("surprised")
		end,
	},
	{
		PLOP,
		function(s)
			s:Sound("poof")
			s:Sound("deflate")
			s.hero:Face("o")
			s.state.want = 1
		end,
	},
	Reel.sound(PLOP + 0.26, "bump"),
	{
		SEW,
		function(s)
			Away.camera(s, "plush.sew", sew)
			s:Sound("whoosh")
			s.hero:Pose("float")
			s.hero:Face("determined")
		end,
	},
	Reel.sound(STITCH[1], "tick"),
	Reel.sound(BORN - 1, "rise.stitches"),
	Reel.sound(STITCH[2], "tick"),
	Reel.sound(STITCH[3], "tick"),
	{
		WHOLE,
		function(s)
			s:Sound("heart")
			s.hero:Pose("cheer")
			s.hero:Face("happy")
		end,
	},
	{
		HUG,
		function(s)
			Away.camera(s, "plush.hug", hug)
			s:Sound("purr")
			s:Sound("grow")
			s:Lift(0.7, 0.4)
			s.hero:Pose("hug")
			s.hero:Face("love")
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("float")
			s.hero:Face("laugh")
			Away.camera(s, "plush.born", born)
			s:Flash(0xFFD8EC, 0.1, 0.35)
			s:Shake(0.6)
			s:Sound("awake.stitches")
			s.state.want = 3
		end,
	},
	Reel.sound(BORN + 0.4, "giggle"),
	{
		NAME,
		function(s)
			Away.title(s, HOME - NAME - 0.05, 0.3)
			s.hero:Pose("cheer")
			s.hero:Face("joy")
			s:Sound("cheer")
		end,
	},
	{
		HOME,
		function(s)
			Away.camera(s, "plush.home", home)
			s:Lift(0, 0.05)
			s.hero:Pose("royal")
			s.hero:Face("smile")
			s:Sound("close")
			s:Duck(0, 0.6)
		end,
	},
	{
		AGAIN,
		function(s)
			s:Sound("plink")
			s.hero:Pose("tiptoe")
			s.hero:Face("o")
		end,
	},
	Reel.sound(OUT, "squeak"),
	{
		LOVE,
		function(s)
			s:Sound("heart")
			s.hero:Pose("clasp")
			s.hero:Face("love")
			s.state.want = 2
		end,
	},
	Reel.sound(SHUT - 0.28, "rustle"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("poof")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.35, { "rustle", "awake.stitches" }),
	budget = { particles = 40, parts = 8, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "rustle", "awake.stitches" }),
	budget = { particles = 24, parts = 8, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
