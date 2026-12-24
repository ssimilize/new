--[[
	Things, server: hands a client the baked things it asks for and takes back what it is done with (README.md).

	Actions   Get
	Nothing is saved.
]]

local Things = { Name = "Things" }

-- { Give, Take }: core/server/Kit. Specs put theirs here.
Things.Kit = nil :: any

function Things.Init(ctx)
	ctx.Net:Handle("Get", function(player, args)
		Things.Kit = Things.Kit or require(game:GetService("ServerScriptService").Core.Kit)
		if #args.back > 0 then
			Things.Kit.Take(player, args.back)
		end
		local never, done = Things.Kit.Give(player, args.names, args.near)
		return { never = never, done = done }
	end)
end

return Things
