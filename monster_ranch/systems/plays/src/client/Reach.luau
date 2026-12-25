--[[
	Reach: things of a game whose size a finger may change, for Big.
		local reach = Reach.new(ctx, name, list)      list() -> { { key, natural, at = its foot, tall, root } }: what is there now
		reach:Destroy()
]]
local Reach = {}
Reach.__index = Reach

function Reach.new(ctx: any, name: string, list: () -> { any }): any
	local self = setmetatable({ ctx = ctx, name = name }, Reach)
	ctx:Get("Big"):RegisterThings(name, {
		Near = function(x: number, z: number, reach: number): { any }
			local near = {}
			for _, thing in list() do
				if (thing.at.X - x) ^ 2 + (thing.at.Z - z) ^ 2 < (reach + thing.tall) ^ 2 then
					table.insert(near, thing)
				end
			end
			return near
		end,
		Find = function(key: string): any
			for _, thing in list() do
				if thing.key == key then
					return thing
				end
			end
			return nil
		end,
		Under = function(origin: Vector3, way: Vector3): any
			local best, far = nil, math.huge
			for _, thing in list() do
				local middle = thing.at + Vector3.new(0, thing.tall / 2, 0)
				local along = (middle - origin):Dot(way.Unit)
				local off = (origin + way.Unit * along - middle).Magnitude
				if along > 0 and along < far and off < (thing.wide or thing.tall) * 0.55 + 1 then
					best, far = thing, along
				end
			end
			return best, far
		end,
	})
	return self
end

function Reach:Destroy()
	self.ctx:Get("Big"):RegisterThings(self.name, nil)
end

return Reach
