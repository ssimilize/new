--!strict
--[[
	The hat thief: a den full of hats, and somebody under one that does not fit. Make the hat right, or whoever wears it: both are good.

		Hat.make(seed) -> { rounds = { { hat, head, recipe } }, lost = { recipe } }     sizes both have when the round begins, 0 or 1
		Hat.frame(place) -> frame of the den for Fit, ahead 0 = its back wall, as in the mouse hole
	A round is solved as soon as hat and head have the same size; then it looks into its spoon for SPOON seconds, and does not like itself
	yet, or does. No light is needed: whichever is too large can always be made small.
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Hat = {}

Hat.ROUNDS = 3
Hat.SPOON = 2.4 -- seconds
Hat.LONG, Hat.WIDE, Hat.TALL = 40, 26, 15 -- the den: one room of a burrow
Hat.IN = 9 -- ahead: where one lands
Hat.AT = 23 -- ahead: where it stands
Hat.HATS = {
	"toon/hat_party",
	"toon/hat_chef",
	"toon/hat_mushroom",
	"toon/hat_propeller",
	"plush/hat_bunny",
	"plush/hat_nightcap",
	"toon/hat_crown",
}

function Hat.make(seed: number): any
	local rng = Rng.new(seed)
	local hats = rng:Shuffle(table.clone(Hat.HATS))
	local rounds = {}
	for n = 1, Hat.ROUNDS do
		-- first it always sits in the dark; later the hat may be a thimble on a great head as well
		local large = n == 1 or rng:Chance(0.5)
		rounds[n] = { hat = if large then 1 else 0, head = if large then 0 else 1, recipe = hats[n] }
	end
	return { rounds = rounds, lost = { hats[4], hats[5], hats[6], hats[7] } }
end

function Hat.frame(place: any): any
	return { x = place.x, z = place.z, turn = place.turn or 0 }
end

return Hat
