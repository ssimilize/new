--!strict
--[[
	Rules of the season, for server and client.
	  Rules.last(season) -> steps to its end        Rules.stop(season, points) -> how many stops are behind her
	  Rules.key(side, stop) -> the name under which a taken thing is saved
	  Rules.open(now) -> ids of the seasons that have begun, in order
	  Rules.next(walks, open, now) -> the road that gets the next step, or nil when all are walked
	  Rules.waiting(walk, season, both) -> things that can be taken now
]]

local replicated = game:GetService("ReplicatedStorage")
local Seasons = require(replicated.Content.Seasons)

local Rules = {}

export type Walk = { points: number, more: boolean, took: { [string]: boolean } }

function Rules.new(): Walk
	return { points = 0, more = false, took = {} }
end

function Rules.last(season: any): number
	return season.stops[#season.stops].at
end

function Rules.stop(season: any, points: number): number
	local count = 0
	for index, stop in season.stops do
		if points >= stop.at then
			count = index
		end
	end
	return count
end

function Rules.key(side: string, stop: number): string
	return side .. stop
end

function Rules.open(now: number): { string }
	local out = {}
	for _, season in Seasons.List do
		if now >= season.startsAt then
			table.insert(out, season.id)
		end
	end
	return out
end

-- The road she chose while it has stops left, then the first one that has.
function Rules.next(walks: { [string]: Walk }, open: { string }, now: string): string?
	local function left(id: string): boolean
		local walk = walks[id]
		return not walk or walk.points < Rules.last(Seasons.ById[id])
	end
	if table.find(open, now) and left(now) then
		return now
	end
	for _, id in open do
		if left(id) then
			return id
		end
	end
	return nil
end

function Rules.waiting(walk: Walk?, season: any, both: boolean): number
	if not walk then
		return 0
	end
	local count = 0
	for index = 1, Rules.stop(season, walk.points) do
		if not walk.took[Rules.key("free", index)] then
			count += 1
		end
		if both and walk.more and not walk.took[Rules.key("more", index)] then
			count += 1
		end
	end
	return count
end

return Rules
