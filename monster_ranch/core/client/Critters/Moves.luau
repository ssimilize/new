--[[
	Moves: what a body does by itself: breathe, stand, look, walk and run, for each of the eight body types.
	Pure numbers into a body `b` (see Pose); nothing here touches an instance.

		Moves.life(b, w)         breathing, weight shift, tail and ears; w = how much of it (0 to 1)
		Moves.walk[kind](b, w)   the step at b.phase; w = how much; b.run 0 to 1 = how close to running
		Moves.gaze(b, w)         head and body towards b.yaw, b.pitch (kept by the critter)
		Moves.stride(rig, run)   length of a full step in body heights: phase = way / (stride x size)
		Moves.steps[kind]        how many times a foot comes down in one full step

	b.way is 1 while she goes somewhere and 0 while she treads on the spot to turn; b.leap see Moves.stride.

	Directions: a turn with +x lifts the nose, swings a hanging leg forward, lays an ear back and lowers a tail; +y
	turns to her left; +z leans to her left, and side * z lifts an arm or a wing on either side.
	Nothing slides: while a foot is on the ground it moves back exactly as fast as she moves forward, and bodies
	without feet to put down stand still in the ground part of a hop and make up for it in the air (b.ro).
]]

local Moves = { walk = {} :: any }

local v3 = Vector3.new
local sin, cos, pi, abs = math.sin, math.cos, math.pi, math.abs
local floor, min, max = math.floor, math.min, math.max
local TAU = 2 * pi

local function add(list: { Vector3 }, bone: number?, x: number, y: number, z: number)
	if bone then
		list[bone] += v3(x, y, z)
	end
end
Moves.add = add

local function smooth(u: number): number
	return u * u * (3 - 2 * u)
end

-- ─── Standing alive ──────────────────────────────────────────────────────────────────

-- What sets the types apart while they stand: breath (how deep), sway (weight from foot to foot), tail, ears.
local STAND = {
	fox = { breath = 1, sway = 1, tail = 1, ears = 1 },
	bunny = { breath = 1.3, sway = 0.6, tail = 1.4, ears = 1 },
	golem = { breath = 1.2, sway = 1.3, tail = 0, ears = 0 },
	blob = { breath = 1.6, sway = 1.2, tail = 0.7, ears = 1 },
	slug = { breath = 1.1, sway = 0.7, tail = 0.9, ears = 1.2 },
	moth = { breath = 0.7, sway = 0.6, tail = 0.6, ears = 1.2 },
	bug = { breath = 1, sway = 0.7, tail = 0.5, ears = 1.4 },
	sprite = { breath = 1, sway = 0.8, tail = 1.2, ears = 1 },
}

