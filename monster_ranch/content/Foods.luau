--!strict
--[[
	Foods: 27 things to give from the hand, three for each world. They make nobody heavier; stars do that. Every
	pet loves one of them for ever and refuses a few (systems/decor Rules.favourite, Rules.taste).

	  id       also the recipe <world>/food_<id>       world  where it grows: there it is given from
	  bites    how many until it is gone               index  its place in this list
]]

export type Food = { id: string, name: string, world: string, bites: number, index: number }

local List: { Food } = {}

local function row(world: string, id: string, name: string, bites: number?)
	table.insert(List, { id = id, name = name, world = world, bites = bites or 2, index = #List + 1 })
end

row("toon", "apple", "Shiny apple")
row("toon", "carrot", "Crunchy carrot", 3)
row("toon", "honey", "Honeycomb")

row("jelly", "worm", "Gummy worm", 3)
row("jelly", "cube", "Wobble cube", 1)
row("jelly", "tea", "Bubble tea")

row("clay", "mudpie", "Mud pie")
row("clay", "corn", "Roasted corn", 3)
row("clay", "dumpling", "Clay dumpling", 1)

row("plush", "berry", "Felt strawberry")
row("plush", "button", "Button cookie")
row("plush", "spaghetti", "Yarn spaghetti", 3)

row("foil", "popcorn", "Popcorn", 3)
row("foil", "candy", "Candy apple")
row("foil", "cotton", "Cotton candy")

row("painted", "rainbow", "Rainbow berries", 3)
row("painted", "pop", "Paint pop")
row("painted", "melon", "Brushed melon")

row("film", "hotdog", "Hot dog")
row("film", "pie", "Clown pie", 1)
row("film", "soda", "Ink soda")

row("fluff", "cone", "Snow cone")
row("fluff", "mallow", "Marshmallow", 1)
row("fluff", "milk", "Warm milk")

row("moon", "cheese", "Moon crumb cheese")
row("moon", "star", "Star cookie")
row("moon", "noodles", "Space noodles", 3)

local ById: { [string]: Food } = {}
for _, food in List do
	ById[food.id] = food
end

return { List = List, ById = ById }
