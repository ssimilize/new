--[[
	Lean: whoever is as large as a house pushes against the flank of the sleeping dog. He gives a little, and a little more, then he has had
	enough of it, grunts and rolls away: for ten seconds one walks under that side of him (land's Dog moves him, on both sides; Hound grunts).

	  Lean.new(ctx, stick) -> lean      stick() -> x, z of the thumb      lean:Step(dt, at, here)      lean:Under()  I went under him today
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Config = require(ReplicatedStorage.Systems.Toon.Config)

local L = Config.LEAN

local Lean = {}
Lean.__index = Lean

function Lean.new(ctx: any, stick: () -> (number, number)): any
	return setmetatable(
		{ ctx = ctx, Mount = ctx:Get("Mount"), stick = stick, pushed = 0, rest = 0, said = 0 },
		Lean
	)
end

-- Is the dog before me, and do I push?
function Lean:_pushes(at: Vector3): boolean
	local Mount = self.Mount
	if Mount:Size() < L.least or Mount:Busy() or Dog.At.lift > 0 then
		return false
	end
	local x, z = self.stick()
	local long = math.sqrt(x * x + z * z)
	return long > 0.4
		and Dog.lying(at.X, at.Z, true) == nil
		and Dog.lying(at.X + x / long * L.reach, at.Z + z / long * L.reach, true) ~= nil
end

function Lean:Step(dt: number, at: Vector3, here: boolean)
	Dog.Leant = self.ctx.Store:Get("global.Toon.lean")
	self.rest = math.max(0, self.rest - dt)
	if not here or self.rest > 0 or not self:_pushes(at) then
		self.pushed, self.said = 0, 0
		return
	end
	self.pushed += dt
	local Stage = self.ctx.Stage
	if self.pushed > 0.24 * (self.said + 1) then -- fur against fur, a little higher every time
		self.said += 1
		Stage.Sound:Play("rustle", { at = at, pitch = 0.7 + 0.12 * self.said, volume = 0.7 })
		Stage.Fx:Burst("dust", at, { size = 2, ground = at.Y })
	end
	if self.pushed >= L.push then
		self.pushed, self.said, self.rest = 0, 0, 1.5
		task.spawn(function()
			self.ctx.Net:Request("Lean")
		end)
	end
end

function Lean:Under()
	local at = self.Mount:Place().Position
	local Stage = self.ctx.Stage
	Stage.Fx:Burst("stars", at + Vector3.new(0, 3, 0), { size = 3 })
	Stage.Sound:Play("perfect", { at = at })
end

return Lean
