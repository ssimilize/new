--!strict
--[[
	Callers: the folk who come by with a wish, so that also a ranch without monsters as guests has somebody at the gate. They are cousins
	of those in the land: the same figure (folk/Looks `look`), something else in the hand. A kitten for its wishes: everybody is as small
	as you.

	  first     the wish it brings when it can; so the very first evening tells the whole story (FILM.md two, 9)

		Callers.pick(user, visit) -> row          Callers.ById[id]
]]

export type Caller = { id: string, look: string, first: string }

local List: { Caller } = {
	{ id = "washer", look = "washer", first = "tub" },
	{ id = "porter", look = "porter", first = "jump" },
	{ id = "uncle", look = "uncle", first = "bed" },
}

local ById: { [string]: Caller } = {}
for _, row in List do
	ById[row.id] = row
end

local Callers = { List = List, ById = ById }

-- The first visit is the goose; after that they take turns, on every ranch in another order.
function Callers.pick(user: number, visit: number): Caller
	return List[if visit <= 1 then 1 else (user + visit) % #List + 1]
end

return Callers
