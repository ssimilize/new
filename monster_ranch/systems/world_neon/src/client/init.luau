-- Neon Stage, client: gives the world to the Stack, which builds it when somebody comes near.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Laws = require(ReplicatedStorage.Content.Laws)
local Sky = require(ReplicatedStorage.Content.Sky)

local Idol = require(script.Idol)
local Moments = require(script.Moments)
local Place = require(script.Place)

local WorldNeon = { Name = "WorldNeon" }

function WorldNeon.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if not stack then
		return
	end
	Moments.Say = ctx.UI.Say
	Idol.Say = ctx.UI.Say
	Idol.Metres = function(studs: number): number
		return Laws.metres(Sky.z(studs))
	end
	stack:Add(Place)
	-- A row of rings is broken: the whole city is sorry.
	ctx.Cue:Subscribe("Flight.ChainBroke", function(left: any)
		if type(left) == "number" and left >= 3 then
			Place.Sigh = true
		end
	end)
end

return WorldNeon
