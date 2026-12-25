--[[
	Flock: what lies and sits in the way of a hill. Geese, bales, snails and sunflowers beside her path; when her foot comes down
	near them they fly aside, turn over, land, and shake themselves. Nobody is hurt: they are ink.

		local flock = Flock.new(ctx, parent, rows, height)      rows of ROWS; height(x, z) -> studs
		flock:Step(dt, x, z, speed, tall?)       where she is; tall = her studs when she is smaller than a hill: then the eye hangs close behind
		                                  her, and whatever sits there gets up at once (it stood in the belly of a duck, first play in Studio)
		flock:Pull(point, power)          a wind to there: what is light is dragged off and swallowed. power 0 = none
		flock:Stamp(x, z, reach)          a bump: whatever is that near hops
		flock.Swallowed                   how many are gone
		flock:Destroy()
]]

local Thing = require(script.Parent.Thing)

local Flock = {}
Flock.__index = Flock

-- share of the way, studs beside it (right is positive), scale; `light` ones the vacuum takes; voice when they fly
Flock.KINDS = {
	goose = { name = "toon/goose", reach = 46, up = 62, light = true, voice = "honk", hop = 1 },
	bale = { name = "toon/bale", reach = 34, up = 48, light = true, voice = "pop", spin = 2 },
	sheep = { name = "toon/sheep", reach = 48, up = 52, light = true, voice = "squeak", hop = 0.6 },
	duck = { name = "toon/duck", reach = 60, up = 40, light = true, voice = "squeak" },
	flower = { name = "toon/sunflower", reach = 30, up = 0, bends = true },
	snail = { name = "toon/snail", reach = 30, up = 34, light = true, voice = "bubble" },
}

local GRAVITY = 88
local sin, cos, rad, clamp, max, exp = math.sin, math.cos, math.rad, math.clamp, math.max, math.exp

function Flock.new(ctx: any, parent: Instance, rows: { any }, height: (number, number) -> number): any
	local self =
		setmetatable({ ctx = ctx, list = {}, height = height, time = 0, Swallowed = 0 }, Flock) :: any
	for i, row in rows do
		local kind = Flock.KINDS[row.kind]
		local y = height(row.x, row.z)
		table.insert(self.list, {
			kind = kind,
			thing = Thing.new(ctx.World.Kit, kind.name, parent, { shadow = true }),
			at = Vector3.new(row.x, y, row.z),
			go = Vector3.zero,
			scale = row.scale or 1,
			big = row.scale or 1,
			yaw = (i * 2.399) % (math.pi * 2),
			roll = 0,
			tilt = 0,
			bend = 0,
			state = "sits",
			phase = i * 1.7,
			late = 0,
		})
	end
	return self
end

function Flock:Pull(point: Vector3?, power: number)
	self.to, self.power = point, power
end

function Flock:Stamp(x: number, z: number, reach: number)
	for _, one in self.list do
		if one.state == "sits" and not one.kind.bends then
			local far = math.sqrt((one.at.X - x) ^ 2 + (one.at.Z - z) ^ 2)
			if far < reach then
				one.state = "flies"
				one.go = Vector3.new(0, 26 * (1 - far / reach) + 8, 0)
				one.spin = 0
			end
		end
	end
end

-- So near a smaller one nothing sits: the seat of the eye behind her (by her height), and half of the thing itself.
local SEAT, HALF = 14, 5

