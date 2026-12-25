--!native
--[[
	By Numbers. Linen is laid over the picture; on it, in pencil, a tree, a sun, a river, two hills, and in each of them a number that
	stands about on two legs. She reads one and shrugs. A brush as tall as a tower comes down and begins, and it is wrong: the
	tree is blue. The next ones, faster: a violet sun, an orange river; the numbers jump out of the way. She takes hold of the
	bristles and is lifted. One stroke across the whole sky, and she rides on its end. It was the back of a whale. He opens
	the eye beside her, painted just now, it still runs. Then he dives through the page, and what splashes up is every colour.
	What stays: he leaps over her, in one stroke.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Gouache = require(Build.Gouache)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, min, max, abs, rad = math.sin, math.cos, math.exp, math.min, math.max, math.abs, math.rad
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop

local HALL, DOWN, LIFT, STROKE, WHALE, EYE, DIVE = 0.36, 1.2, 2.5, 2.9, 3.86, 4.36, 4.92
local BORN, NAME, SHUT, DAY, END = 5.4, 5.56, 6.8, 7.1, 7.7
local LARGE, MIDX, MIDY = 3.3, -1.5, 4.2 -- the whale: how much larger than drawn, the middle of its arc
local SWEEPS = Gouache.SWEEPS

-- What is in the picture: right, up, near, when it is painted, where the brush has to go for it.
local FIELDS = {
	{ what = "hill", x = 0, y = 0, z = -26, when = 2.34, bx = 9, by = 6 },
	{ what = "sun", x = 13, y = 17.5, z = -22, when = 1.86, bx = 9.5, by = 13.5 },
	{ what = "bank", x = 0, y = 0, z = -19, when = 2.42, bx = -3, by = 4 },
	{ what = "river", x = 0, y = 0.1, z = -11, when = 2.14, bx = 3, by = 0.8 },
	{ what = "tree", x = -9, y = 0, z = -7, when = 1.46, bx = -7.2, by = 6.5 },
}
-- The numbers: where they stand, where they jump to.
local NUMBERS = {
	{ x = 6, y = 5.6, z = -18.5, to = 14 },
	{ x = 10.6, y = 13.6, z = -20, to = 19 },
	{ x = -14, y = 3.4, z = -18, to = -22 },
	{ x = 5.2, y = 0.2, z = -7.5, to = 12 },
	{ x = -5.2, y = 0.1, z = -3, to = -3.4 },
}

local function page(t: number): (Vector3, Vector3, number)
	return V(0.8 - 0.7 * t, 4.4, 17 - 0.5 * t), V(0.2, 5.3, 0), 56
end
local function sky(t: number): (Vector3, Vector3, number)
	local s = soft(min(t / 1.2, 1))
	return V(-1 + 2 * s, 5.4 + 3 * s, 23 + 2.4 * s), V(-0.6 + 0.8 * s, 8.4 + 1.2 * s, 0), 60
end
local function eye(t: number): (Vector3, Vector3, number)
	return V(9.4 - 0.5 * t, 12.8, 15.6 - 0.8 * t), V(6.8, 13, 0), 54
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 4)
	return V(0.8 - 0.4 * t, 5, 11 + 7 * s + 0.3 * t), V(0, 5.4 - 0.6 * s, 0), 55
end

local piece: any = {
	id = "nearlydone",
	slot = "awakening",
	name = "By Numbers",
	line = "The tree is blue, the sun is violet. One stroke across the whole sky, and it opens an eye.",
	set = "nearlydone",
	tier = 5,
	seconds = END,
	channels = { "main", "second", "accent", "metal", "glow", "hair" },
	budget = { particles = 80, parts = 60, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	-- Now he has been back from lunch: no linen is left, and all of it is wet.
	c.glow = mix(c.glow, c.second, 0.6)
	c.main, c.second = mix(c.main, 0x3FA0FF, 0.35), mix(c.second, 0xFFE86A, 0.4)
	c.accent, c.tip = mix(c.accent, 0xFF6FB0, 0.4), mix(c.tip, c.second, 0.6)
	c.hair = mix(c.hair, c.accent, 0.4)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xF2FFC0
	return new
end

-- A place on the back of the whale: degrees along its arc (180 left, 0 right), out = studs outside the middle of the stroke.
local function back(degrees: number, size: number, off: number): (number, number)
	local a, r = rad(degrees), (3 + off) * size
	return cos(a) * r, sin(a) * r
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	if film then
		state.reel = Reel.new(kit, { HALL, BORN, { SHUT, DAY } })
		state.linen, state.sky, state.wipe = Gouache.linen(kit), Gouache.sky(kit), Gouache.wipe(kit)
		Toon.rest()
		state.splash = Gouache.splash(kit)
		state.fields, state.numbers = {}, {}
		for i, row in FIELDS do
			state.fields[i] = Gouache.field(kit, row.what)
			state.numbers[i] = Gouache.number(kit, i)
			Toon.rest()
		end
	end
	state.whale = Gouache.whale(kit)
	Toon.rest()
	state.brush = Gouache.brush(kit, 3)
	state.spot = kit:Point()
	state.spot.Size = V(1.4, 1, 1)
	state.drops = {}
	for i, colour in { c.second, c.accent, c.main } do
		state.drops[i] = kit:Spray(state.spot, {
			sprite = "drop",
			n = if film then 20 else 5,
			life = { 0.7, 1.4 },
			speed = if film then { 10, 26 } else { 4, 9 },
			size = { { 0, 0.8 }, { 0.7, 0.6 }, { 1, 0 } },
			colour = colour,
			from = "up",
			spread = 75,
			gravity = 30,
			glow = 0,
		})
	end
	if not film then
		return state
	end
	state.all =
		{ state.linen, state.sky, state.splash, state.fields, state.numbers, state.whale, state.brush }
	return state
end

-- One stroke over her head; it has a tail, and it opens an eye.
local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local own = Toon.upright(kit, kit.hero:Feet().Position)
	local size, y = 1.12, 2.7
	local from, done, awake, full, last = 0.06, 0.56, 0.68, 0.86, 1.52
	if flight then
		size, y = 0.86, 2.0
		from, done, awake, full, last = 0.0, 0.32, 0.42, 0.55, 1.28
	end
	local gone = 1 - into(at(t, last, last + 0.24))
	local s = at(t, from, done)
	if s <= 0 or gone < 0.04 then
		state.whale:Hide()
	else
		local n = Gouache.sweep(s)
		local which = if t < done
			then n
			elseif t < awake then SWEEPS + 1
			elseif t < full then SWEEPS + 2
			else SWEEPS + 3
		local since = max(t - done, 0)
		local swell = 1 + 0.12 * exp(-since * 6) * sin(since * 28) + 0.02 * sin(t * 5)
		local r = size * gone * swell
		-- It breathes and dips its head a little, as if it swam on the spot.
		state.whale:Show(
			which,
			own
				* CFrame.new(0, y + 0.12 * sin(t * 3.4), 1.9)
				* CFrame.Angles(0, 0, if t > done then 0.06 * sin((t - done) * 3) else 0),
			V(r, r, 0.4)
		)
	end
	if s > 0 and t < done + 0.3 then
		local _, degrees = Gouache.sweep(s)
		local x, up = back(degrees, size, 0)
		local away = into(at(t, done, done + 0.3))
		state.brush:Show(
			if t < done then 1 else 3,
			own * CFrame.new(-x - 2.5 * away, y + up + 2 * away, 1.6) * CFrame.Angles(0, 0, 0.3 - 0.5 * s),
			V(0.8, 0.8, 0.3) * (1 - 0.95 * away)
		)
	else
		state.brush:Hide()
	end
	local hx, hy = back(22, size, 0.6)
	kit:Put(state.spot, own * CFrame.new(-hx, y + hy, 1.2))
	if t >= full and not state.done then
		state.done = true
		for _, drops in state.drops do
			drops:Burst(5)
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
	local function spot(x: number, up: number, near: number?): CFrame
		return reel:Spot(x, up, near)
	end

	-- ─── Linen over the picture ───
	if t < HALL + 0.34 then
		reel:Over(
			state.wipe,
			-4.6 * (1 - out(at(t, 0.02, HALL - 0.05))) + 4.9 * into(at(t, HALL + 0.02, HALL + 0.34)),
			0,
			1.06,
			0,
			0.1
		)
	elseif t > SHUT and t < DAY + 0.34 then
		reel:Over(
			state.wipe,
			-4.6 * (1 - out(at(t, SHUT, DAY - 0.06))) + 4.9 * into(at(t, DAY + 0.02, DAY + 0.34)),
			0,
			1.06,
			0,
			0.1
		)
	else
		state.wipe:Hide()
	end
	if t < HALL or t >= DAY then
		Reel.hide(state.all)
		return
	end
	local bright = t >= BORN
	if bright then
		state.sky:Put(reel.ground)
		state.linen:Hide()
	else
		state.linen:Put(reel.ground)
		state.sky:Hide()
	end

	-- ─── The fields and their numbers ───
	for i, row in FIELDS do
		local since = t - row.when
		local k = if since > 0 then 1 + 0.08 * exp(-since * 6) * sin(since * 30) else 1
		state.fields[i]:Show(
			if since > 0 then 2 else 1,
			spot(row.x, row.y, row.z),
			if row.what == "river" then V(1, 1, k) else V(1, k, 0.3)
		)
		local n = NUMBERS[i]
		if bright then
			state.numbers[i]:Hide()
		else
			local far = 1.05 + 0.05 * -n.z -- (what stands far away is written larger)
			local s = at(t, row.when - 0.16, row.when + 0.26)
			local x, y = n.x + (n.to - n.x) * s, n.y + (3.4 * far) * hop(s)
			if s >= 1 and i ~= 5 then
				-- They run, all of them, and out of the picture.
				x += (if n.to > 0 then 1 else -1) * 13 * (t - row.when - 0.26)
				y += 0.5 * abs(sin(t * 16 + i))
			elseif s >= 1 then
				y += 0.12 * abs(sin(t * 9))
			end
			local lean = if s > 0 and s < 1
				then 6.283 * s * (if n.to > n.x then 1 else -1)
				else 0.07 * sin(t * 5 + i * 2)
			if abs(x) < 34 then
				state.numbers[i]:Put(
					spot(x, y + 0.9 * far, n.z) * CFrame.Angles(0, 0, lean) * CFrame.new(0, -0.9 * far, 0),
					V(far * 1.35, far * 1.35, 0.3)
				)
			else
				state.numbers[i]:Hide()
			end
		end
	end

	-- ─── The whale, first only a stroke ───
	local painted = at(t, STROKE, WHALE - 0.1)
	local n, degrees = Gouache.sweep(painted)
	degrees = 196 - 188 * painted -- (the brush goes evenly, the stroke in steps)
	local dive = at(t, DIVE, BORN)
	local roll, mx, my = 0, MIDX, MIDY
	if t > WHALE then
		roll = 0.05 * sin((t - WHALE) * 2.4)
		my += 0.4 * hop(at(t, WHALE, WHALE + 0.3))
	end
	if dive > 0 then
		-- He turns over his own middle, head first, and is gone.
		roll -= 1.9 * dive * dive
		my += 2.4 * hop(min(dive * 1.3, 1)) - 13 * into(dive)
		mx += 2 * dive
	end
	if t >= STROKE and not bright then
		local which = if t < WHALE
			then n
			elseif t < EYE then SWEEPS + 1
			elseif t < DIVE - 0.12 then SWEEPS + 2
			else SWEEPS + 3
		local wake = if t > WHALE then 1 + 0.06 * exp(-(t - WHALE) * 5) * sin((t - WHALE) * 26) else 1
		state.whale:Show(
			which,
			spot(mx, my, -1.6) * CFrame.Angles(0, 0, -roll),
			V(LARGE * wake, LARGE * wake, 0.4)
		)
	else
		state.whale:Hide()
	end

	-- ─── The brush, as tall as a tower ───
	local bx, by, near, tilt = 0, 0, -2.4, 0.2
	local sx, sy = back(degrees, LARGE, 0)
	if t < LIFT then
		-- From field to field, in the order of their moments.
		bx, by = 2, 26
		local last = DOWN
		for _, i in { 5, 2, 4, 1, 3 } do
			local row = FIELDS[i]
			local s = soft(at(t, last, row.when))
			bx, by = bx + (row.bx - bx) * s, by + (row.by - by) * s
			near = near + (row.z * 0.35 - near) * s
			last = row.when + 0.04
		end
		tilt = 0.25 + 0.22 * sin(t * 9)
	else
		local a = soft(at(t, LIFT, LIFT + 0.18))
		local b = soft(at(t, LIFT + 0.2, STROKE))
		bx, by = -3 + 4.6 * a, 4 - 1.2 * a
		bx, by = bx + (MIDX + sx - bx) * b, by + (MIDY + sy - by) * b
		near = -4 + 2.8 * a
		tilt = 0.5 - 0.9 * painted
		if t > WHALE - 0.1 then
			local away = into(at(t, WHALE - 0.1, WHALE + 0.35))
			bx += 10 * away
			by += 22 * away
		end
	end
	if t > DOWN and t < WHALE + 0.35 then
		state.brush:Show(1, spot(bx, by, near) * CFrame.Angles(0, 0, -tilt), V(5, 5, 0.3))
	else
		state.brush:Hide()
	end

	-- ─── She ───
	local x, up, lean = 0, 0, 0
	if t > LIFT + 0.2 and not bright then
		if t < STROKE then
			local s = at(t, LIFT + 0.2, STROKE)
			-- She hangs in the bristles.
			x, up =
				1.4 * (1 - s) + (MIDX + sx + 2.7) * s, max(by + 1.4 - 3 * (1 - s), 0) * soft(min(s * 3, 1))
			lean = 0.4 * s
		else
			-- On the end of the stroke, and from there down on his forehead.
			local place = if t < WHALE - 0.1
				then degrees + 7
				else 15 + 33 * soft(at(t, WHALE - 0.1, WHALE + 0.3))
			local px, py = back(place, LARGE, 0.86)
			local co, si = cos(roll), sin(roll)
			x, up = mx + px * co - py * si, my + px * si + py * co
			lean = 0.5 * rad(place - 90) + roll * 0.7
			-- First she holds on to the bristles; when there is enough of it she stands on what has been painted.
			local holds = 1 - soft(at(painted, 0.3, 0.62))
			x, up = x + (MIDX + sx + 2.7 - x) * holds, up + (MIDY + sy + 1.4 - up) * holds
			lean *= 1 - holds
			if t > WHALE - 0.1 and t < WHALE + 0.3 then
				up += 1.2 * hop(at(t, WHALE - 0.1, WHALE + 0.3))
			end
			if dive > 0.55 then
				-- She lets go.
				local s = at(dive, 0.55, 1)
				x, up = x * (1 - s), max(up, 0) * (1 - s) + 5 * hop(0.5 + 0.5 * s) * s
				lean *= 1 - s
			end
		end
	elseif t > LIFT and not bright then
		x = 1.4 * soft(at(t, LIFT, LIFT + 0.2))
	elseif bright then
		up = 3.4 * hop(0.5 + 0.5 * at(t, BORN, BORN + 0.42))
	end
	Away.walk(hero, x, max(up, 0), if t > STROKE and not bright then -0.6 else 0, 0)
	if abs(lean) > 0.01 then
		hero.Shift *= CFrame.Angles(0, 0, -lean) -- (a positive turn goes with the clock; lean and roll go against it)
	end
	Away.gaze(hero, reel.eye, if t > EYE and t < DIVE then 0.8 else 1, 0)

	-- ─── Every colour at once ───
	if bright then
		local since = t - BORN
		local size = 10.5 * min(pop(since, 0.75), 1.15)
		state.splash:Put(
			spot(0, 4.6, -4) * CFrame.Angles(0, 0, 0.05 * since),
			V(size, size * (1 - 0.03 * sin(t * 6)), 0.4)
		)
	else
		state.splash:Hide()
	end
	kit:Put(state.spot, if t < DIVE - 0.1 then spot(bx, max(by, 0.5), near + 1.5) else spot(0, 3, 1))
end

function piece.stop(state: any)
	Reel.stop(state)
end

local function dab(when: number, colour: number, sound: string): any
	return {
		when,
		function(s)
			s:Sound("splat")
			s:Sound(sound)
			s.state.drops[colour]:Burst(12)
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
			s:Sound("sweep")
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "nearlydone.page", page)
			s.hero:Pose("stand")
			s.hero:Face("neutral")
			s:Sound("page")
		end,
	},
	{
		0.84,
		function(s)
			s:Sound("asks")
			s.hero:Pose("carry")
			s.hero:Face("smirk")
		end,
	},
	{
		DOWN,
		function(s)
			s:Sound("whoosh")
			s.hero:Pose("stand")
			s.hero:Face("surprised")
		end,
	},
	dab(FIELDS[5].when, 3, "nope"),
	dab(FIELDS[2].when, 2, "jump"),
	dab(FIELDS[4].when, 1, "jump"),
	dab(FIELDS[1].when, 2, "bounce"),
	{
		LIFT,
		function(s)
			s:Sound("ready")
			s.hero:Pose("reach")
			s.hero:Face("determined")
		end,
	},
	{
		STROKE,
		function(s)
			Away.camera(s, "nearlydone.sky", sky)
			s:Sound("sweep")
			s:Sound("whoosh")
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
		end,
	},
	{
		WHALE,
		function(s)
			s:Sound("grow")
			s:Sound("splash")
			s.hero:Pose("star")
			s.hero:Face("surprised")
		end,
	},
	{
		EYE,
		function(s)
			Away.camera(s, "nearlydone.eye", eye)
			s:Sound("blip")
			s.hero:Pose("stand")
			s.hero:Face("o")
		end,
	},
	{
		DIVE,
		function(s)
			Away.camera(s, "nearlydone.dive", sky)
			s:Sound("slide")
			s:Sound("fall")
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s:Flash(0xFFF4DC, 0.1, 0.35)
			s:Shake(0.7)
			Away.camera(s, "nearlydone.born", born)
			s.hero:Pose("star")
			s.hero:Face("joy")
			for _, drops in s.state.drops do
				drops:Burst(20)
			end
			s:Sound("splash")
			s:Sound("legendary")
		end,
	},
	{
		NAME,
		function(s)
			-- Low, as painters sign.
			Away.title(s, SHUT - NAME - 0.04, -1.9)
			s:Sound("cheer")
		end,
	},
	Reel.sound(SHUT, "sweep"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("star")
			s.hero:Face("wink", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Duck(0, 0.6)
			s:Sound("pop")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.54, { "sweep", "legendary" }, "surprised"),
	budget = { particles = 24, parts = 26, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.84, { "sweep", "legendary" }, "surprised"),
	budget = { particles = 20, parts = 26, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
