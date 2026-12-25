-- Dynamo: the rules of what comes out of the dynamo. The numbers: Config.DYNAMO.
local Dynamo = {}

--[[
	The string of lamps round a yard: a square of half width `half` about its middle, three lamps a side, twelve in all.
	-> { { x, z, turn } } in the frame of the ranch: where the middle of each third of a side lies, and how it is turned (radians).
]]
function Dynamo.string(half: number): { any }
	local list = {}
	local step = half * 2 / 3
	for side = 0, 3 do
		local turn = side * math.pi / 2
		for n = -1, 1 do
			local along = n * step
			table.insert(list, {
				x = math.cos(turn) * along + math.sin(turn) * half,
				z = math.cos(turn) * half - math.sin(turn) * along,
				turn = turn,
			})
		end
	end
	return list
end

-- Where the cabin is after so much of one turn (0 to 1) of a wheel: studs sideways and up from where one got in, at the bottom.
function Dynamo.cabin(share: number, radius: number): (number, number)
	local a = math.clamp(share, 0, 1) * 2 * math.pi
	return radius * math.sin(a), radius * (1 - math.cos(a))
end

return Dynamo
