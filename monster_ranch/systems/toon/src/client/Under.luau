--[[
	Under: he lies down, or back from where somebody has leant on him, and somebody is still there. His belly comes down slowly; whoever it touches is blown out to the nearer side, like a
	feather from under a cushion. Nobody is ever caught in him.

	  under:Step(dt, at, now)
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Big = require(ReplicatedStorage.Content.Big)

local Under = {}
Under.__index = Under

local OUT = 74 -- studs a second, sideways
local UP = 34
local AGAIN = 1.2 -- seconds

function Under.new(ctx: any): any
	return setmetatable({ ctx = ctx, rest = 0 }, Under)
end

function Under:Step(dt: number, at: Vector3, now: number)
	self.rest = math.max(0, self.rest - dt)
	if self.rest > 0 or not Dog.sinks(now) then
		return
	end
	local Mount = self.ctx:Get("Mount")
	local top, belly = Dog.top(at.X, at.Z)
	if not top or not belly or at.Y > belly + 6 or Mount:Busy() then
		return -- beside him, or on his back
	end
	if belly - at.Y > Big.SIZES[Mount:Size() + 1].studs + 9 then
		return -- there is room yet
	end
	local dx, dz = at.X - Dog.X, at.Z - Dog.Z
	local far = math.max(1, math.sqrt(dx * dx + dz * dz))
	local way = if far > Dog.RADIUS then 1 else -1
	self.rest = AGAIN
	Mount:Fling(UP, dx / far * way * OUT, dz / far * way * OUT)
	local Stage = self.ctx.Stage
	Stage.Fx:Burst("poof", at + Vector3.new(0, 2, 0), { size = 2 + Mount:Size() })
	Stage.Sound:Play("whoosh", { at = at, pitch = 0.9 })
end

return Under
