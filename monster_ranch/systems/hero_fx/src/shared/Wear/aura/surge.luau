--!native
--[[
	Little Lights: five small candles with faces live around her. They stand about her in a loose ring, hop after her like
	ducklings when she walks and float along behind her in the air. Now and then one of them is blown out; its neighbour leans
	over and lights it again. Under her lies the wax that melts where she stands.
]]
local Build = script.Parent.Parent.Parent.Build
local Candle = require(Build.Candle)
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, rad, exp, clamp = math.sin, math.rad, math.exp, math.clamp
local atan2 = math.atan2

-- Where each has its place, seen from her (she looks along -Z): the small ones in front, nobody before her legs. In the air
-- they fly behind and below her, never where she is going.
local ROWS = {
	{ at = V(-1.75, 0, -0.95), air = V(-1.5, 0.5, 1.5), tall = 0.92, kind = 1, late = 0 },
	{ at = V(1.8, 0, -0.7), air = V(1.7, 0.9, 1.3), tall = 1.12, kind = 2, late = 0.05 },
	{ at = V(2.15, 0, 0.75), air = V(0.7, 0.1, 2.3), tall = 0.8, kind = 3, late = 0.09 },
	{ at = V(-2.2, 0, 0.6), air = V(-2.1, 1.5, 1.9), tall = 1.2, kind = 2, late = 0.12 },
	{ at = V(-1.02, 0, -1.75), air = V(-0.5, 1.2, 2.7), tall = 0.68, kind = 3, late = 0.03 },
}
local NEXT = { 5, 3, 2, 1, 1 } -- who lights whom again: the nearest

local HOP = 0.27
local ROUND = { cycle = 9, blown = 0.5, lean = 2.0, lit = 2.45, glad = 3.7 }

local function flat(v: Vector3): Vector3
	return V(v.X, 0, v.Z)
end

local function yaw(v: Vector3): number
	return atan2(-v.X, -v.Z)
end

local function turnTo(from: number, to: number, share: number): number
	local d = (to - from + math.pi) % (2 * math.pi) - math.pi
	return from + d * share
end

