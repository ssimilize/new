--[[
	Lens: films the ring. It only rises, sinks and nods; it never turns to a side, never zooms by itself. A hit may push it
	(Stage.Camera's kicks); that is gone after a quarter of a second.

		Lens.new(ctx) -> lens       lens:Go(mine, wild, now?)       lens:Step(dt)       lens.at = { y, z, pitch }
		lens.Peak                   the most degrees a second it has nodded, for the README
]]

local RS = game:GetService("ReplicatedStorage")
local Spring = require(RS.Packages.Spring)
local Places = require(RS.Systems.RingLab.Places)

local SPEED = 1.5 -- swings a second; without overshoot it is there after about 0.45 s

local Lens = {}
Lens.__index = Lens

function Lens.new(ctx)
	local self = setmetatable(
		{ at = Places.lens(2, 2), to = Places.lens(2, 2), v = { y = 0, z = 0, pitch = 0 }, Peak = 0 },
		Lens
	) :: any
	self.take = ctx.Stage.Camera:Take({
		name = "Ring",
		priority = 50,
		blend = 0,
		step = function()
			if self.free then
				return self.free, self.freeFov or Places.FOV
			end
			local at = self.at
			return CFrame.new(0, at.y, at.z) * CFrame.Angles(math.rad(at.pitch), 0, 0), Places.FOV
		end,
	})
	return self
end

function Lens:Go(mine: number, wild: number, now: boolean?)
	self.to = Places.lens(mine, wild)
	if now then
		self.at = table.clone(self.to)
		self.v = { y = 0, z = 0, pitch = 0 }
	end
end

function Lens:Step(dt: number)
	for key, goal in self.to do
		self.at[key], self.v[key] = Spring.solve(self.at[key], self.v[key], goal, SPEED, 1, dt)
	end
	self.Peak = math.max(self.Peak, math.abs(self.v.pitch))
end

function Lens:Destroy()
	self.take:Release(0)
end

return Lens
