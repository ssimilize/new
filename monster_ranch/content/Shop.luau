--!strict
--[[
	Shop: what is sold for Robux. Looks only. Every hat and toy in a box can be had for hearts as well, so nobody misses
	anything. The second side of a season holds things of its own and never leaves the shop. Nothing here is a number or a chance.
	The system is off (content/Release.luau).

	  id       saved with a purchase that waits, so it never changes
	  robux    the price on the card; the platform's own window says it again before anybody pays
	  product  the developer product of the experience. 0 = not made yet: the card is not shown
	  gives    things of content/Toys.luau                     season   its second side; `gives` says what lies there
]]

local replicated = game:GetService("ReplicatedStorage")
local Seasons = require(replicated.Content.Seasons)
local Toys = require(replicated.Content.Toys)
local Worlds = require(replicated.Content.Worlds)

export type Product = {
	id: string,
	name: string,
	world: string?,
	season: string?,
	robux: number,
	product: number,
	gives: { string },
}

local List: { Product } = {}

local BOX: { [string]: { robux: number, product: number } } = {
	toon = { robux = 99, product = 0 },
	jelly = { robux = 79, product = 0 },
	clay = { robux = 79, product = 0 },
	plush = { robux = 79, product = 0 },
	foil = { robux = 79, product = 0 },
	painted = { robux = 79, product = 0 },
	film = { robux = 79, product = 0 },
	fluff = { robux = 79, product = 0 },
	moon = { robux = 79, product = 0 },
}
for _, world in Worlds.List do
	local gives = {}
	for _, list in { Toys.Hats :: { any }, Toys.Toys :: { any } } do
		for _, row in list do
			if row.world == world.id and row.hearts > 0 then
				table.insert(gives, row.id)
			end
		end
	end
	local box = BOX[world.id]
	table.insert(List, {
		id = "box_" .. world.id,
		name = world.name,
		world = world.id,
		robux = box.robux,
		product = box.product,
		gives = gives,
	})
end

-- The second side of a season's road: things of its own, no better than those of the free side. It never closes.
local SIDE: { [string]: { robux: number, product: number } } = {
	lantern = { robux = 249, product = 0 },
	spring = { robux = 249, product = 0 },
}
for _, season in Seasons.List do
	local gives = {}
	for _, stop in season.stops do
		table.insert(gives, stop.more)
	end
	local side = SIDE[season.id]
	table.insert(List, {
		id = "season_" .. season.id,
		name = season.name,
		season = season.id,
		robux = side.robux,
		product = side.product,
		gives = gives,
	})
end

local ById: { [string]: Product } = {}
for _, row in List do
	ById[row.id] = row
end

return { List = List, ById = ById }
