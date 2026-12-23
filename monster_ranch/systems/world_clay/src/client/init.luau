-- Clay Canyon, client: gives the world to the Stack, which builds it when somebody comes near, and lumps to the glass.
local Lens = require(script.Lens)
local Place = require(script.Place)

local WorldClay = { Name = "WorldClay" }

function WorldClay.Init(ctx: any)
	if not ctx.World then
		return
	end
	if ctx.World.Stack then
		ctx.World.Stack:Add(Place)
	end
	WorldClay.Bits = Lens.Start(ctx)
end

return WorldClay
