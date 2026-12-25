--!strict
--[[
	Teams: two teams for a game, as even as it goes, players against each other rather than all on one side. Whoever has a team keeps it.
		Teams.choose(lawn, teams, rng)      teams = { [key] = 1 | 2 } is filled; who[key].team says it to everybody
]]
type Any = any

local Teams = {}

function Teams.choose(lawn: Any, teams: { [string]: number }, rng: Any)
	local count, people = { 0, 0 }, { 0, 0 }
	local order = {}
	for key, body in lawn.bodies do
		local team = teams[key]
		if team then
			count[team] += 1
			people[team] += if body.player then 1 else 0
		else
			table.insert(order, body)
		end
	end
	table.sort(order, function(a, b)
		if (a.player == nil) ~= (b.player == nil) then
			return a.player ~= nil
		end
		return a.key < b.key
	end)
	for _, body in order do
		local team = if body.player and people[1] ~= people[2]
			then (if people[1] < people[2] then 1 else 2)
			elseif count[1] ~= count[2] then (if count[1] < count[2] then 1 else 2)
			else rng:Int(1, 2)
		teams[body.key] = team
		count[team] += 1
		people[team] += if body.player then 1 else 0
	end
	for key, one in lawn.row.who do
		one.team = teams[key]
	end
end

return Teams
