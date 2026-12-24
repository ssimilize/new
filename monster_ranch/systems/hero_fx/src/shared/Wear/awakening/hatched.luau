--!native
--[[
	Knock Knock. Two halves of a shell bite the picture shut. Inside it is dark, warm and round; she sits there and sleeps. On
	the wall the shadow of somebody goes by. Knock. A crack. Knock knock. She thinks about it, and knocks back. Then a piece of
	the wall falls out, and in the hole there is an eye, larger than she is. It blinks. The egg bursts: morning, a nest over
	the clouds, and behind her stands who has sat on her for three weeks, as high as the sky and beside itself with joy. All
	the other eggs hatch as well. It looks at her for a long time. It thinks. And because it is all it has ever learned, it
	sits down on her again. The picture ends in down.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Nest = require(Build.Nest)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, pi, exp, abs, floor, min, max =
	math.sin, math.cos, math.rad, math.pi, math.exp, math.abs, math.floor, math.min, math.max
local at, soft, into, pop, hop = Ease.at, Ease.soft, Ease.into, Ease.pop, Ease.hop

local HALL, ONE, TWO, BACK, HOLE, WINK = 0.42, 0.95, 1.4, 1.92, 2.42, 2.86
local BORN, NAME, LOOK, THINK, RISE, SIT, SHUT, DAY = 3.32, 3.95, 5.0, 5.32, 5.8, 6.14, 6.98, 7.18
local HX = 6.6 -- where the wall breaks
local HZ = 2.6 -- how much nearer to us than the middle of the nest she stands
-- The other eggs: right, near, size
local EGGS = {
	{ -5.6, 2.2, 1.5 },
	{ 5.8, 1.9, 1.35 },
	{ -8.6, -1.8, 1.7 },
	{ 9.0, -1.6, 1.8 },
	{ -4.5, 5.2, 1.05 },
	{ 4.6, 5.4, 1.1 },
}

local function hash(i: number, n: number): number
	local x = sin(i * 71.3 + n * 39.7) * 7331.77
	return x - floor(x)
end

-- ─── The places ──────────────────────────────────────────────────────────────────────

local function wall(room: any, mix: any, rows: { any })
	local list, n = {}, 1
	for up = -20, 90, 5 do
		while n < #rows - 1 and up > rows[n + 1][1] do
			n += 1
		end
		local a, b = rows[n], rows[n + 1]
		table.insert(list, { up, mix(a[2], b[2], math.clamp((up - a[1]) / (b[1] - a[1]), 0, 1)) })
	end
	room:Wall(list)
end

local function inside(kit: any): any
	return Toon.thing(kit, "hatched.inside", function(w, _c)
		local mix = w.Colour.mix
		local room = Room.new(w, { far = 30, sides = 36 })
		-- The sun shines on the shell from outside: it glows where it is thin, high up.
		wall(room, mix, {
			{ -20, 0xA8441A },
			{ 0, 0xA8441A },
			{ 14, 0xCF5F1E },
			{ 30, 0xF08A2C },
			{ 48, 0xFFB648 },
			{ 66, 0xFFD877 },
			{ 90, 0xFFE9A8 },
		})
		-- Veins, as in every egg against the light.
		for i = 0, 8 do
			local turn, up = 96 + i * 21, 8 + 10 * hash(i, 1)
			for n = 1, 4 do
				local t2, u2 = turn + (hash(i, n + 2) - 0.5) * 20, up + 7 + 5 * hash(i, n + 6)
				room:Beam(
					{ turn, up },
					{ t2, u2 },
					0.9 - 0.18 * n,
					0.72 - 0.18 * n,
					mix(0xC4561C, 0xF08A2C, up / 45),
					mix(0xD9681F, 0xFFB648, u2 / 60),
					0.3
				)
				turn, up = t2, u2
			end
		end
		-- She has counted the days: four strokes and one across, and again. And a picture of how she thinks a sun looks.
		for n = 0, 20 do
			local week, day = n // 5, n % 5
			local turn, up = 137 + (week % 3) * 9.5, 24 - (week // 3) * 7.5
			local path = if day < 4
				then {
					-1.5 + day * 0.72,
					-1.1,
					-1.32 + day * 0.72,
					-1.14,
					-1.3 + day * 0.72,
					1.1,
					-1.5 + day * 0.72,
					1.06,
				}
				else { -1.95, -0.72, -1.88, -0.92, 1.3, 0.66, 1.2, 0.86 }
			room:Draw(path, turn, up, 0xFFD98A, 0.45)
		end
		room:Draw(Toon.oval(0, 0, 0.85, 0.85), 165, 34, 0xFFD98A, 0.45)
		room:Draw(Toon.oval(0, 0, 0.62, 0.62), 165, 34, 0xF08A2C, 0.5)
		for i = 0, 7 do
			local a = i / 8 * 2 * pi
			local x, y, u, v = cos(a), sin(a), -0.09 * sin(a), 0.09 * cos(a)
			room:Draw({
				x * 1.1 + u,
				y * 1.1 + v,
				x * 1.7 + u,
				y * 1.7 + v,
				x * 1.7 - u,
				y * 1.7 - v,
				x * 1.1 - u,
				y * 1.1 - v,
			}, 165, 34, 0xFFD98A, 0.45)
		end
		room:Floor({ { 0, 0xFFC24A }, { 5, 0xF6A23A }, { 12, 0xDC7427 }, { 21, 0xB9521D }, { 30, 0xA8441A } })
		return room.shape
	end, Room.PLAIN)
end

local function outside(kit: any): any
	return Toon.thing(kit, "hatched.outside", function(w, _c)
		local mix = w.Colour.mix
		local room = Room.new(w, { far = 44, sides = 40 })
		wall(room, mix, {
			{ -20, 0xFFE3B0 },
			{ 0, 0xFFE3B0 },
			{ 12, 0xFFC9A8 },
			{ 26, 0x9FD8F6 },
			{ 50, 0x4FA8EE },
			{ 90, 0x2F7FDC },
		})
		-- The morning comes from behind the great one.
		for i = 0, 14 do
			local a = rad(-10 + i * 14.3)
			room:Beam(
				{ 180 + 8 * cos(a), 18 + 8 * sin(a) },
				{ 180 + 84 * cos(a), min(18 + 66 * sin(a), 84) },
				1.6,
				9,
				0xFFF6CF,
				mix(0x9FD8F6, 0xFFFFFF, 0.25),
				0.2
			)
		end
		-- Clouds we look down on.
		for row = 1, 2 do
			for i = 0, 15 do
				local turn = 82 + i * 13 + row * 5
				local size = 3.2 + 2.4 * hash(i, row)
				local own = if row == 1 then mix(0xFFFFFF, 0xFFC9A8, 0.4) else 0xFFFFFF
				for p = -1, 1 do
					room:Draw(
						Toon.oval(
							p * size * 0.8,
							-0.4 * abs(p),
							size * (0.9 - 0.2 * abs(p)),
							size * (0.62 - 0.12 * abs(p))
						),
						turn,
						(if row == 1 then 9 else 4.5) + 2 * hash(i, row + 4),
						own,
						0.4 + row * 0.5
					)
				end
			end
		end
		-- The rim of the nest: twigs, one over the other.
		for row = 1, 4 do
			for i = 0, 27 do
				local turn = 80 + i * 7.4 + row * 2.6
				local lean = (hash(i, row) - 0.5) * 0.9
				local long, thick = 3.6 + 1.6 * hash(i, row + 5), 0.42
				local cu, cv = cos(lean) * long, sin(lean) * long
				local path = { -cu, -cv - thick, cu, cv - thick, cu, cv + thick, -cu, -cv + thick }
				local up = 5.5 - row * 1.8
				room:Draw(Toon.grow(path, 0.17), turn, up, 0x5A2F1A, 1.4 + row * 0.22)
				room:Draw(
					path,
					turn,
					up,
					({ 0x9C6032, 0xC08243, 0xD9A25A, 0xB5743A })[(i + row) % 4 + 1],
					1.5 + row * 0.22
				)
			end
		end
		room:Floor({ { 0, 0xFFE08A }, { 7, 0xF2BE5C }, { 16, 0xC98A44 }, { 44, 0x8A5730 } })
		-- Straw on the ground.
		local n = 0
		for i = 1, 70 do
			local a, r = hash(i, 1) * 2 * pi, 3 + 15 * hash(i, 2)
			local x, z, turn = sin(a) * r, cos(a) * r, hash(i, 3) * pi
			local dx, dz = cos(turn) * (0.7 + 0.8 * hash(i, 4)), sin(turn) * (0.7 + 0.8 * hash(i, 4))
			local nx, nz = -dz * 0.08, dx * 0.08
			local own = if i % 2 == 0 then 0xFFF0B0 else 0xC98A3C
			n += 0.0004
			local y = 0.06 + n
			room:_face(
				V(x - dx, y, z - dz),
				V(x + dx + nx, y, z + dz + nz),
				V(x - dx + nx, y, z - dz + nz),
				own,
				own,
				own,
				V(0, 9, 0)
			)
			room:_face(
				V(x - dx, y, z - dz),
				V(x + dx, y, z + dz),
				V(x + dx + nx, y, z + dz + nz),
				own,
				own,
				own,
				V(0, 9, 0)
			)
		end
		return room.shape
	end, Room.PLAIN)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function dark(t: number): (Vector3, Vector3, number)
	return V(-1.6 + 0.4 * t, 2.6, 12.6 - 0.9 * t), V(1.0, 5.2, -3), 58
end
local function eye(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 5)
	return V(-0.4 - 0.5 * s, 1.7 + 0.2 * s, 10.4 - 1.5 * s), V(1.2 + 0.7 * s, 6.3, -7), 62
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 6)
	return V(-2.0 + 0.55 * t, 1.3 + 0.2 * t, 9 + 6.4 * s - 0.5 * t), V(0, 4 + 4.6 * s, -4), 68
end
local function look(t: number): (Vector3, Vector3, number)
	local s, n = soft(at(t, 0.72, 1.2)), soft(at(t, 1.2, 1.7))
	return V(-4.2 + 2.6 * s, 2.8 - 0.4 * s, 17.4 - 1.0 * s - 1.0 * n),
		V(0.9 - 0.7 * s, 7.6 - 0.6 * s - 1.6 * n, -3),
		62
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "hatched",
	slot = "awakening",
	name = "Knock Knock",
	line = "Somebody has sat on you for three weeks. They would like to meet you now.",
	set = "hatched",
	tier = 4,
	seconds = 8.0,
	channels = { "main", "accent", "glow" },
	budget = { particles = 90, parts = 75, lights = 0 },
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFFE95A, 0.7), mix(c.tip, 0xFF9A2A, 0.7)
	c.main, c.second = mix(c.main, 0xFFFFFF, 0.5), mix(c.second, 0xFFE95A, 0.6)
	c.accent, c.glow = mix(c.accent, 0xFF7A1A, 0.6), mix(c.glow, 0xFFF3A0, 0.6)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0x7A3A12, 0xFFB84A
	return new
end

local MOODS = { "open", "happy", "oh", "smile", "sleep" }
local function great(kit: any): any
	local faces = {}
	for i, mood in MOODS do
		faces[mood] = Nest.face(kit, mood)
		if i % 2 == 0 then
			Toon.rest()
		end
	end
	return {
		body = Nest.great(kit),
		face = Toon.flip(kit, faces),
		wings = { Nest.wing(kit), Nest.wing(kit, true) },
	}
end

-- The great one stands at `feet`; flap: how far its wings are lifted.
local function stand(state: any, feet: CFrame, size: Vector3, mood: string, flap: number, wave: number)
	local one = state.great
	local own = feet * CFrame.new(0, 1.2 * size.Y, 0)
	one.body:Put(own, size)
	one.face:Show(mood, one.body:On(own, size), size)
	for i, wing in one.wings do
		local side = if i == 1 then 1 else -1
		local turn = side * (0.12 + 2.1 * flap + 0.22 * sin(wave + i * 0.4) * flap)
		wing:Put(
			one.body:On(own * CFrame.new(side * 0.88 * size.X, 0.16 * size.Y, 0), size)
				* CFrame.Angles(0, 0, turn),
			size
		)
	end
end

local function nobody(state: any)
	state.great.body:Hide()
	state.great.face:Hide()
	state.great.wings[1]:Hide()
	state.great.wings[2]:Hide()
end

function piece.start(kit: any): any
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if as == "film" then 6 else 3, 1, 2)
	state.bits = kit:Spray(state.spot, {
		sprite = "shard",
		n = if as == "film" then 26 else 12,
		life = { 0.8, 1.5 },
		speed = if as == "film" then { 14, 26 } else { 5, 10 },
		size = { { 0, if as == "film" then 1.0 else 0.4 }, { 0.8, 0.7 }, { 1, 0 } },
		colour = { 0xFFFBF4, 0xD8CDF0, 0xFFFFFF },
		from = "up",
		spread = 60,
		gravity = if as == "film" then 30 else 14,
		drag = 0.6,
		spin = { -360, 360 },
		glow = 0.2,
		behind = 1.5,
	})
	state.down = kit:Spray(state.spot, {
		sprite = "feather",
		n = if as == "film" then 40 else 12,
		life = { 1.4, 2.6 },
		speed = if as == "film" then { 8, 20 } else { 3, 6 },
		size = { { 0, 0 }, { 0.1, if as == "film" then 1.1 else 0.5 }, { 0.85, 0.9 }, { 1, 0 } },
		colour = { 0xFFDF45, 0xFFF1A0, 0xF5B52A },
		from = "up",
		spread = 70,
		gravity = 3,
		drag = 2.4,
		spin = { -120, 120 },
		glow = 0.2,
		behind = 1.5,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	if as == "flight" then
		state.shell = { Nest.half(kit, "front"), Nest.half(kit, "top") }
		state.little = {
			Toon.flip(kit, { Nest.egg(kit, "fly1", 1), Nest.egg(kit, "fly2", 1) }),
			Toon.flip(kit, { Nest.egg(kit, "fly1", 2), Nest.egg(kit, "fly2", 2) }),
		}
		return state
	end
	state.great = great(kit)
	Toon.rest()
	state.shell = {
		Nest.half(kit, "front"),
		Nest.half(kit, "top"),
		Nest.half(kit, if as == "film" then "tall" else "back"),
	}
	if as == "far" then
		return state
	end
	state.lids = { Nest.lid(kit, true), Nest.lid(kit) }
	Toon.rest()
	state.halls = Toon.flip(kit, { inside(kit), outside(kit) })
	Toon.rest()
	state.shadow = Nest.shadow(kit)
	state.hole = Toon.flip(kit, {
		one = Nest.hole(kit, "one"),
		two = Nest.hole(kit, "two"),
		eye = Nest.hole(kit, "eye"),
		blink = Nest.hole(kit, "blink"),
		glad = Nest.hole(kit, "glad"),
	})
	Toon.rest()
	state.eggs = {}
	for i in EGGS do
		local kind = i % 3 + 1
		state.eggs[i] = Toon.flip(kit, {
			Nest.egg(kit, "shut", kind),
			Nest.egg(kit, "crack", kind),
			Nest.egg(kit, "out", kind),
			Nest.egg(kit, "glad", kind),
			Nest.egg(kit, "peek", kind),
		})
		Toon.rest()
	end
	state.thought, state.fluff, state.shade = Nest.thought(kit), Nest.fluff(kit), Toon.shade(kit)
	state.skirt = Nest.skirt(kit)
	state.shards = {}
	for i = 1, 7 do
		state.shards[i] = Nest.shard(kit, i % 2 + 1)
	end
	return state
end

local function short(state: any, t: number)
	local kit = state.kit
	local feet = kit.hero:Feet()
	if state.as == "flight" then
		-- She flies in her shell, the lid still on. It bursts, and two others come along who can hardly fly.
		local gone = at(t, 0.5, 1.1)
		local middle = kit.hero:Middle().Position
		local view = Toon.upright(kit, middle)
		local knock = if t > 0.2 and t < 0.5 then 0.09 * sin(t * 55) else 0
		for i, half in state.shell do
			local side = if i == 1 then -1 else 1
			local size = 0.86 * pop(t - 0.02, 0.9) * (1 - into(at(t, 0.85, 1.15)))
			if size > 0.03 then
				-- What the lid is over is behind her as the way goes: nothing stands before her.
				local low = if i == 1 then -1.95 else 0.35
				half:Put(
					view
						* CFrame.new(
							side * (3.6 * gone),
							low + (if i == 2 then 2.6 else -0.6) * gone - 5.2 * gone * gone,
							if i == 1 then -1.2 else 1.2
						)
						* CFrame.Angles(0, 0, knock + side * 2.6 * gone),
					V(size, size, 0.3)
				)
			else
				half:Hide()
			end
		end
		for i, one in state.little do
			local side = if i == 1 then -1 else 1
			local size = 1.25 * pop(t - 0.52 - 0.06 * i, 0.8) * (1 - into(at(t, 1.3, 1.56)))
			if size > 0.03 then
				one:Show(
					floor(t * 14 + i) % 2 + 1,
					view
						* CFrame.new(-side * (2.7 + 0.2 * sin(t * 9)), -2.2 + 0.35 * sin(t * 11 + i * 2), 0)
						* CFrame.Angles(0, 0, 0.16 * sin(t * 8 + i)),
					V(size, size, 0.3)
				)
			else
				one:Hide()
			end
		end
		kit:Put(state.spot, CFrame.new(middle))
	else
		local face = Toon.upright(kit, feet.Position)
		local burst = t > 0.72
		for i, half in state.shell do
			local size = 1.5 * pop(t - 0.04, 0.9)
			if not burst then
				local knock = if t > 0.3 then 0.07 * sin(t * 40) * exp(-((t - 0.3) % 0.22) * 14) else 0
				half:Put(
					face
						* CFrame.new(0, if i == 2 then 1.5 * size else 0, if i == 3 then 1.6 else -1.6)
						* CFrame.Angles(0, 0, knock),
					V(size, size * (if i == 2 then 1.35 else 1), 0.3)
				)
			else
				local s = t - 0.72
				local small = size * (1 - into(at(t, 1.45, 1.75)))
				if small < 0.04 then
					half:Hide()
				elseif i == 2 then
					half:Put(
						face
							* CFrame.new(3.2 * s, 2.3 + 9 * s - 14 * s * s, 1.7)
							* CFrame.Angles(0, 0, -5 * s),
						V(small, small, 0.3)
					)
				else
					half:Put(
						face * CFrame.new(0, 0, if i == 3 then 1.6 else -1.6),
						V(small, small * 0.8, 0.3)
					)
				end
			end
		end
		local up = pop(t - 0.74, 0.7) * (1 - into(at(t, 1.62, 1.88)))
		if up > 0.04 then
			local size = 5.4 * min(up, 1.1)
			stand(
				state,
				face * CFrame.new(0, 0.1, 3) * CFrame.Angles(0, 0, 0.05 * sin(t * 9)),
				V(size, size, 0.35),
				if t < 1.1 then "open" else "happy",
				soft(at(t, 0.8, 0.95)),
				t * 16
			)
		else
			nobody(state)
		end
		kit:Put(state.spot, CFrame.new(feet.Position + V(0, 2.2, 0)))
	end
	if t > (if state.as == "flight" then 0.5 else 0.72) and not state.done then
		state.done = true
		state.bits:Burst(12)
		state.down:Burst(10)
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
	local camera = workspace and workspace.CurrentCamera
	state.soft:Step(camera, t, { HALL, BORN, LOOK, { SHUT, DAY } })
	local here = t >= HALL and t < DAY
	local place = if t < BORN then 1 else 2
	local function spot(x: number, y: number, z: number): CFrame
		return CFrame.new(Away.spot(ground, x, y, z)) * ground.Rotation
	end
	local lens = if camera then math.tan(rad(camera.FieldOfView or 70) / 2) / 0.7 else 1

	-- The two halves of the shell bite the picture shut, and open it.
	for i, lid in state.lids do
		local side = if i == 1 then 1 else -1
		local shut, jolt = 0, 0
		if t < HALL + 0.5 then
			shut = into(at(t, 0.04, 0.27)) - soft(at(t, HALL + 0.02, HALL + 0.36))
			jolt = if t > 0.27 then 0.03 * exp(-(t - 0.27) * 16) * sin((t - 0.27) * 60) else 0
		elseif t >= DAY then
			-- After the down it is a shell again: day comes through the crack.
			shut = 1 - soft(at(t, DAY + 0.05, DAY + 0.4))
		end
		if camera and shut > 0.01 then
			lid:Put(
				camera.CFrame
					* CFrame.new(0, side * 1.35 * (1 - shut) + jolt, -1.7 / lens)
					* CFrame.Angles(0, pi, 0),
				V(1, 1, 0.2)
			)
		else
			lid:Hide()
		end
	end
	state.halls:Show(if here then place else 0, ground)
	if not here then
		nobody(state)
		for _, list in
			{
				state.eggs,
				state.shell,
				state.shards,
				{ state.shadow, state.hole, state.thought, state.fluff, state.skirt, state.shade },
			}
		do
			for _, thing in list do
				thing:Hide()
			end
		end
		return
	end

	local x, up, z = 0, 0, 0
	if place == 1 then
		-- Somebody goes by outside, stops, and knocks.
		local s = t - HALL
		local walk = HX + 5.0 - 5.0 * soft(at(s, 0, 0.5))
		local nod = 0
		for _, when in { ONE, TWO, TWO + 0.17 } do
			nod = max(nod, if t < when then into(at(t, when - 0.12, when)) else exp(-(t - when) * 12))
		end
		local close = if t < HOLE then 0 else 1
		if close == 0 then
			local size = 6.2
			state.shadow:Put(
				spot(walk + 4.4 - 1.1 * nod, 8.4 + 0.35 * abs(sin(s * 11)) * (1 - at(s, 0.4, 0.55)), -15)
					* CFrame.Angles(0, 0, 0.12 * nod),
				V(size, size, 0.2)
			)
		else
			state.shadow:Hide()
		end
		-- What it does to the wall.
		local which = if t < ONE
			then nil
			elseif t < TWO then "one"
			elseif t < HOLE then "two"
			elseif t < WINK then "eye"
			elseif t < WINK + 0.13 then "blink"
			else "glad"
		if which then
			local hit = exp(
				-(
						t
						- (
							if t < TWO
								then ONE
								elseif t < TWO + 0.17 then TWO
								elseif t < HOLE then TWO + 0.17
								else HOLE
						)
					) * 11
			)
			local size = if t < HOLE then 4.6 * (1 + 0.12 * hit) else 5.0 * min(pop(t - HOLE + 0.05, 1), 1.12)
			state.hole:Show(
				which,
				spot(HX, 8.6, -13) * CFrame.Angles(0, 0, 0.03 * sin(t * 50) * hit),
				V(size, size, 0.3)
			)
		else
			state.hole:Hide()
		end
		x, z = -2.1, 0
		kit:Put(state.spot, spot(HX, 8, -12))
		nobody(state)
		for _, list in { state.eggs, state.shell, state.shards, { state.thought, state.fluff, state.skirt } } do
			for _, thing in list do
				thing:Hide()
			end
		end
	else
		state.shadow:Hide()
		state.hole:Hide()
		local s = t - BORN
		local beat = abs(sin(s * 6.3))
		-- Her own shell: she stands in the lower half, the upper one is far away already.
		local open = min(pop(s + 0.05, 0.9), 1.15)
		local flat = if t > SIT then 1 - 0.9 * soft(at(t, SIT, SIT + 0.2)) else 1
		state.shell[1]:Put(spot(0, 0.05, HZ + 1.4), V(1.6 * open, 1.2 * open * flat, 0.3))
		state.shell[3]:Put(spot(0, 0.05, HZ - 1.5), V(1.95 * open, 2.0 * open * flat, 0.3))
		-- What was the rest of it flies past us.
		for i, one in state.shards do
			local far = 5 + 17 * s
			if s < 1.1 then
				local a = 0.5 + (i - 1) * 0.36 + 0.5 * hash(i, 4)
				local wide = cos(a * 1.05) * (4 + 15 * s) * (1 + 0.3 * hash(i, 1))
				one:Put(
					spot(wide, 3.4 + sin(a) * (3 + 15 * s) - 11 * s * s, HZ + far * (0.35 + 0.4 * hash(i, 2)))
						* CFrame.Angles(0, 0, (hash(i, 3) - 0.5) * 22 * s + i),
					V(1, 1, 0.3) * (1.1 + 0.9 * hash(i, 5))
				)
			else
				one:Hide()
			end
		end
		if s < 1.5 then
			state.shell[2]:Put(
				spot(3.0 + 7 * s, 6 + 19 * s - 12 * s * s, -5) * CFrame.Angles(0, 0, -0.4 - 3.4 * s),
				V(1.9, 1.9, 0.3)
			)
		else
			state.shell[2]:Hide()
		end
		up, z = 0.9 + (if t < LOOK then 0.35 * beat else 0), HZ

		-- The others hatch one after the other, look, and are glad.
		for i, egg in state.eggs do
			local row = EGGS[i]
			local own = s - 0.35 - 0.11 * i
			local which = if own < 0 then 1 elseif own < 0.1 then 2 elseif own < 0.3 then 3 else 4
			local lift = if own > 0 and t < LOOK then 0.7 * abs(sin((s + i * 0.12) * 6.3)) else 0
			local wide, tall = Ease.squash(own, 0.4)
			if t >= LOOK then
				-- They know what comes now: the lids go down.
				which = if t > RISE + 0.05 * i then (if t > SIT then 1 else 5) else 3
			end
			egg:Show(
				which,
				spot(row[1], 0.05 + lift, row[2])
					* CFrame.Angles(0, 0, 0.1 * sin(s * 6.3 + i) * (if t < LOOK then 1 else 0)),
				V(row[3] * wide, row[3] * tall, 0.3)
			)
		end

		-- The great one.
		local mood, flap, size = "open", 1, 9.6 * min(pop(s + 0.02, 0.5), 1.1)
		local gx, gy, gz, lean = 0, 0.5 * beat, -8, 0.045 * sin(s * 6.3)
		local wide, tall = 1, 1
		if t >= LOOK then
			mood, flap, gy, size, lean = "smile", 0, 0, 8.6, 0
			gx = 1.4
			if t < THINK then
				lean = -0.13 * soft(at(t, LOOK, LOOK + 0.2))
			elseif t < RISE then
				mood, lean = "oh", -0.13 + 0.25 * soft(at(t, THINK, THINK + 0.16))
			else
				-- Up it goes, over her, and down.
				local a = at(t, RISE, SIT)
				mood = if a < 1 then "happy" else "sleep"
				lean = 0
				gx = 1.4 * (1 - soft(a))
				gz = -8 + 13 * soft(a)
				gy = 4.2 * hop(a) + 1.2 * a * (1 - into(at(t, SIT - 0.1, SIT + 0.04)))
				flap = 0.5 * hop(a)
				size = 8.6 - 2.6 * soft(a)
				wide, tall = Ease.squash(t - SIT - 0.02, 0.3)
			end
		elseif s > 0.9 then
			mood = "happy"
		end
		stand(
			state,
			spot(gx, gy - 0.2, gz) * CFrame.Angles(0, 0, lean),
			V(size * wide, size * tall, 0.5),
			mood,
			flap,
			s * 13
		)

		if t > THINK and t < RISE + 0.1 then
			local big = 2.5 * min(pop(t - THINK, 0.8), 1.15) * (1 - into(at(t, RISE - 0.05, RISE + 0.1)))
			state.thought:Put(spot(10.4, 16.6 + 0.2 * sin(t * 4), -5.5), V(big, big, 0.3))
		else
			state.thought:Hide()
		end
		-- Only her head looks out of it.
		if t > SIT + 0.16 then
			local own = pop(t - SIT - 0.16, 0.8)
			x, z, up = 0, 5.9, -2.6 + 3.0 * min(own, 1.1)
			state.skirt:Put(spot(0, 1.2, 7.3), V(4.7, 3.4 * min(own, 1.1), 0.3))
		else
			state.skirt:Hide()
		end
		-- Down, nothing but down.
		if camera and t > SHUT - 0.3 then
			local down = into(at(t, SHUT - 0.3, SHUT - 0.03))
			state.fluff:Put(
				camera.CFrame
					* CFrame.new(0.02 * sin(t * 9), 3.1 * (1 - down) + 0.25, -1.6 / lens)
					* CFrame.Angles(0, pi, 0),
				V(1, 1, 0.2)
			)
		else
			state.fluff:Hide()
		end
		kit:Put(state.spot, spot(0, 3, -1))
	end
	Away.walk(hero, x, up, z, 0)
	state.shade:Put(spot(x, 0.05, z), V(1.5, 1, 1.1))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

local function sound(when: number, name: string): any
	return {
		when,
		function(s)
			s:Sound(name)
		end,
	}
end

piece.rows = {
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
		0.27,
		function(s)
			s:Sound("crack")
			s:Shake(0.25)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "egg.dark", dark)
			s.hero:Pose("clasp")
			s.hero:Face("sleepy")
			s:Sound("snore")
		end,
	},
	{
		ONE,
		function(s)
			s:Sound("tap")
			s:Sound("crack")
			s:Shake(0.25)
			s.hero:Face("surprised")
			s.hero:Pose("stand")
		end,
	},
	{
		TWO,
		function(s)
			s:Sound("tap")
			s:Shake(0.3)
		end,
	},
	{
		TWO + 0.17,
		function(s)
			s:Sound("tap")
			s:Sound("crack")
			s:Shake(0.3)
			s.hero:Face("neutral")
		end,
	},
	{
		BACK - 0.14,
		function(s)
			s.hero:Pose("knock")
			s.hero:Face("smile")
		end,
	},
	sound(BACK, "wood"),
	sound(BACK + 0.15, "wood"),
	{
		BORN - 1,
		function(s)
			s:Sound("rise.hatched")
		end,
	},
	{
		HOLE,
		function(s)
			Away.camera(s, "egg.eye", eye)
			s:Sound("shatter")
			s:Shake(0.5)
			s.state.bits:Burst(12)
			s.hero:Pose("stand")
			s.hero:Face("surprised")
		end,
	},
	{
		WINK,
		function(s)
			s:Sound("squeak")
			s.hero:Face("blink")
		end,
	},
	sound(WINK + 0.13, "surprised"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("cheer")
			s.hero:Face("shout")
			Away.camera(s, "egg.born", born)
			s:Flash(0xFFF3C0, 0.1, 0.4)
			s:Shake(0.9)
			s:Lift(1, 0.15)
			s:Sound("awake.hatched")
			s.state.bits:Burst(26)
			s.state.down:Burst(40)
		end,
	},
	sound(BORN + 0.45, "pop"),
	sound(BORN + 0.57, "pop"),
	{
		NAME,
		function(s)
			Away.title(s, LOOK - NAME - 0.05, 0.4)
			s:Sound("cheer")
			s.hero:Face("laugh")
		end,
	},
	{
		LOOK,
		function(s)
			Away.camera(s, "egg.look", look)
			s:Lift(0, 0.05)
			s.hero:Pose("wave")
			s.hero:Face("smile")
			s:Sound("asks")
		end,
	},
	{
		THINK,
		function(s)
			s:Sound("ding")
			s.hero:Face("neutral")
		end,
	},
	{
		RISE,
		function(s)
			s:Sound("effort")
			s:Sound("flap")
			s.hero:Pose("stand")
			s.hero:Face("surprised")
		end,
	},
	{
		SIT,
		function(s)
			s:Sound("poof")
			s:Sound("bounce")
			s:Shake(0.6)
			s.state.down:Burst(16)
		end,
	},
	{
		SIT + 0.18,
		function(s)
			s:Sound("pop")
			s:Sound("purr")
			s.hero:Face("blink")
		end,
	},
	{
		SIT + 0.42,
		function(s)
			s:Sound("yawn")
			s.hero:Face("happy")
		end,
	},
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("shout", 0.7)
			s:Sound("crack")
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
		end,
	},
}

local function awake(when: number): { any }
	return {
		{
			0,
			function(s)
				s.hero:Face("sleepy")
				s:Sound("tap")
				s:Aura(0)
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("shout", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.hatched")
				s:Shake(0.3)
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

piece.flight = { seconds = 1.6, rows = awake(0.5), budget = { particles = 40, parts = 10, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.72), budget = { particles = 24, parts = 14, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
