--!strict
--[[
	Loot: what he has carried off lies about, small things and large ones. As large as a thing is, one can take it on one's back; it belongs in the
	box of its size, a drawer or a trunk. Whoever changes on the way drops it.

		state = { things = { { size, x, z, look, by = false | who, home = false } }, boxes = { { size, x, z } }, left = n, open }
]]

local Loot = { EACH = 3, TAKE = 3.4, BOX = 5.5 }

local SPOTS = { { -7, 11 }, { 6, 14 }, { -2, 19 }, { 7.5, 24 }, { -7.5, 27 }, { 1.5, 32 } }

function Loot.new(rng: any): any
	local things, order = {}, {}
	for i = 1, #SPOTS do
		order[i] = i
	end
	for i = #order, 2, -1 do
		local k = rng:Int(1, i)
		order[i], order[k] = order[k], order[i]
	end
	for i, spot in order do
		things[i] = {
			size = i % 2,
			look = (i + 1) // 2,
			x = SPOTS[spot][1],
			z = SPOTS[spot][2],
			by = false,
			home = false,
		}
	end
	local side = if rng:Chance(0.5) then 1 else -1
	return {
		things = things,
		boxes = { { size = 0, x = -6.5 * side, z = 40 }, { size = 1, x = 6 * side, z = 39.5 } },
		left = #things,
		open = false,
	}
end

local function near(a: any, b: any, reach: number): boolean
	return (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 <= reach * reach
end

function Loot.step(state: any, bodies: { any }, _now: number, _world: any): { any }
	local facts, by, busy = {}, {}, {}
	if state.open then
		return facts
	end
	for _, body in bodies do
		by[body.id] = body
	end
	for n, thing in state.things do
		local body = thing.by and by[thing.by]
		if thing.by and (not body or body.size ~= thing.size) then
			if body then
				thing.x, thing.z = body.x, body.z
			end
			table.insert(facts, { what = "drop", n = n, who = thing.by })
			thing.by = false
		elseif body then
			busy[thing.by] = true
			thing.x, thing.z = body.x, body.z
			for _, box in state.boxes do
				if box.size == thing.size and near(box, thing, Loot.BOX + 1.5 * thing.size) then
					thing.home, thing.by, busy[body.id] = true, false, nil
					thing.x, thing.z = box.x, box.z
					state.left -= 1
					table.insert(facts, { what = "home", n = n, who = body.id })
				end
			end
		end
	end
	for _, body in bodies do
		if not body.pal and not busy[body.id] then
			for n, thing in state.things do
				if
					not thing.by
					and not thing.home
					and thing.size == body.size
					and near(thing, body, Loot.TAKE + 1.5 * thing.size)
				then
					thing.by, busy[body.id] = body.id, true
					table.insert(facts, { what = "take", n = n, who = body.id })
					break
				end
			end
		end
	end
	if state.left == 0 then
		state.open = true
		table.insert(facts, { what = "open" })
	end
	return facts
end

function Loot.hint(state: any, body: any): any
	for _, thing in state.things do
		if thing.by == body.id then
			for _, box in state.boxes do
				if box.size == thing.size then
					return { x = box.x, z = box.z - 3, size = thing.size }
				end
			end
		end
	end
	for _, mine in { true, false } do -- first what is as large as I am
		for _, thing in state.things do
			if not thing.by and not thing.home and (thing.size == body.size) == mine then
				return { x = thing.x, z = thing.z, size = thing.size }
			end
		end
	end
	return nil
end

return Loot
