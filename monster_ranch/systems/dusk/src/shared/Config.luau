--[[
	Dusk: numbers and rows. Seconds and studs.

	Giants   id, figure (client/Figures), foot = radius he stands on, high, gifts = pieces for the home (content/Decor), one for each time he was helped
	         voice = the line whose voice it has, or nil
	         things = what stands round him: { recipe, scale, high = its origin over the ground }. seat; run, and how: gallop = { jump, gap = seconds from
	         one to the next, way = its nose goes first }; rug; box; lost = what is in the box; tower = { recipes, step = so high one lies over the next }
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
			things = {
				seat = { "dusk/doughnut", 0.85, 2.5 },
				run = { "dusk/star", 4, 9 },
				gallop = { jump = 6, gap = 0.35, way = false },
				rug = { "dusk/cookie", 1.7, 1.5 },
				box = { "dusk/cupcake", 1.15, 8.5 },
				lost = { "dusk/cherry", 0.55, 14 },
				tower = { { "dusk/wafer" }, 6.1 },
			},
		},
		{
			id = "kitten",
			figure = "kitten",
			scale = 1.5,
			foot = 53,
			high = 100,
			voice = "staticat",
			gifts = { "plush_yarn", "plush_music", "film_train", "plush_chair", "foil_drummer", "plush_fort" },
			things = {
				seat = { "dusk/drum", 0.95, -5.4 },
				run = { "dusk/mouse", 1.4, 0 },
				gallop = { jump = 1.6, gap = 0.75, way = true },
				rug = { "dusk/cushion", 1, 2 },
				box = { "dusk/box", 1.15, 8.8 },
				lost = { "dusk/wool", 0.7, 14 },
				tower = { { "dusk/block_red", "dusk/block_teal", "dusk/block_blue" }, 12.2 },
			},
		},
	},
	ById = {} :: { [string]: any },
	Stands = {} :: { [string]: { x: number, z: number, fx: number, fz: number } },
}

for _, row in Config.Giants do
	Config.ById[row.id] = row
end

for land, at in Skies.BLOOMS do
	local middle, far = Lands.ById[land], math.sqrt(at.x ^ 2 + at.z ^ 2)
	Config.Stands[land] = { x = middle.x + at.x, z = middle.z + at.z, fx = at.x / far, fz = at.z / far }
end

return Config
