--!strict
--[[
	Kitchen: the cook tidies his shelves by throwing everything over his shoulder. In every round a cup and a pot fall, and long before that their
	shadows lie on the floor. A kitten catches the cup, a horse the pot; a pot on a kitten is a hat for a moment. SIX caught, and the door opens.

		state = { seed, start = false | unix, round = the last one that has landed, got = n, last = { round, size, who } | false, open }
		Kitchen.lands(state, round) -> unix        Kitchen.drop(state, round, size) -> x, z
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Kitchen = { NEED = 6, FIRST = 4, EVERY = 3.8, FALL = 0.9, REACH = { [0] = 3.2, [1] = 5 } }

function Kitchen.new(rng: any): any
	return { seed = rng:Int(1, 1e6), start = false, round = 0, got = 0, last = false, open = false }
end

function Kitchen.lands(state: any, round: number): number
	return state.start + Kitchen.FIRST + (round - 1) * Kitchen.EVERY
end

-- The cup and the pot never fall on the same spot, and never far from the middle.
function Kitchen.drop(state: any, round: number, size: number): (number, number)
	local rng = Rng.new(state.seed + round * 7)
	local side = if rng:Chance(0.5) then 1 else -1
	local ax, az, bx, bz = rng:Float(2.5, 7), rng:Float(14, 30), rng:Float(2.5, 6), rng:Float(14, 30)
	if size == 0 then
		return ax * side, az
	end
	return -bx * side, bz
end

function Kitchen.step(state: any, bodies: { any }, now: number, _world: any): { any }
	local facts = {}
	if state.open then
		return facts
	elseif not state.start then
		if #bodies > 0 then
			state.start = now
			table.insert(facts, { what = "start" })
		end
		return facts
	end
	local round = state.round + 1
	if now < Kitchen.lands(state, round) then
		return facts
	end
	state.round = round
	for size = 0, 1 do
		local x, z = Kitchen.drop(state, round, size)
		local best, bonk = nil, nil
		for _, body in bodies do
			if not body.pal and (body.x - x) ^ 2 + (body.z - z) ^ 2 <= Kitchen.REACH[size] ^ 2 then
				if body.size == size then
					best = best or body
				else
					bonk = bonk or body
				end
			end
		end
		if best then
			state.got += 1
			table.insert(facts, { what = "catch", n = state.got, who = best.id, size = size, round = round })
		else
			table.insert(facts, { what = "crash", who = bonk and bonk.id or nil, size = size, round = round })
		end
	end
	if state.got >= Kitchen.NEED then
		state.open = true
		table.insert(facts, { what = "open" })
	end
	return facts
end

function Kitchen.hint(state: any, body: any): any
	if not state.start then
		return { x = 0, z = 14 }
	end
	local size = math.min(1, body.size)
	local x, z = Kitchen.drop(state, state.round + 1, size)
	return { x = x, z = z, size = size }
end

return Kitchen
