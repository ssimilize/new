--[[
	Gust: what was put right is felt in the whole land: a ring of leaves that runs outwards from it, over whoever stands there.

		local gust = Gust.new(ctx, hub, land)        land = its id; the ring ends at its seams
		gust:Step(dt, feet) -> boolean               false: it is over
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)

local V = Vector3.new
local FAST, FAR = 170, 1250 -- studs a second, and in all

local Gust = {}
Gust.__index = Gust

function Gust.new(ctx: any, hub: Vector3, land: string): any
	return setmetatable({ ctx = ctx, hub = hub, land = Lands.ById[land], r = 20, next = 0 }, Gust)
end

function Gust:Step(dt: number, feet: Vector3): boolean
	self.r += dt * FAST
	self.next -= dt
	if self.next <= 0 then
		self.next = 0.12
		-- Only the piece of the ring that is near her: a wave of leaves that comes, passes and goes.
		local hub, land = self.hub, self.land
		local flat = V(feet.X - hub.X, 0, feet.Z - hub.Z)
		local way = if flat.Magnitude > 1 then flat.Unit else V(0, 0, 1)
		local Land = self.ctx:Get("Land")
		for side = -2, 2 do
			local a = math.atan2(way.Z, way.X) + side * math.min(0.5, 26 / math.max(self.r, 26))
			local x, z = hub.X + math.cos(a) * self.r, hub.Z + math.sin(a) * self.r
			if math.max(math.abs(x - land.x), math.abs(z - land.z)) < 640 then
				self.ctx.Stage.Fx:Burst(
					if side % 2 == 0 then "petals" else "dust",
					V(x, Land:Height(x, z) + 2, z),
					{ size = 4, stream = V(math.cos(a), 0.1, math.sin(a)) * 40 }
				)
			end
		end
		if not self.felt and self.r > flat.Magnitude then
			self.felt = true
			self.ctx.Stage.Sound:Play("gust", {})
			self.ctx.Stage.Sound:Play("cheer", {})
		end
	end
	return self.r <= FAR
end

return Gust
