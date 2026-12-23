-- Film City, client: gives the world to the Stack, which builds it when somebody comes near.
local Place = require(script.Place)

local WorldFilm = { Name = "WorldFilm" }

function WorldFilm.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if stack then
		stack:Add(Place)
	end
end

return WorldFilm
