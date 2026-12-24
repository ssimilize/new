--!strict
--[[
	Rival: way 26, the one with the short cuts. It runs the course of a race as fast as a horse, and is as big as each hoop wants just
	before it: whoever watches it learns how. Each time it has won it is slower, and the fifth time it stops at a flower for good.

		Rival.time(place, gates, tries) -> seconds until it is there, math.huge if it never comes
		Rival.at(place, gates, tries, seconds) -> { x, z, turn, size, speed, state }      state = "scrapes" "runs" "smells" "there"
]]
local Rival = {}

Rival.START = 1.4 -- seconds in which it only scrapes with its foot
Rival.CHANGE = 24 -- studs before and behind a hoop at which it is as big as the hoop wants
local PACE = { 46, 40, 35, 30 } -- studs a second, by how often it has won already; a horse of a player runs 60
local FLOWER = 0.55 -- of the fifth leg: there it smells

local function legs(place: any, gates: { any }): ({ number }, number)
	local list, sum = {}, 0
	local x, z = place.x, place.z
	for n, gate in gates do
		list[n] = math.sqrt((gate.x - x) ^ 2 + (gate.z - z) ^ 2)
		sum += list[n]
		x, z = gate.x, gate.z
	end
	return list, sum
end

function Rival.time(place: any, gates: { any }, tries: number): number
	local pace = PACE[tries + 1]
	local _, sum = legs(place, gates)
	return if pace then Rival.START + sum / pace else math.huge
end

function Rival.at(place: any, gates: { any }, tries: number, seconds: number): any
	local list, sum = legs(place, gates)
	local pace = PACE[tries + 1] or PACE[#PACE]
	local way = math.max(0, seconds - Rival.START) * pace
	local state = if way <= 0 then "scrapes" else "runs"
	if not PACE[tries + 1] then
		local flower = 0
		for n = 1, 4 do
			flower += list[n]
		end
		flower += list[5] * FLOWER
		if way >= flower then
			way, state = flower, "smells"
		end
	end
	if way >= sum then
		way, state = sum, "there"
	end
	local x, z = place.x, place.z
	for n, gate in gates do
		if way <= list[n] or n == #gates then
			local share = math.min(1, way / list[n])
			local left, passed = list[n] - way, if n > 1 then way else math.huge
			local size = if left < Rival.CHANGE
				then gate.size
				elseif passed < Rival.CHANGE then gates[n - 1].size
				else 1
			return {
				x = x + (gate.x - x) * share,
				z = z + (gate.z - z) * share,
				turn = math.atan2(-(gate.x - x), -(gate.z - z)),
				size = size,
				speed = if state == "runs" then pace else 0,
				state = state,
			}
		end
		way -= list[n]
		x, z = gate.x, gate.z
	end
	error("a race without gates")
end

return Rival
