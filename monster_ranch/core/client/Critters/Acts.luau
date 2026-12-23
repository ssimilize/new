--[[
	Acts: what a pet does when she is told to: Critter:Do(name, options). Every act is a function of its own
	time, so it looks the same at any frame rate, and is laid over standing and walking with a weight, so it
	comes and goes softly.

		Acts.list[name] = {
			seconds,           how long at kitten size; giants take longer (nil = until it is stopped)
			own = 1,           how much standing and walking give way
			gaze = 1,          how much she still looks around
			pose = function(b, w, u, t, a) end,   w weight, u 0 to 1 (t for endless ones), a = { options, ... }
			moods              joy = 0..1 while it runs
		}
		Acts.gulps(b, w)       the bumps that travel from mouth to belly, on top of anything

	Directions as in Moves.
]]

local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)
local Moves = require(script.Parent.Moves)

local Acts = { list = {} :: any }
local list = Acts.list

local v3 = Vector3.new
local sin, cos, pi, abs = math.sin, math.cos, math.pi, math.abs
local min, max, clamp = math.min, math.max, math.clamp
local add = Moves.add
local TAU = 2 * pi

local function smooth(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

-- 0 up to 1 between a and b, back to 0 between c and d.
local function window(u: number, a: number, b: number, c: number, d: number): number
	return smooth((u - a) / (b - a)) * (1 - smooth((u - c) / (d - c)))
end

local function plant(b, value: number, w: number)
	b.plant = b.plant * (1 - w) + value * w
end

local function lids(b, both: number, w: number)
	b.lidL, b.lidR = max(b.lidL, both * w), max(b.lidR, both * w)
end

-- How far she can go down on her legs.
local function lower(b, share: number, w: number)
	local rig = b.rig
	b.ro += v3(0, -(rig.legLong * share + rig.hover) * w, 0)
end

-- One front leg, arm, fin or wing on her right that can be lifted while she stands on the others.
local function raise(b, w: number, x: number, z: number, bend: number)
	local rig, r = b.rig, b.r
	for _, arm in if #rig.arms > 0 then rig.arms else rig.wings do
		if arm.side > 0 then
			add(r, arm.bone, x * w, 0, z * w)
			add(r, arm.tip, bend * w, 0, 0)
			return
		end
	end
	for i, leg in rig.legs do
		if leg.front and leg.side > 0 then
			b.free[i] = max(b.free[i], w)
			add(r, leg.bone, x * w, 0, z * 0.6 * w)
			add(r, leg.paw, bend * w, 0, 0)
			return
		end
	end
	-- Nothing to wave with: the right ear or stalk does it.
	for _, ear in rig.ears do
		if ear.side > 0 then
			add(r, ear.bone, 0.3 * w, 0, -(z - 1.6) * 0.9 * w)
			add(r, ear.tip, 0, 0, -(z - 1.6) * 0.6 * w)
			return
		end
	end
end

-- ─── Shapes several acts share ───────────────────────────────────────────────────────

-- Loaded like a spring: low, hips up, ears back, eyes on the goal.
local function crouch(b, w: number, wiggle: number)
	local rig, r = b.rig, b.r
	b.sq -= 0.24 * w
	b.ro += v3(0, -rig.legLong * 0.45 * w, 0.05 * w)
	b.rr += v3(-0.05 * w, 0, 0)
	add(r, rig.chest, -0.14 * w, 0, 0)
	add(r, rig.neck, 0.12 * w, 0, 0)
	add(r, rig.head, 0.24 * w, 0, 0)
	for _, ear in rig.ears do
		add(r, ear.bone, 0.5 * w, 0, 0)
	end
	for _, arm in rig.arms do
		add(r, arm.bone, -0.75 * w, 0, arm.side * 0.25 * w)
		add(r, arm.tip, -0.3 * w, 0, 0)
	end
	for _, wing in rig.wings do
		add(r, wing.bone, 0, 0, wing.side * 0.75 * w)
	end
	for i, bone in rig.tail do
		add(r, bone, (if i == 1 then 0.1 else -0.12) * w, wiggle * (0.35 + 0.1 * i) * w, 0)
	end
	-- The wriggle before the leap.
	add(r, rig.hips, 0, 0, wiggle * 0.11 * w)
	b.ro += v3(wiggle * 0.03 * w, 0, 0)
end
Acts.crouch = crouch

-- In the air, everything spread: a flying carpet with a face.
local function spread(b, w: number, amount: number)
	local rig, r, t = b.rig, b.r, b.t
	local kind = rig.kind
	local paddle = sin(t * 5 + b.seed * 7)
	add(r, rig.chest, 0.14 * amount * w, 0, 0)
	add(r, rig.neck, 0.2 * amount * w, 0, 0)
	add(r, rig.head, 0.22 * amount * w, 0, 0)
	for i, leg in rig.legs do
		local kick = 0.12 * sin(t * 5 + i * 2.1)
		if kind == "bug" then
			add(r, leg.bone, kick * w, 0, leg.side * 0.7 * amount * w)
		elseif kind == "fox" then
			add(
				r,
				leg.bone,
				(if leg.front then 1.25 else -1.15) * amount * w + kick * w,
				0,
				leg.side * 0.55 * amount * w
			)
			add(r, leg.paw, (if leg.front then 0.45 else -0.5) * amount * w, 0, 0)
		else
			add(r, leg.bone, (0.25 * amount + kick) * w, 0, leg.side * 0.4 * amount * w)
		end
	end
	for _, arm in rig.arms do
		add(r, arm.bone, 0.2 * amount * w, 0, arm.side * (1.35 * amount + 0.14 * paddle) * w)
		add(r, arm.tip, 0, 0, arm.side * 0.35 * amount * w)
	end
	for _, wing in rig.wings do
		add(r, wing.bone, 0, 0, wing.side * (0.7 * amount + 0.12 * paddle) * w)
		add(r, wing.tip, 0, 0, wing.side * 0.3 * amount * w)
	end
	for i, bone in rig.tail do
		add(r, bone, -0.22 * amount * w, 0.12 * sin(t * 4 - i) * w, 0)
	end
	if kind == "slug" then
		b.sq -= 0.08 * amount * w
		b.long += 0.1 * amount * w
	end
end
Acts.spread = spread

-- Rolled up: nose to belly, legs in, tail around.
local function curl(b, w: number)
	local rig, r = b.rig, b.r
	-- A long body rounds its back; the head goes to the chest, never through the ground.
	local long = rig.kind == "fox" or rig.kind == "slug"
	b.ro += v3(0, 0.1 * w, 0)
	b.rr += v3((if long then 0.3 else 0) * w, 0, 0)
	add(r, rig.chest, (if long then -0.35 else -0.4) * w, 0, 0)
	add(r, rig.neck, -0.4 * w, 0, 0)
	if rig.head ~= rig.hips then
		add(r, rig.head, (if long then -0.6 else -0.5) * w, 0, 0)
	end
	for _, leg in rig.legs do
		add(r, leg.bone, (if leg.front then -0.7 else 1.25) * w, 0, -leg.side * 0.2 * w)
		add(r, leg.paw, (if leg.front then -0.8 else 0.5) * w, 0, 0)
		b.o[leg.bone] += v3(0, 0.05 * w, 0)
	end
	for _, arm in rig.arms do
		add(r, arm.bone, 0.9 * w, 0, -arm.side * 0.35 * w)
		add(r, arm.tip, 0.8 * w, 0, 0)
	end
	for _, wing in rig.wings do
		add(r, wing.bone, 0, -wing.side * 0.9 * w, -wing.side * 0.3 * w)
	end
	for _, ear in rig.ears do
		add(r, ear.bone, 0.8 * w, 0, 0)
	end
	for _, bone in rig.tail do
		add(r, bone, (if rig.kind == "fox" then 0.5 else 0.15) * w, 0.4 * w, 0)
	end
	plant(b, 0, w)
end
Acts.curl = curl

-- Big chest, chin up, tail like a flag.
local function proud(b, w: number)
	local rig, r = b.rig, b.r
	b.sq += 0.07 * w
	b.rr += v3(0.05 * w, 0, 0)
	add(r, rig.chest, 0.16 * w, 0, 0)
	add(r, rig.neck, 0.14 * w, 0, 0)
	add(r, rig.head, 0.14 * w, 0, 0)
	for _, arm in rig.arms do
		add(r, arm.bone, -0.25 * w, 0, arm.side * 0.5 * w)
		add(r, arm.tip, 0.5 * w, 0, 0)
	end
	for _, wing in rig.wings do
		add(r, wing.bone, 0, 0, wing.side * 0.55 * w)
	end
	for _, ear in rig.ears do
		add(r, ear.bone, -0.12 * w, 0, 0)
	end
	for i, bone in rig.tail do
		add(r, bone, -0.28 * w, 0.08 * sin(b.t * 2.4 - i) * w, 0)
	end
end
Acts.proud = proud

-- Belly on the ground, legs folded away under it.
local function lie(b, w: number)
	local rig, r = b.rig, b.r
	lower(b, 0.92, w)
	b.sq -= 0.06 * w
	for _, arm in rig.arms do
		add(r, arm.bone, 0.35 * w, 0, -arm.side * 0.08 * w)
	end
	for _, wing in rig.wings do
		add(r, wing.bone, 0, wing.side * 0.25 * w, -wing.side * 0.55 * w)
		add(r, wing.tip, 0, 0, -wing.side * 0.3 * w)
	end
	for i, leg in rig.legs do -- front paws out in front, hind legs beside the belly
		b.fz[i] += (if leg.front and rig.kind == "fox" then -0.1 elseif leg.front then 0 else 0.02) * w
	end
end

-- ─── In the air ──────────────────────────────────────────────────────────────────────

-- The leap itself (where she is) is the critter's: here is only what the body does. a.rise and a.fall run
-- from 0 to 1 on the way up and down, a.wait while she crouches.
list.jump = {
	own = 1,
	gaze = 0.35,
	joy = 0.6,
	pose = function(b, w, _, _, a)
		local wait, rise, fall = a.wait, a.rise, a.fall
		if rise <= 0 then
			-- Down slowly, a wriggle, then the last deep dip that says NOW.
			local load = smooth(wait / 0.55) * 0.75
				+ 0.25 * smooth((wait - 0.72) / 0.2)
				+ 0.15 * smooth((wait - 0.72) / 0.2)
			local wriggle = sin(wait * TAU * 2.5) * window(wait, 0.28, 0.4, 0.62, 0.74)
			local push = smooth((wait - 0.93) / 0.07) -- the first moment of the stretch
			crouch(b, w * load * (1 - push), wriggle)
			b.sq += 0.2 * push * w
			return
		end
		plant(b, 1 - smooth(a.away / 0.12), w) -- the toes leave last
		-- Stretched from the push, which takes a moment to run through her.
		local off = (1 - smooth(rise / 0.7)) * smooth(a.away / 0.14)
		local open = smooth((rise - 0.35) / 0.65) * (1 - smooth((fall - 0.86) / 0.14))
		local reach = smooth((fall - 0.8) / 0.2) -- the legs look for the ground
		b.sq += (0.36 * off + 0.1 * reach - 0.05 * open) * w
		local nose = a.nose or 0
		b.rr += v3((0.75 * off * nose - 0.1 * open + 0.06 * reach) * w, 0, 0)
		spread(b, w, open)
		local rig, r = b.rig, b.r
		for _, leg in rig.legs do
			-- Pushed off: all legs long behind her. Before the ground: all four down, a bit apart.
			add(r, leg.bone, ((if leg.front then 0.75 else -0.6) * off) * w, 0, leg.side * 0.18 * reach * w)
			add(r, leg.paw, (-0.5 * off + 0.2 * reach) * w, 0, 0)
		end
		for _, arm in rig.arms do
			add(r, arm.bone, (2.3 * off + 0.3 * reach) * w, 0, arm.side * 0.5 * reach * w)
		end
		for _, wing in rig.wings do
			add(r, wing.bone, 0, 0, -wing.side * 0.7 * off * w)
		end
		add(r, rig.head, (0.15 * off - 0.42 * smooth((fall - 0.45) / 0.3)) * w, 0, 0) -- looks where she will land
	end,
}

list.fall = {
	own = 1,
	gaze = 0.4,
	joy = 0.6,
	pose = function(b, w)
		plant(b, 0, w)
		spread(b, w, 1)
		b.rr += v3(-0.08 * w, 0, 0.09 * sin(b.t * 2.6 + b.seed) * w)
		b.sq += 0.03 * sin(b.t * 6) * w
	end,
}

-- The spring of the body is kicked by the critter; here legs give way, the head comes late, she shakes it off.
list.land = {
	seconds = 0.7,
	own = 0.85,
	gaze = 0.2,
	pose = function(b, w, u, _, a)
		local rig, r = b.rig, b.r
		local force = a.force or 1
		local sink = window(u, -0.12, 0.05, 0.12, 0.55) * force
		b.ro += v3(0, -(rig.legLong * 0.75 + rig.hover * 0.8) * sink * w, 0)
		-- The head is still up when the body is flat, goes down after it and comes up last.
		local nod = 0.22 * window(u, -0.1, 0.06, 0.1, 0.2)
			- 0.42 * window(u, 0.14, 0.3, 0.34, 0.58)
			+ 0.18 * window(u, 0.5, 0.68, 0.72, 1)
		add(r, rig.neck, nod * 0.5 * force * w, 0, 0)
		add(r, rig.head, nod * 0.9 * force * w, 0, 0)
		add(r, rig.chest, -0.06 * sink * w, 0, 0)
		for i, leg in rig.legs do
			b.fz[i] += (if leg.front then -0.07 else 0.06) * sink * w
		end
		for _, arm in rig.arms do
			-- Fists on the ground, then a throw outwards.
			local fly = window(u, 0.1, 0.3, 0.34, 0.7)
			add(r, arm.bone, 0.55 * sink * w, 0, arm.side * (0.5 * sink + 0.6 * fly) * w)
			add(r, arm.tip, -0.25 * sink * w, 0, 0)
		end
		for _, wing in rig.wings do
			add(r, wing.bone, 0, 0, wing.side * (0.9 * window(u, 0, 0.12, 0.2, 0.6) - 0.3 * sink) * w)
		end
	end,
}

list.fly = {
	own = 1,
	gaze = 0.7,
	joy = 0.7,
	pose = function(b, w, _, t)
		local rig, r = b.rig, b.r
		plant(b, 0, w)
		-- Belly on the back, four paws hold on, the wind pulls at everything that hangs.
		b.ro += v3(0, -(rig.legLong * 0.8 + rig.hover) * w, 0)
		b.rr += v3((0.05 + 0.03 * sin(t * 3.1)) * w, 0, 0.07 * sin(t * 1.7 + b.seed) * w)
		b.sq += (-0.05 + 0.02 * sin(t * 7)) * w
		add(r, rig.chest, 0.1 * w, 0, 0)
		add(r, rig.neck, 0.1 * w, 0, 0)
		add(r, rig.head, (0.12 + 0.04 * sin(t * 6.3)) * w, 0, 0)
		for _, leg in rig.legs do
			add(r, leg.bone, (if leg.front then 0.55 else -0.35) * w, 0, leg.side * 0.75 * w)
			add(r, leg.paw, -0.4 * w, 0, -leg.side * 0.4 * w)
		end
		for _, arm in rig.arms do
			add(r, arm.bone, 0.9 * w, 0, arm.side * 0.55 * w)
			add(r, arm.tip, 0.4 * w, 0, 0)
		end
		for _, wing in rig.wings do
			add(r, wing.bone, 0, wing.side * -0.5 * w, wing.side * (0.25 + 0.1 * sin(t * 13)) * w)
		end
		b.wind += v3(0.12 * sin(t * 5), 0.15 + 0.1 * sin(t * 7.3), 1) * w
	end,
}

-- ─── Eating ──────────────────────────────────────────────────────────────────────────

local GULP = 0.62 -- seconds a mouthful travels, at kitten size

-- b.gulp1..3: when she swallowed last (b.t); a bump runs head, neck, chest, hips, then the belly swells.
function Acts.gulps(b, w: number)
	local rig, r, o = b.rig, b.r, b.o
	for slot = 1, 3 do
		local u = (b.t - b.gulp[slot]) / GULP
		if u >= 0 and u < 1.4 then
			local snap = window(u, 0, 0.08, 0.1, 0.34)
			add(r, rig.neck, -0.12 * snap * w, 0, 0)
			add(r, rig.head, (-0.34 * snap + 0.2 * window(u, 0.16, 0.34, 0.36, 0.6)) * w, 0, 0)
			local throat = window(u, 0.12, 0.28, 0.3, 0.48)
			add(o, rig.head, 0, 0.03 * throat * w, -0.015 * throat * w)
			local breast = window(u, 0.28, 0.44, 0.46, 0.66)
			add(o, rig.chest, 0, 0.03 * breast * w, -0.035 * breast * w)
			add(r, rig.chest, 0.1 * breast * w, 0, 0)
			local belly = window(u, 0.44, 0.62, 0.66, 1.05)
			b.wide += 0.085 * belly * b.mouthful * w
			b.sq += (0.05 * belly - 0.05 * snap) * w
			b.ro += v3(0, 0.012 * belly * w, 0)
			lids(b, 1, window(u, 0.05, 0.12, 0.3, 0.42) * w)
		end
	end
end

list.eat = {
	cue = "eat",
	every = { 0.5, "eat" },
	own = 0.35,
	gaze = 1, -- the critter looks at a.from, where the stars come from
	joy = 0.8,
	pose = function(b, w, _, t)
		local rig, r = b.rig, b.r
		-- Up on the toes towards the food, tail going, paws treading.
		local eager = 0.5 + 0.5 * sin(t * 6.5)
		b.rr += v3(0.06 * w, 0, 0.03 * sin(t * 3.2) * w)
		add(r, rig.chest, 0.07 * w, 0, 0)
		add(r, rig.head, (0.1 + 0.05 * eager) * w, 0, 0)
		for i, bone in rig.tail do
			add(r, bone, -0.12 * w, 0.24 * sin(t * 7 - i * 0.8) * w, 0)
		end
		for i, leg in rig.legs do
			if leg.front then
				b.fy[i] += 0.03 * max(0, sin(t * 6.5 + leg.side * pi / 2)) * w
			end
		end
		for _, arm in rig.arms do
			add(r, arm.bone, (0.5 + 0.12 * sin(t * 6.5 + arm.side)) * w, 0, arm.side * 0.2 * w)
			add(r, arm.tip, 0.5 * w, 0, 0)
		end
		for _, wing in rig.wings do
			add(r, wing.bone, 0, 0, wing.side * 0.2 * sin(t * 9) * w)
		end
	end,
}

-- ─── At rest ─────────────────────────────────────────────────────────────────────────

local function sleepShape(b, w: number, t: number, deep: number)
	local rig, r = b.rig, b.r
	lie(b, w)
	local breath = sin(t * 1.5 + b.seed * 5)
	b.sq += (0.045 * breath) * w
	b.wide += 0.015 * breath * w
	b.rr += v3(0, 0, 0.05 * deep * w)
	add(r, rig.chest, -0.06 * deep * w, 0.1 * deep * w, 0)
	add(r, rig.neck, -0.34 * deep * w, 0.18 * deep * w, 0)
	add(r, rig.head, (-0.2 * deep + 0.02 * breath) * w, 0.12 * deep * w, 0.2 * deep * w)
	for _, ear in rig.ears do
		add(r, ear.bone, 0.45 * deep * w, 0, 0)
	end
	for _, bone in rig.tail do -- around the body
		add(r, bone, 0.12 * w, 0.55 * w, 0)
	end
end

list.sleep = {
	every = { 5.2, "snore" }, -- every second breath
	own = 1,
	gaze = 0,
	pose = function(b, w, _, t)
		sleepShape(b, w, t, 1)
		lids(b, 1, w)
	end,
}

-- Asleep, but one eye is on you.
list.doze = {
	own = 1,
	gaze = 0.75,
	pose = function(b, w, _, t)
		sleepShape(b, w, t, 0.6)
		b.lidL = max(b.lidL, w)
		b.lidR = max(b.lidR, 0.35 * w)
	end,
}

list.lie = {
	own = 0.8,
	gaze = 1,
	pose = function(b, w, _, t)
		lie(b, w)
		local rig, r = b.rig, b.r
		b.sq += 0.02 * sin(t * 1.6) * w
		for i, bone in rig.tail do
			add(r, bone, 0.1 * w, (0.25 + 0.2 * sin(t * 1.3 - i)) * w, 0)
		end
	end,
}

list.sit = {
	own = 0.6,
	gaze = 1,
	pose = function(b, w, _, t)
		local rig, r = b.rig, b.r
		if rig.kind == "fox" then
			b.rr += v3(0.42 * w, 0, 0)
			b.ro += v3(0, -rig.legLong * 0.5 * w, 0.05 * w)
			add(r, rig.chest, 0.06 * w, 0, 0)
			add(r, rig.neck, -0.18 * w, 0, 0)
			add(r, rig.head, -0.26 * w, 0, 0)
			for i, leg in rig.legs do
				b.fz[i] += (if leg.front then 0.1 else -0.05) * w
			end
			for i, bone in rig.tail do
				add(r, bone, 0.3 * w, (0.35 + 0.12 * sin(t * 1.8 - i)) * w, 0)
			end
		else
			lower(b, 0.8, w)
			b.sq -= 0.05 * w
			b.rr += v3(0.07 * w, 0, 0)
			for i in rig.legs do
				b.fz[i] += -0.09 * w
				b.fc[i] += 0.3 * w
			end
			for _, arm in rig.arms do
				add(r, arm.bone, 0.3 * w, 0, 0)
			end
		end
	end,
}

list.yawn = {
	cue = "yawn",
	seconds = 2,
	own = 0.4,
	gaze = 0.2,
	pose = function(b, w, u)
		local rig, r = b.rig, b.r
		local open = window(u, 0.08, 0.4, 0.62, 0.8)
		b.sq += (0.1 * open - 0.05 * window(u, 0, 0.08, 0.1, 0.25)) * w
		add(r, rig.chest, 0.1 * open * w, 0, 0)
		add(r, rig.neck, 0.3 * open * w, 0, 0)
		add(r, rig.head, (0.55 * open - 0.2 * window(u, 0.74, 0.84, 0.86, 1)) * w, 0, 0.1 * open * w)
		for _, ear in rig.ears do
			add(r, ear.bone, 0.55 * open * w, 0, 0)
		end
		for _, arm in rig.arms do
			add(r, arm.bone, 0, 0, arm.side * 1.5 * open * w)
		end
		for _, wing in rig.wings do
			add(r, wing.bone, 0, 0, wing.side * 0.8 * open * w)
		end
		lids(b, 1, window(u, 0.12, 0.3, 0.7, 0.86) * w)
	end,
}

-- Long and low in front, tail end up; the others reach for the sky.
list.stretch = {
	seconds = 2.2,
	own = 0.7,
	gaze = 0.2,
	pose = function(b, w, u)
		local rig, r = b.rig, b.r
		if rig.kind == "fox" then
			local bow = window(u, 0.05, 0.3, 0.5, 0.68)
			b.rr += v3(-0.3 * bow * w, 0, 0)
			b.ro += v3(0, -rig.legLong * 0.35 * bow * w, 0.1 * bow * w)
			b.long += 0.1 * bow * w
			add(r, rig.neck, 0.35 * bow * w, 0, 0)
			add(r, rig.head, 0.3 * bow * w, 0, 0)
			for i, leg in rig.legs do
				b.fz[i] += (if leg.front then -0.14 else 0) * bow * w
			end
			for _, bone in rig.tail do
				add(r, bone, -0.3 * bow * w, 0, 0)
			end
			proud(b, window(u, 0.62, 0.78, 0.86, 1) * w)
		else
			local up = window(u, 0.05, 0.4, 0.65, 0.95)
			b.sq += 0.2 * up * w
			b.rr += v3(0.08 * up * w, 0, 0.14 * sin(u * TAU) * up * w)
			for _, arm in rig.arms do
				add(r, arm.bone, 0.3 * up * w, 0, arm.side * 2 * up * w)
			end
			for _, wing in rig.wings do
				add(r, wing.bone, 0, 0, wing.side * 1 * up * w)
			end
			add(r, rig.head, 0.3 * up * w, 0, 0)
		end
		lids(b, 1, window(u, 0.12, 0.25, 0.5, 0.65) * w)
	end,
}

-- ─── Feelings ────────────────────────────────────────────────────────────────────────

-- Two or three hops with everything in the air.
list.cheer = {
	cue = "cheer",
	seconds = 1.8,
	own = 0.9,
	gaze = 0.6,
	joy = 1,
	pose = function(b, w, u, _, a)
		local rig, r = b.rig, b.r
		local hops = a.options.hops or 3
		local ph = (u * hops) % 1
		local fade = if u < 1 then 1 else 0
		local air = clamp((ph - 0.28) / 0.55, 0, 1)
		local up = 4 * air * (1 - air)
		local down = window(ph, 0, 0.1, 0.18, 0.3) + 0.8 * window(ph, 0.83, 0.92, 0.95, 1.05)
		b.ro += v3(0, 0.26 * up * fade * w, 0)
		b.sq += (0.13 * window(ph, 0.24, 0.32, 0.36, 0.5) - 0.17 * down) * fade * w
		plant(b, 1 - smooth(up * 5), w)
		local high = smooth(up * 1.2) * fade
		b.rr += v3(0.12 * high * w, (if math.floor(u * hops) % 2 == 0 then 0.2 else -0.2) * high * w, 0)
		spread(b, 0.5 * w, high)
		for _, arm in rig.arms do
			add(r, arm.bone, 0.2 * w, 0, arm.side * (0.9 + 0.7 * high) * w)
		end
		for _, wing in rig.wings do
			add(r, wing.bone, 0, 0, wing.side * 0.5 * sin(u * 40) * w)
		end
		for i, bone in rig.tail do
			add(r, bone, -0.25 * w, 0.3 * sin(b.t * 9 - i) * w, 0)
		end
		b.happy = max(b.happy, w)
	end,
}

list.wave = {
	seconds = 1.7,
	own = 0.35,
	gaze = 1,
	joy = 0.8,
	pose = function(b, w, u)
		local rig = b.rig
		local up = window(u, 0.02, 0.18, 0.82, 1) * w
		local swing = sin(u * TAU * 3.5)
		if rig.kind == "fox" then
			b.rr += v3(0.12 * up, 0, 0.07 * up)
			b.ro += v3(-0.03 * up, 0, 0)
			raise(b, up, 1.75, 0.3 + 0.35 * swing, 0.3 * swing)
		else
			b.rr += v3(0, 0, 0.08 * up)
			raise(b, up, 0.2, 1.9 + 0.45 * swing, 0)
		end
		b.tilt += 0.14 * up
	end,
}

-- One eye, chin up, a nod: that was me.
list.wink = {
	seconds = 0.55,
	own = 0.3,
	gaze = 1,
	joy = 1,
	pose = function(b, w, u)
		local shut = window(u, 0.02, 0.2, 0.75, 1)
		b.lidL = max(b.lidL, shut * w)
		b.tilt += 0.22 * shut * w
		b.sq += (0.1 * window(u, 0, 0.15, 0.2, 0.5) - 0.06 * window(u, 0.3, 0.5, 0.55, 0.9)) * w
		add(b.r, b.rig.head, 0.16 * shut * w, 0, 0)
	end,
}

-- Leans into the hand, eyes shut, and trembles a little: she purrs.
list.pet = {
	cue = "pet",
	every = { 1.6, "pet" },
	own = 0.5,
	gaze = 0,
	joy = 0.9,
	pose = function(b, w, _, t, a)
		local rig, r = b.rig, b.r
		local side = a.side or 1 -- the hand is on her right
		local push = 0.75 + 0.25 * sin(t * 2.3)
		b.rr += v3(0, 0, -side * 0.15 * push * w)
		b.ro += v3(side * 0.035 * push * w, 0, 0)
		b.sq += (-0.04 * push + 0.006 * sin(t * 52)) * w
		add(r, rig.neck, 0.06 * w, 0, -side * 0.16 * push * w)
		add(r, rig.head, (0.14 + 0.05 * sin(t * 2.3)) * w, -side * 0.16 * push * w, -side * 0.24 * push * w)
		for _, ear in rig.ears do
			add(r, ear.bone, 0.4 * w, 0, 0)
		end
		for i, bone in rig.tail do
			add(r, bone, -0.2 * w, 0.24 * sin(t * 3 - i * 0.8) * w, 0)
		end
		b.happy = max(b.happy, w)
	end,
}

list.shy = {
	seconds = 2.6,
	own = 0.7,
	gaze = 0,
	pose = function(b, w, u)
		local rig, r = b.rig, b.r
		local hide = window(u, 0, 0.14, 0.88, 1)
		local peek = window(u, 0.38, 0.5, 0.62, 0.72)
		b.sq -= 0.1 * hide * w
		b.rr += v3(0, 0.4 * (hide - 0.5 * peek) * w, 0.05 * hide * w)
		add(r, rig.chest, -0.1 * hide * w, 0, 0)
		add(r, rig.neck, -0.2 * (hide - peek) * w, 0.2 * (hide - 1.4 * peek) * w, 0)
		add(r, rig.head, (-0.35 * hide + 0.42 * peek) * w, (0.35 * hide - 0.75 * peek) * w, 0.12 * peek * w)
		for _, ear in rig.ears do
			add(r, ear.bone, (0.7 * hide - 0.45 * peek) * w, 0, 0)
		end
		for _, arm in rig.arms do -- hands before the face
			add(r, arm.bone, 1.7 * (hide - 0.3 * peek) * w, 0, -arm.side * 0.3 * hide * w)
			add(r, arm.tip, 0.6 * hide * w, 0, 0)
		end
		for _, wing in rig.wings do
			add(r, wing.bone, 0, -wing.side * 0.8 * hide * w, 0)
		end
		for _, bone in rig.tail do
			add(r, bone, 0.3 * hide * w, 0, 0)
		end
		lids(b, 1, (hide - peek) * w)
	end,
}

list.proud = {
	seconds = 1.8,
	own = 0.6,
	gaze = 0.3,
	joy = 0.6,
	pose = function(b, w, u)
		proud(b, window(u, 0, 0.16, 0.8, 1) * w)
		b.sq += 0.05 * sin(clamp(u / 0.3, 0, 1) * TAU) * (1 - clamp(u / 0.3, 0, 1)) * w
	end,
}

list.shake = {
	seconds = 1,
	own = 0.3,
	gaze = 0.3,
	pose = function(b, w, u)
		local rig, r = b.rig, b.r
		-- Starts at the head and runs through to the tail.
		local head = sin(u * 40) * window(u, 0, 0.1, 0.5, 0.75)
		local body = sin(u * 40 - 1.2) * window(u, 0.12, 0.25, 0.65, 0.9)
		local tail = sin(u * 40 - 2.4) * window(u, 0.25, 0.4, 0.8, 1)
		add(r, rig.head, 0, 0.12 * head * w, 0.32 * head * w)
		add(r, rig.chest, 0, 0, 0.14 * body * w)
		b.rr += v3(0, 0, 0.1 * body * w)
		for _, bone in rig.tail do
			add(r, bone, 0, 0.4 * tail * w, 0)
		end
		for _, ear in rig.ears do
			add(r, ear.bone, 0.5 * abs(head) * w, 0, 0.5 * head * w)
		end
		lids(b, 1, window(u, 0, 0.1, 0.6, 0.8) * w)
	end,
}

-- Ah... ah... TSCHI. The critter kicks the body's spring and lets a puff out at a.at.
list.sneeze = {
	seconds = 1.5,
	own = 0.5,
	gaze = 0.2,
	marks = { 0.56 },
	pose = function(b, w, u)
		local rig, r = b.rig, b.r
		local back = 0.4 * window(u, 0.02, 0.14, 0.18, 0.26)
			+ 0.7 * window(u, 0.24, 0.36, 0.4, 0.46)
			+ window(u, 0.42, 0.52, 0.54, 0.565)
		local out = window(u, 0.55, 0.575, 0.62, 0.85)
		add(r, rig.neck, (0.25 * back - 0.3 * out) * w, 0, 0)
		add(r, rig.head, (0.5 * back - 0.6 * out) * w, 0, 0)
		add(r, rig.chest, (0.1 * back - 0.2 * out) * w, 0, 0)
		b.sq += (0.07 * back - 0.16 * out) * w
		b.ro += v3(
			0,
			0.1 * window(u, 0.555, 0.6, 0.6, 0.68) * w,
			0.12 * smooth((u - 0.555) / 0.1) * (1 - smooth((u - 0.85) / 0.15)) * w
		)
		for _, ear in rig.ears do
			add(r, ear.bone, (0.3 * back - 0.6 * out) * w, 0, 0)
		end
		lids(b, 1, window(u, 0.3, 0.45, 0.66, 0.8) * w)
	end,
}

-- A newborn on new legs: sways, falls on her side, looks surprised, rolls back up, stands wide.
list.tumble = {
	seconds = 3,
	own = 1,
	gaze = 0.25,
	marks = { 0.3 },
	pose = function(b, w, u)
		local rig, r = b.rig, b.r
		local sway = 0.16 * sin(u * 26) * window(u, 0, 0.08, 0.16, 0.24)
		-- Over like a sack: speeds up, bounces once, lies.
		local over = if u < 0.18
			then 0
			elseif u < 0.3 then ((u - 0.18) / 0.12) ^ 2
			elseif u < 0.4 then 1 - 0.13 * sin((u - 0.3) / 0.1 * pi)
			elseif u < 0.66 then 1
			else 1 - Ease.outBack((u - 0.66) / 0.14)
		local half = rig.size.X / 2
		b.rr += v3(0, 0, (sway + 1.45 * over) * w)
		b.ro += v3(-0.25 * over * w, (0.9 * half - 0.32) * min(1, over) * w - rig.hover * 0.8 * over * w, 0)
		plant(b, 1 - smooth(over * 3), w)
		local kick = window(u, 0.34, 0.42, 0.58, 0.68)
		for i, leg in rig.legs do
			add(r, leg.bone, 0.6 * sin(u * 46 + i * 2) * kick * w, 0, leg.side * 0.3 * over * w)
		end
		for _, arm in rig.arms do
			add(r, arm.bone, 0.7 * sin(u * 46 + arm.side) * kick * w, 0, arm.side * 0.9 * over * w)
		end
		add(
			r,
			rig.head,
			(0.2 * over - 0.15 * window(u, 0.78, 0.84, 0.86, 0.95)) * w,
			0,
			-0.35 * window(u, 0.36, 0.44, 0.6, 0.68) * w
		)
		b.sq += (-0.12 * window(u, 0.28, 0.31, 0.32, 0.42) - 0.1 * window(u, 0.78, 0.82, 0.84, 0.95)) * w
		-- Stands with her legs wide apart until she trusts them.
		local wide = window(u, 0.7, 0.8, 0.94, 1)
		b.rr += v3(0, 0, 0.07 * sin(u * 60) * wide * w)
		b.ro += v3(0, -rig.legLong * 0.25 * wide * w, 0)
		lids(b, 1, (window(u, 0.29, 0.31, 0.36, 0.42) + window(u, 0.5, 0.52, 0.53, 0.56)) * w)
	end,
}

-- She ran into something soft (her sister): stops, folds up like an accordion, sits, sees stars.
list.bump = {
	seconds = 1.6,
	own = 0.9,
	gaze = 0.5,
	marks = { 0.02 },
	pose = function(b, w, u)
		local rig, r = b.rig, b.r
		local hit = window(u, -0.05, 0.04, 0.07, 0.22)
		local back = smooth((u - 0.05) / 0.2) * (1 - smooth((u - 0.8) / 0.2))
		b.long -= 0.3 * hit * w
		b.sq += 0.16 * hit * w
		b.ro += v3(
			0,
			0.12 * window(u, 0.06, 0.14, 0.14, 0.25) * w - rig.legLong * 0.5 * back * w,
			0.16 * back * w
		)
		b.rr += v3(0.25 * back * w, 0, 0)
		local dizzy = window(u, 0.24, 0.34, 0.7, 0.85)
		add(
			r,
			rig.head,
			(-0.4 * hit + 0.1 * sin(u * 24) * dizzy - 0.15 * back) * w,
			0,
			0.22 * cos(u * 24) * dizzy * w
		)
		lids(b, 1, max(hit, 0.5 * dizzy) * w)
	end,
}

-- The sister: shoved aside, looks round, not amused, then happy.
list.shove = {
	seconds = 1.1,
	own = 0.5,
	gaze = 0.8,
	joy = 0.6,
	pose = function(b, w, u, _, a)
		local side = a.side or 1
		local push = window(u, -0.05, 0.08, 0.12, 0.45)
		b.rr += v3(0, 0, side * 0.3 * push * w)
		b.ro += v3(-side * 0.13 * push * w, 0.03 * push * w, 0)
		b.sq += -0.1 * window(u, 0.2, 0.3, 0.34, 0.6) * w
	end,
}

-- A giant bends down and looks at something tiny with one eye.
list.peek = {
	own = 0.45,
	gaze = 1,
	pose = function(b, w, _, t)
		local rig, r = b.rig, b.r
		b.ro += v3(0, -rig.legLong * 0.45 * w, 0)
		b.rr += v3(-0.12 * w, 0, 0.04 * sin(t * 0.9) * w)
		add(r, rig.chest, -0.1 * w, 0, 0)
		add(r, rig.neck, -0.3 * w, 0, 0)
		add(r, rig.head, 0, 0.35 * w, 0.42 * w)
		b.lidL = max(b.lidL, w)
	end,
}

list.shiver = {
	seconds = 0.7,
	own = 0.3,
	gaze = 0.4,
	pose = function(b, w, u)
		local rig, r = b.rig, b.r
		local up = smooth(u) * w
		b.ro += v3(0.012 * sin(u * 95) * up, 0, 0)
		b.sq += (0.05 * up + 0.012 * sin(u * 71) * up)
		add(r, rig.head, 0.16 * up, 0, 0.05 * sin(u * 83) * up)
		for _, ear in rig.ears do
			add(r, ear.bone, -0.15 * up, 0, 0.2 * sin(u * 90) * up)
		end
		for _, bone in rig.tail do
			add(r, bone, -0.3 * up, 0.1 * sin(u * 88) * up, 0)
		end
	end,
}

list.curl = {
	own = 1,
	gaze = 0,
	pose = function(b, w)
		curl(b, w)
		b.sq -= 0.04 * w
		lids(b, 1, w)
	end,
}

-- ─── Showing off ─────────────────────────────────────────────────────────────────────

list.hop = {
	seconds = 0.6,
	own = 0.6,
	gaze = 0.8,
	joy = 0.5,
	pose = function(b, w, u)
		local air = clamp((u - 0.25) / 0.45, 0, 1)
		local up = 4 * air * (1 - air)
		b.ro += v3(0, 0.2 * up * w, 0)
		b.sq += (-0.16 * window(u, 0, 0.14, 0.18, 0.28) + 0.12 * window(u, 0.22, 0.3, 0.32, 0.5) - 0.14 * window(
			u,
			0.68,
			0.76,
			0.78,
			1
		)) * w
		plant(b, 1 - smooth(up * 1.2), w) -- the toes let go bit by bit
	end,
}

-- A leap with a full turn over the head and a pose at the end; the trick's effect belongs to the flight.
list.trick = {
	cue = "trick",
	seconds = 1.3,
	own = 1,
	gaze = 0.2,
	joy = 1,
	marks = { 0.2, 0.68 },
	pose = function(b, w, u)
		local load = window(u, 0, 0.12, 0.15, 0.2)
		crouch(b, load * w, 0)
		local air = clamp((u - 0.18) / 0.5, 0, 1)
		local up = 4 * air * (1 - air)
		b.ro += v3(0, 0.62 * up * w, 0)
		local flip = Ease.inOutSine(clamp((air - 0.08) / 0.84, 0, 1))
		if air > 0 and air < 1 then
			b.rr += v3(TAU * flip * w, 0, 0)
		end
		curl(b, window(air, 0.12, 0.3, 0.62, 0.86) * 0.8 * w)
		plant(b, if air > 0 and air < 1 then 0 else 1, w)
		b.sq += (0.2 * window(u, 0.17, 0.22, 0.24, 0.34) - 0.24 * window(u, 0.67, 0.72, 0.74, 0.84)) * w
		proud(b, window(u, 0.78, 0.88, 0.96, 1.02) * w)
	end,
}

-- One of her line's own moves (Critter:Own): the workshop's body does it, so there is nothing to compute here.
list.own = { own = 1, gaze = 0, joy = 0.5, pose = function() end }

-- Over her back and up again, on the ground.
list.roll = {
	seconds = 1.6,
	own = 1,
	gaze = 0,
	joy = 0.8,
	pose = function(b, w, u, _, a)
		local rig = b.rig
		local side = a.side or 1
		local turn = Ease.inOutSine(clamp((u - 0.12) / 0.66, 0, 1))
		local tuck = window(u, 0.02, 0.16, 0.72, 0.86)
		if turn < 1 then
			b.rr += v3(0, 0, -side * TAU * turn * w)
		end
		local radius = 0.36
		b.ro += v3(
			side * radius * 1.2 * sin(turn * TAU * 0.5) ^ 2 * w,
			(rig.size.X * 0.45 - radius) * sin(turn * pi) * w - rig.hover * tuck * w,
			0
		)
		curl(b, tuck * 0.6 * w)
		plant(b, 1 - smooth(tuck * 2), w)
		b.sq -= 0.12 * window(u, 0.76, 0.84, 0.86, 1) * w
		b.happy = max(b.happy, tuck * w)
	end,
}

-- On the beat: down on every beat, left and right in turn, a spin on every eighth. b.beat comes from the band.
list.dance = {
	own = 0.95,
	gaze = 0.3,
	joy = 1,
	pose = function(b, w, _, _, act)
		local rig, r = b.rig, b.r
		local beat = b.beat
		local ph = beat % 1
		local number = math.floor(beat) % 8
		local side = if number % 2 == 0 then 1 else -1
		local before = -side
		-- Lands on the beat, rebounds, hangs, comes down again.
		local down = window(ph, -0.1, 0.04, 0.08, 0.34) + window(ph, 0.86, 1.02, 1.1, 1.2)
		local to = Ease.outBack(clamp(ph / 0.45, 0, 1))
		local lean = before + (side - before) * to
		b.sq += (0.06 - 0.17 * down) * w
		b.ro += v3(0.05 * lean * w, 0.1 * sin(pi * clamp((ph - 0.2) / 0.7, 0, 1)) * w, 0)
		b.rr += v3(0, 0.16 * lean * w, -0.13 * lean * w)
		add(r, rig.head, -0.14 * down * w, 0, 0.2 * lean * w)
		add(r, rig.chest, 0, 0, 0.1 * lean * w)
		for i, leg in rig.legs do
			if leg.side == side then
				b.fy[i] += 0.07 * sin(pi * clamp((ph - 0.15) / 0.7, 0, 1)) * w
			end
		end
		for _, arm in rig.arms do
			local up = 0.675 + 0.325 * arm.side * lean
			add(r, arm.bone, 0.3 * w, 0, arm.side * (0.4 + 1.3 * up * (1 - 0.5 * down)) * w)
		end
		for _, wing in rig.wings do
			add(r, wing.bone, 0, 0, wing.side * (0.7 - 0.7 * down) * w)
		end
		for i, bone in rig.tail do
			add(r, bone, -0.2 * w, 0.3 * lean * (1 + 0.2 * i) * w, 0)
		end
		-- Every eighth beat a whirl, for whoever caught its start. Called away in the middle she goes on or back, whichever
		-- is nearer, and never unwinds the whole turn.
		if act.stopping then
			local turned = act.whirl or 0
			b.rr += v3(0, TAU * (if turned > 0.5 then turned - 1 else turned) * w, 0)
		elseif number ~= 7 then
			act.whirl = nil
		elseif act.whirl or (ph < 0.15 and w > 0.95) then
			act.whirl = smooth(ph)
			b.rr += v3(0, TAU * act.whirl * w, 0)
			b.ro += v3(0, 0.16 * sin(pi * ph) * w, 0)
		end
		b.happy = max(b.happy, w * (if number >= 4 then 1 else 0))
	end,
}

return Acts
