--!strict
--[[
	Work: the twelve workplaces (design/wild/NUMBERS.md 6). A place makes one kind of goods, takes something for it, or helps the
	places beside it. All of it is seen: what lies in front of a place is what is in the store.

	  makes    goods        takes   what goes in, one for one (several: whatever is there, both together give two)
	  helps    { near = how many places beside it, times = so much quicker, only = this place }
	  name     for the map and for voices; no list shows it
]]
export type Place = {
	id: string,
	name: string,
	makes: string?,
	takes: { string }?,
	helps: { near: number, times: number, only: string? }?,
}

local List: { Place } = {
	{ id = "garden", name = "Garden", makes = "crop" },
	{ id = "mill", name = "Mill", makes = "flour" },
	{ id = "fetch", name = "Fetching post", makes = "bale" },
	{ id = "collector", name = "Collector", makes = "star" },
	{ id = "post", name = "Post", makes = "letter" },
	{ id = "oven", name = "Oven", makes = "treat", takes = { "crop", "flour" } },
	{ id = "press", name = "Press", makes = "block", takes = { "bale" } },
	{ id = "dye", name = "Dye tub", makes = "dye", takes = { "bale" } },
	{ id = "rain", name = "Rain cloud", helps = { near = 1, times = 2, only = "garden" } },
	{ id = "dynamo", name = "Dynamo", helps = { near = 2, times = 1.5 } },
	{ id = "copier", name = "Copier", helps = { near = 1, times = 2 } },
	{ id = "tower", name = "Call tower" }, -- visitors come sooner (system home)
}

local ById: { [string]: Place } = {}
for _, row in List do
	ById[row.id] = row
end

return {
	List = List, -- in the order in which goods run
	ById = ById,
	PACE = { 1, 2, 5, 12 }, -- units an hour, by the size of who works there
	OWN = 1.5, -- whose power the place is made for
	BESIDE = 28, -- studs: so far a helper reaches
	NEAR = 16, -- studs from the place to show it something
	PRICE = 150, -- stars for each workplace that stands already
	LAST = 14 * 24, -- hours of being away that are looked at; every store is full long before
	-- Out of the store into the bag: so many units give so much.
	BAG = {
		treat = 1,
		star = 25, -- stars a unit
		bale = 3, -- stuffs a unit
		block = 8, -- units for a toy
		dye = 4, -- units for a pot
		letter = 6, -- units for a present
	},
}