function Moves.life(b, w: number)
	local rig, r, o = b.rig, b.r, b.o
	local kind = rig.kind
	local how = STAND[kind]
	local t, seed = b.t, b.seed
	-- In a little quicker than out, and a rest at the bottom: a breath, not a sine.
	local cycle = t * 0.38 + seed
	local u = cycle % 1
	local breath = (if u < 0.42 then smooth(u / 0.42) else smooth(max(0, 1 - (u - 0.42) / 0.5))) * how.breath
	local later = sin((cycle - 0.16) * TAU)
	b.sq += (breath - 0.45) * 0.022 * w
	b.wide += (breath - 0.45) * 0.008 * w
	add(o, rig.chest, 0, 0.007 * breath * w, 0)
	add(r, rig.chest, 0.028 * breath * w, 0, 0)

	-- Weight from one side to the other: slow, uneven, never the same twice.
	local shift = (sin(t * 0.52 + seed * 9) + 0.6 * sin(t * 0.31 + seed * 23)) * how.sway * w
	b.ro += v3(0.012 * shift, 0, 0)
	b.rr += v3(0, 0, -0.022 * shift)
	add(r, rig.neck or rig.chest, 0, 0, 0.018 * shift)
	add(r, rig.head, -0.02 * later * w, 0.02 * sin(t * 0.43 + seed * 5) * w, 0.03 * shift)

	local tail = rig.tail
	local mood = b.joy
	for i = 1, #tail do
		local wave = sin(t * (1.7 + 2.6 * mood) + seed * 11 - (i - 1) * 0.85)
		add(r, tail[i], (-0.05 - 0.1 * mood) * w, wave * (0.1 + 0.06 * i) * how.tail * (0.7 + mood) * w, 0)
	end

	-- A flick of one ear now and then, a twitch of both whiskers.
	local ears = rig.ears
	for i = 1, #ears do
		local beat = (t * 0.23 + seed * 3 + i * 0.37) % 1
		if beat < 0.045 then
			add(r, ears[i].bone, 0.35 * sin(beat / 0.045 * pi) * how.ears * w, 0, 0)
		end
	end

	if kind == "moth" then
		Moves.flap(b, w, 1.5, 0.5, 0.05)
		b.ro += v3(0, 0.035 * sin(t * 1.5 + seed * 7) * w, 0)
	elseif kind == "sprite" then
		b.ro += v3(0.015 * sin(t * 0.7 + seed * 5) * w, 0.045 * sin(t * 1.25 + seed * 7) * w, 0)
		b.rr += v3(0.03 * sin(t * 1.25 + seed * 7 + 1) * w, 0, 0)
		for _, arm in rig.arms do
			add(
				r,
				arm.bone,
				0.12 * sin(t * 1.25 + seed * 7 - 0.8) * w,
				0,
				arm.side * (0.12 + 0.1 * later) * w
			)
		end
	elseif kind == "bug" then
		-- The wing cases lift and settle with a short buzz.
		local buzz = (t * 0.11 + seed) % 1
		local open = if buzz < 0.1 then sin(buzz / 0.1 * pi) else 0
		for _, wing in rig.wings do
			add(r, wing.bone, 0, 0, wing.side * open * (0.35 + 0.2 * sin(t * 55)) * w)
		end
		add(r, rig.index.abdomen, 0.045 * breath * w, 0, 0)
	else
		for _, arm in rig.arms do
			add(r, arm.bone, 0.03 * later * w, 0, arm.side * 0.05 * (breath + 0.4 * abs(shift)) * w)
		end
	end
	if kind == "blob" then
		add(r, rig.head, 0.03 * later * w, 0, -0.03 * shift)
	elseif kind == "slug" then
		add(r, rig.hips, -0.02 * later * w, 0, 0)
	end
end

-- Wings: down strong and short, up slow, the tips behind the arms. `rest` = how high they are held.
function Moves.flap(b, w: number, speed: number, reach: number, rest: number)
	local t = b.wing
	local wave = sin(t)
	local tip = sin(t - 1.1)
	for _, wing in b.rig.wings do
		add(b.r, wing.bone, 0, wing.side * 0.12 * cos(t) * w, wing.side * (rest + reach * wave) * w)
		add(b.r, wing.tip, 0, 0, wing.side * reach * 0.7 * tip * w)
	end
	b.flap = max(b.flap, speed * w)
end

-- ─── Looking ─────────────────────────────────────────────────────────────────────────

-- The share of the turn that each part takes; the rest of the body follows the head.
local GAZE = {
	fox = { neck = 0.3, head = 0.55, chest = 0.1, body = 0.05 },
	bunny = { neck = 0, head = 0.7, chest = 0.2, body = 0.1 },
	golem = { neck = 0, head = 0.7, chest = 0.2, body = 0.1 },
	blob = { neck = 0, head = 0.3, chest = 0, body = 0.6 },
	slug = { neck = 0, head = 0.55, chest = 0.35, body = 0.1 },
	moth = { neck = 0, head = 0.65, chest = 0, body = 0.35 },
	bug = { neck = 0, head = 0, chest = 0, body = 0.6 },
	sprite = { neck = 0, head = 0.6, chest = 0, body = 0.4 },
}

