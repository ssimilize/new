-- Temple of the Winds, client: gives the world to the Stack, which builds it when somebody comes near.
local Ceiling = require(script.Ceiling)
local Moments = require(script.Moments)
local Place = require(script.Place)

local WorldTemple = { Name = "WorldTemple" }

function WorldTemple.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if not stack then
		return
	end
	Moments.Say = ctx.UI.Say
	Ceiling.Calm = function(): boolean
		return not ctx.Prefs.Motion()
	end
	stack:Add(Place)
end

return WorldTemple
