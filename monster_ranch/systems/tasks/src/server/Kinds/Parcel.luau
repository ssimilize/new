--[[
	The parcel throw, server. The parcel is a body of the ledger ("p"). Whoever stands at the near end and taps, jumps. Rules and `now`:
	shared/Kinds/Parcel. Whoever has thrown one is paid,
	and whoever stood on the mat where one was caught.

	throw.hit = "yes" | "size" (he has it, but wished for the other one) | "miss" | "flop"      Oops the same three
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Parcel)

local Parcel = {}

local AROUND = 130
local AHEAD = 9 -- seconds the hint looks ahead

function Parcel.Open(shelf: any, place: any, seed: number): any
	local x, z = Fit.out(place, 0, -Plan.PAD)
	local key = shelf.Piece(place, 1, function()
		return { natural = 0, cap = 2, owner = false, may = true, x = x, z = z }
	end)
	return { seed = seed, at = shelf.Now(), n = 1, got = 0, mate = false, key = key, throw = false, who = {} }
end

function Parcel.Close(shelf: any, _place: any, now: any)
	shelf.DropPiece(now.key)
end

local function judge(plan: any, now: any, throw: any): string
	if throw.band == 0 then
		return "flop"
	end
	local z = Plan.at(plan, Plan.lands(throw) - now.at, now.mate)
	if math.abs(z - Plan.far(throw.band)) > Plan.ARMS then
		return "miss"
	end
	return if throw.size == plan.wishes[now.n] then "yes" else "size"
end

function Parcel.Act(shelf: any, place: any, now: any, player: any, what: string): any
	local x, z = Fit.out(place, 0, Plan.PAD)
	if what ~= "jump" or now.throw or not shelf.Mount:Near(player, x, z, Plan.REACH) then
		shelf.Fail("Not just now.")
	end
	local own, size = shelf.Size(player), shelf.Big:Size(now.key)
	local throw = { at = shelf.Now(), own = own, size = size, band = Plan.band(own, size) } :: any
	throw.hit = judge(Plan.make(now.seed), now, throw)
	now.throw, now.who["u" .. player.UserId] = throw, true
	shelf.Show(place.id)
	return {}
end

function Parcel.Things(now: any): { string }
	return { now.key }
end

-- A friend on one of the mats: he runs to her, and there he stays.
local function mate(shelf: any, place: any, now: any)
	local band: any = false
	for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
		local at = shelf.Mount:Where(player)
		local mat = Plan.mat(Fit.into(place, at.x, at.z))
		if mat then
			band = mat
			now.who["u" .. player.UserId] = now.who["u" .. player.UserId]
				or now.throw and now.throw.hit == "yes"
				or nil
		end
	end
	if band ~= now.mate then
		now.mate = band
		if not band then
			now.at = shelf.Now() -- he runs on from his first mat
		end
		shelf.Show(place.id)
	end
end

function Parcel.Tick(shelf: any, place: any, now: any, _seconds: number)
	mate(shelf, place, now)
	local throw = now.throw
	if
		not throw
		or shelf.Now()
			< Plan.lands(throw) + (if throw.hit == "yes" and now.got + 1 >= Plan.GOAL then 0 else Plan.AFTER)
	then
		return
	end
	now.throw = false
	local helped = {}
	for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
		if now.who["u" .. player.UserId] then
			table.insert(helped, player)
		end
	end
	if throw.hit == "yes" then
		now.got += 1
		if now.got >= Plan.GOAL then
			shelf.Solve(place.id, helped)
			shelf.Show(place.id)
			return
		end
		now.n = now.n % 24 + 1
	else
		for _, player in helped do
			shelf.Oops(player, place.id, throw.hit)
			shelf.Slip(player, place.id)
		end
	end
	shelf.Show(place.id)
end

function Parcel.Idle(shelf: any, place: any, now: any)
	if now.got > 0 then
		shelf.Again(place.id)
	end
end

-- The parcel as he wishes it; and as large as the next mat asks that her lights allow and to which there is time to change.
function Parcel.Hint(shelf: any, place: any, now: any, player: any): any
	local x, z = Fit.out(place, 0, Plan.STAND)
	local plan = Plan.make(now.seed)
	local wish = plan.wishes[now.n]
	if player.UserId == 0 then
		return { x = x, z = z }
	end
	local own, size = shelf.Size(player), shelf.Big:Size(now.key)
	local lights = math.max(1, shelf.Big:Pool(player))
	local best: number?, when = nil, 0
	for ahead = 0, AHEAD, 0.2 do
		local time = shelf.Now() + ahead
		local _, band, left = Plan.at(plan, time + Plan.HOP + Plan.FLY - now.at, now.mate)
		local body = band and wish + band - 1
		if
			body
			and left > 0.3
			and Big.cost(body) + Big.cost(wish) <= lights
			and (body == own or ahead >= 0.8)
		then
			best, when = body, ahead
			break
		end
	end
	local hint = { x = x, z = z, near = 4, size = best } :: any
	if size < wish and Big.cost(own) + Big.cost(wish) > lights then
		-- her own body holds the light the parcel wants: she gets smaller first
		hint.size = if best and best < own then best else wish
	elseif size ~= wish then
		hint.key, hint.to = now.key, wish
	elseif not now.throw and best == own and when == 0 and shelf.Mount:Near(player, x, z, 5) then
		hint.what = "jump"
	end
	return hint
end

return Parcel
