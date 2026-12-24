--[[
	Bedtime, server. The sleeper is a body of the ledger ("p"); its size can only be changed while it breathes in. Small it rides on a
	back, as long as that back stays the size it was: a pop throws it off. In its bed it wants to be big again.

	open[task].now = { seed, key, at = "road" | "back" | "bed" | "home", x, z, user = false }      Oops "stir": it fell off
	Whoever rides further than FAR with it loses it: it lies in the road again. So it does when everybody has left.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Bedtime)

local Bedtime = {}

Bedtime.FAR = 250 -- studs from the road; the farthest bed is 239 away
local REST = 1.6 -- seconds it lies there before it hops on again
local backs: { [string]: number } = {} -- [task] = how big whoever carries it was when it hopped on
local fell: { [string]: number } = {} -- [task] = when it was thrown off

function Bedtime.Open(shelf: any, place: any, seed: number): any
	local plan = Plan.make(seed, place)
	local now = { seed = seed, at = "road", x = place.x, z = place.z, user = false } :: any
	now.key = shelf.Piece(place, 1, function()
		return {
			natural = Plan.NATURAL,
			cap = Plan.NATURAL,
			owner = false,
			may = now.at ~= "home" and Plan.may(plan, shelf.Now()),
			x = now.x,
			z = now.z,
		}
	end)
	return now
end

function Bedtime.Close(shelf: any, _place: any, now: any)
	shelf.DropPiece(now.key)
end

function Bedtime.Tick(shelf: any, place: any, now: any)
	local Mount, bed = shelf.Mount, Plan.make(now.seed, place).bed
	local size, was = shelf.Big:Size(now.key), now.at
	if was == "road" and size == 0 and shelf.Now() - (fell[place.id] or -9) > REST then
		for _, player in Mount:Within(now.x, now.z, Plan.TAKE) do
			if not Mount:Busy(player) then
				now.at, now.user, backs[place.id] = "back", player.UserId, shelf.Size(player)
				break
			end
		end
	elseif was == "back" then
		local player = shelf.Player(now.user)
		local at = player and Mount:Where(player)
		if at then
			now.x, now.z = at.x, at.z
		end
		if at and (at.x - place.x) ^ 2 + (at.z - place.z) ^ 2 > Bedtime.FAR ^ 2 then
			now.at, now.user, now.x, now.z, fell[place.id] = "road", false, place.x, place.z, shelf.Now()
			shelf.Oops(player, place.id, "stir")
		elseif at and (at.x - bed.x) ^ 2 + (at.z - bed.z) ^ 2 <= Plan.BED ^ 2 then
			now.at, now.user, now.x, now.z = "bed", false, bed.x, bed.z
		elseif not at or size > 0 or Mount:Busy(player) or shelf.Size(player) ~= backs[place.id] then
			now.at, now.user, fell[place.id] = "road", false, shelf.Now()
			if at then
				shelf.Oops(player, place.id, "stir")
			end
		end
	elseif was == "bed" and size == Plan.NATURAL then
		now.at = "home"
	end
	if now.at ~= was then
		shelf.Show(place.id)
		if now.at == "home" then
			shelf.Solve(place.id, Mount:Within(bed.x, bed.z, 110))
		end
	end
end

function Bedtime.Idle(shelf: any, place: any, now: any)
	if
		now.at ~= "road"
		or now.x ~= place.x
		or now.z ~= place.z
		or shelf.Big:Size(now.key) ~= Plan.NATURAL
	then
		shelf.Again(place.id)
	end
end

function Bedtime.Hint(shelf: any, place: any, now: any, player: any): any
	local plan = Plan.make(now.seed, place)
	local breathes = Plan.may(plan, shelf.Now())
	local size = shelf.Big:Size(now.key)
	if now.at == "road" and size > 0 then
		return { key = if breathes then now.key else nil, to = 0, x = now.x + 14, z = now.z }
	elseif now.at == "road" then
		return { x = now.x, z = now.z }
	elseif now.at == "back" and now.user == player.UserId then
		return { x = plan.bed.x, z = plan.bed.z }
	elseif now.at == "bed" and breathes then
		return { key = now.key, to = Plan.NATURAL }
	end
	return {}
end

return Bedtime
