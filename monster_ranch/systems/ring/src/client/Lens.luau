--[[
	Lens: films a fight. It only rises, sinks and nods; it never turns to a side, never zooms by itself. A hit may push it
	(Stage.Camera's kicks); that is gone after a quarter of a second. It cuts into the ring, and travels out of it.

		Lens.new(ctx, stand) -> lens      lens:Go(mine, its, now?)      lens:Step(dt)      lens.at = { y, z, pitch }
		lens.slow = 0 to 1                on a win the picture creeps nearer
		lens:Destroy(seconds)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Spring = require(ReplicatedStorage.Packages.Spring)
local Places = require(ReplicatedStorage.Systems.Ring.Places)

local SPEED = 1.5 -- swings a second; without overshoot it is there after about 0.45 s

local Lens = {}
Lens.__index = Lens

function Lens.new(ctx, stand)
	local self = setmetatable({
		at = Places.lens(1, 1),
		to = Places.lens(1, 1),
		v = { y = 0, z = 0, pitch = 0 },
		zoom = 0,
	}, Lens) :: any
	self.take = ctx.Stage.Camera:Take({
		name = "Ring",
		priority = 50,
		blend = 0,
		step = function()
			local at = self.at
			return stand:Eye(at.y, at.z, at.pitch), Places.FOV - self.zoom
		end,
	})
	return self
end

function Lens:Go(mine: number, its: number, now: boolean?)
	self.to = Places.lens(mine, its)
	if now then
		self.at = table.clone(self.to)
		self.v = { y = 0, z = 0, pitch = 0 }
	end
end

function Lens:Step(dt: number)
	for key, goal in self.to do
		self.at[key], self.v[key] = Spring.solve(self.at[key], self.v[key], goal, SPEED, 1, dt)
	end
end

function Lens:Destroy(seconds: number?)
	self.take:Release(seconds or 0.35)
end

return Lens
