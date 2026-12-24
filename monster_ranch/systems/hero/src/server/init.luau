--[[
	Hero, server: tells everybody what somebody shows. Nothing is saved and nothing depends on it.

	Actions   Feel        Events   Felt
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Feelings = require(ReplicatedStorage.Systems.Hero.Feelings)

local Hero = { Name = "Hero" }

function Hero.Init(ctx)
	ctx.Net:Handle("Feel", function(player, args)
		local row = Feelings.Of[args.id]
		local n = if row then math.min(args.n, #row.acts) else 1
		ctx.Net:FireAll("Felt", { user = player.UserId, id = args.id, n = n })
		return { id = args.id }
	end)
end

return Hero
