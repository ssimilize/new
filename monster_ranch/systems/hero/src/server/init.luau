--[[
	Hero, server: tells everybody what somebody shows. Nothing is saved and nothing depends on it. Two of whom one does not want to see
	the other (Hud:Hidden, both ways) see no signs of each other.

	Actions   Feel   Enter        Events   Felt   Entered
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Feelings = require(ReplicatedStorage.Systems.Hero.Feelings)

local Hero = { Name = "Hero", OptionalDependencies = { "Hud" } }

local AGAIN = 30 -- seconds between two entrances of the same one: nobody fills the square of a village with fireworks
local entered: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any

function Hero.Init(ctx)
	local function tell(player: any, event: string, news: any)
		local Hud = ctx:GetSystem("Hud")
		for _, other in ctx:Players() do
			if other == player or not (Hud and Hud:Hidden(player, other)) then
				ctx.Net:Fire(other, event, news)
			end
		end
	end
	ctx.Net:Handle("Feel", function(player, args)
		local row = Feelings.Of[args.id]
		local n = if row then math.min(args.n, #row.acts) else 1
		tell(player, "Felt", { user = player.UserId, id = args.id, n = n })
		return { id = args.id }
	end)
	ctx.Net:Handle("Enter", function(player)
		local now = ctx:Now()
		if now < (entered[player] or 0) then
			return false, "She has only just come."
		end
		entered[player] = now + AGAIN
		tell(player, "Entered", { user = player.UserId })
		return true
	end)
end

return Hero