function Moves.gaze(b, w: number)
	local rig, r = b.rig, b.r
	local how = GAZE[rig.kind]
	local yaw, pitch, tilt = b.yaw * w, b.pitch * w, b.tilt * w
	add(r, rig.head, pitch * how.head, yaw * how.head, tilt)
	add(r, rig.neck, pitch * how.neck, yaw * how.neck, tilt * 0.3)
	add(r, rig.chest, pitch * how.chest, yaw * how.chest, 0)
	if rig.lean > 0 then
		b.rr += v3(math.clamp(pitch * 0.4, -0.24, 0.24), yaw * 0.4, 0) * rig.lean
	end
	b.rr += v3(pitch * how.body * 0.6, yaw * how.body, if rig.head == rig.hips then tilt * 0.6 else 0)
end

-- ─── Walking ─────────────────────────────────────────────────────────────────────────

Moves.steps = { fox = 4, bunny = 1, golem = 2, blob = 2, slug = 0, moth = 0, bug = 2, sprite = 0 }

-- How far a standing foot travels under the body, and the share of the step it stands.
local function stance(rig, run: number): (number, number)
	local kind = rig.kind
	if kind == "fox" then
		return rig.legLong * (1.35 + 0.5 * run), 0.56 - 0.28 * run
	elseif kind == "golem" then
		return rig.legLong * (1.3 + 0.3 * run), 0.6 - 0.18 * run
	elseif kind == "bug" then
		return rig.legLong * (1.25 + 0.3 * run), 0.58 - 0.2 * run
	end
	return rig.legLong * (1.2 + 0.4 * run), 0.58 - 0.18 * run
end

-- `leap` 1 or more: the same step with a longer flight, for when she has to be faster than her legs.
function Moves.stride(rig, run: number, leap: number?): number
	local kind = rig.kind
	local long = leap or 1
	if kind == "bunny" then
		return (0.95 + 0.85 * run) * long
	elseif kind == "slug" then
		return (0.36 + 0.26 * run) * rig.size.Z
	elseif kind == "moth" or kind == "sprite" then
		return 1.4
	end
	local way, share = stance(rig, run)
	return way / share * long
end

-- Puts every foot where it is in the step. Returns nothing; b.fz, b.fy, b.fc.
local function tread(b, w: number, lift: number, gallop: number)
	local run = b.run
	local way, share = stance(b.rig, run)
	share /= b.leap
	way *= b.way
	local legs = b.rig.legs
	for i = 1, #legs do
		local leg = legs[i]
		local ph = (b.phase + leg.phase + (leg.gallop - leg.phase) * gallop) % 1
		if ph < share then
			b.fz[i] += way * (ph / share - 0.5) * w
		else
			local u = (ph - share) / (1 - share)
			-- Leaves the ground at the speed of the ground, so nothing jerks.
			b.fz[i] += way * (0.5 - smooth(u) - 0.12 * sin(TAU * u)) * w
			b.fy[i] += lift * sin(pi * u) * w
			b.fc[i] += -0.9 * sin(pi * min(1, u * 1.25)) * w
		end
	end
end

