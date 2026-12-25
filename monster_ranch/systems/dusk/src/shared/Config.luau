--[[
	Dusk: numbers and rows. Seconds and studs.

	Giants   id, figure (client/Figures), foot = radius he stands on, high, gifts = pieces for the home (content/Decor), one for each time he was helped
	         opens = his row in content/Opening; icon = his mark on the screen
	         gait = { hops, arc, rest = share of a hop on the ground, bang = how hard he comes down }: how he comes over the horizon
	         order = his three wishes: for each a list the seed takes one of; mixed = true: the three in any order
	         joy = how he is happy, seconds from one beat to the next (shared/Joy)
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
	BOOKS = 1200, -- so long before he is due he asks the Hills for his time: gongs, wonders and the train are told ten minutes ahead
	LATE = 600, -- more than that behind his own time, and he stays away
	SOON = 240, -- from then on his cap may hang over the meadow (systems/caps)
	TOLD = 60, -- so long before he comes everybody is told

	COMES = 45,
	GOES = 40,
	FAR = 1700, -- from there, and back to there

	WISHES = 3,
	WISH = 72, -- so long at most, then he helps himself
	GLAD = 5,
	JOY = 66,

	NEAR = 280, -- who counts as being there
	STARS = { 150, 500 },
	PAR = 30, -- so many seconds of help are a full share
	HANDS = 0.4, -- of all who are there so many have to do it together
	MOST = 8,

	Giants = {
		{
			id = "king",
			opens = "dusk",
			figure = "king",
			icon = "crown",
			gait = { hops = 13, arc = 62, rest = 0.22, bang = 1 },
			order = { { "cherry" }, { "tower" }, { "race", "wobble", "hug" } },
			mixed = true,
			joy = 3,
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
			opens = "dusk_kitten",
			figure = "kitten",
			icon = "paw",
			gait = { hops = 9, arc = 84, rest = 0.4, bang = 0.7 },
			order = { { "mouse" }, { "cherry", "race", "wobble" }, { "cradle" } },
			joy = 1.5,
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
		{
			id = "angler",
			opens = "dusk_angler",
			figure = "angler",
			icon = "moon",
			gait = { hops = 6, arc = 34, rest = 0, bang = 0 },
			order = { { "glow" }, { "cherry", "hug" }, { "shade" } },
			joy = 3,
			scale = 2.7,
			foot = 42,
			high = 138,
			gifts = { "jelly_whale", "film_lamp", "jelly_clam", "plush_bed", "jelly_aqua", "film_spot" },
			things = {
				box = { "angler/clam", 1.35, 0 },
				lost = { "angler/whale", 1.5, 14 },
				rug = { "angler/pillow", 1.5, 0 },
			},
		},
		{
			id = "kraken",
			opens = "dusk_kraken",
			figure = "kraken",
			icon = "bubble",
			gait = { hops = 16, arc = 7, rest = 0, bang = 0.35 },
			order = { { "skip" }, { "wobble", "hug" }, { "juggle" } },
			joy = 0.75,
			scale = 1.12,
			foot = 46,
			high = 92,
			gifts = {
				"jelly_octo",
				"fluff_globe",
				"jelly_soda",
				"foil_river",
				"painted_swing",
				"jelly_choir",
			},
			things = {
				seat = { "kraken/barrel", 0.95, 5 },
				rug = { "kraken/belt", 1.35, 0 },
			},
		},
		{
			id = "sheep",
			opens = "dusk_sheep",
			figure = "flock",
			icon = "cloud",
			gait = { hops = 11, arc = 30, rest = 0.3, bang = 0.6 },
			order = { { "leap" }, { "cherry", "race" }, { "thump" } },
			joy = 0.6,
			scale = 1,
			foot = 46,
			high = 148,
			gifts = {
				"fluff_sheep",
				"painted_swing",
				"fluff_pit",
				"plush_hammock",
				"fluff_dandelion",
				"plush_clock",
			},
			things = {
				run = { "sheep/lamb", 1.3, 0 },
				gallop = { jump = 7, gap = 0.55, way = true },
				box = { "sheep/hay", 1.25, 10 },
				lost = { "sheep/lamb", 1.3, 12 },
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
