--!strict
--[[
	Memories: the 36 kinds of first times (DESIGN.md 2). Each counts once for each monster; so many of them and it can hold
	a bigger body (content/Big, MEMORIES). `system` says who notices it: that system calls Friends:Remember(player, id).
]]

export type Memory = { id: string, name: string, system: string }

local List: { Memory } = {
	{ id = "bridge", name = "First bridge", system = "mount" },
	{ id = "jump", name = "First leap over a gap", system = "mount" },
	{ id = "swim", name = "First swim", system = "mount" },
	{ id = "view", name = "First far view as a hill", system = "mount" },
	{ id = "grass", name = "First walk under the grass", system = "mount" },
	{ id = "bath", name = "First bath in another stuff", system = "mount" },
	{ id = "land", name = "First new land", system = "mount" },
	{ id = "rain", name = "First rain together", system = "land" },
	{ id = "night", name = "First night under the stars", system = "land" },
	{ id = "pour", name = "First Big for a thing", system = "big" },
	{ id = "borrow", name = "First borrowed lights", system = "big" },
	{ id = "fight", name = "First fight", system = "ring" },
	{ id = "giant", name = "First tickled giant", system = "ring" },
	{ id = "duet", name = "First duet", system = "ring" },
	{ id = "rescue", name = "First time it saved a friend", system = "ring" },
	{ id = "friend", name = "First friend it brought home", system = "hold" },
	{ id = "snack", name = "Favourite snack", system = "hold" },
	{ id = "power", name = "First trick out in the world", system = "powers" },
	{ id = "house", name = "First thing you built", system = "home" },
	{ id = "nap", name = "First nap at home", system = "home" },
	{ id = "visitor", name = "First visitor", system = "home" },
	{ id = "work", name = "First work", system = "work" },
	{ id = "hill", name = "First Hill", system = "hills" },
	{ id = "hollow", name = "First Hollow", system = "hills" },
	{ id = "dream", name = "First dream", system = "dreams" },
	{ id = "deep", name = "First dream five floors deep", system = "dreams" },
	{ id = "egg", name = "First egg", system = "nests" },
	{ id = "race", name = "First race", system = "tasks" },
	{ id = "hole", name = "First mouse hole", system = "tasks" },
	{ id = "gap", name = "First problem put right", system = "tasks" },
	{ id = "herd", name = "First herd led home", system = "tasks" },
	{ id = "rival", name = "First rival", system = "folk" },
	{ id = "cup", name = "First cup", system = "folk" },
	{ id = "seesaw", name = "First seesaw", system = "leap" },
	{ id = "print", name = "First footprint", system = "story" },
	{ id = "photo", name = "First photo", system = "story" },
}

local ById: { [string]: Memory } = {}
for _, row in List do
	ById[row.id] = row
end

return { List = List, ById = ById }
