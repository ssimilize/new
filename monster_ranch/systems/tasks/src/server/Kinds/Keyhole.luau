--[[
	Through the keyhole, server. The things are bodies of their own (kind "p" of the ledger): slide one small, run over it and it rides on
	your back, through the little door, off at its place, slide it big again. Nobody begins it and nobody asks: it only looks.

	open[task].now = { seed, things = { a1 = { key, at = "out" | "back" | "in" | "done", x, z, user = false } } }
	Nothing goes further than FAR: then it lies where it began, and when everybody has left, all of it does.
	Oops "cork": whoever or whatever grows large inside is shot out through the door.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Keyhole)

local Keyhole = {}
Keyhole.FAR = 200 -- studs: so far away a thing is lost to the house

local function each(place: any, now: any): any
	local plan = Plan.make(now.seed)
	return coroutine.wrap(function()
		for n, row in plan.things do
			local x, z = Fit.out(place, row.spot[1], row.spot[2])
			coroutine.yield(now.things["a" .. n], row, x, z)
		end
	end)
end

function Keyhole.Open(shelf: any, place: any, seed: number): any
	local now = { seed = seed, things = {} }
	for n, row in Plan.make(seed).things do
		local x, z = Fit.out(place, row.out[1], row.out[2])
		local thing = { at = "out", x = x, z = z, user = false } :: any
		thing.key = shelf.Piece(place, n, function(player)
			return {
				natural = row.natural,
				cap = row.natural,
				owner = false,
				may = thing.at ~= "done"
					and (thing.at ~= "back" or not player or thing.user == player.UserId),
				x = thing.x,
				z = thing.z,
			}
		end)
		now.things["a" .. n] = thing
	end
	return now
end

function Keyhole.Close(shelf: any, _place: any, now: any)
	for _, thing in now.things do
		shelf.DropPiece(thing.key)
	end
end

local function carries(now: any, player: any): boolean
	for _, thing in now.things do
		if thing.at == "back" and thing.user == player.UserId then
			return true
		end
	end
	return false
end

-- Out through the door like the cork of a bottle.
local function cork(shelf: any, place: any, player: any)
	local x, z = Fit.out(place, 0, Plan.DEEP / 2 + 16)
	shelf.Mount:Put(player, x, shelf.Height(x, z), z, "cork")
	shelf.Oops(player, place.id, "cork")
end

function Keyhole.Tick(shelf: any, place: any, now: any)
	local Mount, Big = shelf.Mount, shelf.Big
	local reach = Plan.WIDE + 30
	local shown, all = false, true
	for _, player in Mount:Within(place.x, place.z, reach) do
		local at = Mount:Where(player)
		if at and shelf.Size(player) > 0 and Plan.inside(Fit.into(place, at.x, at.z)) then
			cork(shelf, place, player)
		end
	end
	for thing, row, sx, sz in each(place, now) do
		local size = Big:Size(thing.key)
		if thing.at == "out" and size == 0 then
			for _, player in Mount:Within(thing.x, thing.z, Plan.TAKE) do
				if shelf.Size(player) <= 1 and not carries(now, player) then
					thing.at, thing.user, thing.moved, shown = "back", player.UserId, true, true
					break
				end
			end
		elseif thing.at == "back" then
			local player = shelf.Player(thing.user)
			local at = player and Mount:Where(player)
			if at then
				thing.x, thing.z = at.x, at.z
			end
			if (thing.x - place.x) ^ 2 + (thing.z - place.z) ^ 2 > Keyhole.FAR ^ 2 then
				thing.at, thing.user, shown, all = "out", false, true, false
				thing.x, thing.z = Fit.out(place, row.out[1], row.out[2])
				continue
			end
			local inside = Plan.inside(Fit.into(place, thing.x, thing.z))
			if not at or size > 0 or Mount:Busy(player) then
				thing.at, thing.user, shown = "out", false, true
				if inside then
					thing.x, thing.z = Fit.out(place, row.out[1], row.out[2])
					if at and size > 0 then
						cork(shelf, place, player)
					end
				end
			elseif inside and (at.x - sx) ^ 2 + (at.z - sz) ^ 2 <= Plan.DROP ^ 2 then
				thing.at, thing.user, thing.x, thing.z, shown = "in", false, sx, sz, true
			end
		elseif thing.at == "in" and size >= row.natural then
			thing.at, shown = "done", true
		end
		all = all and thing.at == "done"
	end
	if shown then
		shelf.Show(place.id)
	end
	if all then
		shelf.Solve(place.id, Mount:Within(place.x, place.z, reach))
	end
end

-- Nobody within sight: whatever was moved, small or on a back lies there as in the beginning, for whoever comes next.
function Keyhole.Idle(shelf: any, place: any, now: any)
	for thing, row in each(place, now) do
		if thing.at ~= "out" or thing.moved or shelf.Big:Size(thing.key) ~= row.natural then
			shelf.Again(place.id)
			return
		end
	end
end

-- One step at a time: small, to it, to its place, big again.
function Keyhole.Hint(shelf: any, place: any, now: any, player: any): any
	for thing, row, x, z in each(place, now) do
		if thing.at == "out" then
			return { key = thing.key, to = 0, x = thing.x, z = thing.z, size = 0 }
		elseif thing.at == "back" and thing.user == player.UserId then
			return { x = x, z = z, size = 0 }
		elseif thing.at == "in" and shelf.Big:Size(thing.key) < row.natural then
			return { key = thing.key, to = row.natural, size = 0 }
		end
	end
	return nil
end

return Keyhole
