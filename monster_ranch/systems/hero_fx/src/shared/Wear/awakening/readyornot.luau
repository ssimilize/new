--!native
--[[
	Ready or Not. She covers her eyes, and two paws of plush cover the picture. Three stitches, two, one. Silence; the ground is a
	quilt now, and it breathes. She looks: nobody. Behind her somebody ducks. Then lumps run together under the quilt from all
	sides, giggling, and it swells behind her until it is a hill with two ears. A zip opens in it from the top to the bottom, light
	and stuffing pour out, and all the small rabbits of the land tumble past her, each with both paws before its eyes. One runs into
	her and sits down on her foot. A needle sews a line under it. And now everybody once more, eyes shut.
	Page: design/hero/lands/plush.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Quilt = require(Build.Quilt)
require(Build.Moves)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, abs, min, max, pi, atan2 =
	math.sin, math.cos, math.exp, math.abs, math.min, math.max, math.pi, math.atan2
local at, soft, into, out3, hop, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.hop, Ease.pop

local HALL, TWO, ONE, HUSH, LOOK, RUN = 0.46, 1.2, 1.9, 2.5, 3.0, 3.36
local SWELL, BORN, TUMBLE, BUMP, NAME = 4.0, 4.6, 5.0, 5.86, 6.2
local AGAIN, SHUT, DAY = 6.92, 7.2, 7.36
local HILL, BACK = 1.2, -8 -- how large it is, and how far behind her
local OPENS = 0.5 -- seconds until the slider is at the bottom

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function count(t: number): (Vector3, Vector3, number)
	return V(0, 3.2, 15.6 - 0.9 * t), V(0, 5.0, 0), 50
end
local function hush(t: number): (Vector3, Vector3, number)
	return V(1.6 - t, 9.6, 17 - t), V(0, 1.7, -1), 52
end
local function look(t: number): (Vector3, Vector3, number)
	return V(0.5 - 0.6 * t, 3.5, 10.6 - 0.6 * t), V(0, 3.3, 0), 48
end
local function run(t: number): (Vector3, Vector3, number)
	return V(-1.4 + 0.8 * t, 5.4, 18), V(0, 2.8, -2), 56
end
local function swell(t: number): (Vector3, Vector3, number)
	return V(-2.6 + 0.8 * t, 1.8, 17 + 2 * t), V(0, 6.2 + 1.4 * t, -4), 62
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.4)
	return V(-1.2 + 1.2 * s, 2.2 + 1.2 * s, 8.6 + 6.6 * s - 0.25 * t), V(0, 5.0 - 0.9 * s, 0), 58
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "readyornot",
	slot = "awakening",
	name = "Ready or Not",
	line = "You count to three with your eyes shut. Then you look. The ground giggles.",
	set = "readyornot",
	tier = 5,
	seconds = 8.0,
	channels = { "main", "second", "accent", "metal", "hair", "tip", "glow" },
	budget = { particles = 90, parts = 72, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	-- Warm milk with raspberry tips: now she is one of them.
	c.hair, c.tip = mix(c.hair, 0xFFF4E2, 0.82), mix(c.tip, 0xFF5470, 0.85)
	c.main, c.second = mix(c.main, 0x5CE6CE, 0.55), mix(c.second, 0xFFFFFF, 0.5)
	c.accent, c.glow = mix(c.accent, 0xFFE27A, 0.5), mix(c.glow, 0xFFFFFF, 0.4)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0xE0366A, 0xFFC531
	return new
end

-- From where the lumps come: right, near; tone.
local FROM = {
	{ -11, 9, 1 },
	{ 10, 10, 2 },
	{ -17, 1, 3 },
	{ 17, 0, 1 },
	{ -15, -11, 2 },
	{ 14, -13, 3 },
	{ -5.5, 13, 3 },
	{ 5, 13.5, 1 },
}
-- Where a few of the rabbits stay: right, near, size.
local SEATS = {
	{ -4.0, 1.4, 1.7 },
	{ 4.3, 1.0, 1.8 },
	{ -7.2, 0.2, 1.75 },
	{ 7.6, 0.4, 1.6 },
	{ -10.4, 1.6, 1.8 },
	{ 10.8, 1.2, 1.75 },
	{ -5.6, -2.4, 1.6 },
	{ 6.0, -2.6, 1.7 },
}
local HEAPS = { { -4.2, -5.6 }, { 4.4, -5.8 }, { -7.0, -4.6 }, { 7.4, -4.8 }, { -2.2, -4.9 }, { 2.4, -5.0 } }
local BUNDLES, STITCHES = 10, 14
local PITCH, UNDER = 0.155, -0.965 -- the line under her name: from stitch to stitch, and how low in the picture

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if film then 3 else 1.5, 1, 1)
	state.puffs = kit:Spray(state.spot, {
		sprite = "puff",
		n = if film then 44 else 12,
		life = if film then { 0.6, 1.5 } else { 0.4, 0.8 },
		speed = if film then { 7, 20 } else { 3, 7 },
		size = {
			{ 0, if film then 0.5 else 0.2 },
			{ 0.3, if film then 1.3 else 0.5 },
			{ 1, 0 },
		},
		colour = { kit.colours.second, 0xFFFFFF, kit.colours.glow },
		drag = 1.8,
	})
	state.hill = Quilt.hill(kit)
	Toon.rest()
	state.ears = { Quilt.ear(kit), Quilt.ear(kit, true) }
	state.gap, state.slider, state.shine = Quilt.gap(kit), Quilt.slider(kit), Quilt.shine(kit)
	Toon.rest()
	if not film then
		state.sit = {}
		for i = 1, 3 do
			state.sit[i] = Quilt.rabbit(kit, "hide")
		end
		return state
	end
	state.reel = Reel.new(kit, { HALL, HUSH, LOOK, RUN, SWELL, BORN, { SHUT, DAY } })
	state.paws = { Quilt.paw(kit, 1), Quilt.paw(kit, -1) }
	state.rooms = Toon.flip(kit, { Quilt.room(kit, 1), Quilt.room(kit, 2) })
	Toon.rest()
	state.field = Quilt.field(kit)
	Toon.rest()
	state.stitches, state.runners, state.bundles, state.sit, state.cotton = {}, {}, {}, {}, {}
	for i = 1, STITCHES do
		state.stitches[i] = Quilt.stitch(kit)
	end
	state.needle = Quilt.needle(kit)
	for i, row in FROM do
		state.runners[i] = Quilt.runner(kit, row[3])
	end
	Toon.rest()
	for i = 1, BUNDLES do
		state.bundles[i] = Quilt.bundle(kit, i % 2 == 0)
	end
	Toon.rest()
	for i = 1, #SEATS do
		state.sit[i] = Quilt.rabbit(kit, "hide")
	end
	for i = 1, #HEAPS do
		state.cotton[i] = Quilt.cotton(kit)
	end
	state.one = Quilt.hides(kit)
	state.all = {
		state.hill,
		state.ears,
		state.gap,
		state.slider,
		state.shine,
		state.field,
		state.stitches,
		state.needle,
		state.runners,
		state.bundles,
		state.sit,
		state.cotton,
		state.one,
	}
	return state
end

-- The hill: own = the middle of its foot; high = how far it has swollen, ears = how far they are up, open = how far the slider is
-- down, wag = seconds.
local function hill(
	state: any,
	own: CFrame,
	size: number,
	high: number,
	ears: number,
	open: number,
	wag: number
)
	if size * high < 0.03 then
		Reel.hide({ state.hill, state.ears, state.gap, state.slider, state.shine })
		return
	end
	local wide = size * (1.25 - 0.25 * min(high, 1.2))
	local tall = size * high
	state.hill:Put(own, V(wide, tall, 0.3))
	for i, ear in state.ears do
		local side = if i == 1 then 1 else -1
		if ears > 0.03 then
			ear:Put(
				own
					* CFrame.new(-side * 2.1 * wide, 7.4 * tall, 0.2 * size)
					* CFrame.Angles(0, 0, side * (0.1 * sin(wag * 5 + i) + 0.5 * (1 - min(ears, 1.2)))),
				V(size, size * (0.3 + 0.7 * ears), 0.3) * min(ears + 0.2, 1.1)
			)
		else
			ear:Hide()
		end
	end
	local top = own * CFrame.new(0, 9.15 * tall, 0)
	local before = 0.25 * size
	if open > 0.02 then
		local shut = 0.3 + 0.7 * open
		state.shine:Put(
			-- (behind the hill: before it, it would wash the ears out)
			own * CFrame.new(0, 6.6 * tall, 2 * before) * CFrame.Angles(0, 0, 0.1 * sin(wag * 2)),
			V(1, 1, 0.1) * 15 * size * open * (1 + 0.05 * sin(wag * 13))
		)
		state.gap:Put(
			top * CFrame.new(0, 0, -before * 1.6),
			V(size * (0.24 + 0.76 * open ^ 1.6) * (1 + 0.02 * sin(wag * 11)), size * shut * high, 0.3)
		)
	else
		state.gap:Hide()
		state.shine:Hide()
	end
	local down = if open > 0.02 then 8 * (0.3 + 0.7 * open) else 0.4
	state.slider:Put(
		top * CFrame.new(0, -down * tall, -before * 2.4) * CFrame.Angles(0, 0, 0.3 * sin(wag * 9)),
		V(size, size, 0.3) * 1.05
	)
end

local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local from, last = if flight then 0.2 else 0.42, if flight then 1.22 else 1.5
	local s = t - from
	local gone = 1 - into(at(t, last, last + 0.3))
	local own = Toon.upright(kit, kit.hero:Feet().Position) * CFrame.new(0, if flight then 0.2 else 0, 2.2)
	local size = if flight then 0.42 else 0.76
	local high = min(pop(s, 0.62), 1.14) * gone
	local open = soft(at(s, 0.16, 0.46)) * gone
	hill(state, own, size, high, min(pop(s - 0.12, 0.7), 1.15) * gone, open, t)
	for i, one in state.sit do
		-- One to the left, one to the right, one comes late.
		local side = if i == 1 then -1 elseif i == 2 then 1 else -1
		local e = at(s, 0.24 + 0.08 * i, 0.62 + 0.08 * i)
		if e <= 0 or gone < 0.05 then
			one:Hide()
			continue
		end
		local far = (if i == 3 then 5.0 else 3.4) * (if flight then 0.8 else 1)
		local mine = (if i == 3 then 0.95 else 1.2) * (if flight then 0.8 else 1) * gone
		local jump = if e >= 1 then 0.2 * abs(sin(kit.time * 7 + i)) else 0
		one:Put(
			own
				* CFrame.new(-side * far * out3(e), 2.2 * (1 - e) + 1.5 * hop(e) + jump, -1.6 * e)
				* CFrame.new(0, 0.8, 0)
				* CFrame.Angles(0, 0, -side * 2 * pi * out3(e) + 0.08 * sin(kit.time * 7 + i))
				* CFrame.new(0, -0.8, 0),
			V(mine, mine, 0.3)
		)
	end
	kit:Put(state.spot, own * CFrame.new(0, 9 * size, -1))
	if s > 0.2 and not state.done then
		state.done = true
		state.puffs:Burst(12)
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

	-- Two paws before the picture: now nobody sees it.
	local shut = if t < 2
		then into(at(t, 0.04, 0.27)) - soft(at(t, HALL + 0.03, HALL + 0.34))
		else into(at(t, SHUT - 0.24, SHUT)) - soft(at(t, DAY + 0.03, DAY + 0.34))
	for i, paw in state.paws do
		local side = if i == 1 then 1 else -1
		if shut > 0.01 then
			reel:Over(
				paw,
				side * 2.35 * (1 - shut),
				-0.5 * (1 - shut),
				1,
				side * 0.25 * (1 - shut),
				3 + 0.4 * i
			)
		else
			paw:Hide()
		end
	end
	local inside = t >= HALL and t < DAY
	state.rooms:Show(if not inside then 0 elseif t < BORN then 1 else 2, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	local s = t - BORN

	-- ─── She ───
	local up, turn, lean = 0, 0, 0
	if t >= RUN and t < BORN then
		-- What runs under the quilt lifts her a little.
		up = 0.3 * abs(sin((t - RUN) * 15)) * (1 - at(t, BORN - 0.2, BORN))
	elseif t >= BORN then
		up = 1.3 * hop(at(s, 0, 0.5))
			+ 0.25 * abs(sin(t * 6.6)) * at(s, 0.5, 0.7) * (1 - at(t, AGAIN - 0.1, AGAIN))
		if t > BUMP then
			lean = -0.5 * exp(-(t - BUMP) * 6) * sin((t - BUMP) * 15)
			up *= 0.3
		end
	end
	if t >= LOOK and t < RUN then
		turn = 14 * sin((t - LOOK) * 17)
	end
	Away.walk(hero, lean, up, 0, turn)
	Away.gaze(hero, if t >= SWELL then reel.eye else nil, 0.6, 4)

	-- ─── Three, two, one ───
	for i, one in state.stitches do
		if t < HUSH + 0.24 and i <= 3 then
			-- i = 1 stays the longest and ends in the middle.
			local pull = if i == 3 then TWO elseif i == 2 then ONE else HUSH
			local e = at(t, pull, pull + 0.24)
			local x = (i - 2) * 3.4
			x += (if i == 1 then 1.7 else 1.7) * (if i == 3 then 0 else soft(at(t, TWO + 0.04, TWO + 0.2)))
			if i == 1 then
				x += 1.7 * soft(at(t, ONE + 0.04, ONE + 0.2))
			end
			local size = 3.7 * min(pop(t - HALL - 0.08 * i + 0.06, 0.9), 1.15)
			-- With every number they jump.
			local beat = if t > ONE then t - ONE elseif t > TWO then t - TWO else 9
			size *= 1 + 0.22 * exp(-beat * 9) * cos(beat * 20)
			if i == 1 and t > ONE then
				size *= 1.2
			end
			-- Pulled out: long, thin, and up and away.
			local long = 1 + 1.4 * into(e)
			if e < 1 then
				one:Put(
					spot(x, 8.0 + size / 2 + 13 * into(e), -1.6)
						* CFrame.Angles(0, 0, 0.12 * sin(t * 3 + i * 2) * (1 - e)),
					V(size * (1.25 - 0.8 * e), size * long, 0.3)
				)
			else
				one:Hide()
			end
		elseif t > NAME then
			-- The line under her name.
			local e = t - NAME - 0.02 - 0.03 * i
			local size = min(pop(e, 1.1), 1.2)
			if size > 0.04 then
				local x = (i - (STITCHES + 1) / 2) * PITCH
				reel:Over(one, x - 0.35 * PITCH * size, UNDER, V(PITCH, 0.7 * PITCH, 0.05) * size, -pi / 2, 2)
			else
				one:Hide()
			end
		else
			one:Hide()
		end
	end
	if t > NAME - 0.1 and t < SHUT then
		local e = at(t, NAME, NAME + 0.03 * STITCHES + 0.04)
		local off = into(at(t, NAME + 0.62, NAME + 0.95))
		local wave = e * STITCHES * 2 * pi
		reel:Over(
			state.needle,
			(e - 0.5) * (STITCHES + 1) * PITCH + 1.4 * off,
			UNDER + 0.05 * sin(wave) * (1 - at(e, 0.95, 1)) + 0.9 * off,
			0.15,
			atan2(-1, -0.35 * cos(wave) - 0.6 * off),
			3
		)
	else
		state.needle:Hide()
	end

	-- ─── The quilt ───
	if t >= HUSH then
		local wide = min(pop(t - HUSH, 0.6), 1.05)
		local breath = 1 + 0.45 * sin((t - HUSH) * 7.5 - 1.2)
		if t > RUN then
			breath = 1 + 0.12 * sin(t * 24) * (1 - at(t, BORN, BORN + 0.6))
		end
		state.field:Put(reel.ground, V(wide, max(breath, 0.05), wide))
	else
		state.field:Hide()
	end

	-- ─── Who is under it ───
	for i, one in state.runners do
		local row = FROM[i]
		if t >= LOOK and t < RUN then
			-- Behind her somebody looks out, and is gone when she turns round.
			local e = if i == 5
				then Ease.bump(t, LOOK + 0.02, LOOK + 0.17, 0.05)
				elseif i == 6 then Ease.bump(t, LOOK + 0.19, LOOK + 0.35, 0.05)
				else 0
			if e > 0.3 then
				one:Put(spot(if i == 5 then -3.6 else 3.7, 0.2, -4), V(1.5 * (1.3 - 0.3 * e), 1.5 * e, 0.3))
			else
				one:Hide()
			end
		elseif t >= RUN and t < SWELL + 0.26 then
			local late = 0.035 * (i % 4)
			local e = at(t, RUN - 0.06 + late, SWELL + 0.06 + late)
			local q = e * e * 0.55 + e * 0.45
			local x, z = row[1] * (1 - q), row[2] + (BACK + 0.6 - row[2]) * q
			-- Not through her: round her.
			local close = max(0, 1 - abs(z) / 5)
			x = if abs(x) < 3.6 * close then (if row[1] > 0 then 3.6 else -3.6) * close else x
			local step = abs(sin(t * 19 + i * 1.3))
			local size = 1.55 * (1 - into(at(t, SWELL + 0.02 + late, SWELL + 0.2)))
			if size > 0.04 then
				one:Put(
					spot(x, 0.15 + 0.7 * step, z) * CFrame.Angles(0, 0, 0.2 * sin(t * 19 + i * 1.3)),
					V(size * (1.1 - 0.16 * step), size * (0.86 + 0.24 * step), 0.3)
				)
			else
				one:Hide()
			end
		else
			one:Hide()
		end
	end

	-- ─── The hill ───
	if t >= SWELL then
		local e = t - SWELL
		-- It swells in three gasps, and shakes before it opens.
		local high = 0.34 * min(pop(e, 0.9), 1.15)
			+ 0.33 * min(pop(e - 0.17, 0.9), 1.15)
			+ 0.33 * min(pop(e - 0.33, 0.9), 1.15)
		local shake = if t < BORN then 0.09 * at(e, 0.3, 0.6) * sin(t * 70) else 0
		if s > 0 then
			high *= 1 + 0.06 * exp(-s * 4) * sin(s * 22) + 0.015 * sin(t * 6.6)
		end
		hill(
			state,
			spot(shake, -0.1, BACK),
			HILL,
			high,
			min(pop(e - 0.3, 0.7), 1.2),
			if s > 0 then min(soft(at(s, 0, OPENS)) * (1 + 0.1 * exp(-s * 3) * sin(s * 16)), 1.1) else 0,
			t
		)
	else
		hill(state, reel.ground, 0, 0, 0, 0, 0)
	end

	-- ─── Stuffing ───
	for i, one in state.cotton do
		local e = at(s, 0.04 + 0.05 * i, 0.62 + 0.05 * i)
		if e > 0 then
			local row = HEAPS[i]
			local a, b = Ease.squash(s - 0.62 - 0.05 * i, 0.3)
			local size = 1.0 + 0.16 * (i % 3)
			one:Put(
				spot(row[1] * out3(e), 0.7 + 8 * (1 - e) + 4.2 * hop(e), BACK + 0.8 + (row[2] - BACK) * e)
					* CFrame.Angles(0, 0, 4 * (1 - e)),
				V(size * a, size * b, 0.3)
			)
		else
			one:Hide()
		end
	end

	-- ─── All the rabbits of the land ───
	for i, one in state.bundles do
		local e = at(t, TUMBLE + 0.09 * (i - 1), TUMBLE + 0.09 * (i - 1) + 0.95)
		if e > 0 and e < 1 then
			local side = if i % 2 == 0 then 1 else -1
			local swing = 0.75 + 0.5 * ((i * 0.37) % 1)
			local size = (0.42 + 0.65 * min(e * 1.6, 1)) * min(e * 8, 1)
			one:Put(
				spot(
					side * (0.6 + 13.5 * e ^ 1.1 * swing),
					1.2 + 5.6 * (1 - e) ^ 1.5 + 1.1 * abs(sin(e * 9 + i)),
					BACK + 1.6 + 15 * e
				) * CFrame.Angles(0, 0, -side * (7 * e + i)),
				V(size, size, 0.3)
			)
		else
			one:Hide()
		end
	end
	for i, one in state.sit do
		local row = SEATS[i]
		local from = TUMBLE + 0.06 + 0.09 * i
		local e = at(t, from, from + 0.62)
		if e > 0 then
			local side = if row[1] > 0 then 1 else -1
			local jump = if e >= 1 then abs(sin(t * 6.6 + i * 0.7)) * 0.5 else 0
			local a, b = Ease.squash(t - from - 0.62, 0.3)
			local size = row[3] * min(e * 5, 1)
			one:Put(
				spot(
					row[1] * e,
					0.3 + 4.6 * (1 - e) + 3.4 * hop(e) + jump,
					BACK + 1.4 + (row[2] - BACK - 1.4) * e
				)
					* CFrame.new(0, 0.8 * size, 0)
					* CFrame.Angles(0, 0, -side * 4 * pi * out3(e) + 0.08 * sin(t * 6.6 + i))
					* CFrame.new(0, -0.8 * size, 0),
				V(size * a, size * b, 0.3)
			)
		else
			one:Hide()
		end
	end
	-- And the one that does not look where it goes.
	if t > BUMP - 0.62 then
		local e = at(t, BUMP - 0.62, BUMP)
		local r = t - BUMP
		local x, y, z, roll, mood = 0, 0, 0, 0, "hide"
		if e < 1 then
			x, z = -5.4 + 4.0 * e, BACK + 2 + 6.8 * e
			y, roll = 0.4 + 1.5 * abs(sin(e * 2 * pi)) + 3 * (1 - e) ^ 2, 0.15 + 4 * pi * e
		else
			-- Boing; and down on her foot.
			local q = at(r, 0, 0.34)
			x, z = -1.4 + 0.95 * soft(q), 0.8
			y = 0.55 * q + 1.7 * hop(q)
			roll = -0.7 * exp(-r * 6) * cos(r * 14)
			if t > NAME + 0.3 and t < AGAIN - 0.1 then
				mood = "peek"
				roll += 0.12
			end
		end
		local a, b = Ease.squash(r - 0.34, 0.3)
		local size = 1.12
		state.one:Show(
			mood,
			spot(x, y + 0.8 * size, z) * CFrame.Angles(0, 0, -roll) * CFrame.new(0, -0.8 * size, 0),
			V(size * a, size * b, 0.3)
		)
	else
		state.one:Hide()
	end

	kit:Put(state.spot, spot(0, 8.4, BACK + 1.6))
	if state.want then
		-- (the place has to be there first)
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			state.puffs:Burst(44)
		end
	end
end

local function face(when: number, name: string): any
	return {
		when,
		function(s)
			s.hero:Face(name)
		end,
	}
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("seek")
			s.hero:Face("calm")
			s:Duck(0.08, 7.2)
			s:Aura(0)
			s:Sound("rustle")
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "quilt.count", count)
			s:Sound("count")
		end,
	},
	{
		TWO,
		function(s)
			s:Sound("count")
			s:Sound("flick")
		end,
	},
	{
		ONE,
		function(s)
			s:Sound("count")
			s:Sound("flick")
		end,
	},
	{
		HUSH,
		function(s)
			Away.camera(s, "quilt.hush", hush)
			s:Sound("breath")
		end,
	},
	{
		LOOK,
		function(s)
			Away.camera(s, "quilt.look", look)
			s.hero:Pose("spy")
			s.hero:Face("o")
			s:Sound("asks")
		end,
	},
	Reel.sound(LOOK + 0.19, "squeak"),
	{
		RUN,
		function(s)
			Away.camera(s, "quilt.run", run)
			s.hero:Pose("caught")
			s.hero:Face("surprised")
			s:Sound("giggle")
			s:Sound("rustle")
			s:Shake(0.3)
		end,
	},
	{
		SWELL,
		function(s)
			Away.camera(s, "quilt.swell", swell)
			s:Sound("grow")
			s:Sound("creak")
			s:Shake(0.5)
			s:Lift(0.7, 0.4)
		end,
	},
	Reel.sound(SWELL + 0.32, "pop"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			Away.camera(s, "quilt.born", born)
			s:Flash(0xFFF1D8, 0.1, 0.35)
			s:Shake(0.7)
			s:Sound("ratchet")
			s:Sound("legendary")
			s.state.want = 3
		end,
	},
	{
		TUMBLE + 0.1,
		function(s)
			s:Sound("giggle")
			s:Sound("cheer")
		end,
	},
	{
		BUMP,
		function(s)
			s:Sound("bounce")
			s.hero:Face("surprised")
		end,
	},
	Reel.sound(BUMP + 0.34, "squeak"),
	{
		NAME,
		function(s)
			Away.title(s, SHUT - NAME - 0.02, -0.5)
			s.hero:Face("love")
			s.hero:Pose("star")
			s:Sound("heart")
		end,
	},
	{
		AGAIN,
		function(s)
			s.hero:Pose("seek")
			s:Sound("giggle")
		end,
	},
	face(AGAIN + 0.01, "calm"),
	Reel.sound(SHUT - 0.02, "poof"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("pop")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.3, { "ratchet", "legendary", "giggle" }),
	budget = { particles = 24, parts = 10, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "ratchet", "legendary", "giggle" }),
	budget = { particles = 20, parts = 10, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
