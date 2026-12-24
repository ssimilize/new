--[[
	The night light, server. The mushrooms are bodies of the ledger ("p"). It begins when the first of them is made larger. Rules and
	`now`: shared/Kinds/Night. Whoever is near when the last shadow sleeps has helped.

	Oops "bump": one has slipped into the nest; it comes out of the dusk once more.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Night)

local Night = {}

local AROUND = 90

function Night.Open(shelf: any, place: any, seed: number): any
	local now = { seed = seed, keys = {}, at = false, wave = {}, yawn = {}, sleep = {}, slips = 0 } :: any
	for n, lane in Plan.LANES do
		local x, z = Fit.out(place, lane, Plan.ROW)
		now.keys[n] = shelf.Piece(place, n, function()
			return { natural = 0, cap = 2, owner = false, may = true, x = x, z = z }
		end)
	end
	return now
end

function Night.Close(shelf: any, _place: any, now: any)
	for _, key in now.keys do
		shelf.DropPiece(key)
	end
end

local function sizes(shelf: any, now: any): { number }
	local list = {}
	for n, key in now.keys do
		list[n] = shelf.Big:Size(key)
	end
	return list
end

function Night.Things(now: any): { string }
	return now.keys
end

function Night.Tick(shelf: any, place: any, now: any, _seconds: number)
	local time, all = shelf.Now(), sizes(shelf, now)
	if not now.at then
		for _, size in all do
			if size > 0 then
				now.at = time
				shelf.Show(place.id)
				break
			end
		end
		return
	end
	local news, slipped, awake = Plan.look(Plan.make(now.seed), now, time, all)
	now.slips += slipped
	for _, player in if slipped > 0 then shelf.Mount:Within(place.x, place.z, AROUND) else {} do
		shelf.Oops(player, place.id, "bump")
	end
	if awake == 0 then
		shelf.Solve(place.id, shelf.Mount:Within(place.x, place.z, AROUND))
	end
	if news then
		shelf.Show(place.id)
	end
end

function Night.Idle(shelf: any, place: any, now: any)
	if now.at then
		shelf.Again(place.id)
	end
end

-- From behind the nest one sees them all. First what gives a light back.
function Night.Hint(shelf: any, place: any, now: any, player: any): any
	local x, z = Fit.out(place, 0, -12)
	local hint = { x = x, z = z, size = 0 } :: any
	local plan, want = Plan.make(now.seed), { 0, 0, 0, 0, 0 }
	if now.at then
		want = Plan.wants(
			plan,
			now,
			shelf.Now(),
			if player.UserId == 0 then 3 else math.max(1, shelf.Big:Pool(player))
		)
	else
		want[plan.shades[1].lane] = 1
	end
	for pass = 1, 2 do
		for n, key in now.keys do
			local size = shelf.Big:Size(key)
			if not hint.key and size ~= want[n] and (pass == 2 or size > want[n]) then
				hint.key, hint.to = key, want[n]
			end
		end
	end
	return hint
end

return Night
