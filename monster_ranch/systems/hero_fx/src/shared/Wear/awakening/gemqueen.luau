--!native
--[[
	Who Else. A mirror has slept under a dust cloth for years. She pulls it off, the mirror sneezes. She asks the question. It puts
	on its glasses, it unrolls the list, the list runs past her feet and out of the picture. Then the mirror shows who is the
	fairest: a duck. She looks at us. She blows one kiss. The duck's eyes turn into hearts, the glass cannot take it: it breaks
	into crystal, and behind her nine feathers open one after the other; in every stone there is an eye, and all of them look at
	her. Later the mirror is mended and shows her, on place one. The duck sits beside it, in dark glasses, and does not take it well.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Gems = require(Build.Gems)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, exp, abs, min, max, pi =
	math.sin, math.cos, math.rad, math.exp, math.abs, math.min, math.max, math.pi
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, PULL, SNEEZE, ASK, READ, LIST = 0.46, 0.78, 1.06, 1.36, 1.7, 1.92
local DUCK, US, KISS, HIT, BORN, NAME = 2.52, 2.9, 3.2, 3.5, 4.0, 4.75
local HOME, TURN, SHUT, DAY = 5.85, 6.5, 7.15, 7.3
local SLEEP, SULK, READS, OH = 1, 2, 3, 4
local GLASS = 4.6 -- the middle of the glass over the floor
local MX, MZ = 3.6, -1.2 -- where the mirror stands
local MANY = 9

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function hall(t: number): (Vector3, Vector3, number)
	return V(0.2 + 0.3 * t, 3.2, 14.6 - 0.8 * t), V(0.9, 4.0, 0), 50
end
local function list(t: number): (Vector3, Vector3, number)
	local s = soft(at(t, 0.05, 0.5))
	return V(0.2 - 2.6 * s, 2.4 - 0.7 * s, 12.6 - 1.2 * s), V(0.8 - 2.6 * s, 3.2 - 0.6 * s, 0), 52
end
local function shows(t: number): (Vector3, Vector3, number)
	return V(1.4, 4.1, 10.4 - 0.7 * t), V(1.5, 4.3, 0), 50
end
local function us(t: number): (Vector3, Vector3, number)
	return V(-1.2, 3.9, 7.4 - 0.6 * t), V(-0.4, 3.9, 0), 46
end
local function kiss(t: number): (Vector3, Vector3, number)
	return V(0.8 + 0.5 * t, 3.4, 12.4 - 1.5 * t), V(1.3, 4.0, 0), 52
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.2)
	return V(-1.2 + 0.9 * t, 2.6 - 1.2 * s, 7.0 + 12.4 * s - 0.5 * t), V(0, 3.8 + 5.4 * s, 0), 60
end
local function home(t: number): (Vector3, Vector3, number)
	return V(0.9, 3.2, 13.6 - 0.6 * t), V(1.6, 4.0, 0), 50
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "gemqueen",
	slot = "awakening",
	name = "Who Else",
	line = "You ask the mirror who is the fairest. It has to look it up.",
	set = "gemqueen",
	tier = 5,
	aura = "aura/gemqueen",
	seconds = 8.1,
	channels = { "main", "hair", "skin" },
	budget = { particles = 90, parts = 95, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFF9AD8, 0.8), mix(c.tip, 0x9BE0FF, 0.9)
	c.main, c.second = mix(c.main, 0xFF2FA8, 0.7), mix(c.second, 0xFFFFFF, 0.7)
	c.metal, c.glow = mix(c.metal, 0xFFE9A0, 0.7), mix(c.glow, 0xFFE0F8, 0.6)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0xFF4FB8, 0x9BE8FF
	return new
end

local function flips(kit: any, list_: { any }, fn: any): any
	local all = {}
	for i, one in list_ do
		all[i] = fn(kit, one)
	end
	Toon.rest()
	return Toon.flip(kit, all)
end

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0, feathers = {}, eyes = {} }
	state.spot = kit:Point()
	state.spot.Size = V(if film then 4 else 2, 2, 1)
	state.stars = kit:Spray(state.spot, {
		sprite = "star",
		n = if film then 44 else 12,
		life = if as == "flight" then { 0.3, 0.5 } else { 0.8, 1.6 },
		speed = if film then { 7, 20 } else { 3, 7 },
		size = { { 0, 0.1 }, { 0.25, if film then 1.3 elseif as == "flight" then 0.3 else 0.6 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xFFB4E4, 0xCBEFFF, 0xFFE9A0 },
		from = "ball",
		gravity = 6,
		drag = 1.2,
		spin = { -120, 120 },
		glow = 0.4,
	})
	local many = if film then MANY else 5
	state.many = many
	for i = 1, many do
		state.feathers[i] = Gems.feather(kit, i % 2 + 1)
		state.eyes[i] = Toon.flip(kit, { Gems.eye(kit, "open"), Gems.eye(kit, "love") })
		if i % 3 == 0 then
			Toon.rest()
		end
	end
	if not film then
		return state
	end
	state.dust = kit:Spray(state.spot, {
		sprite = "puff",
		n = 26,
		life = { 0.5, 1.0 },
		speed = { 3, 9 },
		size = { { 0, 0.5 }, { 0.3, 1.7 }, { 1, 0 } },
		colour = { 0xEDE6FF, 0xD0C4EE },
		from = "ball",
		drag = 2.5,
	})
	state.reel = Reel.new(kit, { HALL, BORN, HOME, { SHUT, DAY } })
	state.rooms = Toon.flip(kit, { Gems.room(kit, 1), Gems.room(kit, 2) })
	Toon.rest()
	state.mirror, state.cloth = Gems.mirror(kit), Gems.cloth(kit)
	state.look = flips(kit, Gems.LOOKS, Gems.look)
	state.duck = flips(kit, { "smirk", "oh", "love" }, Gems.duck)
	state.diva = flips(kit, { "cool", "sulk", "happy" }, Gems.diva)
	state.crack = flips(kit, { 1, 2, 3 }, Gems.crack)
	state.paper, state.roll, state.heart, state.tape =
		Gems.paper(kit), Gems.roll(kit), Gems.heart(kit), Gems.tape(kit)
	state.her = Gems.her(kit)
	state.shards = {}
	for i = 1, 14 do
		state.shards[i] = Gems.shard(kit, i % 4 + 1)
	end
	Toon.rest()
	state.fan = Gems.fan(kit)
	state.all = {
		state.feathers,
		state.eyes,
		state.mirror,
		state.cloth,
		state.look,
		state.duck,
		state.diva,
		state.crack,
		state.paper,
		state.roll,
		state.heart,
		state.tape,
		state.her,
		state.shards,
	}
	return state
end

-- The fan: feathers from one place, each at its angle. open(i) = 0..1 how far it is out.
local function fan(
	state: any,
	own: CFrame,
	size: number,
	wide: number,
	t: number,
	open: (number) -> number,
	eye: (number) -> number
)
	local many = state.many
	for i = 1, many do
		-- The middle one first, then outwards.
		local n = i - (many + 1) / 2
		local much = open(i)
		if much < 0.03 then
			state.feathers[i]:Hide()
			state.eyes[i]:Hide()
			continue
		end
		local turn = n * rad(wide) * min(much, 1.06) + 0.015 * sin(t * 3 + i)
		local place = own * CFrame.new(0, 0, 0.12 * abs(n)) * CFrame.Angles(0, 0, turn)
		local s = size * (0.35 + 0.65 * much)
		state.feathers[i]:Put(place, V(s * (0.4 + 0.6 * min(much, 1)), s, 0.3))
		local e = eye(i)
		if e > 0.03 then
			local top = (place * CFrame.new(0, 9.2 * s, -0.12)).Position
			-- Now and then one of them blinks.
			local blink = if (t * 0.9 + i * 0.37) % 2.2 < 0.09 then 0.1 else 1
			local own2 = CFrame.new(top) * own.Rotation * CFrame.Angles(0, 0, turn * 0.4)
			state.eyes[i]:Show(
				if e > 1.5 then 2 else 1,
				own2,
				V(0.86 * s * min(e, 1.15), 0.86 * s * min(e, 1.15) * blink, 0.3)
			)
		else
			state.eyes[i]:Hide()
		end
	end
end

local function short(state: any, t: number)
	local kit = state.kit
	local feet = kit.hero:Feet()
	local flight = state.as == "flight"
	local from, last = if flight then 0.3 else 0.45, if flight then 1.25 else 1.5
	local s = t - from
	local gone = 1 - into(at(t, last, last + 0.3))
	local own = Toon.upright(kit, feet.Position + V(0, if flight then 2.2 else 1.6, 0))
		* CFrame.new(0, 0, 1.4)
	kit:Put(state.spot, own * CFrame.new(0, 1, 0))
	if s > 0.05 and not state.done then
		state.done = true
		state.stars:Burst(12)
	end
	fan(state, own, (if flight then 0.42 else 0.66) * gone, if flight then 34 else 30, t, function(i)
		return if s > 0 then max(min(pop(s - 0.05 * abs(i - 3), 0.5), 1.12), 0) * gone else 0
	end, function(i)
		local e = s - 0.3 - 0.05 * i
		return if e > 0.35 then 2 elseif e > 0 then min(pop(e, 0.3), 1.2) else 0
	end)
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

	-- The fan over the picture: it opens from below.
	local over = 0
	if t < HALL then
		over = out3(at(t, 0.12, 0.42))
	elseif t < PULL then
		over = 1 - soft(at(t, HALL + 0.02, HALL + 0.3))
	elseif t > SHUT - 0.32 and t < DAY then
		over = out3(at(t, SHUT - 0.3, SHUT))
	elseif t >= DAY then
		over = 1 - soft(at(t, DAY + 0.02, DAY + 0.34))
	end
	if over > 0.02 then
		reel:Over(state.fan, 0, -1.3, over, 0.12 * (1 - over), 3)
	else
		state.fan:Hide()
	end

	local place = if t < BORN then 1 elseif t < HOME then 2 else 3
	state.rooms:Show(if not inside then 0 elseif place == 2 then 2 else 1, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	local s = t - BORN

	-- ─── She ───
	local x, up, z, turn = -2.0, 0, 0, 0
	if t < PULL + 0.16 then
		x, turn = 0.4 - 0.6 * at(t, PULL, PULL + 0.16), -58
	elseif t < ASK then
		x, turn = -2.0 + 1.8 * (1 - out3(at(t, PULL + 0.16, SNEEZE))), -48
	elseif t < DUCK then
		turn = -40
	elseif t < US then
		turn = -52
	elseif t < KISS then
		x, turn = -1.6, -8
	elseif t < BORN then
		x, turn = -1.9, -50
	elseif t < HOME then
		x, up = 0, 0.6 + 1.4 * out3(at(s, 0, 0.6)) + 0.18 * sin(s * 3)
	else
		x, turn = -1.7, -14
	end
	Away.walk(hero, x, up, z, turn)
	if place == 1 and (t < US or t > KISS) then
		Away.gaze(hero, reel.eye, 0.72, 4)
	else
		Away.gaze(hero, nil)
	end

	-- ─── The mirror ───
	if place ~= 2 then
		local w2, t2, shake = 1, 1, 0
		if t > SNEEZE and t < ASK then
			-- It has waited for this for years.
			local e = t - SNEEZE
			w2, t2 = Ease.squash(e, 0.3)
			shake = 0.05 * exp(-e * 6) * sin(e * 46)
		elseif t > HIT and place == 1 then
			local e = t - HIT
			shake = 0.035 * sin(t * 71) * at(e, 0, 0.45)
			w2 = 1 + 0.1 * at(e, 0.2, 0.5)
			t2 = 1 + 0.06 * at(e, 0.2, 0.5)
		elseif place == 3 and t > TURN then
			-- Somebody pushes it.
			shake = -0.1 * soft(at(t, TURN, TURN + 0.12)) * (1 - soft(at(t, TURN + 0.16, TURN + 0.36)))
		end
		local own = spot(MX, 0, MZ) * CFrame.Angles(0, 0, shake)
		local size = V(w2, t2, 0.3)
		local front = -state.mirror.front * 0.3 - 0.03 -- the surface of the glass
		state.mirror:Put(own, size)
		local glass = own * CFrame.new(0, (GLASS + 0.5) * t2, front)
		if place == 1 and t > PULL and t < DUCK then
			local mood = if t < SNEEZE - 0.06
				then SLEEP
				elseif t < SNEEZE + 0.12 then OH
				elseif t < READ then SULK
				else READS
			local down = if t > READ then 0.9 + 0.1 * min(pop(t - READ, 0.3), 1.3) else 1
			local nod = if t > LIST then 0.05 * sin(t * 26) else 0
			state.look:Show(mood, glass * CFrame.new(0, nod, 0), V(1.12, 1.12 * down, 0.3))
		else
			state.look:Hide()
		end
		-- Who it is.
		if place == 1 and t > DUCK then
			local p = min(pop(t - DUCK, 0.45), 1.15)
			local mood = if t < HIT then (if t > KISS + 0.1 then 2 else 1) else 3
			local wobble = 0.05 * sin(t * 5)
			state.duck:Show(
				mood,
				own * CFrame.new(0, GLASS - 0.1, front) * CFrame.Angles(0, 0, wobble),
				V(1.75 * p, 1.75 * p, 0.3)
			)
		elseif place == 3 and t > TURN + 0.1 then
			state.duck:Show(
				1,
				own * CFrame.new(0, GLASS - 0.1, front),
				V(1.6, 1.6, 0.3) * min(pop(t - TURN - 0.1, 0.35), 1.15)
			)
		else
			state.duck:Hide()
		end
		-- She is on place one, for a moment.
		if place == 3 and t < TURN + 0.1 then
			state.her:Put(
				own * CFrame.new(0, GLASS - 0.1, front) * CFrame.Angles(0, 0, 0.04 * sin(t * 4)),
				V(1.62, 1.62, 0.3)
			)
		else
			state.her:Hide()
		end
		if place == 1 and t > HIT + 0.06 then
			local e = t - HIT
			state.crack:Show(
				if e < 0.2 then 1 elseif e < 0.34 then 2 else 3,
				own * CFrame.new(0, 0, front - 0.5),
				size
			)
		else
			state.crack:Hide()
		end
		if place == 3 then
			state.tape:Put(own * CFrame.new(-0.7, 6.3, front - 0.5), V(0.72, 0.72, 0.3))
		else
			state.tape:Hide()
		end
	else
		Reel.hide({ state.mirror, state.look, state.duck, state.crack, state.tape, state.her })
	end

	-- ─── The cloth ───
	if place == 1 and t < SNEEZE + 0.3 then
		local e = max(t - PULL, 0)
		local pulled = into(at(e, 0, 0.42))
		local own = spot(MX - 7.5 * pulled, 2.4 * sin(min(e / 0.42, 1) * pi) - 3 * pulled, MZ + 0.5 + pulled)
			* CFrame.Angles(0, 0, -1.4 * pulled + (if e == 0 then 0.012 * sin(t * 9) else 0))
		local flat = 1 - 0.5 * pulled
		state.cloth:Put(own, V(1.02 * (1 + 0.5 * pulled), 1.02 * flat, 0.3) * (1 - into(at(e, 0.36, 0.5))))
	else
		state.cloth:Hide()
	end

	-- ─── The list ───
	if place == 1 and t > LIST and t < DUCK then
		local e = t - LIST
		-- It falls out of the mirror and runs.
		local fall = at(e, 0, 0.12)
		local run = 16 * at(e, 0.1, 0.62) ^ 1.3
		local start = MX - 0.6
		local y = 3.0 * (1 - into(fall))
		if run > 0.1 then
			state.paper:Put(spot(start, 0.02, 1.7), V(run, 1.1, 0.3))
		else
			state.paper:Hide()
		end
		local r = 1.1 * (1 - 0.35 * at(run, 0, 16))
		if run < 15 then
			state.roll:Put(
				spot(start - run, 0.6 * r + y + 0.12 * abs(sin(run * 1.2)), 1.75)
					* CFrame.Angles(0, 0, -run / (0.6 * r)),
				V(r, r, 0.3)
			)
		else
			state.roll:Hide()
		end
	else
		state.paper:Hide()
		state.roll:Hide()
	end

	-- ─── One kiss ───
	if place == 1 and t > KISS and t < HIT then
		local e = at(t, KISS, HIT)
		local from, to = Away.spot(reel.ground, -1.1, 3.4, 1), Away.spot(reel.ground, MX, GLASS, MZ + 0.6)
		local way = from:Lerp(to, e) + V(0, 0.9 * sin(e * pi), 0)
		local big = 0.34 + 0.42 * e
		state.heart:Put(
			CFrame.new(way) * reel.ground.Rotation * CFrame.Angles(0, 0, 0.35 * sin(t * 24)),
			V(big, big, 0.3)
		)
	else
		state.heart:Hide()
	end

	-- ─── Crystal ───
	for i, shard in state.shards do
		if place == 2 then
			-- Out of the glass into the picture; the last ones stay and turn round her.
			local a = i * 2.4
			local far = 3 + 15 * out3(at(s, 0, 0.5 + 0.03 * i))
			local ring = 6.4 + 1.6 * (i % 3)
			local stay = soft(at(s, 0.45, 1.0))
			local b = a + s * 0.7
			local px = (cos(a) * far) * (1 - stay) + ring * 1.25 * cos(b) * stay
			local py = (4.6 + sin(a) * far * 0.8) * (1 - stay) + (5.5 + 1.7 * sin(b * 2 + i)) * stay
			local pz = (3 + 4 * at(s, 0, 0.3)) * (1 - stay) + ring * 0.8 * sin(b) * stay
			local big = (0.9 + 0.35 * (i % 3)) * (1 - 0.25 * stay)
			local flash = 0.35 + 0.65 * abs(cos(t * 2.6 + i))
			shard:Put(spot(px, py, pz) * CFrame.Angles(0, 0, 0.5 * sin(t * 2 + i)), V(big * flash, big, 0.3))
		else
			shard:Hide()
		end
	end
	if place == 2 then
		local own = spot(0, 2.6 + up * 0.8, -1.6)
		fan(state, own, 1.36, 21.5, t, function(i)
			local e = s - 0.12 - 0.055 * abs(i - 5) * 2
			return if e > 0 then min(pop(e, 0.55), 1.14) else 0
		end, function(i)
			-- One after the other they open, and fall in love.
			local e = s - 0.62 - 0.05 * i
			if e <= 0 then
				return 0
			end
			return if s > 1.25 + 0.03 * i then 2 else min(pop(e, 0.3), 1.2)
		end)
	else
		Reel.hide({ state.feathers, state.eyes })
	end

	-- ─── The fairest, off duty ───
	if place == 2 and s > 0.7 then
		-- It claps, against its will.
		local e = s - 0.7
		local jump = abs(sin(s * 9))
		state.diva:Show(
			3,
			spot(-7.4 + 3.2 * out3(at(e, 0, 0.3)), 0.1 + 0.8 * jump, 3),
			V(1.35 / (0.92 + 0.12 * jump), 1.35 * (0.92 + 0.12 * jump), 0.3)
		)
	elseif place == 3 then
		local e = t - TURN
		local mood = if e > 0.12 then 3 elseif e > 0 then 1 else 2
		local step = soft(at(e, -0.24, 0)) * (1 - 0.6 * soft(at(e, 0.2, 0.4)))
		local jump = if e > 0.2 then 0.35 * abs(sin((e - 0.2) * 15)) else 0
		state.diva:Show(mood, spot(7.6 - 1.1 * step, 0.05 + jump, 0.6), V(1.5, 1.5, 0.3))
	else
		state.diva:Hide()
	end

	kit:Put(
		state.spot,
		if place == 2
			then spot(0, 4 + up, 0)
			elseif t < SNEEZE + 0.2 then spot(MX, 4.4, 0.8)
			else spot(MX, 5.0, 0.6)
	)
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			state.stars:Burst(44)
		end
	end
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("royal")
			s.hero:Face("smirk")
			s:Duck(0.12, 7)
			s:Sound("slide")
			s:Aura(0)
		end,
	},
	Reel.sound(0.36, "tally"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "gems.hall", hall)
			s.hero:Pose("reach")
			s.hero:Face("smile")
		end,
	},
	{
		PULL,
		function(s)
			s:Sound("flap")
			s:Sound("whoosh")
			s.hero:Pose("cut")
			s.state.dust:Burst(14)
		end,
	},
	{
		SNEEZE,
		function(s)
			s:Sound("sneeze")
			s:Shake(0.3)
			s.hero:Face("surprised")
			s.state.dust:Burst(12)
		end,
	},
	{
		ASK,
		function(s)
			s.hero:Pose("royal")
			s.hero:Face("smug")
			s:Sound("asks")
		end,
	},
	{
		READ,
		function(s)
			s:Sound("tap")
			s:Sound("yawn")
		end,
	},
	{
		LIST,
		function(s)
			Away.camera(s, "gems.list", list)
			s:Sound("roll")
			s.hero:Pose("stand")
			s.hero:Face("o")
		end,
	},
	Reel.sound(LIST + 0.3, "count"),
	{
		DUCK,
		function(s)
			Away.camera(s, "gems.shows", shows)
			s:Sound("ding")
			s:Sound("honk")
			s:Duck(0, 0.8)
			s.hero:Face("surprised")
			s.hero:Pose("caught")
		end,
	},
	{
		US,
		function(s)
			Away.camera(s, "gems.us", us)
			s.hero:Pose("stand")
			s.hero:Face("squint")
		end,
	},
	{
		KISS,
		function(s)
			Away.camera(s, "gems.kiss", kiss)
			s.hero:Pose("poke")
			s.hero:Face("kiss")
			s:Sound("pop")
		end,
	},
	{
		HIT,
		function(s)
			s:Sound("heart")
			s:Sound("crack")
			s.hero:Pose("royal")
			s.hero:Face("smug")
		end,
	},
	Reel.sound(HIT + 0.2, "crack"),
	Reel.sound(HIT + 0.34, "charge"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("float")
			s.hero:Face("laugh")
			Away.camera(s, "gems.born", born)
			s:Flash(0xFFE6F8, 0.1, 0.35)
			s:Shake(0.6)
			s:Lift(0.7, 0.2)
			s:Sound("shatter")
			s:Sound("fanfare")
			s.state.want = 2
		end,
	},
	Reel.sound(BORN + 0.3, "sweep"),
	Reel.sound(BORN + 0.65, "plink"),
	{
		NAME,
		function(s)
			Away.title(s, HOME - NAME - 0.05, 0.4)
			s.hero:Pose("royal")
			s.hero:Face("smirk")
			s:Sound("cheer")
		end,
	},
	Reel.sound(BORN + 1.28, "heart"),
	{
		HOME,
		function(s)
			Away.camera(s, "gems.home", home)
			s:Lift(0, 0.05)
			s.hero:Pose("royal")
			s.hero:Face("smug")
			s:Sound("bell")
			s:Sound("purr")
		end,
	},
	{
		TURN,
		function(s)
			s:Sound("bump")
			s:Sound("honk")
			s.hero:Face("surprised")
			s.hero:Pose("caught")
		end,
	},
	Reel.sound(SHUT - 0.3, "tally"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("royal")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("sweep")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.35, { "plink", "fanfare", "sweep" }),
	budget = { particles = 40, parts = 18, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "plink", "fanfare", "sweep" }),
	budget = { particles = 24, parts = 18, lights = 0 },
}

return piece
