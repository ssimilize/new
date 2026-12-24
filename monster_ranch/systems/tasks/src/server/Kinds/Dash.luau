--[[
	The dash, server: it runs by the clock (shared/Kinds/Dash), so all see it in the same place. Whoever comes near wakes it; whoever is
	there in the right body gets something out of it. No prompt, nobody says "caught".

	open[task].now = { seed, n, at, x, z, left = things still in it, who = { [u<id>] = how often she got it } }
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Dash)

local Dash = {}

local told: { [string]: { [any]: number } } = {} -- [task][player] = the stop at which she was laughed at

function Dash.Open(_shelf: any, place: any, seed: number): any
	told[place.id] = {}
	return { seed = seed, n = 0, at = 0, x = place.x, z = place.z, left = Plan.THINGS, who = {} }
end

local function go(shelf: any, place: any, now: any, plan: any, x: number, z: number)
	if now.n == #plan.stops then
		shelf.Again(place.id) -- it has got away, and stands there again with a full sack
		return
	end
	now.n += 1
	now.at, now.x, now.z = shelf.Now(), x, z
	local stop = plan.stops[now.n]
	shelf.Move(place.id, stop.x, stop.z)
end

local function caught(shelf: any, place: any, now: any, plan: any, x: number, z: number, by: { any })
	now.left -= 1
	for _, player in by do
		local who = "u" .. player.UserId
		now.who[who] = (now.who[who] or 0) + 1
	end
	if now.left > 0 then
		go(shelf, place, now, plan, x, z)
		return
	end
	local paid = {}
	for _, player in shelf.Mount:Within(x, z, 200) do
		if now.who["u" .. player.UserId] then
			table.insert(paid, player)
		end
	end
	shelf.Move(place.id, x, z)
	shelf.Solve(place.id, paid)
end

function Dash.Tick(shelf: any, place: any, now: any)
	local plan, time = Plan.make(now.seed, place), shelf.Now()
	if now.n == 0 then
		if #shelf.Mount:Within(place.x, place.z, Plan.SHY) > 0 then
			go(shelf, place, now, plan, place.x, place.z)
		end
		return
	end
	local x, z, runs = Plan.where(now, plan, time)
	if time - now.at < Plan.AWAY then
		return
	end
	local want = if runs then 1 else plan.stops[now.n].size
	local by = {}
	for _, player in shelf.Mount:Within(x, z, Plan.REACH[want + 1]) do
		if shelf.Size(player) == want then
			table.insert(by, player)
		elseif not runs and told[place.id][player] ~= now.n then
			told[place.id][player] = now.n
			shelf.Oops(player, place.id, "size")
		end
	end
	if #by > 0 then
		caught(shelf, place, now, plan, x, z, by)
	elseif not runs and time > Plan.arrives(now, plan) + Plan.STAY then
		go(shelf, place, now, plan, x, z)
	end
end

-- Nobody is after it any more: it goes back to where it waits.
function Dash.Idle(shelf: any, place: any, now: any)
	if now.n > 0 then
		shelf.Again(place.id)
	end
end

function Dash.Hint(_shelf: any, place: any, now: any, _player: any): any
	local stop = Plan.make(now.seed, place).stops[now.n]
	return if stop then { x = stop.x, z = stop.z, size = stop.size } else { x = place.x, z = place.z }
end

return Dash
