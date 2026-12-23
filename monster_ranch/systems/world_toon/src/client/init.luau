-- Toon Meadows, client: gives the world to the Stack, which builds it when somebody comes near.
local Place = require(script.Place)

local WorldToon = { Name = "WorldToon" }

function WorldToon.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if stack then
		stack:Add(Place)
	end
end

return WorldToon