function Flock:Step(dt: number, x: number, z: number, speed: number, tall: number?)
	self.time += dt
	local t = self.time
	local Sound = self.ctx.Stage.Sound
	local loud = 0
	for _, one in self.list do
		local kind = one.kind
		if one.state == "gone" then
			continue
		end
		local dx, dz = one.at.X - x, one.at.Z - z
		local far = math.sqrt(dx * dx + dz * dz)
		if kind.bends then
			-- Flowers bow before her and look after her.
			local want = clamp(1 - far / (kind.reach * 2.2), 0, 1) * clamp(speed / 30, 0, 1)
			one.bend += (want - one.bend) * (1 - exp(-dt * 5))
			one.yaw = if far < 90 then math.atan2(dx, dz) else one.yaw
		elseif
			if tall
				then one.state ~= "flies" and one.state ~= "swallowed" and far < SEAT + 1.2 * tall + HALF * one.big
				else one.state == "sits" and speed > 8 and far < kind.reach
		then
			one.state = "flies"
			local out = Vector3.new(dx, 0, dz)
			out = if out.Magnitude > 0.1 then out.Unit else Vector3.xAxis
			one.go = out * (26 + speed * 0.75)
				+ Vector3.new(0, kind.up * (0.85 + 0.3 * sin(one.phase * 7)), 0)
			one.spin = (kind.spin or 1) * (6 + 3 * sin(one.phase * 3))
			one.squash = 1
			loud += 1
			if loud < 3 then
				Sound:Play(kind.voice, { at = one.at, pitch = 0.9 + 0.3 * math.abs(sin(one.phase)) })
				self.ctx.Stage.Fx:Burst(
					if kind.voice == "honk" then "feathers" else "dust",
					one.at + Vector3.new(0, 3, 0),
					{ size = 2.4 }
				)
			end
		end
		if self.to and (self.power or 0) > 0 and kind.light and one.state ~= "swallowed" then
			local way = self.to - one.at
			local near = way.Magnitude
			if near < 150 * self.power then
				one.state = "swallowed"
				one.from, one.goes = one.at, 0
				one.long = 0.35 + near / 150 + 0.25 * math.abs(sin(one.phase))
			end
		end
		if one.state == "swallowed" then
			one.goes += dt / one.long
			local k = clamp(one.goes, 0, 1)
			local e = k * k
			one.at = one.from:Lerp(self.to or one.from, e)
				+ Vector3.new(sin(k * 9 + one.phase) * 5 * (1 - k), sin(k * math.pi) * 9, 0)
			one.scale = one.big * (1 - 0.86 * e)
			one.tilt += dt * 11
			if k >= 1 then
				one.state = "gone"
				one.thing:Show(false)
				self.Swallowed += 1
				Sound:Play("pop", { at = one.at, pitch = 1 + 0.08 * (self.Swallowed % 6), volume = 0.7 })
				continue
			end
		elseif one.state == "flies" then
			one.go -= Vector3.new(0, GRAVITY * dt, 0)
			one.at += one.go * dt
			one.tilt += one.spin * dt
			local ground = self.height(one.at.X, one.at.Z)
			if one.at.Y <= ground and one.go.Y < 0 then
				if one.go.Y < -26 and kind.spin then -- a bale hops on
					one.go = Vector3.new(one.go.X * 0.5, -one.go.Y * 0.42, one.go.Z * 0.5)
				else
					one.state, one.late = "shakes", t
				end
				one.at = Vector3.new(one.at.X, ground, one.at.Z)
				one.squash = 1
			end
		end
		one.squash = max(0, (one.squash or 0) - dt * 3.2)
		local wob = one.squash * sin(one.squash * 14) * 0.28
		local shake = if one.state == "shakes" then max(0, 1 - (t - one.late)) else 0
		if one.state == "shakes" then
			one.tilt *= exp(-dt * 12)
			if t - one.late > 1.1 then
				one.state, one.tilt = "sits", 0
			end
		end
		local hop = if one.state == "sits" and kind.hop
			then max(0, sin(t * 3.1 + one.phase)) * 0.35 * kind.hop
			else 0
		one.thing:At(
			CFrame.new(one.at.X, one.at.Y + hop, one.at.Z)
				* CFrame.Angles(0, one.yaw + sin(t * 34) * shake * 0.3, 0)
				* CFrame.Angles(
					one.tilt + rad(58) * one.bend,
					0,
					sin(t * 1.9 + one.phase) * 0.03 + cos(t * 30) * shake * 0.14
				),
			one.scale,
			Vector3.new(1 - wob * 0.5, 1 + wob, 1 - wob * 0.5)
		)
	end
end

function Flock:Destroy()
	for _, one in self.list do
		one.thing:Destroy()
	end
	table.clear(self.list)
end

return Flock
