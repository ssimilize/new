-- Plush Hills, client: gives the world to the Stack, which builds it when somebody comes near, and thread to the glass.
local Place = require(script.Place)
local Tangle = require(script.Tangle)

local WorldPlush = { Name = "WorldPlush" }

function WorldPlush.Init(ctx: any)
	if not ctx.World then
		return
	end
	if ctx.World.Stack then
		ctx.World.Stack:Add(Place)
	end
	WorldPlush.Bits = Tangle.Start(ctx)
end

return WorldPlush
