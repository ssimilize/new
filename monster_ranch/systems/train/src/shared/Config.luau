--!strict
--[[
	Train: numbers. Seconds, studs, studs a second.

	Villages   the houses he takes: things of the land with one of these recipes, no farther than r from there (from the middle of the land)
	Rooms      x, z under the land where the inside of the train lies, far below; the floor is at UNDER. turn = the way it looks
	Kinds      the six wagons, `built` = it may come
]]

local Wonders = require(game:GetService("ReplicatedStorage").Content.Wonders)

local GONG = Wonders.HOUR / 3

local Config = {
	EVERY = 5 * GONG, -- after every fifth gong, 95 minutes: no whole number of times into a day (D169)
	FIRST = Wonders.FIRST, -- so long after that gong
	TOLD = 45, -- so long before one hears him whistle far away
	LONG = 540, -- then he has enough and goes, if nobody is in his way or in his train
	BOOKS = 135, -- so long before his time he asks the Hills for it
	GAP = 300, -- a place later than that he does not take, but
	AGAIN = 120, -- asks again after so long
	LATE = 3000, -- behind his time he stops asking, and leaves this time out
	OVER = 1500, -- nobody may keep him longer than this
	BEFORE = 330, -- studs of rail before the village: there he comes out of his painted tunnel

	FAST = 30,
	SLOW = 11, -- past the village: he has to swallow
	STOPS = 8, -- lights on the rails that stop him dead
	GIVES = 1.6, -- how quickly he loses speed, and how slowly he has steam again
	TAKES = 5.5,
	REACH = { 4, 7, 15, 40 }, -- how far to the side of the rails a body of that size still pushes
	STEP = 0.5, -- so often the server weighs who stands in his way

	-- He is so long: the engine to the last platform, and where the hole for a kitten is, behind his nose
	NOSE = 15, -- before the middle of the engine
	CARS = { 0, 34, 63, 92 }, -- middles behind the middle of the engine
	TAIL = 111, -- the last platform, behind the middle of the engine
	HOLE = 92,
	WIDE = 6.5, -- half of it
	BOARD = { 9, 10 }, -- how near a kitten has to be to the hole, a horse to the platform
	RAILS = { 120, 62 }, -- laid so far before his nose, and still there behind his tail

	SUCK = 2.1, -- a house flies so long
	SWALLOW = 15, -- studs of rail from one house to the next

	UNDER = -400,
	LAND = -200, -- below this one is inside
	PLACES = 6, -- so many may get in

	POP = { hold = 1.6, fly = 2.4, gap = 0.42 }, -- after the third hiccup: he swells; a house flies home; the next one
	SHINE = 90,
	GONE = 75, -- so long the end of the story is played
	STARS = 520, -- once a game day; four minutes of play at 130
	HELPED = 130, -- who only stood in his way
	GIFT = 30, -- a folk child gets its house back

	Villages = {
		toon = { x = -330, z = -304, r = 100, is = { ["toon/cottage"] = true } },
		plush = { x = -348, z = -437, r = 85, is = { ["plush/isle_hat"] = true, ["plush/isle_cap"] = true } },
		jelly = { x = 190, z = -165, r = 75, is = { ["jelly/isle_cake"] = true } },
	} :: { [string]: any },

	Rooms = {
		toon = { x = -60, z = 20 },
		plush = { x = 60, z = 60 },
		jelly = { x = -120, z = -60 },
	} :: { [string]: any },

	Kinds = {
		{ id = "sleep", built = true },
		{ id = "jars", built = true },
		{ id = "loot", built = true },
		{ id = "upside", built = true },
		{ id = "kitchen", built = true },
		{ id = "stoker", built = true },
	},
}

return Config
