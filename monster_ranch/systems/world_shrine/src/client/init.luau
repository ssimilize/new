-- Blossom Shrine, client: gives the world to the Stack, which builds it when a floor wears it and somebody comes near.
local Moments = require(script.Moments)
local Place = require(script.Place)

local WorldShrine = { Name = "WorldShrine" }

function WorldShrine.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if not stack then
		return
	end
	Moments.Say = ctx.UI.Say
	stack:Add(Place)
end

return WorldShrine
