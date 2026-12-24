--!strict
--[[
	Four-gate race: another course every game day, the same for everybody.

		Race.make(seed, place) -> { { x, z, size, turn } }     place.way = the points a course can use, in order, from start to end
	A hoop is as wide as the body it wants. Neighbours never want the same; no more than HOUSES houses, for three lights are enough.
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Race = {}

Race.GATES = 6
Race.HOUSES = 2
Race.INNER = { 2.3, 7, 21, 70 } -- studs from the middle of a hoop to its rim, by size

function Race.make(seed: number, place: any): { any }
	local rng = Rng.new(seed)
	local way = place.way
	local drop: { [number]: boolean } = {}
	for _ = 1, #way - Race.GATES do
		local n
		repeat
			n = 1 + math.floor(rng:Next() * (#way - 1)) -- the last one stays: there the feast is
		until not drop[n]
		drop[n] = true
	end
	local gates, houses, last = {}, 0, 1
	for n, point in way do
		if not drop[n] then
			local can = {}
			for size = 0, 2 do
				if size ~= last and (size < 2 or houses < Race.HOUSES) then
					table.insert(can, size)
				end
			end
			last = can[1 + math.floor(rng:Next() * #can)]
			houses += if last == 2 then 1 else 0
			table.insert(gates, { x = point[1], z = point[2], size = last, turn = 0 })
		end
	end
	local x, z = place.x, place.z
	for n, gate in gates do
		local after = gates[n + 1] or gate
		gate.turn = math.atan2(after.x - x, after.z - z) -- it stands across the way
		x, z = gate.x, gate.z
	end
	return gates
end

return Race
