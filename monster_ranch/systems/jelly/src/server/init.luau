--[[
	Jelly, server: says with the clients what one stands on in the lagoon, and how much of it Medusa holds in her lungs (Land:RegisterTide). What happens there by itself follows from the clock.
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Clock = require(Shared.Clock)
local Place = require(Shared.Place)

local Jelly = { Name = "Jelly", Dependencies = { "Land" } }

function Jelly.Init(ctx)
	local Land = ctx:GetSystem("Land")
	Land:RegisterTop("jelly_bell", Place.face)
	Land:RegisterTop("jelly_bridge", Place.deck)
	Land:RegisterTide("lagoon", Clock.breath)
end

return Jelly
