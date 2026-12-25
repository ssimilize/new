--[[
	Wet run, server. Rules: shared/Kinds/WetRun. Nobody has to begin it: whoever stands in the bath of this land is wet, and drips.

	now = { seed, chicks = { { x, z, size, turn } }, wet = { [n] = until it is thirsty again | false }, drops = { [u<id>] = 0..5 },
	        shook = { [u<id>] = { at, x, z, size, n = whom it hit | nil, no = one of another size | nil } } }
	Together: friends share the chicks. Paid is whoever has given one a drink. A treat, once a game day: for whoever has WELL left.
	Cheat: the water is counted here, from the size and the place the server knows; a shake is a size that has changed.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.WetRun)

local WetRun = {}

local GENTLE = 0.6 -- so much of the dripping for who has asked for more time
local AROUND = 90 -- studs round the bath, and round each chick, in which somebody still runs it

local wets: { [string]: { [any]: { water: number, size: number, off: number } } } = {}

local helps: { [string]: { [any]: boolean } } = {} -- [task][player] = has given one a drink, also when she is dry again

function WetRun.Open(_shelf: any, place: any, seed: number): any
	wets[place.id], helps[place.id] = {}, {}
	local chicks = Plan.make(seed, place)
	return { seed = seed, chicks = chicks, wet = table.create(#chicks, false), drops = {}, shook = {} }
end

local function dry(place: any, now: any, player: any)
	wets[place.id][player] = nil
	now.drops["u" .. player.UserId] = nil
	now.shook["u" .. player.UserId] = nil
end

local function finish(shelf: any, place: any, now: any)
	local helped = {}
	for player in helps[place.id] do
		if shelf.Mount:Where(player) then
			table.insert(helped, player)
		end
	end
	local paid = shelf.Solve(place.id, helped)
	for player in paid do
		local one = wets[place.id][player]
		if one and one.water >= Plan.WELL then
			shelf.Treat(player, place.land, now.seed, "wetrun")
		end
	end
end

-- -> true when everybody has had a drink
local function shake(shelf: any, place: any, now: any, player: any, one: any, size: number): boolean
	local at, time = shelf.Mount:Where(player), shelf.Now()
	local n, wrong = Plan.hit(now.chicks, at.x, at.z, size)
	one.water -= Plan.SHAKE
	now.shook["u" .. player.UserId] = { at = time, x = at.x, z = at.z, size = size, n = n, no = wrong }
	if n then
		now.wet[n] = time + Plan.DRY
		helps[place.id][player] = true
		for _, till in now.wet do
			if not till then
				return false
			end
		end
		return true
	end
	return false
end

function WetRun.Tick(shelf: any, place: any, now: any, seconds: number)
	local id, time = place.id, shelf.Now()
	local mine, show, done = wets[id], false, false
	local state = shelf.All()[id]
	if state and state.till then
		return
	end
	for n, till in now.wet do
		if till and time >= till then
			now.wet[n], show = false, true
		end
	end
	local bx, bz, r = Plan.bath(place)
	for _, player in shelf.Mount:Within(bx, bz, r) do
		if shelf.Mount:Lead(player) and not shelf.Mount:Busy(player) then
			local one = mine[player] or { water = 0, size = shelf.Size(player), off = 0 }
			one.water, one.size = Plan.FULL + Plan.drip(shelf.Size(player), seconds), shelf.Size(player)
			mine[player] = one
		end
	end
	for player, one in mine do
		local at = shelf.Mount:Where(player) -- nil: she has left
		if not at or not shelf.Mount:Lead(player) then
			dry(place, now, player)
			show = true
			continue
		end
		local size, name = shelf.Size(player), "u" .. player.UserId
		one.water -= Plan.drip(size, seconds) * (if shelf.Gentle({ player }) then GENTLE else 1)
		if size ~= one.size and one.water > 0 then
			one.size, show = size, true
			done = shake(shelf, place, now, player, one, size) or done
		end
		one.size = size
		local near = shelf.Mount:Near(player, bx, bz, r + AROUND)
		for _, chick in now.chicks do
			near = near or shelf.Mount:Near(player, chick.x, chick.z, AROUND)
		end
		one.off = if near then 0 else one.off + seconds
		local drops = Plan.drops(one.water)
		if one.off > 6 then -- she has something else to do; what is on her skin dries by itself
			dry(place, now, player)
			show = true
		elseif drops ~= now.drops[name] then
			if drops == 0 and now.drops[name] then
				shelf.Oops(player, id, "dry")
			end
			now.drops[name], show = drops, true
		end
	end
	if done then
		finish(shelf, place, now)
	elseif show then
		shelf.Show(id)
	end
end

function WetRun.Idle(shelf: any, place: any, now: any)
	if next(wets[place.id]) or next(now.drops) then
		shelf.Again(place.id)
	end
end

function WetRun.Close(_shelf: any, place: any, _now: any)
	wets[place.id], helps[place.id] = nil, nil
end

-- To the bath while she is dry; then to the next thirsty one, with another size, and there into its own.
function WetRun.Hint(shelf: any, place: any, now: any, player: any): any
	local one = wets[place.id] and wets[place.id][player]
	local x, z = Plan.bath(place)
	if not one or one.water <= Plan.SHAKE then
		return { x = x, z = z, near = 3 }
	end
	for n, chick in now.chicks do
		if not now.wet[n] then
			local there = shelf.Mount:Near(player, chick.x, chick.z, 8)
			local other = if chick.size == 1 then 0 else 1
			if not there or shelf.Size(player) == chick.size then
				return { x = chick.x + 4, z = chick.z, near = 3, size = other }
			end
			return { size = chick.size }
		end
	end
	return nil
end

return WetRun
