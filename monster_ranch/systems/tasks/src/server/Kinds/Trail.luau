--[[
	Footprint trail, server. It belongs to everybody who stands in one of its prints: any of them opens the next.

	open[task].now = { seed, n = the print that glows, last = the print it ends at (who opens the first settles it), who = { [u<id>] = prints she has opened } }      open[task].x z: that print
	Whoever opened at least two, or was near when they opened, and is near the end is paid. A shy one sits there and trusts her a little.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Trail)

local Trail = {}

local TOGETHER = 45 -- studs from a print that opens

local stood: { [string]: number } = {} -- [task] = seconds somebody has stood in it
local wrong: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any -- seconds in a print that wants another body
local moved: { [string]: number } = {} -- [task] = when the last print was opened

function Trail.Open(shelf: any, place: any, seed: number): any
	stood[place.id], moved[place.id] = 0, shelf.Now()
	return { seed = seed, n = 1, who = {} }
end

local function finish(shelf: any, place: any, now: any, plan: any)
	local last = plan.prints[now.last]
	local paid = {}
	for _, player in shelf.Mount:Within(last.x, last.z, 160) do
		if (now.who["u" .. player.UserId] or 0) >= 2 then
			table.insert(paid, player)
		end
	end
	if shelf.Wild then
		local x, z = last.x + math.sin(last.turn) * -18, last.z + math.cos(last.turn) * -18
		shelf.Wild:Spawn({ line = plan.line, stuff = shelf.Stuff(place), size = 1, x = x, z = z, life = 150 })
	end
	for player in shelf.Solve(place.id, paid) do
		if shelf.Friends.Trust then
			shelf.Friends:Trust(player, plan.line, 1)
		end
	end
end

function Trail.Tick(shelf: any, place: any, now: any, seconds: number)
	local plan = Plan.make(now.seed, place)
	local print = plan.prints[now.n]
	local in_ = {}
	for _, player in shelf.Mount:Within(print.x, print.z, Plan.wide(print.size) * 0.5 + 4) do
		if shelf.Size(player) == print.size then
			table.insert(in_, player)
		end
	end
	if #in_ == 0 then
		stood[place.id] = 0
		-- in the print, but in another body, and for longer than one needs to change it
		for _, player in shelf.Mount:Within(print.x, print.z, Plan.wide(print.size) * 0.4) do
			wrong[player] = (wrong[player] or 0) + seconds
			if wrong[player] > 2 then
				wrong[player] = -1e9 -- once is enough, until the next right one
				shelf.Slip(player, place.id)
			end
		end
		return
	end
	for _, player in in_ do
		wrong[player] = nil
	end
	stood[place.id] += seconds
	if stood[place.id] < Plan.STAND then
		return
	end
	stood[place.id], moved[place.id] = 0, shelf.Now()
	if now.n == 1 then
		now.last = if shelf.Knows(in_[1], "trail") then Plan.SHORT else #plan.prints
	end
	-- six who run together: one is always first in the print, and all of them have followed it
	for _, player in shelf.Mount:Within(print.x, print.z, TOGETHER) do
		local who = "u" .. player.UserId
		now.who[who] = (now.who[who] or 0) + 1
	end
	if now.n == now.last then
		finish(shelf, place, now, plan)
	else
		now.n += 1
		local next = plan.prints[now.n]
		shelf.Move(place.id, next.x, next.z)
	end
end

-- Nobody follows it any more: it begins anew where it always begins.
function Trail.Idle(shelf: any, place: any, now: any)
	if now.n > 1 and shelf.Now() - moved[place.id] > Plan.IDLE then
		shelf.Again(place.id)
	end
end

-- Well done: hardly slower than its own legs would have carried it.
function Trail.Par(_shelf: any, place: any, now: any): number
	return Plan.par(now.seed, place, now.last)
end

function Trail.Hint(_shelf: any, place: any, now: any, _player: any): any
	local print = Plan.make(now.seed, place).prints[now.n]
	return { x = print.x, z = print.z, size = print.size }
end

return Trail
