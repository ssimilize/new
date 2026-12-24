--[[
	Any-size hide and seek, server: somebody lays the blindfold over her eyes, they hide, and whoever touches one as large as it is has
	it. All who are there seek together. Nothing says where they are but the things themselves: one too many.

	open[task].now = { seed, at = 0 | when they began to hide, found = { [h<n>] = user id }, who = { [u<id>] = how many } }
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Seek)

local Seek = {}

local told: { [string]: { [any]: number } } = {} -- [task][player] = the one that has laughed at her size

function Seek.Open(_shelf: any, place: any, seed: number): any
	told[place.id] = {}
	return { seed = seed, at = 0, found = {}, who = {} }
end

function Seek.Begin(shelf: any, place: any, now: any, player: any): any
	if now.at > 0 then
		shelf.Fail("They hide already.")
	end
	now.at = shelf.Now()
	now.who["u" .. player.UserId] = 0
	shelf.Show(place.id)
	return {}
end

function Seek.Tick(shelf: any, place: any, now: any)
	if now.at == 0 then
		return
	end
	local time = shelf.Now() - now.at
	if time < Plan.COUNT then
		return
	elseif time > Plan.COUNT + Plan.TIME then
		shelf.Again(place.id) -- they come out by themselves
		return
	end
	local rows, left = Plan.make(now.seed, place), 0
	for n, row in rows do
		if now.found["h" .. n] then
			continue
		end
		left += 1
		for _, player in shelf.Mount:Within(row.x, row.z, Plan.reach(row, 3)) do
			local size = shelf.Size(player)
			if not shelf.Mount:Near(player, row.x, row.z, Plan.reach(row, size)) then
				continue
			elseif size == row.size then
				local who = "u" .. player.UserId
				now.found["h" .. n] = player.UserId
				now.who[who] = (now.who[who] or 0) + 1
				left -= 1
				shelf.Show(place.id)
				break
			elseif told[place.id][player] ~= n then
				told[place.id][player] = n
				shelf.Oops(player, place.id, if size < row.size then "small" else "large")
			end
		end
	end
	if left == 0 then
		local paid = {}
		for _, player in shelf.Mount:Within(place.x, place.z, Plan.FAR + 80) do
			if now.who["u" .. player.UserId] then
				table.insert(paid, player)
			end
		end
		shelf.Solve(place.id, paid)
	end
end

function Seek.Idle(shelf: any, place: any, now: any)
	if now.at > 0 then
		shelf.Again(place.id)
	end
end

function Seek.Hint(_shelf: any, place: any, now: any, _player: any): any
	if now.at > 0 then
		for n, row in Plan.make(now.seed, place) do
			if not now.found["h" .. n] then
				return { x = row.x, z = row.z, size = row.size }
			end
		end
	end
	return { x = place.x, z = place.z }
end

return Seek
