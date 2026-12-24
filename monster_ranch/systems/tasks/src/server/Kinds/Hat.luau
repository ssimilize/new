--[[
	The hat thief, server. Only a kitten gets into the den. Rules: shared/Kinds/Hat.

	open[task].now = { seed, round, hat = key, head = key, fit = false | since when they fit }
	Begin -> { fit = "big" | "fits" }        Oops "stuck": too big for the hole
	Way "hat": it goes along with everybody who was there when the last hat fitted, and for whom the way is open.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Config = require(Shared.Config)
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Hat)

local Hat = {}

local function pieces(shelf: any, place: any, now: any)
	local x, z = Fit.out(Plan.frame(place), 0, Plan.AT)
	local round = Plan.make(now.seed).rounds[now.round]
	for i, what in { "hat", "head" } do
		now[what] = shelf.Piece(place, now.round * 2 - 2 + i, function()
			return {
				natural = round[what],
				cap = 1,
				owner = false,
				may = next(shelf.In(place.id)) ~= nil and not now.fit,
				x = x,
				z = z,
			}
		end)
	end
end

function Hat.Open(shelf: any, place: any, seed: number): any
	local now = { seed = seed, round = 1, fit = false }
	pieces(shelf, place, now)
	return now
end

function Hat.Close(shelf: any, _place: any, now: any)
	shelf.DropPiece(now.hat)
	shelf.DropPiece(now.head)
end

local function surface(shelf: any, place: any, player: any)
	local x, z = Fit.out(place, 0, 12)
	shelf.Mount:Put(player, x, shelf.Height(x, z), z, "hole")
end

local function fresh(shelf: any, place: any, now: any)
	if (now.round > 1 or now.fit) and next(shelf.In(place.id)) == nil then
		shelf.Again(place.id)
	end
end

function Hat.Begin(shelf: any, place: any, _now: any, player: any): any
	if shelf.Size(player) > 0 then
		shelf.Oops(player, place.id, "stuck")
		return { fit = "big" }
	end
	shelf.Join(player, place)
	local x, z = Fit.out(Plan.frame(place), 0, Plan.IN)
	shelf.Mount:Put(player, x, Config.UNDER, z, "hole", (place.turn or 0) + math.pi)
	return { fit = "fits" }
end

local function solved(shelf: any, place: any)
	local all = {}
	for player in shelf.In(place.id) do
		table.insert(all, player)
	end
	for _, player in all do
		shelf.Free(player)
		surface(shelf, place, player)
	end
	shelf.Solve(place.id, all)
	for _, player in all do
		shelf.Ways.Give(player, "hat", 0)
	end
end

function Hat.Tick(shelf: any, place: any, now: any)
	local left = false
	for player, this in shelf.In(place.id) do
		local at, since = shelf.Mount:Where(player), shelf.Now() - this.at
		if shelf.Lost(player) or at and at.y > Config.UNDER / 2 and since > 3 then
			shelf.Free(player)
			surface(shelf, place, player)
			left = true
		end
	end
	if left then
		fresh(shelf, place, now)
	end
	if next(shelf.In(place.id)) == nil then
		return
	end
	if not now.fit then
		if shelf.Big:Size(now.hat) == shelf.Big:Size(now.head) then
			now.fit = shelf.Now()
			for player in shelf.In(place.id) do
				shelf.Did(player)
			end
			shelf.Show(place.id)
		end
	elseif shelf.Now() - now.fit >= Plan.SPOON then
		if now.round == Plan.ROUNDS then
			solved(shelf, place)
			return
		end
		Hat.Close(shelf, place, now)
		now.round += 1
		now.fit = false
		pieces(shelf, place, now)
		shelf.Show(place.id)
	end
end

function Hat.Left(shelf: any, place: any, now: any, player: any)
	surface(shelf, place, player)
	fresh(shelf, place, now)
end

function Hat.Hint(_shelf: any, place: any, now: any, _player: any, this: any?): any
	if not this then
		return { x = place.x, z = place.z, size = 0 }
	end
	local x, z = Fit.out(Plan.frame(place), 0, Plan.AT - 9)
	if now.fit then
		return { x = x, z = z, size = 0 }
	end
	local round = Plan.make(now.seed).rounds[now.round]
	return { key = if round.hat > round.head then now.hat else now.head, to = 0, x = x, z = z, size = 0 }
end

return Hat