return {
	id = "surge",
	slot = "aura",
	name = "Little Lights",
	line = "Five candles hop after you and light each other again.",
	set = "surge",
	tier = 2,
	channels = { "second", "main", "tip", "accent", "glow", "metal" },
	budget = { particles = 26, parts = 30, lights = 1 },
	start = function(kit)
		local state: any = { ones = {}, shown = 0, round = 3.2, turn = 0, wax = 0.4 }
		local count = if kit.own then 5 else 3
		for i = 1, count do
			local row = ROWS[i]
			state.ones[i] = {
				row = row,
				body = Candle.body(kit, row.kind),
				face = Candle.face(kit, "calm", row.kind == 2),
				flame = Toon.flip(kit, { Candle.flame(kit, 1), Candle.flame(kit, -1) }),
				hop = 1,
				lit = 1,
				since = 9,
				lean = Vector3.zero,
				rest = 0.6 + i * 1.3,
			}
		end
		state.oh = { Candle.face(kit, "oh"), Candle.face(kit, "oh", true) }
		state.joy = {
			Candle.face(kit, "joy"),
			Candle.face(kit, "joy", true),
			Candle.face(kit, "joy"),
			Candle.face(kit, "joy", true),
		}
		state.puff = Candle.puff(kit)
		state.pool = Candle.pool(kit)
		state.low = kit:Point()
		state.spot = kit:Point()
		state.spot.Size = V(2.4, 0.3, 2.4)
		state.sparks = kit:Spray(state.spot, {
			sprite = "spark",
			rate = 5,
			life = { 1.1, 1.9 },
			speed = { 1, 2.4 },
			size = { { 0, 0 }, { 0.2, 0.26 }, { 0.7, 0.18 }, { 1, 0 } },
			colour = { kit.colours.glow, kit.colours.tip },
			from = "up",
			spread = 16,
			gravity = -1,
			glow = 0.6,
		})
		state.pops = kit:Spray(state.spot, {
			sprite = "spark",
			n = 8,
			life = { 0.25, 0.5 },
			speed = { 2, 5 },
			size = { { 0, 0.32 }, { 1, 0 } },
			colour = { 0xFFFFFF, kit.colours.glow },
			drag = 3,
			glow = 0.8,
		})
		state.light = kit:Light(
			state.low,
			{ range = 9, strength = 0, colour = kit.mix(kit.colours.glow, 0xFFFFFF, 0.25) }
		)
		return state
	end,
	step = function(state, dt)
		local kit = state.kit
		local hero, t = kit.hero, kit.time
		local feet = hero:Feet()
		local much = clamp(kit.strength * 1.6, 0, 1)
		state.shown += ((if kit.strength > 0.04 then 1 else 0) - state.shown) * (1 - exp(-dt * 8))
		local shown = state.shown

		-- How she moves, and whether there is ground.
		local here = feet.Position
		local floor = hero.Floor
		local high = if floor then here.Y - floor else 99
		local air = high > 1.1
		state.last = state.last or here
		local way = (here - state.last) / math.max(dt, 1e-3)
		state.last = here
		if way.Magnitude > 400 then
			way = Vector3.zero
		end
		state.way = (state.way or Vector3.zero):Lerp(way, 1 - exp(-dt * 10))
		local speed = flat(state.way).Magnitude
		local look = yaw(feet.LookVector)
		state.turn = turnTo(state.turn, look, 1 - exp(-dt * 5))
		local frame = CFrame.new(here.X, if air then here.Y else floor or here.Y, here.Z)
			* CFrame.Angles(0, if air then look else state.turn, 0)
		local eye = kit:Facing(here).LookVector

		-- The small play: out, oh, lit again, glad.
		local count = #state.ones
		if shown > 0.8 then
			state.round += dt
		end
		local cycle = ROUND.cycle * (if kit.own then 1 else 1.6)
		local r = state.round % cycle
		local out = math.floor(state.round / cycle) * 2 % count + 1
		local helper = NEXT[out]
		if helper > count then
			helper = out % count + 1
		end
		local quiet = speed < 2.5 and not air

		for i, one in state.ones do
			local row = one.row
			local want = (frame * CFrame.new(if air then row.air else row.at)).Position
			if air then
				want += V(sin(t * 1.7 + i * 1.9) * 0.14, sin(t * 2.3 + i * 2.4) * 0.2, 0)
			end
			local place = one.place or want
			local far = (want - place).Magnitude
			if far > 16 then
				place, one.since, one.hop = want, 9, 1
			end
			local lift, wide, tall = 0, 1, 1
			if air then
				place = place:Lerp(want, 1 - exp(-dt * (13 - i)))
				one.hop, one.since = 1, 9
				tall = 1 + 0.05 * sin(t * 6 + i)
				wide = 2 - tall
			elseif one.hop < 1 then
				one.hop = math.min(1, one.hop + dt / HOP)
				-- It aims at where its place will be, not at where it was.
				local goal = one.goal + flat(state.way) * (HOP * one.hop * 0.55)
				place = one.from:Lerp(goal, one.hop)
				lift = Ease.hop(one.hop) * (0.42 + 0.03 * speed)
				tall = 1 + 0.2 * sin(one.hop * math.pi)
				wide = 1 / math.sqrt(tall)
				if one.hop >= 1 then
					one.since, one.rest = 0, 1.4 + (i * 0.73 + t) % 2.4
				end
			else
				one.since += dt
				one.rest -= dt
				wide, tall = Ease.squash(one.since, 0.42)
				-- It crouches before it jumps.
				if far > 0.45 and one.since > 0.04 + row.late then
					one.hop, one.from = 0, place
					local reach = math.min(far, math.max(1.3, far * 0.85))
					one.goal = place + (want - place).Unit * reach
				elseif one.rest < 0 and quiet then
					one.hop, one.from, one.goal = 0, place, want
				else
					tall *= 1 + 0.03 * sin(t * 3.1 + i * 2)
				end
			end
			one.place = place

			-- Standing they look at whoever looks at them, on the way where they go.
			local to = if air or speed > 3 then look else yaw(eye) + rad(({ -16, 12, 6, -8, -4 })[i])
			one.turn = turnTo(one.turn or to, to, 1 - exp(-dt * 9))
			local lean = CFrame.new()
			local mood, lit = "calm", true
			if i == out then
				if r > ROUND.blown and r < ROUND.lit then
					mood, lit = "oh", false
				elseif r >= ROUND.lit and r < ROUND.glad then
					mood = "joy"
				end
			elseif i == helper and quiet and r > ROUND.lean and r < ROUND.glad then
				local other = state.ones[out]
				if r < ROUND.lit + 0.25 and other.place then
					-- Over to the other, flame to wick.
					local over = Ease.soft(Ease.bump(r, ROUND.lean, ROUND.lit + 0.25, 0.22))
					local side = flat(other.place - place)
					if side.Magnitude > 0.1 then
						local axis = V(0, 1, 0):Cross(side.Unit)
						lean = CFrame.new(side.Unit * over * math.min(0.5, side.Magnitude * 0.35))
							* CFrame.fromAxisAngle(axis, rad(38) * over)
					end
				else
					mood = "joy"
				end
			end

			local size = row.tall * shown * (0.35 + 0.65 * much)
			local stand = CFrame.new(place + V(0, lift + 0.02, 0)) * lean
			if not air then
				-- They rock a little from foot to foot.
				stand *= CFrame.Angles(0, 0, rad(4) * sin(t * 2.6 + i * 1.3))
			end
			local body = stand * CFrame.Angles(0, one.turn, 0)
			local scale = V(size * wide, size * tall, size * wide)
			one.body:Put(body, scale)
			local plum = if row.kind == 2 then 1 else 0
			local special = if mood == "oh"
				then state.oh[1 + plum]
				elseif mood == "joy" then state.joy[(if i == out then 1 else 3) + plum]
				else nil
			if special then
				one.face:Hide()
				special:Put(body, scale)
				special.used = t
			else
				one.face:Put(body, scale)
			end

			-- The flame lies against the wind of its own way.
			local wick = (body * CFrame.new(Candle.WICK * scale)).Position
			one.lit += ((if lit then 1 else 0) - one.lit) * (1 - exp(-dt * (if lit then 16 else 30)))
			local pull = (one.seen or wick) - wick
			one.seen = wick
			one.lean = one.lean:Lerp(pull / math.max(dt, 1e-3) * 0.075, 1 - exp(-dt * 9))
			local up = V(0, 1, 0)
				+ V(clamp(one.lean.X, -1.4, 1.4), clamp(one.lean.Y, -0.45, 0.3), clamp(one.lean.Z, -1.4, 1.4))
			if one.lit > 0.03 then
				local beat = t * 5.5 + i * 0.37
				local tip = 0.82 * size * one.lit * (1 + 0.09 * sin(beat * 4.1) + 0.12 * sin(t * 3.3 + i))
				if i == helper and r > ROUND.lit and r < ROUND.lit + 0.4 then
					tip *= 1.25
				end
				local fire = Toon.upright(kit, wick, up) * CFrame.new(0, -0.05 * size, 0)
				one.flame:Show(
					1 + math.floor(beat) % 2,
					fire,
					V(tip * 0.92, tip * (0.9 + 0.12 * up.Magnitude), tip)
				)
			else
				one.flame:Hide()
			end
			if i == out then
				state.wick, state.outSize = wick, size
			end
		end
		for _, set in { state.oh, state.joy } do
			for _, thing in set do
				if thing.used ~= t then
					thing:Hide()
				end
			end
		end

		-- The curl of smoke, and the sparks when it burns again.
		if r > ROUND.blown and r < ROUND.blown + 1.3 and state.wick and shown > 0.5 then
			local s = (r - ROUND.blown) / 1.3
			local tall = 1.05 * Ease.out(math.min(1, s * 2.2)) * (1 - Ease.into(s))
			local thin = (1 - Ease.into(s)) * state.outSize
			state.puff:Put(
				kit:Facing(state.wick + V(0, 0.25 + s * 0.7, 0)),
				V(thin * (0.8 + 0.3 * s), tall * state.outSize * 1.1, 1)
			)
		else
			state.puff:Hide()
		end
		if r >= ROUND.lit and (state.before or r) < ROUND.lit and state.wick then
			state.burst = state.wick
		end
		state.before = r

		-- Wax gathers where she stands and stays behind when she goes.
		local pool = if air or speed > 2 then 0.35 else 1
		state.wax += (pool - state.wax) * (1 - exp(-dt * (if pool > state.wax then 0.9 else 6)))
		if air or shown < 0.05 then
			state.pool:Hide()
		else
			local wide = 1.42 * state.wax * shown * (0.3 + 0.7 * much)
			state.pool:Put(
				CFrame.new(here.X, floor + 0.02, here.Z) * CFrame.Angles(0, state.turn * 0.4, 0),
				V(wide, 1, wide)
			)
		end
		if state.burst then
			kit:Put(state.spot, CFrame.new(state.burst))
			state.pops:Burst(6)
			state.burst = nil
		else
			kit:Put(state.spot, CFrame.new(here + V(0, 0.8, 0)))
		end
		state.sparks:Rate(much * shown)
		kit:Put(state.low, feet * CFrame.new(0, 0.9, -1.6))
		state.light.Brightness = (0.8 + 0.12 * sin(t * 7) * sin(t * 4.3)) * much * shown
	end,
}
