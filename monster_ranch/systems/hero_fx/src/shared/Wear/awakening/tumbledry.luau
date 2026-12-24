--!native
--[[
	High Voltage. Wool closes the picture and opens it on a rug, before a storm. She rubs her feet: three times, she knows what she does.
	She stops. One sock comes floating, all alone; she puts out a finger. Zap: she stands on end, all of her, in three jerks. And then,
	from behind every hill, they come: all the socks that were ever lost. They circle her, she goes up among them, and a bolt as high
	as the sky strikes. It is warm and bright; the socks still turn, and one after the other finds its other one. The pairs hang
	themselves on a line, properly, and below it stands her name. Page: design/hero/lands/fluff.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Lint = require(Build.Lint)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, abs, min, max, pi, floor =
	math.sin, math.cos, math.exp, math.abs, math.min, math.max, math.pi, math.floor
local at, soft, into, out3, hop, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.hop, Ease.pop

local HALL, HUSH, ZAP, COME, RISE = 0.46, 1.62, 2.3, 3.0, 3.6
local BORN, PAIR, NAME = 4.6, 5.3, 6.2
local SHUT, DAY = 7.2, 7.36
local MANY = 12 -- socks: six pairs, for the six pairs of pegs

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function rug(t: number): (Vector3, Vector3, number)
	return V(1.6 - 1.0 * t, 3.6 - 0.5 * t, 13.6 - 2.0 * t), V(0, 2.7, 0), 46
end
local function finger(t: number): (Vector3, Vector3, number)
	return V(0.8 - 0.4 * t, 3.7, 11.6 - 0.6 * t), V(0.5, 3.3, 0), 45
end
local function storm(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 2)
	return V(-1.4 + 1.4 * s, 2.6 - 0.4 * s, 12.4 + 6.4 * s), V(0, 3.4 + 2.2 * s, 0), 58
end
local function warm(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3)
	return V(0.8 - 0.8 * s, 4.0 + 0.6 * s, 12.6 + 5.6 * s - 0.2 * t), V(0, 5.8 - 0.7 * s, 0), 57
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "tumbledry",
	slot = "awakening",
	name = "High Voltage",
	line = "You rub your feet, and every lost sock comes flying. Some find their other one.",
	set = "tumbledry",
	tier = 5,
	seconds = 8.0,
	channels = { "main", "second", "accent", "metal", "hair", "tip", "glow" },
	budget = { particles = 80, parts = 56, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	-- Charged: the wool is the blue of a spark, what was lilac is deep, the pompoms are gold.
	c.main, c.second = mix(c.main, 0x9FF0FF, 0.8), mix(c.second, 0x6A3FE0, 0.7)
	c.accent, c.metal = mix(c.accent, 0xFFE14A, 0.85), mix(c.metal, 0xFFFFFF, 0.5)
	c.hair, c.tip = mix(c.hair, 0x59E0FF, 0.85), mix(c.tip, 0xFFFFFF, 0.8)
	c.glow = mix(c.glow, 0xFFFFFF, 0.4)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0x12B5E8, 0xE6FFFF
	return new
end

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.puffs = kit:Spray(state.spot, {
		sprite = "puff",
		n = if film then 34 else 10,
		life = if film then { 0.5, 1.2 } else { 0.4, 0.8 },
		speed = if film then { 8, 20 } else { 3, 7 },
		size = { { 0, 0.3 }, { 0.3, if film then 1.1 else 0.5 }, { 1, 0 } },
		colour = { kit.colours.main, 0xFFFFFF, kit.colours.glow },
		drag = 2.4,
	})
	if not film then
		state.fuzz = Lint.fuzz(kit, 3)
		Toon.rest()
		state.socks = {}
		for i = 1, 6 do
			state.socks[i] = Lint.sock(kit, (i - 1) % 4 + 1, i % 2 == 0)
			Toon.rest()
		end
		state.zaps = { Lint.zap(kit), Lint.zap(kit) }
		return state
	end
	state.hearts = kit:Spray(state.spot, {
		sprite = "heart",
		n = 12,
		life = { 0.6, 1.1 },
		speed = { 4, 8 },
		size = { { 0, 0.2 }, { 0.3, 0.7 }, { 1, 0 } },
		colour = { kit.colours.accent, 0xFF9AC0 },
		drag = 2,
	})
	state.reel = Reel.new(kit, { HALL, BORN, { SHUT, DAY } })
	state.wool = { Lint.wool(kit), Lint.wool(kit, true) }
	Toon.rest()
	state.rooms = Toon.flip(kit, { Lint.room(kit, 1), Lint.room(kit, 2) })
	Toon.rest()
	state.rug = Lint.rug(kit)
	state.fuzz = {}
	for i = 1, 3 do
		state.fuzz[i] = Lint.fuzz(kit, i)
		Toon.rest()
	end
	state.fuzz = Toon.flip(kit, state.fuzz)
	state.socks, state.flocks = {}, {}
	for i = 1, MANY do
		-- (1 and 2 are a pair, 3 and 4, and so on)
		state.socks[i] = Lint.sock(kit, ((i - 1) // 2) % 4 + 1, i % 2 == 0)
		Toon.rest()
	end
	for i = 1, 6 do
		state.flocks[i] = Lint.flock(kit, i % 3)
		Toon.rest()
	end
	state.zaps = {}
	for i = 1, 4 do
		state.zaps[i] = Lint.zap(kit)
	end
	state.bolts = { Lint.bolt(kit), Lint.bolt(kit), Lint.bolt(kit) }
	state.line = Lint.line(kit)
	state.all = {
		state.rug,
		state.fuzz,
		state.socks,
		state.flocks,
		state.zaps,
		state.bolts,
		state.line,
	}
	return state
end

-- All of her stands on end, and six socks do not want to go home.
local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local from, last = if flight then 0.2 else 0.42, if flight then 1.22 else 1.5
	local s, gone = t - from, 1 - into(at(t, last, last + 0.3))
	local own = Toon.upright(kit, kit.hero:Feet().Position) * CFrame.new(0, 0, 1.9)
	local size = if flight then 0.5 else 0.94
	local clock = kit.time
	local much = min(pop(s, 0.7), 1.14) * gone
	if much < 0.04 then
		state.fuzz:Hide()
		Reel.hide(state.socks)
		Reel.hide(state.zaps)
		return
	end
	local middle = own * CFrame.new(0, 4.1 * size, 0)
	local shiver = 1 + 0.025 * sin(clock * 31)
	state.fuzz:Put(
		middle * CFrame.new(0, 0, 0.3) * CFrame.Angles(0, 0, 0.1 * sin(clock * 1.7)),
		V(4.7 * size * much * shiver, 4.7 * size * much * shiver, 0.3)
	)
	for i, sock in state.socks do
		local a = clock * 1.5 + i / 6 * 2 * pi
		local r = 5.1 * size * much
		-- (they fly toes first)
		sock:Put(
			middle
				* CFrame.new(-r * cos(a), r * 0.86 * sin(a) + 0.6 * size, -0.05 * i)
				* CFrame.Angles(0, 0, -a + pi + 0.25 * sin(clock * 9 + i)),
			V(1.25, 1.25, 0.3) * size * much
		)
	end
	for i, zap in state.zaps do
		local beat = floor(clock * 8 + i * 3)
		if beat % 5 < 2 then
			local a = beat * 2.4 + i
			local one = (middle * CFrame.new(-2.7 * size * cos(a), 2.7 * size * sin(a), -0.2)).Position
			local two = (middle * CFrame.new(-4.9 * size * cos(a + 0.3), 4.6 * size * sin(a + 0.3), -0.2)).Position
			zap:Put(Toon.along(kit, one, two), V(1.6 * size, (one - two).Magnitude, 0.3) * max(gone, 0.05))
		else
			zap:Hide()
		end
	end
	kit:Put(state.spot, middle)
	if s > 0.05 and not state.done then
		state.done = true
		state.puffs:Burst(10)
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

	-- Wool, from both sides.
	local open = if t < 2
		then 1 - soft(at(t, 0.04, 0.27)) + into(at(t, HALL + 0.02, HALL + 0.36))
		else 1 - soft(at(t, SHUT - 0.26, SHUT)) + into(at(t, DAY + 0.02, DAY + 0.36))
	for i, half in state.wool do
		local side = if i == 1 then 1 else -1
		if open < 0.999 then
			reel:Over(half, side * (-0.3 + 2.6 * open), 0.04 * sin(t * 9 + i), 1.12, side * 0.1 * open, 4)
		else
			half:Hide()
		end
	end
	local inside = t >= HALL and t < DAY
	state.rooms:Show(if not inside then 0 elseif t < BORN then 1 else 2, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end

	-- ─── She ───
	local x, up, turn = 0, 0, 0
	if t < HUSH then
		-- Three times over the rug, and back.
		x = 0.9 * sin(at(t, HALL + 0.1, HUSH) * 3 * 2 * pi)
	elseif t > ZAP and t < COME then
		up = 0.7 * hop(at(t, ZAP, ZAP + 0.34)) + 0.02 * sin(t * 80)
	elseif t >= RISE and t < PAIR + 0.5 then
		up = 3.2 * soft(at(t, RISE, BORN)) * (1 - into(at(t, PAIR + 0.1, PAIR + 0.5)))
		turn = 360 * soft(at(t, BORN - 0.7, BORN))
	elseif t > NAME then
		up = 0.8 * hop(at(t, NAME, NAME + 0.4))
	end
	Away.walk(hero, x, up, 0, turn)
	Away.gaze(hero, if t > ZAP and t < RISE or t >= BORN then reel.eye else nil, 0.6, 3)
	if t < BORN then
		state.rug:Put(spot(0.2 * x, 0.05, 0.4), V(3.7 - 0.12 * abs(x), 1, 3.4))
	else
		state.rug:Put(spot(0, 0.05, 0.4), V(3.7, 1, 3.4))
	end

	-- ─── On end, in three jerks; and again when it strikes ───
	local step, size = 0, 0
	if t > ZAP and t < PAIR + 0.5 then
		step = 1 + floor(min(at(t, ZAP, ZAP + 0.36) * 3, 2))
		size = ({ 2.7, 3.4, 4.1 })[step] * (0.9 + 0.1 * pop((t - ZAP) % 0.12, 2))
		if t > RISE then
			size = 4.1 + 0.9 * soft(at(t, RISE, BORN))
		end
		size *= (1 + 0.02 * sin(t * 44)) * (1 - into(at(t, PAIR + 0.1, PAIR + 0.5)))
	end
	if size > 0.1 then
		state.fuzz:Show(
			step,
			spot(x, up + 3.0, -1.3) * CFrame.Angles(0, 0, 0.06 * sin(t * 3)),
			V(size, size, 0.3)
		)
	else
		state.fuzz:Hide()
	end

	-- ─── Sparks ───
	local beat = floor(t * 12)
	for i, zap in state.zaps do
		if t < HUSH and t > HALL + 0.3 and i <= 2 then
			-- Where her feet rub.
			if beat % 3 > 0 then
				local side = if i == 1 then 1 else -1
				local a, b =
					spot(x + side * 0.5, 0.2, 1),
					spot(x + side * (1.3 + 0.3 * (beat % 2)), 0.9 + 0.4 * (beat % 2), 1)
				reel:Line(zap, b, a, 0.7 + at(t, HALL, HUSH))
			else
				zap:Hide()
			end
		elseif t > ZAP - 0.02 and t < ZAP + 0.2 and i == 1 then
			-- From her finger to the sock.
			reel:Line(zap, spot(3.0, 4.6, 0.8), spot(1.35, 3.1, 0.8), 1.5)
		elseif t > COME and t < BORN + 0.5 and (beat + i * 2) % 5 < 2 then
			-- Between her and them.
			local a = beat * 1.9 + i * 1.6
			reel:Line(
				zap,
				spot(3.2 * cos(a), up + 3 + 3.2 * sin(a), -0.9),
				spot(6.4 * cos(a + 0.3), max(up + 3 + 5.6 * sin(a + 0.3), 0.3), -0.9),
				1.7
			)
		else
			zap:Hide()
		end
	end
	for i, bolt in state.bolts do
		local s = t - BORN + 0.16 + 0.05 * i
		if s > 0 and s < 0.5 and floor(t * 24) % 3 > 0 then
			local side = ({ 0, 1, -1 })[i]
			bolt:Put(
				spot(side * 7.4, if i == 1 then 5.6 else 0, -3),
				V(if i == 1 then 24 else 15, 22, 0.3) * (1 - 0.5 * at(s, 0.3, 0.5))
			)
		else
			bolt:Hide()
		end
	end

	-- ─── All the socks there ever were ───
	for i, flock in state.flocks do
		local s = t - COME + 0.12 - 0.09 * i
		if s > 0 and t < PAIR + 0.3 then
			local a = 1.7 * s + i / 6 * 2 * pi
			local e = soft(at(s, 0, 0.9))
			local r = 26 - 13.4 * e
			local z = -7 + 3 * sin(a)
			local y = 1 + 6 * e + 4.6 * sin(a * 0.5 + i)
			local much = 1.5 * min(s * 4, 1) * (1 - into(at(t, PAIR, PAIR + 0.3)))
			flock:Put(
				spot(r * cos(a), max(y, 0.6), z) * CFrame.Angles(0, 0, 0.3 * sin(t * 6 + i)),
				V(much, much, 0.3)
			)
		else
			flock:Hide()
		end
	end
	for i, sock in state.socks do
		local couple = (i - 1) // 2 + 1
		local first = i % 2 == 1
		local peg = Lint.PEGS[couple]
		if i == 1 and t > HUSH - 0.3 and t < COME + 0.05 then
			-- The one that came first, and had no idea.
			local s = t - HUSH + 0.3
			local e = out3(at(s, 0, 0.8))
			local hit = t - ZAP
			local roll = if hit > 0 then 0.5 * exp(-hit * 3) * sin(hit * 60) else 0.2 * sin(t * 4)
			sock:Put(
				spot(9 - 5.6 * e, 6.2 - 0.9 * e + 0.16 * sin(t * 4), 0.7) * CFrame.Angles(0, 0, roll + 0.2),
				V(1.3, 1.3, 0.3) * (if hit > 0 then 1 + 0.4 * exp(-hit * 5) else 1)
			)
			continue
		end
		local s = t - COME - 0.05 * i
		if s <= 0 then
			sock:Hide()
			continue
		end
		-- Round and round her, closer and closer.
		local a = 2.3 * s + i / MANY * 2 * pi + (if first then 0 else 0.35)
		local e = soft(at(s, 0, 1.1))
		local r = 22 - (if first then 15.6 else 14) * e
		local cx, cy = r * cos(a), up + 3.2 + (if first then 5.0 else 5.9) * sin(a) * (0.4 + 0.6 * e)
		local cz, roll, much = -1.5 + 1.0 * sin(a + i), a - pi, 1.35
		if i == 1 then
			-- It was here before them: it joins the ring from where it is.
			local g = soft(at(s, 0, 0.6))
			cx, cy, cz = 3.4 + (cx - 3.4) * g, 5.3 + (cy - 5.3) * g, 0.7 + (cz - 0.7) * g
		end
		if t > PAIR then
			-- There it is! And off to the line with it, side by side.
			local g = soft(at(t, PAIR + 0.08 * couple, PAIR + 0.42 + 0.08 * couple))
			local hx = peg[1] + (if first then -0.5 else 0.5)
			local hy = 9.0 + peg[2] - 0.2
			local arc = 1.6 * hop(g)
			cx, cy, cz = cx + (hx - cx) * g, cy + (hy - cy) * g + arc, cz + (-1.0 - cz) * g
			local sway = 0.1 * sin(t * 5 + couple)
			roll = ((roll + pi) % (2 * pi) - pi) * (1 - g) + sway * g
			much = 1.35 + 0.1 * g
		end
		sock:Put(spot(cx, max(cy, 1.7), cz) * CFrame.Angles(0, 0, roll), V(much, much, 0.3))
	end
	if t > PAIR - 0.1 and t < DAY then
		local e = min(pop(t - PAIR + 0.1, 0.7), 1.06)
		state.line:Put(spot(0, 9.0 + 5 * (1 - e), -1.2), V(1, 1, 0.3))
	else
		state.line:Hide()
	end

	kit:Put(state.spot, if t < PAIR then spot(x, up + 3, 0.4) else spot(0, 8.6, -0.6))
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			if state.love then
				state.hearts:Burst(12)
			else
				state.puffs:Burst(state.many or 14)
			end
		end
	end
end

local function sounds(when: number, list: { string }): any
	return {
		when,
		function(s)
			for _, name in list do
				s:Sound(name)
			end
		end,
	}
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("smile")
			s:Duck(0.08, 7.2)
			s:Aura(0)
			s:Sound("breath")
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "fluff.rug", rug)
			s.hero:Pose("shuffle")
			s.hero:Face("smug")
			s:Sound("rustle")
		end,
	},
	sounds(HALL + 0.4, { "rustle", "sizzle" }),
	sounds(HALL + 0.8, { "rustle" }),
	{
		HUSH,
		function(s)
			Away.camera(s, "fluff.finger", finger)
			s.hero:Pose("wave")
			s.hero:Face("o")
			s:Sound("flap")
		end,
	},
	{
		ZAP,
		function(s)
			s.hero:Pose("star")
			s.hero:Face("surprised")
			s:Flash(0xBFF4FF, 0.05, 0.18)
			s:Sound("thunder")
			s:Sound("squeak")
			s:Shake(0.5)
			s.state.want, s.state.many = 2, 14
		end,
	},
	{
		COME,
		function(s)
			Away.camera(s, "fluff.storm", storm)
			s.hero:Face("open")
			s:Sound("wind")
			s:Sound("flap")
		end,
	},
	{
		RISE,
		function(s)
			s.hero:Pose("float")
			s:Sound("charge")
		end,
	},
	{
		BORN - 0.36,
		function(s)
			s.hero:Pose("gather")
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("star")
			s.hero:Face("laugh")
			Away.camera(s, "fluff.warm", warm)
			s:Flash(0xE8FCFF, 0.1, 0.4)
			s:Shake(0.8)
			s:Sound("thunder")
			s:Sound("legendary")
			s.state.want, s.state.many = 2, 34
		end,
	},
	{
		PAIR,
		function(s)
			s.hero:Face("happy")
			s:Sound("plink")
		end,
	},
	{
		PAIR + 0.5,
		function(s)
			s.hero:Pose("clasp")
			s:Sound("heart")
			s.state.want, s.state.love = 2, true
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, SHUT - NAME - 0.02, -1.2)
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			s:Sound("perfect")
		end,
	},
	sounds(SHUT - 0.1, { "breath" }),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("ding")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.3, { "sizzle", "legendary", "thunder" }),
	budget = { particles = 14, parts = 10, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "sizzle", "legendary", "thunder" }),
	budget = { particles = 14, parts = 10, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
