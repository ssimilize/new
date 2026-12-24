--!native
--[[
	It Won't Stay Put: the ink she got up from has come along. It lies at her feet and quivers, a bump wanders in it, and somebody
	climbs out who was drawn with one line: a snail in a hurry, a dog, a bird with the legs of somebody else, a fish in boots. Each
	runs once round her and jumps back in; the puddle swallows, and spits out a drop. The drop looks about and hops home.
	When she runs they all run after her. In the air the puddle pulls itself together and is one fat drop that flies.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Inkwell = require(Build.Inkwell)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, floor, sqrt, pi = math.sin, math.cos, math.exp, math.floor, math.sqrt, math.pi
local at, soft, into, pop, hop = Ease.at, Ease.soft, Ease.into, Ease.pop, Ease.hop

-- Where each goes when she runs and when she flies; steps a second, how high it hops, how it sways, how large it is.
local ROWS = {
	{
		kind = "dog",
		run = V(-2.5, 0, 1.9),
		air = V(-3.4, 0.7, 2.4),
		pace = 9,
		hop = 0.26,
		sway = 0.1,
		size = 0.98,
	},
	{
		kind = "fish",
		run = V(2.7, 0, 1.6),
		air = V(3.4, 1.1, 2.0),
		pace = 7,
		hop = 0.1,
		sway = 0.2,
		size = 0.98,
	},
	{
		kind = "bird",
		run = V(-1.2, 0, 4.1),
		air = V(-2.3, -1.9, 3.6),
		pace = 6,
		hop = 0.14,
		sway = 0.07,
		size = 0.94,
	},
	{
		kind = "snail",
		run = V(1.9, 0, 4.1),
		air = V(2.6, -1.7, 3.2),
		pace = 12,
		hop = 0.05,
		sway = 0.05,
		size = 0.98,
	},
}
local PUDDLE = { at = V(0, 0, 0), run = V(0, 0, 1.5), air = V(0.1, -0.6, 4.0) }

-- One of them, from the bump to the drop that is spat out.
local LATE, UP, OFF, BACK, IN, SPIT, DOWN, HOME, GONE = 2.6, 0.32, 0.72, 5.0, 5.42, 5.75, 6.35, 6.6, 7.0
local WIDE, FAR = 2.15, 3.2
local FIRST, ROUND = -0.85, 2 * pi + 0.35

return {
	id = "stillwet",
	slot = "aura",
	name = "It Won't Stay Put",
	line = "Somebody climbs out of the puddle, runs once round you and jumps back in.",
	set = "stillwet",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 14, parts = 24, lights = 0 },
	start = function(kit)
		local state: any = { ones = {}, busy = 0, kick = 9 }
		local rows = { PUDDLE }
		for i = 1, if kit.own then 4 else 2 do
			local row = ROWS[i]
			rows[i + 1] = { at = PUDDLE.at, run = row.run, air = row.air }
			state.ones[i] = { row = row, flip = Inkwell.runner(kit, row.kind), size = 0, way = 1 }
			Toon.rest()
		end
		state.round = LATE * (if kit.own then 4 else 3)
		state.pack = Pack.new(kit, rows, "glide")
		state.puddle, state.under = Inkwell.puddle(kit, 1), Inkwell.puddle(kit, 2)
		state.bump, state.crown = Inkwell.bump(kit), Inkwell.crown(kit)
		state.drop, state.fat = Inkwell.drop(kit, "open"), Inkwell.drop(kit, "oh")
		state.spot = kit:Point()
		state.spot.Size = V(0.8, 0.1, 0.8)
		state.flecks = kit:Spray(state.spot, {
			sprite = "drop",
			n = 7,
			life = { 0.4, 0.7 },
			speed = { 5, 9 },
			size = { { 0, 0.3 }, { 0.7, 0.24 }, { 1, 0 } },
			colour = { kit.colours.second, kit.colours.glow },
			from = "up",
			spread = 38,
			gravity = 24,
			glow = 0,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t = kit.time
		local size0 = pack.shown * (0.45 + 0.55 * pack.much)
		local air = pack.air
		local run = air or pack.speed > 4
		state.busy += ((if run then 1 else 0) - state.busy) * (1 - exp(-dt * 5))
		local busy = state.busy
		local out = pack.eye
		local right = V(0, 1, 0):Cross(out)
		local lies = pack.ones[1].place
		local ground = V(lies.X, (pack.floor or pack.here.Y) + 0.02, lies.Z)
		state.kick += dt
		local function spot(a: number, far: number, up: number): Vector3
			return ground + right * (sin(a) * far) + out * (cos(a) * far) + V(0, up, 0)
		end

		local bump, splash, spat = nil, nil, nil
		for i, one in state.ones do
			local row = one.row
			local r = (t + (i - 1) * LATE) % state.round
			if r < (one.last or 0) then
				one.sank = false
			end
			one.last = r
			local mine = pack.ones[i + 1].place
			local s = at(r, OFF, BACK)
			-- It starts at a run, and is a little out of breath at the end.
			local a = FIRST + ROUND * (s + 0.05 * sin(s * 2 * pi))
			local far = WIDE * 0.72 + (FAR - WIDE * 0.72) * soft(at(s, 0, 0.16))
			local place, turn, tall, there = spot(a, far, 0), 0, 1, 0
			local along = cos(a)
			local paces = t * row.pace
			local lift = row.hop * math.abs(sin(paces * pi / 2))
			turn = row.sway * sin(paces * pi)
			if r < OFF then
				if r > UP then
					there = pop(r - UP, 0.8)
					lift = 0.75 * hop(at(r, UP, OFF))
				end
				if r > 0.02 and busy < 0.5 then
					local grown = pop(r, 0.7) * (1 - into(at(r, UP + 0.05, OFF)))
					bump = { spot(FIRST, WIDE * 0.72, 0), grown }
				end
			elseif r < BACK then
				there = 1
			elseif r < IN then
				-- Head first.
				local j = at(r, BACK, IN)
				place = spot(a, far, 0):Lerp(spot(FIRST + ROUND, WIDE * 0.35, 0), j)
				lift = 1.5 * hop(j * 0.93 + 0.02)
				turn = -1.9 * soft(j)
				there = 1 - 0.55 * into(j)
			elseif busy < 0.5 then
				local since = r - IN
				if since < 0.4 then
					splash = { spot(FIRST + ROUND, WIDE * 0.35, 0), since }
				end
				if not one.sank and since < 0.2 then
					one.sank, state.kick = true, 0
					kit:Put(state.spot, CFrame.new(spot(FIRST + ROUND, WIDE * 0.35, 0.2)))
					state.flecks:Burst(7)
				end
				if r > SPIT and r < GONE then
					spat = r
				end
			end
			if busy > 0.02 then
				local beat = pack.ones[i + 1]
				local with = mine + V(0, if air then 0.25 * sin(t * 2.4 + i * 2) else 0, 0)
				place = place:Lerp(with, soft(busy))
				if busy > 0.5 then
					along = beat.fast:Dot(right)
					there = 1
					lift = row.hop * math.abs(sin(paces * pi / 2)) * (if air then 0.4 else 1.5)
					turn = row.sway * sin(paces * pi)
				end
			end
			one.size += (there - one.size) * (1 - exp(-dt * 24))
			-- It turns round on its heel; whoever goes away from us is still seen from the side.
			if math.abs(along) > 0.12 * (1 + 8 * busy) then
				one.want = if along > 0 then 1 else -1
			end
			one.way += ((one.want or 1) - one.way) * (1 - exp(-dt * 13))
			local size = one.size * size0 * row.size
			if size < 0.04 then
				one.flip:Hide()
			else
				local w = math.clamp(one.way, -1, 1)
				local x = -(right * w + out * sqrt(math.max(0, 1 - w * w)))
				local y = V(0, 1, 0)
				tall = 1 + 0.07 * sin(paces * pi)
				one.flip:Show(
					floor(paces) % 2 + 1,
					CFrame.fromMatrix(place + V(0, lift * size0, 0), x, y, x:Cross(y))
						* CFrame.Angles(0, 0, -turn),
					V(size / sqrt(tall), size * tall, 0.3)
				)
			end
		end

		-- The puddle. It never lies still, and it shakes when somebody has jumped into it.
		local lying = size0 * (1 - soft(at(busy, 0.1, 0.9)) * (if air then 1 else 0.3))
		local shake = 0.2 * exp(-state.kick * 4) * cos(state.kick * 17)
		local quiver = 0.035 * sin(t * 6.1) + 0.03 * sin(t * 9.7)
		if lying > 0.05 and pack.floor then
			local flat = CFrame.fromMatrix(ground, -right, V(0, 1, 0), (-right):Cross(V(0, 1, 0)))
			state.under:Put(
				flat * CFrame.Angles(0, 0.5 * sin(t * 0.8), 0),
				V(WIDE * (1.02 - quiver - shake), 1, WIDE * (0.96 + quiver + shake)) * lying
			)
			state.puddle:Put(
				flat * CFrame.new(0, 0.035, 0),
				V(WIDE * (1 + quiver + shake), 1, WIDE * (0.92 - quiver - shake)) * lying
			)
		else
			state.under:Hide()
			state.puddle:Hide()
		end
		if bump and bump[2] > 0.04 then
			local tall = bump[2] * size0
			state.bump:Put(
				Toon.upright(kit, bump[1]) * CFrame.Angles(0, 0, 0.1 * sin(t * 23)),
				V(0.95 * size0 * (1.15 - 0.2 * bump[2]), 0.95 * tall, 0.3)
			)
		else
			state.bump:Hide()
		end
		if splash then
			local step = floor(splash[2] / 0.13) + 1
			state.crown:Show(
				math.min(step, 3),
				Toon.upright(kit, splash[1]),
				Inkwell.size(0.85 * size0, (if step == 3 then 0.75 else 0.85) * size0)
			)
		else
			state.crown:Hide()
		end

		-- What the puddle did not like. In the air it is the puddle itself.
		if spat then
			local fly, back = at(spat, SPIT, DOWN), at(spat, HOME, GONE)
			local x = 0.9 + 1.7 * fly - 1.7 * back
			local up = 2.6 * hop(fly) + 0.9 * hop(back) + 0.36
			local wide, tall = Ease.squash(spat - DOWN, 0.5)
			local size = 0.6 * size0 * math.min(1, 6 * fly) * (1 - into(at(back, 0.6, 1)))
			local turn = if fly < 1 then 0.5 * cos(fly * pi) else 0
			state.drop:Put(
				Toon.upright(
					kit,
					ground + right * x + out * 1.35 + V(0, up * (if fly < 1 or back > 0 then 1 else tall), 0)
				) * CFrame.Angles(0, 0, turn),
				V(size * wide, size * tall, 0.3)
			)
		else
			state.drop:Hide()
		end
		if air and busy > 0.3 then
			local beat = 0.09 * sin(t * 11)
			local size = 1.15 * size0 * soft(at(busy, 0.3, 0.9))
			state.fat:Put(
				Toon.upright(kit, lies + V(0, 0.3 * sin(t * 1.9), 0), pack.way + V(0, 6, 0)),
				V(size * (1 + beat), size * (1 - beat), 0.3)
			)
		else
			state.fat:Hide()
		end
	end,
}
