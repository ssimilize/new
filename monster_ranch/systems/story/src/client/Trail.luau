--[[
	Trail: the gold that the thief has lost, a path to the bridge that needs no arrow. Only this player sees it. Whoever runs
	over a drop has it: a note, each one higher than the last, and it flies into her fur. It is worth nothing but the way.

		local trail = Trail.new(ctx, parent)
		trail:Lay(n, ground)      one more lies there           trail:All()      all at once: somebody comes back later
		trail:Step(dt, feet, tall)
		trail:Left() -> number    trail:Next() -> Vector3?      the nearest to the start that still lies there
		trail:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)
local Thing = require(script.Parent.Minute.Thing)

local REACH = 5 -- studs, and half of her own height
local GLINTS, HEARS = 2.5, 40 -- every so many seconds the nearest one answers, when it is not farther than that
local GOLD = Color3.fromRGB(255, 205, 60)

local Trail = {}
Trail.__index = Trail

function Trail.new(ctx: any, parent: Instance): any
	return setmetatable({ ctx = ctx, parent = parent, drops = {}, time = 0, got = 0 }, Trail)
end

function Trail:Lay(n: number, ground: Vector3)
	if self.drops[n] then
		return
	end
	self.drops[n] = {
		thing = Thing.new(self.ctx.World.Kit, "toon/most_drop", self.parent),
		at = ground,
		born = self.time,
	}
end

function Trail:All()
	local Land = self.ctx:Get("Land")
	for n = 1, #Config.GOLD do
		local x, z, up = Rules.drop(n)
		self:Lay(n, Vector3.new(x, (if Land then Land:Height(x, z) else 0) + 1.6 + up, z))
	end
end

function Trail:Left(): number
	local n = 0
	for _ in self.drops do
		n += 1
	end
	return n
end

function Trail:Next(): Vector3?
	for n = 1, #Config.GOLD do
		if self.drops[n] and not self.drops[n].goes then
			return self.drops[n].at
		end
	end
	return nil
end

function Trail:Step(dt: number, feet: Vector3, tall: number)
	self.time += dt
	local t = self.time
	if t >= (self.glints or GLINTS) then
		self.glints = t + GLINTS
		local near, least = nil, HEARS
		for _, drop in self.drops do
			local far = (drop.at - feet).Magnitude
			if not drop.goes and far < least then
				near, least = drop.at, far
			end
		end
		if near then
			self.ctx.Stage.Sound:Play("light.lies", { at = near })
		end
	end
	for n, drop in self.drops do
		local at = drop.at
		if drop.goes then
			drop.goes += dt / 0.32
			local k = math.min(1, drop.goes)
			local to = feet + Vector3.new(0, tall * 0.6, 0)
			drop.thing:At(
				CFrame.new(at:Lerp(to, k * k) + Vector3.new(0, math.sin(k * math.pi) * 4, 0)),
				1 - 0.7 * k
			)
			if k >= 1 then
				drop.thing:Destroy()
				self.drops[n] = nil
			end
			continue
		end
		-- They wait one after the other: a wave runs through them towards the bridge.
		local wave = math.max(0, math.sin(t * 3.4 + (at.X - Config.BRIDGE.x) * 0.04)) ^ 6
		local new = math.clamp((t - drop.born) * 5, 0, 1)
		drop.thing:At(
			CFrame.new(at + Vector3.new(0, 0.5 + 0.35 * math.sin(t * 2 + n) + wave * 1.4, 0))
				* CFrame.Angles(0, t * 1.5 + n, 0),
			0.75 * new * (1 + wave * 0.3)
		)
		local reach = REACH + tall * 0.5
		if new >= 1 and (at.X - feet.X) ^ 2 + (at.Z - feet.Z) ^ 2 < reach * reach then
			drop.goes = 0
			drop.thing:Tail(true)
			self.got += 1
			self.ctx.Stage.Sound:Play("light", { count = math.min(12, self.got), at = at })
			self.ctx.Stage.Fx:Burst("stars", at, { colour = GOLD, size = 0.7 })
		end
	end
end

function Trail:Destroy()
	for _, drop in self.drops do
		drop.thing:Destroy()
	end
	table.clear(self.drops)
end

return Trail
