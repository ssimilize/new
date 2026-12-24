--[[
	Tells: while a toy has me, my own feet say nothing to the server (Mount tells only what it moves itself). The toy says it instead, four
	times a second, with the same word; the server measures it as always, with the speed that this toy has lent me.

	  Tells.new(ctx) -> tells      tells:Step(dt, body: CFrame)
]]

local EVERY = 0.25

local Tells = {}
Tells.__index = Tells

function Tells.new(ctx: any): any
	return setmetatable({ ctx = ctx, t = 0 }, Tells)
end

function Tells:Step(dt: number, body: CFrame)
	self.t += dt
	if self.t < EVERY then
		return
	end
	self.t = 0
	local at, look = body.Position, body.LookVector
	task.spawn(function()
		self.ctx.Net:Request("Mount.Walk", { x = at.X, y = at.Y, z = at.Z, r = math.atan2(-look.X, -look.Z) })
	end)
end

return Tells
