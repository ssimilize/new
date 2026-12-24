--[[
	Solver: can this team do this room? Pure; the generator, the server (when somebody leaves) and the specs ask it.

	  kit = { lights, team = { { hold = 0..3, stuff } }, calls = { [power] = n } }

	  Solver.fits(way, room, kit) -> boolean         lights, bodies, stuff, calls
	  Solver.ways(room, troubles, kit) -> { way }    all that work, the plain ones first
	  Solver.plain(way) -> boolean                   needs neither a stuff nor a sleeper's call
	  Solver.lights(way, room) -> n                  what it costs while one does it
	  Solver.answers(room, troubles, kit) -> n, sizes      how many really different answers there are; { [size I ride] = true }
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Rooms = require(script.Parent.Rooms)
local Troubles = require(script.Parent.Troubles)

local Solver = {}

function Solver.lights(way: any, room: any): number
	local sum = Big.cost(way.by)
	for _, size in way.set or {} do
		sum += Big.cost(size)
	end
	if way.grow then
		sum += Big.cost(way.grow) - Big.cost(room.toy.natural)
	end
	return sum
end

-- One of the team carries me, others stand where the way wants them; nobody is two things at once.
local function seated(way: any, team: { any }): boolean
	local set = way.set or {}
	local busy = {}
	local function place(index: number): boolean
		local size = set[index]
		if size == nil then
			return true
		end
		for who, one in team do
			if not busy[who] and one.hold >= size then
				busy[who] = true
				if place(index + 1) then
					return true
				end
				busy[who] = nil
			end
		end
		return false
	end
	for who, one in team do
		if one.hold >= way.by and (way.stuff == nil or way.stuff == one.stuff) then
			busy[who] = true
			if place(1) then
				return true
			end
			busy[who] = nil
		end
	end
	return false
end

function Solver.fits(way: any, room: any, kit: any): boolean
	local hills = if way.by == 3 then 1 else 0
	for _, size in way.set or {} do
		hills += if size == 3 then 1 else 0
	end
	if hills > Big.HILLS or Solver.lights(way, room) > kit.lights then
		return false
	elseif way.call and (kit.calls[way.call] or 0) < 1 then
		return false
	end
	return seated(way, kit.team)
end

function Solver.plain(way: any): boolean
	return way.stuff == nil and way.call == nil
end

function Solver.ways(room: any, troubles: { string }, kit: any): { any }
	local all = Rooms.ways(room)
	for _, id in troubles do
		for _, way in Troubles.ById[id].adds(room) do
			table.insert(all, way)
		end
	end
	local plain, gifts = {}, {}
	for _, way in all do
		local good = Solver.fits(way, room, kit)
		if good and not room.shelter then
			for _, id in troubles do
				good = good and not Troubles.ById[id].spoils(way, room)
			end
		end
		if good then
			table.insert(if Solver.plain(way) then plain else gifts, way)
		end
	end
	table.move(gifts, 1, #gifts, #plain + 1, plain)
	return plain
end

function Solver.answers(room: any, troubles: { string }, kit: any): (number, { [number]: boolean })
	local count, seen, sizes = 0, {}, {}
	for _, way in Solver.ways(room, troubles, kit) do
		local name = way.by
			.. (way.stuff or "")
			.. (way.call or "")
			.. (if way.set then "s" else "")
			.. (if way.grow then "g" else "")
		if not seen[name] then
			seen[name] = true
			count += 1
			if Solver.plain(way) then
				sizes[way.by] = true
			end
		end
	end
	return count, sizes
end

return Solver
