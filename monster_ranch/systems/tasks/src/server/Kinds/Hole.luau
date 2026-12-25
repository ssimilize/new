--[[
	Mouse hole, server. Only a kitten goes in. Below lies a burrow (shared/Kinds/Hole) for everybody who is in it together; behind its
	last door one comes out again. Nobody is kept: after LOST seconds without doing anything, or with Leave, one stands before the hole again.

	open[task].now = { seed, rooms = { r1 = { key, open = false } } }     open for good, also when the light is taken back
	Begin -> { fit = "big" | "fits" }        Oops "stuck": too big for the hole
	A place with `through` leads through and has no rooms: ../Through.
	Somebody who comes late finds the doors open; when the last one has left, another burrow lies there.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Config = require(Shared.Config)
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Hole)
local Through = require(script.Parent.Parent.Through)

local Hole = {}

local UP = 1 -- seconds after which whoever is not below any more has left it

function Hole.Open(shelf: any, place: any, seed: number): any
	if place.through then
		return Through.Open(seed)
	end
	local now = { seed = seed, rooms = {} }
	local frame = Plan.frame(place)
	for n, room in Plan.make(seed).rooms do
		local x, z = Fit.out(frame, room.at[1], room.at[2])
		local row = { open = false } :: any
		row.key = shelf.Piece(place, n, function()
			return {
				natural = room.key.natural,
				cap = 1,
				owner = false,
				may = next(shelf.In(place.id)) ~= nil,
				x = x,
				z = z,
			}
		end)
		now.rooms["r" .. n] = row
	end
	return now
end

function Hole.Close(shelf: any, _place: any, now: any)
	for _, row in now.rooms or {} do
		shelf.DropPiece(row.key)
	end
end

-- She stands before it and looks at it: behind her, where the eye is, lies the meadow. The other way round the eye would be in the mound,
-- and all is black until she takes a step.
local function surface(shelf: any, place: any, player: any, out: boolean)
	local at = shelf.Mount:Where(player)
	if not at or at.y > Config.UNDER / 2 then
		return -- a friend, a fight or a dream has her already: nobody pulls her back
	end
	local x, z = Fit.out(place, 0, 9)
	if out and place.out then
		x, z = place.out[1], place.out[2]
	end
	shelf.Mount:Put(player, x, shelf.Height(x, z), z, "hole", math.atan2(x - place.x, z - place.z))
end

-- The last one has left a burrow in which something was moved.
local function fresh(shelf: any, place: any, now: any)
	if next(shelf.In(place.id)) == nil then
		for _, row in now.rooms or {} do
			if row.open then
				shelf.Again(place.id)
				return
			end
		end
	end
end

function Hole.Begin(shelf: any, place: any, _now: any, player: any): any
	if shelf.Size(player) > 0 then
		shelf.Oops(player, place.id, "stuck")
		return { fit = "big" }
	end
	shelf.Join(player, place)
	local x, z = Fit.out(Plan.frame(place), 0, Plan.IN)
	shelf.Mount:Put(player, x, Config.UNDER, z, "hole", (place.turn or 0) + math.pi)
	return { fit = "fits" }
end

function Hole.Tick(shelf: any, place: any, now: any)
	if place.through then
		Through.Tick(shelf, place, now, Config.UNDER, function(player, done)
			shelf.Free(player)
			surface(shelf, place, player, done)
			return done and select(2, shelf.Finish(player, place.id))
		end)
		return
	end
	local plan = Plan.make(now.seed)
	local opened, way = false, true
	for n, room in plan.rooms do
		local row = now.rooms["r" .. n]
		if not row.open and shelf.Big:Size(row.key) == room.key.wants then
			row.open, opened = true, true
		end
		way = way and row.open
	end
	if opened then
		shelf.Show(place.id)
		for player in shelf.In(place.id) do
			shelf.Did(player)
		end
	end
	local frame, left = Plan.frame(place), false
	for player, this in shelf.In(place.id) do
		local at = shelf.Mount:Where(player)
		if
			way
			and at
			and at.y < Config.UNDER / 2
			and select(2, Fit.into(frame, at.x, at.z)) > Plan.gate(3) + 2
		then
			shelf.Free(player)
			surface(shelf, place, player, true)
			shelf.Finish(player, place.id)
			left = true
		elseif shelf.Lost(player) or at and at.y > Config.UNDER / 2 and shelf.Now() - this.at > UP then
			shelf.Free(player)
			surface(shelf, place, player, false)
			left = true
		end
	end
	if left then
		fresh(shelf, place, now)
	end
end

function Hole.Left(shelf: any, place: any, now: any, player: any)
	surface(shelf, place, player, false)
	fresh(shelf, place, now)
end

-- Room by room: its key, then through; a light that is missing is taken back from the room before.
function Hole.Hint(shelf: any, place: any, now: any, player: any, this: any?): any
	if place.through then
		return Through.Hint(shelf, place, now, player, this)
	elseif not this then
		return { x = place.x, z = place.z, size = 0 }
	end
	local frame = Plan.frame(place)
	for n, room in Plan.make(now.seed).rooms do
		local row = now.rooms["r" .. n]
		if not row.open then
			local key, to = row.key, room.key.wants
			if to > room.key.natural and shelf.Big:Free(player) < 1 then
				for before = n - 1, 1, -1 do
					local other = now.rooms["r" .. before].key
					if shelf.Big:Size(other) > 0 then
						key, to = other, 0
						break
					end
				end
			end
			local x, z = Fit.out(frame, 0, Plan.gate(n) - 14)
			return { key = key, to = to, x = x, z = z, size = 0 }
		end
	end
	local x, z = Fit.out(frame, 0, Plan.OUT)
	return { x = x, z = z, size = 0 }
end

return Hole
