--[[
	Dusk: numbers and rows. Seconds and studs.

	Giants   id, figure (client/Figures), foot = radius he stands on, high, gifts = pieces for the home (content/Decor), one for each time he was helped
	Stands   where he stands in a land, from its middle: the field of blossoms is flat and open. He comes from outside, straight in
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
local Skies = require(game:GetService("ReplicatedStorage").Content.Skies)

local Config = {
	EVERY = 3 * Lands.DAY,
	HOUR = 18.4, -- of the land: the sky is red
	LONG = 440, -- all of it at most
	TOLD = 60, -- so long before he comes everybody is told

	COMES = 45,
	GOES = 40,
	FAR = 1700, -- from there, and back to there
	HOPS = 13,
	ARC = 62, -- how high he hops

	WISHES = 3,
	WISH = 72, -- so long at most, then he helps himself
	GLAD = 5,
	JOY = 66,
	BEAT = 3, -- in his joy he jumps so often, and everybody with him

	NEAR = 280, -- who counts as being there
	THROW = 150, -- so far his jump throws
	STARS = { 150, 500 },
	PAR = 30, -- so many seconds of help are a full share
	HANDS = 0.4, -- of all who are there so many have to do it together
	MOST = 8,

	Giants = {
		{
			id = "king",
			figure = "king",
			scale = 2.1,
			foot = 63,
			high = 87,
			gifts = {
				"jelly_pudding",
				"clay_kiln",
				"jelly_soda",
				"foil_popcorn",
				"jelly_xylo",
				"fluff_cocoa",
			},
		},
	},
	Stands = {} :: { [string]: { x: number, z: number, fx: number, fz: number } },
}

for land, at in Skies.BLOOMS do
	local middle, far = Lands.ById[land], math.sqrt(at.x ^ 2 + at.z ^ 2)
	Config.Stands[land] = { x = middle.x + at.x, z = middle.z + at.z, fx = at.x / far, fz = at.z / far }
end

return Config
