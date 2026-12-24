--[[
	The lamps that go out, as one sees it: low ones under a leaf, high ones on a stalk. A flame shrinks while it burns, and hisses before it
	goes out. All of them at once: they flare up together, and one more lamp opens.
]]
local Workspace = game:GetService("Workspace")
local Plan = require(game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Lamps)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local FLAME = { low = V(0, 1.5, 0), high = V(0, 6.6, 1.6) }
local WARM, COLD = Color3.fromRGB(255, 214, 92), Color3.fromRGB(110, 128, 170)

local Lamps = {}
Lamps.__index = Lamps

function Lamps.new(shelf: any, place: any, state: any)
	local self = setmetatable({ shelf = shelf, place = place, time = 0, lamps = {}, tries = 0 }, Lamps) :: any
	self:Show(state)
	return self
end

function Lamps:_clear()
	for _, one in self.lamps do
		self.shelf.Kit:Drop(one.model)
		one.flame:Destroy()
	end
	self.lamps = {}
end

function Lamps:_add(n: number, pops: boolean)
	local shelf, row = self.shelf, self.plan.lamps[n]
	local x, z = self.place.x + row.x, self.place.z + row.z
	-- it looks to the middle
	local at = CF(x, shelf.Ground(x, z), z) * TURN(0, math.atan2(-row.x, -row.z), 0)
	local flame = Instance.new("Part")
	flame.Name, flame.Shape, flame.Material = "TaskFlame", Enum.PartType.Ball, Enum.Material.Neon
	flame.Color, flame.Anchored, flame.CastShadow = COLD, true, false
	flame.CanCollide, flame.CanQuery, flame.CanTouch = false, false, false
	flame.Position = at * (if row.high then FLAME.high else FLAME.low)
	flame.Parent = Workspace
	self.lamps[n] = {
		row = row,
		at = at,
		flame = flame,
		model = shelf.Kit:Put(if row.high then "toon/task_lamp_high" else "toon/task_lamp_low", at),
		high = row.high,
	}
	if pops then
		shelf.Stage.Fx:Burst("poof", at.Position + V(0, 2, 0), { size = 1 })
		shelf.Stage.Sound:Play("pop", { at = at.Position, pitch = 1.3 })
	end
end

function Lamps:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	local fresh = self.seed ~= now.seed
	if fresh then
		self:_clear()
		self.seed, self.plan, self.glad = now.seed, Plan.make(now.seed), now.glad
	end
	if now.glad ~= self.glad or not self.done and state.till then
		self.glad = now.glad
		for n, one in self.lamps do
			stage.Fx:Burst("stars", one.flame.Position, { size = 1 })
			stage.Sound:Play("pick", { at = one.flame.Position, pitch = 0.9 + n * 0.12 })
		end
		self.flare = self.time
	end
	for n = #self.lamps + 1, #now.lit do
		self:_add(n, not fresh)
	end
	local alight = 0
	for n, when in now.lit do
		alight += if when then 1 else 0
		local one = self.lamps[n]
		if when and not one.when then
			stage.Sound:Play("pick", { at = one.flame.Position, pitch = 0.8 + alight * 0.16 })
			stage.Fx:Burst("sparks", one.flame.Position, { size = 0.8 })
			stage.Buzz("light")
		elseif
			one.when and not when and now.glad == 0
			or one.when and not when and self.time - (self.flare or -9) > 1
		then
			stage.Sound:Play("whoosh", { at = one.flame.Position, pitch = 1.9, volume = 0.4 })
			stage.Fx:Burst("smoke", one.flame.Position, { size = 0.6 })
		end
		one.when = when
	end
	self.now, self.done = now, state.till ~= false
end

function Lamps:_hand()
	local want: number? = nil
	if self.now.round == 1 and not self.done and self.tries < 40 then
		local me, size = self.shelf.Mount:Place().Position, self.shelf.Size()
		for _, one in self.lamps do
			local far = ((one.at.Position - me) * V(1, 0, 1)).Magnitude
			if not one.when and far < 6 and one.high ~= (size > 0) then
				want = if one.high then 1 else 0
			end
		end
	end
	if want ~= self.wants then
		self.wants = want
		self.tries += 1
		if self.points then
			self.points()
			self.points = nil
		end
		local Hud = want and self.shelf.ctx:Get("Hud")
		if Hud then
			self.points = Hud:Finger("tap", want, 0)
		end
	end
end

function Lamps:Step(dt: number)
	self.time += dt
	local now, burns = self.shelf.Now(), Plan.burns(self.now.round)
	local flare = self.done or self.time - (self.flare or -9) < Plan.REST
	for n, one in self.lamps do
		local left = if one.when then math.clamp(1 - (now - one.when) / burns, 0, 1) else 0
		local size
		if flare then
			size = 2.6 + 0.4 * math.sin(self.time * 12 + n)
		elseif left > 0 then
			-- at the end it flickers: now or never
			size = 0.7 + 1.5 * left + (if left < 0.3 then math.sin(self.time * 40) * 0.25 else 0)
		else
			size = 0.55 + 0.06 * math.sin(self.time * 2 + n)
		end
		one.flame.Size = V(size, size, size)
		one.flame.Color = if flare or left > 0 then WARM else COLD
	end
	self:_hand()
end

function Lamps:Feast(stars: number)
	local at = V(self.place.x, self.shelf.Ground(self.place.x, self.place.z) + 8, self.place.z)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Fx:Burst("fireflies", at, { size = 3 })
	self.shelf.Stage.Buzz("medium")
end

function Lamps:Destroy()
	self:_clear()
	if self.points then
		self.points()
	end
end

return Lamps
