--!strict
--[[
	Seasons: roads of looks. Each flight that lands and each wish brings a step; a stop of the road holds one thing on the free side
	and one on the second side. A season begins on its date and never ends: whoever comes later walks the same road and finds the
	same things. No chance, no days to keep, nothing that disappears.

	  id        saved, so it never changes; the world of its things: <id>_<name> in content/Toys.luau and content/Decor.luau
	  startsAt  unix seconds, a Saturday 15:00 UTC; 0 = from the first day on
	  stops     { at = steps from the start, free = id, more = id }
]]

export type Stop = { at: number, free: string, more: string }
export type Season = { id: string, name: string, icon: string, startsAt: number, stops: { Stop } }

local List: { Season } = {
	{
		id = "lantern",
		name = "Lantern Nights",
		icon = "moon",
		startsAt = 0,
		stops = {
			{ at = 3, free = "lantern_lamp", more = "lantern_star" },
			{ at = 8, free = "lantern_ball", more = "lantern_stove" },
			{ at = 14, free = "lantern_tree", more = "lantern_jar" },
			{ at = 22, free = "lantern_owl", more = "lantern_moon" },
			{ at = 32, free = "lantern_moth", more = "lantern_boats" },
			{ at = 44, free = "lantern_hammock", more = "lantern_cake" },
			{ at = 58, free = "lantern_dragon", more = "lantern_tower" },
			{ at = 75, free = "lantern_parade", more = "lantern_lighthouse" },
		},
	},
	{
		id = "spring",
		name = "Sneezy Spring",
		icon = "leaf",
		startsAt = 1804345200, -- Sat 6 Mar 2027
		stops = {
			{ at = 3, free = "spring_sprout", more = "spring_can" },
			{ at = 8, free = "spring_ball", more = "spring_pond" },
			{ at = 14, free = "spring_beehive", more = "spring_snail" },
			{ at = 22, free = "spring_frog", more = "spring_tulip" },
			{ at = 32, free = "spring_ladybird", more = "spring_worm" },
			{ at = 44, free = "spring_cloud", more = "spring_egg" },
			{ at = 58, free = "spring_butterfly", more = "spring_bee" },
			{ at = 75, free = "spring_cherry", more = "spring_mole" },
		},
	},
}

local ById: { [string]: Season } = {}
for _, season in List do
	ById[season.id] = season
end

return { List = List, ById = ById }
