--[[
	Jelly, server: says with the clients what one stands on in the lagoon. What happens there by itself follows from the clock.
]]

local Place = require(game:GetService("ReplicatedStorage").Systems.Jelly.Place)

local Jelly = { Name = "Jelly", Dependencies = { "Land" } }

function Jelly.Init(ctx)
	local Land = ctx:GetSystem("Land")
	Land:RegisterTop("jelly_bell", Place.face)
	Land:RegisterTop("jelly_bridge", Place.deck)
end

return Jelly
