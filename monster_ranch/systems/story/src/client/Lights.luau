--[[
	Lights: how one of the enormous gives its Big away in every footprint: gold balls that fly in an arc and burst into stars.

		local lights = Lights.new(ctx, parent, spark)      they look like the one on your shoulder
		lights:Give(from, to, { high, seconds, size }, landed?)
		lights:Step(dt)
		lights:Clear()
]]

local GOLD = Color3.fromRGB(255, 205, 60)

local Lights = {}
Lights.__index = Lights

function Lights.new(ctx: any, parent: Instance, spark: any): any
	return setmetatable({ ctx = ctx, parent = parent, spark = spark, list = {} }, Lights)
end

function Lights:Give(from: Vector3, to: Vector3, how: any, landed: (() -> ())?)
	local part = self.spark.part:Clone()
	part.Name, part.Size, part.Position, part.Parent = "Given", Vector3.one * how.size, from, self.parent
	table.insert(self.list, {
		part = part,
		trail = self.ctx.Stage.Fx:Trail(
			part,
			{ width = how.size, life = 1.3, colour = part.Color, glow = 1 }
		),
		from = from,
		to = to,
		high = how.high,
		size = how.size,
		t = 0,
		long = how.seconds,
		landed = landed,
	})
end

local function drop(light: any)
	light.trail:Stop()
	light.part:Destroy()
end

function Lights:Step(dt: number)
	for i = #self.list, 1, -1 do
		local light = self.list[i]
		light.t += dt / light.long
		local k = math.min(1, light.t)
		light.part.Position = light.from:Lerp(light.to, k * k * (3 - 2 * k))
			+ Vector3.new(0, math.sin(k * math.pi) * light.high, 0)
		if k >= 1 then
			self.ctx.Stage.Fx:Burst("stars", light.to, { colour = GOLD, size = light.size * 0.6 })
			drop(light)
			table.remove(self.list, i)
			if light.landed then
				light.landed()
			end
		end
	end
end

function Lights:Clear()
	for _, light in self.list do
		drop(light)
	end
	table.clear(self.list)
end

return Lights