Moves.walk.fox = function(b, w: number)
	local rig, r = b.rig, b.r
	local run = b.run
	local gallop = smooth(max(0, run * 1.6 - 0.6))
	local trot = 1 - gallop
	local a = b.phase * TAU
	tread(b, w, 0.05 + 0.07 * run, gallop)
	-- Trot: two small bounces a step, hips and shoulders turn against each other, the head stays quiet.
	local bounce = 0.5 - 0.5 * cos(2 * a - 0.7)
	b.ro += v3(0, (0.028 + 0.03 * run) * bounce * trot * w, 0)
	b.sq += 0.035 * (bounce - 0.5) * trot * w
	b.rr += v3(0.02 * sin(2 * a) * trot, 0.05 * sin(a) * trot, 0.045 * cos(a) * trot) * w
	add(r, rig.chest, -0.02 * sin(2 * a) * trot * w, -0.1 * sin(a) * trot * w, -0.03 * cos(a) * trot * w)
	-- Gallop: the spine is the spring. Gathers, throws the front up, flies, reaches.
	local rock = sin(a - 0.4)
	b.ro += v3(0, 0.085 * (0.5 + 0.5 * sin(a + 0.6)) * gallop * w, 0)
	b.rr += v3(0.17 * rock * gallop * w, 0, 0)
	b.long += 0.09 * sin(a + 0.9) * gallop * w
	add(r, rig.chest, 0.13 * sin(a - 1.1) * gallop * w, 0, 0)
	local still = (0.02 * sin(2 * a - 0.5) * trot - 0.2 * sin(a - 0.9) * gallop) * w
	add(r, rig.neck, still * 0.5 + 0.06 * w, 0, 0)
	add(r, rig.head, still * 0.6 - 0.05 * w, 0.04 * sin(a) * trot * w, 0)
	for i, bone in rig.tail do
		add(r, bone, (-0.14 + 0.1 * sin(2 * a - i * 0.7)) * w, 0.16 * sin(a - i * 0.8) * trot * w, 0)
	end
end

-- Down, wait, spring: she stands still in the first part of the hop and makes up for it in the air.
local HOP = 0.44
local function hop(b, w: number, high: number, squash: number)
	local stride = Moves.stride(b.rig, b.run, b.leap) * b.way
	local ph = b.phase % 1
	local ahead, up, tall, pitch, air = 0, 0, 0, 0, 0
	if ph < HOP then
		local u = ph / HOP
		tall = if u < 0.35
			then -squash * sin(u / 0.35 * pi * 0.5)
			elseif u < 0.72 then -squash * (1 - 0.1 * (u - 0.35) / 0.37)
			else -squash * 0.9 + squash * 1.7 * smooth((u - 0.72) / 0.28)
		pitch = -0.12 * sin(pi * min(1, u * 1.4)) + 0.2 * smooth(max(0, (u - 0.7) / 0.3))
	else
		air = (ph - HOP) / (1 - HOP)
		ahead = air
		up = 4 * air * (1 - air) * high
		tall = squash * 0.8 * (1 - air) ^ 2 + squash * 0.35 * air ^ 3
		pitch = 0.2 - 0.44 * smooth(air)
	end
	b.ro += v3(0, up * w, -(ahead - ph + HOP / 2) * stride * w)
	b.sq += tall * w
	b.rr += v3(pitch * w, 0, 0)
	return air, stride
end

Moves.walk.bunny = function(b, w: number)
	local rig, r = b.rig, b.r
	local run = b.run
	local air, stride = hop(b, w, 0.24 + 0.16 * run, 0.17)
	local ph = b.phase % 1
	local legs = rig.legs
	for i = 1, #legs do
		if air > 0 then
			-- Trail behind, then reach for the ground.
			b.fy[i] += (4 * air * (1 - air) * (0.24 + 0.16 * run) + 0.03) * w
			b.fz[i] += (-(air - ph + HOP / 2) * stride + 0.14 * sin(air * TAU)) * w
			b.fc[i] += -0.7 * sin(air * TAU) * w
		else
			b.fz[i] += (ph - HOP / 2) * stride * w
		end
	end
	local flying = sin(pi * air)
	add(r, rig.chest, -0.1 * w + 0.12 * flying * w, 0, 0)
	add(r, rig.head, (0.12 - 0.2 * flying) * w, 0, 0)
	for _, ear in rig.ears do
		add(r, ear.bone, 0.16 * w, 0, 0)
	end
end

