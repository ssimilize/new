-- Comic City, client: gives the world to the Stack, which builds it when somebody comes near.
local Moments = require(script.Moments)
local Pages = require(script.Pages)
local Place = require(script.Place)

local WorldComic = { Name = "WorldComic" }

function WorldComic.Init(ctx: any)
	local stack = ctx.World and ctx.World.Stack
	if not stack then
		return
	end
	Moments.Say = ctx.UI.Say
	Pages.Calm = function(): boolean
		return not ctx.Prefs.Motion()
	end
	stack:Add(Place)
	-- What the bubbles talk about: how this flight goes.
	local flight = Moments.Flight
	ctx.Cue:Subscribe("Flight.Began", function()
		flight.chain, flight.hit, flight.broke = 0, false, false
	end)
	ctx.Cue:Subscribe("Flight.Ring", function(ring: any)
		if type(ring) == "table" and type(ring.chain) == "number" then
			flight.chain = ring.chain
			Place.Bang = ring.chain
		end
	end)
	ctx.Cue:Subscribe("Flight.ChainBroke", function(left: any)
		flight.chain = 0
		flight.broke = type(left) == "number" and left >= 3
	end)
	ctx.Cue:Subscribe("Flight.Hit", function()
		flight.hit = true
	end)
end

return WorldComic
