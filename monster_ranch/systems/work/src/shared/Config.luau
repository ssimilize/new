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
	OPEN = { garden = true, mill = true, oven = true }, -- the ones whose four works there are: the others cannot be built yet
	FRUIT = 3, -- treats in a basket
	NEAR = 16, -- studs from the place to show it something
	PARTY = { seconds = 300, near = 46, hear = 80 }, -- so long, so near one is part of it, and so far one hears it
	PRICE = 150, -- stars for each workplace that stands already
}