-- The heavy one: falls from one foot to the other, arms like bells, the head comes after.
Moves.walk.golem = function(b, w: number)
	local rig, r = b.rig, b.r
	local run = b.run
	local a = b.phase * TAU
	tread(b, w, 0.07 + 0.05 * run, 0)
	local side = sin(a - 0.5)
	local down = 0.5 - 0.5 * cos(2 * a - 1.3)
	b.ro += v3(-0.04 * side * w, (0.03 + 0.03 * run) * down * w, 0)
	b.rr += v3((-0.05 - 0.08 * run) * w, 0.1 * sin(a) * w, 0.12 * side * w)
	b.sq += 0.045 * (down - 0.5) * w
	add(r, rig.chest, 0, -0.18 * sin(a) * w, -0.08 * side * w)
	add(r, rig.head, (0.06 * sin(2 * a - 2.2) + 0.04) * w, 0.08 * sin(a - 0.6) * w, -0.1 * sin(a - 1.4) * w)
	for _, arm in rig.arms do
		local swingArm = sin(a - 0.35) * arm.side
		add(r, arm.bone, swingArm * (0.38 + 0.3 * run) * w, 0, arm.side * (0.12 + 0.08 * down) * w)
		add(r, arm.tip, (0.18 + 0.25 * sin(a - 1.1) * arm.side) * w, 0, 0)
	end
end

-- Round ones: from foot to foot with a wobble that comes too late; the faster, the more they bounce.
Moves.walk.blob = function(b, w: number)
	local rig, r = b.rig, b.r
	local run = b.run
	local a = b.phase * TAU
	tread(b, w, 0.06 + 0.08 * run, 0)
	local side = sin(a - 0.4)
	local bounce = abs(sin(a - 0.1))
	b.ro += v3(-0.045 * side * w, (0.05 + 0.13 * run) * bounce * w, 0)
	b.rr += v3((-0.05 - 0.08 * run) * w, 0.12 * sin(a) * w, 0.17 * side * w)
	b.sq += (0.1 + 0.05 * run) * (bounce - 0.55) * w
	add(r, rig.head, 0.05 * sin(2 * a - 1) * w, -0.06 * sin(a - 0.8) * w, -0.14 * sin(a - 1.3) * w)
	for _, fin in rig.arms do
		add(r, fin.bone, 0.2 * sin(a) * fin.side * w, 0, fin.side * (0.35 + 0.35 * sin(2 * a - 0.9)) * w)
	end
	for i, bone in rig.tail do
		add(r, bone, 0, 0.22 * sin(a - 0.9 - i * 0.6) * w, 0)
	end
end

-- A wave along the ground: reaches out while the tail stands, pulls the tail in while the head stands.
Moves.walk.slug = function(b, w: number)
	local rig, r = b.rig, b.r
	local stride = Moves.stride(rig, b.run) * b.way
	local half = rig.size.Z / 2
	local amount = stride / (4 * half)
	local ph = b.phase % 1
	local s = 1 - amount * cos(ph * TAU)
	local shift = if ph < 0.5
		then stride * ph - half * (s - 1 + amount)
		else stride * ph + half * s - half * (1 + 3 * amount)
	b.long += (s - 1) * w
	b.sq += -(s - 1) * 0.55 * w
	b.ro += v3(0, 0, shift * w)
	local a = ph * TAU
	add(r, rig.chest, 0.13 * sin(a + 0.4) * w, 0, 0)
	add(r, rig.head, (-0.1 * sin(a - 0.3) + 0.03) * w, 0.05 * sin(a) * w, 0)
	add(b.o, rig.chest, 0, 0.02 * max(0, sin(a)) * w, 0)
	for i, bone in rig.tail do
		add(r, bone, 0.1 * sin(a - 0.9 - i * 0.9) * w, 0.14 * sin(a - i) * w, 0)
	end
end

Moves.walk.moth = function(b, w: number)
	local run = b.run
	Moves.flap(b, w, 2.4 + 1.6 * run, 0.75, 0.15)
	-- Each stroke lifts her a little and lets her sink again.
	b.ro += v3(0, (0.04 + 0.04 * run) * sin(b.wing + 2.2) * w + 0.05 * w, 0)
	b.rr += v3((-0.18 - 0.3 * run) * w, 0, 0.06 * sin(b.t * 1.9 + b.seed) * w)
	add(b.r, b.rig.head, (0.14 + 0.22 * run) * w, 0, 0)
