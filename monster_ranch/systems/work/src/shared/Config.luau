--!strict
--[[
	Work: the twelve workplaces. Every place makes works (content/Works); some fill a crate beside it as well, some take out of the crates
	of others, some help their neighbours. The numbers: Tables.luau.

	  makes    what lies in its crate        takes   out of whose crates it works
	  name     for the map and for voices; no list shows it
]]
export type Place = {
	id: string,
	name: string,
	makes: string?,
	takes: { string }?,
}

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

local List: { Place } = {
	{ id = "garden", name = "Garden", makes = "fruit" },
	{ id = "mill", name = "Mill", makes = "flour" },
	{ id = "fetch", name = "Fetching post", makes = "bale" },
	{ id = "collector", name = "Collector" },
	{ id = "post", name = "Post" },
	{ id = "oven", name = "Oven", takes = { "fruit", "flour" } },
	{ id = "press", name = "Press", makes = "stone", takes = { "bale" } },
	{ id = "dye", name = "Dye tub", takes = { "bale" } },
	{ id = "rain", name = "Rain cloud" },
	{ id = "dynamo", name = "Dynamo" },
	{ id = "copier", name = "Copier" },
	{ id = "tower", name = "Call tower" }, -- visitors come sooner (system home)
}

local ById: { [string]: Place } = {}
for _, row in List do
	ById[row.id] = row
end

return {
	List = List, -- in the order in which goods run
	ById = ById,
	-- their four works are there: no other can be built yet
	OPEN = {
		garden = true,
		mill = true,
		fetch = true,
		oven = true,
		press = true,
		dye = true,
		tower = true,
		post = true,
		rain = true,
		collector = true,
		dynamo = true,
		copier = true,
	},
	FRUIT = 3, -- treats in a basket
	NEAR = 16, -- studs from the place to show it something
	PARTY = { seconds = 300, near = 46, hear = 80 }, -- so long, so near one is part of it, and so far one hears it
	-- Stars for a workplace: each has its own, none grows dearer because one has more of them (NUMBERS.md 21.28). A ranch starts
	-- with the mill.
	PRICE = {
		mill = 100,
		garden = 150,
		oven = 150,
		fetch = 200,
		post = 250,
		press = 300,
		dye = 350,
		collector = 400,
		rain = 450,
		dynamo = 500,
		copier = 550,
		tower = 600,
	},
	-- The washing line, in the frame of a ranch: beside the gate (Home Config.GATE). near = studs at which one is at it.
	LINE = { x = -23, z = 46, near = 16 },
	-- What comes out of the dye tub (shared/Dye, server/Dye).
	DYE = {
		coats = { "candy", "rainbow", "frost", "ember", "aurora" }, -- one pot after the other: looks of content/Coats, for a while
		seconds = 1440, -- a game day: so long a colour stays
		face = { near = 40, seconds = 30 }, -- war paint: so near the wild one, so long it stays on
		-- wide = half its width as it was drawn; beyond = studs past its footprint the server still believes; again = seconds
		fountain = { coat = "rainbow", wide = 4.6, beyond = 8, again = 10 },
		hill = { looks = { "pink", "lilac", "orange" }, beyond = 12 }, -- one new colour after the other
	},
	-- What comes out of the call tower (shared/Tower, server/Tower). beyond = studs past its footprint the server still believes
	TOWER = {
		shell = { wishes = { "moon", "choir", "party" }, seconds = Lands.DAY }, -- ids of dreams' wishes; a game day
		-- near = studs to the wild one; armed = seconds the fight may take to begin; long = a song ends at the latest; beat = seconds
		song = { near = 40, armed = 60, long = 120, beat = 0.25 },
		bell = { beyond = 12, seconds = 90 }, -- so long the way to the gate stays on a friend's screen
		horn = { beyond = 12 },
	},
	-- What goes out of the post (shared/Post, server/Post). A day = a game day in seconds
	POST = {
		-- out = studs from the middle of her ranch, past the gate, where the invited one waits; mark = seconds the way is shown
		invitation = { faces = 3, seconds = Lands.DAY, out = 72, mark = 90 },
		-- room = things more in the bag; full = so many she carries before the chest is offered far from home
		chest = { seconds = Lands.DAY, room = 6, full = 12, beyond = 12 },
		camp = { seconds = Lands.DAY, near = 14, scale = 2.5, mark = 120 },
	},
	-- What comes out of the rain cloud (shared/Rain, server/Rain). A day = a game day in seconds
	RAIN = {
		dew = { seconds = Lands.DAY, reach = 220 },
		cans = { seconds = Lands.DAY, times = 2, reach = 40 }, -- reach = studs to a pond they could fill
		bath = { beyond = 12 },
		weather = { seconds = 600 },
	},
	-- What comes out of the collector (shared/Collector, server/Collector)
	COLLECTOR = {
		thread = { seconds = 120, here = 20 }, -- so long the thread of the button stays; so near she has found it
		stars = { seconds = 60 },
		net = { beyond = 12 },
		moon = { times = 3 }, -- so many times as high one jumps under a moon, and on stardust
	},
	-- What comes out of the dynamo (shared/Dynamo, server/Dynamo, client/Dynamo)
	DYNAMO = {
		worm = { seconds = Lands.DAY, deep = -100 }, -- lower than this it is under the ground
		lamps = { seconds = Lands.DAY, half = 36, high = 7 }, -- half = half the side of the square of string
		thunder = { beyond = 12, seconds = 600, times = 4 },
		wheel = { beyond = 10, seconds = 14 }, -- so long takes once round
	},
	-- What comes out of the copier (shared/Copier, server/Copier)
	COPIER = {
		paper = { near = 80, seconds = 60, herd = 6, round = 7 }, -- wild ones so near come, at most so many, to so far from it
		mirror = { beyond = 12, seconds = Lands.DAY }, -- not again before
		globe = { beyond = 12, seconds = Lands.DAY, snow = 60 },
	},
	-- What comes out of the fetching post (shared/Fetching, server/Fetching).
	CART = { seconds = 720, room = 3 }, -- one ride lasts half a game day; so many things more find room in the bag meanwhile
	-- Shares of the hammock as it was drawn: half its length and width, the feet between low and high; studs thrown up, studs a second on.
	HAMMOCK = { long = 3.2, wide = 1.8, low = -1, high = 3, throw = 30, on = 40, again = 1.4 },
	-- What comes out of the press (shared/Press, server/Press).
	-- Stones nobody asked for, against stars (NUMBERS.md 21.28): so many a real day, each at so much; after the last row none.
	BUY = { { 30, 300 } },
	MEDAL = { near = 14 }, -- studs: so near one is may look at the picture
	DOMINOES = { n = 12, apart = 4, ahead = 6, around = 8 }, -- studs; around = grid steps a row is looked for beside where she stands
	SPRING = { high = 60, reach = 0.36, floor = 8, again = 1.5 }, -- reach = share of its height from its middle; floor = studs of feet over its foot
	BRIDGE = {
		long = 120,
		wide = 14,
		hump = 6, -- studs the middle stands over the straight line between its ends
		steep = 40, -- studs one end may lie higher or lower than the other
		seconds = 1440, -- a game day
		wave = 16, -- studs from the middle stone: whoever passes there has crossed
		deep = 8, -- studs: so much lower the ground has to be for the bridge to look out of the bag
	},
}
