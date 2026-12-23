--[[
	The Moon, client: gives the world to the Stack, which builds it when somebody comes near; above it the air of the Deep Sky.

	Hears     Worlds.Entered { rule }: which of the eight rules holds here
]]
local Flag = require(script.Flag)
local Place = require(script.Place)
local Weather = require(script.Weather)

local WorldMoon = { Name = "WorldMoon" }

function WorldMoon.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if stack then
		Flag.Init(ctx)
		stack:Add(Place)
	end
	if not ctx.Stage or not ctx.Cue then
		return
	end
	local weather = ctx.Bin:Add(Weather.new(ctx))
	ctx.Cue:Subscribe("Worlds.Entered", function(now)
		weather:Rule(now.rule)
	end)
	ctx:OnStep(function(dt)
		weather:Step(dt * ctx.Stage.Time())
	end, { name = "Weather" })
end

return WorldMoon