end

Moves.walk.bug = function(b, w: number)
	local rig, r = b.rig, b.r
	local run = b.run
	local a = b.phase * TAU
	tread(b, w, 0.05 + 0.04 * run, 0)
	local bounce = abs(sin(a))
	b.ro += v3(0, (0.012 + 0.03 * run) * bounce * w, 0)
	b.rr += v3(0.03 * sin(2 * a) * w, 0.05 * sin(a) * w, 0.05 * cos(a) * w)
	b.sq += 0.03 * (bounce - 0.5) * w
	add(r, rig.index.abdomen, 0.06 * sin(2 * a - 1.2) * w, -0.12 * sin(a - 0.6) * w, 0)
	for _, wing in rig.wings do -- at a run the cases open and buzz
		add(r, wing.bone, 0, 0, wing.side * run * (0.5 + 0.25 * sin(b.t * 48)) * w)
	end
	for i, ear in rig.ears do
		add(r, ear.bone, 0.14 * sin(2 * a + i) * w, 0, 0)
	end
end

Moves.walk.sprite = function(b, w: number)
	local rig, r = b.rig, b.r
	local run = b.run
	local t = b.t * (2.2 + 1.5 * run)
	b.ro += v3(0, 0.04 * sin(t * 2) * w, 0)
	b.rr += v3((-0.2 - 0.35 * run) * w, 0.1 * sin(t) * w, 0.07 * cos(t) * w)
	b.sq += 0.04 * sin(t * 2 + 1) * w
	add(r, rig.head, (0.16 + 0.25 * run) * w, -0.05 * sin(t) * w, 0)
	for _, arm in rig.arms do
		add(r, arm.bone, (-0.45 - 0.4 * run + 0.18 * sin(t + arm.side)) * w, 0, arm.side * 0.35 * w)
	end
	for i, bone in rig.tail do -- swims
		add(r, bone, 0, 0.32 * sin(t * 1.5 - i * 0.9) * w, 0)
	end
end

-- How many full steps a second she takes at 3 studs of height, walking and running, and how she moves otherwise.
local PACE = {
	fox = { 1.35, 1.75 },
	bunny = { 1.15, 1.6 },
	golem = { 1.25, 1.6 },
	blob = { 1.5, 2 },
	slug = { 0.95, 1.5 },
	moth = { 1.1, 2.2 },
	bug = { 1.8, 2.6 },
	sprite = { 1, 2.1 },
}

-- Walking and running speed in body heights a second at 3 studs of height.
function Moves.speeds(rig): (number, number)
	local pace = PACE[rig.kind]
	return pace[1] * Moves.stride(rig, 0), pace[2] * Moves.stride(rig, 1)
end

-- A clip is a movement made by hand and written down as numbers: { seconds, loop, bones = { head = { x, y, z, x, y, z, ... } },
-- shift = { ... } }, one turn (see Pose) for each picture, evenly spread over the seconds.
function Moves.clip(b, clip, u: number, w: number)
	u = if clip.loop then u % 1 else math.clamp(u, 0, 1)
	for pass = 1, 2 do
		local into = if pass == 1 then b.r else b.o
		for name, list in (if pass == 1 then clip.bones else clip.shift) or {} do
			local bone = b.rig.index[name]
			if bone then
				local count = #list // 3
				local at = u * (count - 1)
				local i = min(floor(at), count - 2)
				local f, j = at - i, i * 3
				into[bone] += v3(list[j + 1], list[j + 2], list[j + 3]):Lerp(
					v3(list[j + 4], list[j + 5], list[j + 6]),
					f
				) * w
			end
		end
	end
end

-- Did a foot come down between two phases? Returns how many.
function Moves.footfalls(kind: string, before: number, after: number): number
	local count = Moves.steps[kind] or 0
	return if count == 0 then 0 else floor(after * count) - floor(before * count)
end

return Moves
