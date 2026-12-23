-- Foil Fair, client: gives the world to the Stack, which builds it when somebody comes near.
local Place = require(script.Place)

local WorldFoil = { Name = "WorldFoil" }

function WorldFoil.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if stack then
		stack:Add(Place)
		ctx.Cue:Subscribe("Flight.Hit", function(hit: any)
			if hit and (hit.hazard == "balloon" or hit.hazard == "balloons") then
				Place.Bump()
			end
		end)
	end
end

return WorldFoil
