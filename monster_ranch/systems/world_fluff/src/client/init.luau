-- Fluff Peaks, client: gives the world to the Stack, which builds it when somebody comes near.
local Moments = require(script.Moments)
local Place = require(script.Place)

local WorldFluff = { Name = "WorldFluff" }

function WorldFluff.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if not stack then
		return
	end
	Moments.Say = ctx.UI.Say
	stack:Add(Place)
	ctx.Cue:Subscribe("Flight.Hit", function(hit: any)
		if hit and hit.hazard == "puff" then
			Place.Bump()
		end
	end)
end

return WorldFluff
