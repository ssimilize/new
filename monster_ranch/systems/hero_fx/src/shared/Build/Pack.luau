--!native
--[[
	Pack: small things that stay with her. Each has a place around her, comes after her in its own way and a little too late, and
	behind and below her in the air. What they look like is not known here.

		local pack = Pack.new(kit, { { at = Vector3, air = Vector3, late = 0.05 }, ... }, way)
		                          at = seen from her on the ground (she looks to -Z), air = in the flight, run = when she
		                          runs, if that is another place
		                          way = "hop" ducklings | "glide" over the ground | "float" beside her, at the height of `at`
		pack:Step(dt)             first thing in step
		pack.ones[i]              { place = where its foot is, lift, wide, tall, turn = where it looks, fast }
		pack.shown  0..1          it comes and goes with kit.strength         pack.much   how strong the aura is
		pack.air pack.speed pack.quiet      she flies, how fast she is, she stands still
		pack.here pack.floor pack.look      her place, the height of the ground (or nil), where she looks (angle)
		pack.eye                  from her to who looks, flat, one stud long
]]

type Any = any
local V = Vector3.new
local sin, exp, clamp, atan2, pi = math.sin, math.exp, math.clamp, math.atan2, math.pi
local Ease = require(script.Parent.Ease)

local Pack = {}
Pack.__index = Pack
local HOP = 0.27

local function flat(v: Vector3): Vector3
	return V(v.X, 0, v.Z)
end

function Pack.yaw(v: Vector3): number
	return atan2(-v.X, -v.Z)
end

function Pack.turn(from: number, to: number, share: number): number
	local d = (to - from + pi) % (2 * pi) - pi
	return from + d * share
end

function Pack.new(kit: Any, rows: { Any }, way: string?): Any
	local self: Any = setmetatable({
		kit = kit,
		kind = way or "hop",
		ones = {},
		shown = 0,
		much = 0,
		time = 0,
		speed = 0,
		air = false,
		quiet = true,
		way = Vector3.zero,
		_turn = 0,
	}, Pack)
	for i, row in rows do
		self.ones[i] = {
			row = row,
			hop = 1,
			since = 9,
			rest = 0.6 + i * 1.3,
			lift = 0,
			wide = 1,
			tall = 1,
			turn = 0,
			fast = Vector3.zero,
		}
	end
	return self
end

function Pack:Step(dt: number)
	local kit = self.kit
	local hero = kit.hero
	local feet = hero:Feet()
	self.time += dt
	local t = self.time
	self.much = clamp(kit.strength * 1.6, 0, 1)
	self.shown += ((if kit.strength > 0.04 then 1 else 0) - self.shown) * (1 - exp(-dt * 8))

	local here = feet.Position
	local floor = hero.Floor
	local high = if floor then here.Y - floor else 99
	local air = high > 1.1
	local last = self._last or here
	local way = (here - last) / math.max(dt, 1e-3)
	self._last = here
	if way.Magnitude > 400 then
		way = Vector3.zero
	end
	self.way = self.way:Lerp(way, 1 - exp(-dt * 10))
	local speed = flat(self.way).Magnitude
	local look = Pack.yaw(feet.LookVector)
	self._turn = Pack.turn(self._turn, look, 1 - exp(-dt * 5))
	local ground = if air then here.Y else floor or here.Y
	local frame = CFrame.new(here.X, ground, here.Z) * CFrame.Angles(0, if air then look else self._turn, 0)
	self.air, self.speed, self.here, self.floor, self.look = air, speed, here, floor, look
	self.quiet = speed < 2.5 and not air
	local eye = flat(kit:Facing(here).LookVector)
	self.eye = if eye.Magnitude > 0.05 then eye.Unit else V(0, 0, 1)

	for i, one in self.ones do
		local row = one.row
		local want = (frame * CFrame.new(
			if air then row.air elseif row.run and speed > 4 then row.run else row.at
		)).Position
		if air or self.kind == "float" then
			want += V(sin(t * 1.7 + i * 1.9) * 0.14, sin(t * 2.3 + i * 2.4) * 0.2, 0)
		end
		local place = one.place or want
		local before = place
		local far = (want - place).Magnitude
		if far > 16 then
			place, one.since, one.hop, before = want, 9, 1, want
		end
		one.lift, one.wide, one.tall = 0, 1, 1
		if air or self.kind ~= "hop" then
			local quick = if air then 13 - i elseif self.kind == "glide" then 8 - i * 0.6 else 9 - i * 0.5
			place = place:Lerp(want, 1 - exp(-dt * math.max(quick, 3)))
			one.hop, one.since = 1, 9
			one.tall = 1 + 0.05 * sin(t * 6 + i)
			one.wide = 2 - one.tall
		elseif one.hop < 1 then
			one.hop = math.min(1, one.hop + dt / HOP)
			-- It aims at where its place will be, not at where it was.
			local goal = one.goal + flat(self.way) * (HOP * one.hop * 0.55)
			place = one.from:Lerp(goal, one.hop)
			one.lift = Ease.hop(one.hop) * (0.42 + 0.03 * speed)
			one.tall = 1 + 0.2 * sin(one.hop * pi)
			one.wide = 1 / math.sqrt(one.tall)
			if one.hop >= 1 then
				one.since, one.rest = 0, 1.4 + (i * 0.73 + t) % 2.4
			end
		else
			one.since += dt
			one.rest -= dt
			one.wide, one.tall = Ease.squash(one.since, 0.42)
			-- It crouches before it jumps.
			if far > 0.45 and one.since > 0.04 + (row.late or 0) then
				one.hop, one.from = 0, place
				local reach = math.min(far, math.max(1.3, far * 0.85))
				one.goal = place + (want - place).Unit * reach
			elseif one.rest < 0 and self.quiet and not self.calm then
				one.hop, one.from, one.goal = 0, place, want
			else
				one.tall *= 1 + 0.03 * sin(t * 3.1 + i * 2)
			end
		end
		one.place = place
		one.fast = one.fast:Lerp((place - before) / math.max(dt, 1e-3), 1 - exp(-dt * 9))
		-- Standing they look at whoever looks at them, on the way where they go.
		local to = if air or speed > 3 then look else Pack.yaw(self.eye) + (row.turn or 0)
		one.turn = Pack.turn(one.turn, to, 1 - exp(-dt * 9))
	end
end

return Pack
