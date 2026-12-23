-- Painted Forest, client: gives the world to the Stack, which builds it when somebody comes near.
local Place = require(script.Place)

local WorldPainted = { Name = "WorldPainted" }

function WorldPainted.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if stack then
		stack:Add(Place)
		ctx.Cue:Subscribe("Flight.Hit", function(hit: any)
			if hit and (hit.hazard == "blot" or hit.hazard == "blots") then
				Place.Bump()
			end
		end)
	end
end

return WorldPainted
