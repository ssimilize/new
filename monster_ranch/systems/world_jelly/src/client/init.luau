-- Jelly Lagoon, client: gives the world to the Stack, which builds it when somebody comes near, and says to the Kit how dark it is:
-- the hearts of the deep jelly shine at night (shared/Goo, deep; Kit:Lit).
local Place = require(script.Place)

local WorldJelly = { Name = "WorldJelly" }

function WorldJelly.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if stack then
		stack:Add(Place)
	end
	local kit = ctx.World and ctx.World.Kit
	if kit and kit.Lit and ctx.Steps then
		ctx.Steps:Add(function()
			local Land = ctx:Get("Land")
			if Land and Land.Dark then
				kit:Lit(Land:Dark())
			end
		end, { name = "WorldJelly.Lit", hz = 3 })
	end
end

return WorldJelly
