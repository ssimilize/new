--!strict
--[[
	Tug: which of those who go along has never done something that is open near here, and wants to (activity 57, first times).

		Tug.pick(team, places) -> friend | nil, place | nil
		    team = { { id, memories = { [kind] = any } } }, the one that is ridden first
		    places = { { id, memory, far } }          open, not solved; far in studs from the player
	The nearest place wins, and there the first of the team that lacks its picture: so the one that is ridden asks most often.
]]
local Tug = {}

Tug.NEAR, Tug.FAR = 45, 260 -- studs: what is nearer one sees anyway
Tug.REST = 300 -- seconds between two of them
Tug.FIRST = 60 -- and before the first one of a visit

export type Friend = { id: string, memories: { [string]: any } }
export type Place = { id: string, memory: string?, far: number }

function Tug.pick(team: { Friend }, places: { Place }): (Friend?, Place?)
	local friend: Friend?, best: Place? = nil, nil
	for _, place in places do
		if place.memory and place.far >= Tug.NEAR and place.far <= Tug.FAR then
			if best == nil or place.far < best.far then
				for _, one in team do
					if not one.memories[place.memory] then
						friend, best = one, place
						break
					end
				end
			end
		end
	end
	return friend, best
end

return Tug
