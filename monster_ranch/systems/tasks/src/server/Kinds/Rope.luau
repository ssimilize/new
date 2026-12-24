--[[
	The rope, server. It begins when somebody takes her end. Rules: shared/Kinds/Rope.

	open[task].now = see shared; who = { [u<id>] = true } has held it
	Oops "lost": the moles have the cart. They laugh, and because it is more fun with somebody they shove it out again.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Rope)

local Rope = {}

local AROUND = 60
local GONE = 8 -- seconds nobody holds it: it is put back

local function rest(shelf: any, seed: number, who: any): any
	return { seed = seed, since = false, p = 0, at = shelf.Now(), rate = 0, who = who }
end

function Rope.Open(shelf: any, _place: any, seed: number): any
	return rest(shelf, seed, {})
end

local function holders(shelf: any, place: any): { any }
	local turn = place.turn or 0
	return shelf.Mount:Within(
		place.x + math.sin(turn) * Plan.GRIP,
		place.z + math.cos(turn) * Plan.GRIP,
		Plan.REACH
	)
end

function Rope.Tick(shelf: any, place: any, now: any, _seconds: number)
	local time, id = shelf.Now(), place.id
	local here = holders(shelf, place)
	if not now.since then
		if #here > 0 and time > now.at then
			now.since, now.at, now.held = time, time, time
			shelf.Show(id)
		end
		return
	end
	local p = now.p + now.rate * (time - now.at)
	local sizes = {}
	for _, player in here do
		table.insert(sizes, shelf.Size(player))
		now.who["u" .. player.UserId] = true
	end
	if #here > 0 then
		now.held = time
	end
	if p >= 1 then
		local helped = {}
		for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
			if now.who["u" .. player.UserId] then
				table.insert(helped, player)
			end
		end
		now.p, now.at, now.rate = 1, time, 0
		shelf.Solve(id, helped)
		shelf.Show(id)
		return
	elseif p <= -1 or time - now.held > GONE then
		if p <= -1 then
			for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
				shelf.Oops(player, id, "lost")
			end
		end
		local fresh = rest(shelf, now.seed % 100000 + 7, now.who)
		fresh.at = time + 2.5 -- they laugh first
		for key, value in fresh do
			now[key] = value
		end
		shelf.Show(id)
		return
	end
	local phase = Plan.at(Plan.make(now.seed), time - now.since)
	local rate = Plan.sum(phase, sizes)
	if rate ~= now.rate then
		now.p, now.at, now.rate = p, time, rate
		shelf.Show(id)
	end
end

function Rope.Idle(shelf: any, place: any, now: any)
	if now.since then
		shelf.Again(place.id)
	end
end

function Rope.Hint(shelf: any, place: any, now: any, _player: any): any
	local turn = place.turn or 0
	local x, z = place.x + math.sin(turn) * Plan.GRIP, place.z + math.cos(turn) * Plan.GRIP
	local phase, left = "pant", 1
	if now.since then
		phase, left = Plan.at(Plan.make(now.seed), shelf.Now() - now.since)
	end
	return { x = x, z = z, size = if phase == "pant" or phase == "heave" and left < 0.15 then 1 else 2 }
end

return Rope
