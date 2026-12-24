--[[
	The footprint pond, server. Everybody has her own print here (save ponds); others do not see it. Rules: shared/Kinds/Pond.

	Begin -> { fit = "small" | "fits" }     stamps with the size she is; a print that is there takes the new size and keeps its time.
	                                        Oops "dot": a kitten leaves nothing that would hold water
	Tick        fills it; sees who sits still at a full one. Oops "splash": somebody large came near, it dives
	Way "pond": somebody of the size of the print. While the way rests, or is not open yet, only a duck lives in it; the stars are the same.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Pond)

local Pond = {}

local sits: { [string]: { [any]: any } } = {} -- [task][player] = { x, z, still, shy = until }

function Pond.Open(_shelf: any, place: any): any
	sits[place.id] = sits[place.id] or setmetatable({}, { __mode = "k" }) :: any
	return {}
end

function Pond.Begin(shelf: any, place: any, _now: any, player: any): any
	local size, ponds = shelf.Size(player), shelf.Save(player).ponds
	if size == 0 then
		shelf.Oops(player, place.id, "dot")
		return { fit = "small" }
	end
	if not shelf.Mount:Near(player, place.x, place.z, Plan.R + 12) then
		shelf.Fail("Too far away.")
	end
	local row = ponds[place.id]
	ponds[place.id] = {
		size = size,
		at = if row then row.at else math.floor(shelf.Now()),
		play = if row then row.play else math.floor(shelf.Played(player)),
		full = if row then row.full else 0,
	}
	shelf.ShowSave(player, "ponds", place.id)
	return { fit = "fits" }
end

local function met(shelf: any, place: any, player: any, row: any)
	shelf.Save(player).ponds[place.id] = nil
	shelf.ShowSave(player, "ponds", place.id)
	shelf.Finish(player, place.id)
	shelf.Ways.Give(player, "pond", row.size, Plan.LINES[row.size])
end

function Pond.Tick(shelf: any, place: any, _now: any, seconds: number)
	local time = shelf.Now()
	for _, player in shelf.Mount:Within(place.x, place.z, 120) do
		local save = shelf.Save(player)
		local row = save and save.ponds[place.id]
		if not row then
			continue
		end
		local full = math.floor(10 * Plan.full(time - row.at, shelf.Played(player) - row.play))
		if full ~= row.full then
			row.full = full
			shelf.ShowSave(player, "ponds", place.id)
		end
		if full < 10 then
			continue
		end
		local at, all = shelf.Mount:Where(player), sits[place.id]
		local mine = all[player] or { x = at.x, z = at.z, still = 0, shy = 0 }
		all[player] = mine
		local near = shelf.Mount:Near(player, place.x, place.z, Plan.wide(row.size) / 2 + Plan.SIT)
		local moved = (at.x - mine.x) ^ 2 + (at.z - mine.z) ^ 2 > Plan.MOVED ^ 2
		mine.x, mine.z = at.x, at.z
		if near and shelf.Size(player) > 0 then
			if time >= mine.shy then
				shelf.Oops(player, place.id, "splash")
			end
			mine.shy, mine.still = time + Plan.DIVES, 0
		elseif not near or moved or time < mine.shy then
			mine.still = 0
		else
			mine.still += seconds
			if mine.still >= Plan.STILL then
				all[player] = nil
				met(shelf, place, player, row)
			end
		end
	end
end

function Pond.Hint(shelf: any, place: any, _now: any, player: any): any
	local save = shelf.Save(player)
	local row = save and save.ponds[place.id]
	if not row then
		return { x = place.x, z = place.z, size = 1 }
	end
	return { x = place.x, z = place.z + Plan.wide(row.size) / 2 + 5, size = 0 }
end

return Pond
