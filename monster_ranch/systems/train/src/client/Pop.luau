--[[
	Pop: the third hiccup. He swells, every window rattles, and then it all comes out again: houses fly home over the meadow and land, plop, plop,
	plop; the train is a toy; the Baron pumps himself away on a slipper with wheels, and his hat does not come after him in time.

		Pop.new(rolling, see)     pop:Step(dt, see, now)     pop:Crew(dt)     pop:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Train.Config)
local Ease = require(ReplicatedStorage.Packages.Ease)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local POP = Config.POP
local TOY = 0.13

local Pop = {}
Pop.__index = Pop

function Pop.new(rolling: any, see: any): any
	local self = setmetatable({ of = rolling, ctx = rolling.ctx, homes = {}, order = {}, t = 0 }, Pop) :: any
	for key in see.got do
		table.insert(self.order, key)
	end
	table.sort(self.order, function(a, b)
		return see.got[a] < see.got[b]
	end)
	self.car = self.ctx:Get("Folk"):Thing("train/handcar", rolling.folder, { shadow = true })
	self.car:Show(false)
	self.patch = self.ctx:Get("Folk"):Thing("train/patch", rolling.folder)
	self.patch:Show(false)
	return self
end

function Pop:_bang(at: Vector3)
	local Stage = self.ctx.Stage
	Stage.Sound:Play("burp", { at = at, pitch = 0.6, volume = 1.5 })
	Stage.Sound:Play("bang", { at = at, pitch = 0.9 })
	Stage.Sound:Play("deflate", { at = at, pitch = 1.1, delay = 0.25 })
	Stage.Fx:Burst("skyburst", at, { size = 12 })
	Stage.Fx:Burst("confetti", at, { size = 12 })
	Stage.Fx:Burst("poof", at - V(0, 10, 0), { size = 16 })
	Stage.Fx:Wave(at - V(0, 24, 0), { size = 16, colour = Color3.fromRGB(255, 214, 90) })
	Stage.Camera:Shake(0.9, at)
	Stage.Ground:Jolt(at - V(0, 26, 0), 1)
	Stage.Buzz("light")
end

function Pop:_house(i: number, key: string, t: number, see: any)
	local Land = self.ctx:Get("Land")
	local row, one = Land:Thing(key), self.homes[key]
	if not row then
		return
	end
	local start = POP.hold + (i - 1) * POP.gap
	local u = (t - start) / POP.fly
	if u < 0 or u > 1.5 then
		return
	end
	local floor = Land:Floor(row.x, row.z)
	local to = V(row.x, floor, row.z)
	local Stage = self.ctx.Stage
	if not one then
		one = {
			it = self.ctx:Get("Folk"):Thing(row.recipe, self.of.folder, { shadow = true }),
			from = self.of:Mouth(),
		}
		one.trail = Stage.Fx:Trail(
			one.it.rows[1].part,
			{ width = 4, life = 0.9, colour = Color3.fromRGB(255, 226, 120) }
		)
		self.homes[key] = one
		Stage.Sound:Play("launch", { at = one.from, pitch = 1 + i * 0.09 })
		Stage.Fx:Burst("stars", one.from, { size = 4 })
	end
	if one.gone then
		return
	end
	if u < 1 then
		local high = 60 + (to - one.from).Magnitude * 0.25
		local p = one.from:Lerp(to, u) + V(0, high * 4 * u * (1 - u), 0)
		local k = (row.scale or 1) * (0.06 + 0.34 * u)
		one.it:At(CF(p) * TURN((1 - u) * 7, u * 6 + (row.turn or 0), (1 - u) * 4), k, V(1, 1.2, 1))
	elseif not see.home or not see.home[key] then
		one.it:At(CF(to) * TURN(0, row.turn or 0, 0), (row.scale or 1) * 0.4, V(1.25, 0.7, 1.25))
	else
		-- The land has it again and lets it grow (its own burst); what is left for here is the plop.
		one.gone = true
		one.trail:Stop()
		one.it:Destroy()
		self.of:Hide(key, false)
		Stage.Sound:Play("pop", { at = to, pitch = 0.75 + i * 0.07, volume = 1.2 })
		Stage.Fx:Burst("land", to, { size = 5, ground = floor })
		Stage.Fx:Burst("hearts", to + V(0, 14, 0), { size = 2.4 })
	end
end

function Pop:Step(_dt: number, see: any, now: number)
	local of, t = self.of, now - see.since
	self.t = t
	local engine = of:_pose(0, 8)
	if t < POP.hold then
		local k = t / POP.hold
		of.swell = Ease.outBack(math.min(1, k * 1.1)) * 0.8 + 0.12 * math.sin(t * 42) * k
		if not self.rattled then
			self.rattled = true
			self.ctx.Stage.Sound:Play("grow", { at = engine.Position, pitch = 0.7 })
			self.ctx.Stage.Sound:Play("wobble", { at = engine.Position, pitch = 0.9, delay = 0.5 })
		end
	else
		if not self.banged then
			self.banged = true
			if t < POP.hold + 2 then
				self:_bang((engine * CF(0, 28, -6)).Position)
			end
			for n in of.rails do
				if n % 1 == 0 then
					local rail = of.rails[n]
					self.ctx.World.Kit:Drop(rail.it)
					if rail.leg then
						rail.leg:Destroy()
					end
					of.rails[n] = nil
				end
			end
		end
		local k = math.clamp((t - POP.hold) / 1.3, 0, 1)
		of.swell = 0.8 * (1 - math.min(1, k * 5)) - 0.12 * math.sin(k * 30) * (1 - k)
		of.size = TOY + (1 - TOY) * (1 - Ease.outBack(k))
		if t > 14 then -- by now it runs round the brim of the hat (Left)
			of.size = 0.001
		end
	end
	for i, key in self.order do
		self:_house(i, key, t, see)
	end
	local on = t > POP.hold + 0.8 and t < 14
	self.patch:Show(on)
	if on then
		self.patch:At(engine * CF(0, 24 * of.size, -9 * of.size) * TURN(-0.6, math.pi, 0), of.size * 1.3)
	end
end

-- Up he goes, comes down on the slipper, looks round for his hat, and pumps.
function Pop:Crew(dt: number)
	local of, t = self.of, self.t - POP.hold
	local Land, baron = self.ctx:Get("Land"), of.baron
	local seat = of:_pose(0, 8) * CF(0, 21.4, 9.6)
	local rolls = math.max(0, t - 2.4)
	local s = of.s + 26 + rolls * 24 + 3 * math.max(0, math.sin(rolls * 6)) * math.min(1, rolls)
	local way = of.way:At(s)
	local y = Land:Height(way.X, way.Z)
	local car = CF(way.X, y, way.Z) * way.Rotation
	for n, nib in of.nibs do
		local side = if n == 1 then 1 else -1
		if t < 0 then
			nib:Place(of:_pose(0, 8) * CF(side * 4.2, 4.2, -14))
			nib:Mood("duck")
		else
			-- They run after him, one with each foot in the air.
			local at = of.way:At(math.max(of.s + 16, s - 9 - n * 5)) * CF(side * 4, 0, 0)
			nib:Place(CF(at.X, Land:Height(at.X, at.Z), at.Z) * at.Rotation)
			nib:Go(if rolls > 0.3 then 26 else 0)
			nib:Mood(if rolls > 0.3 then "cheer" else "duck")
		end
		nib:Show(t < 40)
		nib:Step(dt)
	end
	self.car:Show(t > 0 and t < 40)
	baron:Show(t < 40)
	if t < 0 then
		baron:Place(seat * TURN(0, 0, math.sin(self.t * 30) * 0.08))
		baron:Mood("duck")
	elseif t < 2 then
		local u = t / 2
		local p = seat.Position:Lerp(car.Position + V(0, 2.4, 0), u) + V(0, 70 * 4 * u * (1 - u), 0)
		baron:Place(CF(p) * way.Rotation * TURN(u * 4 * math.pi, 0, 0))
		baron:Mood("cheer")
	else
		if not self.sat then
			self.sat = true
			self.ctx.Stage.Sound:Play("squeak", { at = car.Position, pitch = 0.8 })
			self.ctx.Stage.Fx:Burst("dust", car.Position, { size = 2, ground = y })
		end
		baron:Place(car * CF(0, 2.2 + 0.5 * math.abs(math.sin(rolls * 6)), 0.4))
		baron:Mood(if t < 3.4 then "brim" elseif math.sin(rolls * 6) > 0 then "duck" else "puff")
	end
	baron:Grow("hat", if t < 0 then of.grown else 0.02) -- it is off his head with the bang, and stays behind (Left)
	baron:Step(dt)
	self.car:At(car * TURN(0, math.pi, 0) * TURN(0.05 * math.sin(rolls * 12), 0, 0), 1.7)
end

function Pop:Destroy()
	for _, one in self.homes do
		if not one.gone then
			one.trail:Stop()
			one.it:Destroy()
		end
	end
	self.car:Destroy()
	self.patch:Destroy()
end

return Pop
