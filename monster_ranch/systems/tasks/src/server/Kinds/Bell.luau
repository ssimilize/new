--[[
	The bell that hangs too high, server. Nobody begins it: whoever grows on the pillow has puffed. Rules: shared/Kinds/Bell.

	open[task].now = see shared; who = { [u<id>] = true } has puffed
	Oops "over": the bell went over the beam after her puff
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Bell)

local Bell = {}

local AROUND = 90
local air: { [string]: number } = {} -- [task] = how full the pillow is
local seen: { [string]: number } = {} -- [task] = until when the ends of its swings are counted

local function pillow(place: any): (number, number)
	local turn = place.turn or 0
	return place.x + math.sin(turn) * Plan.PILLOW, place.z + math.cos(turn) * Plan.PILLOW
end

function Bell.Open(shelf: any, place: any, seed: number): any
	local plan, time = Plan.make(seed), shelf.Now()
	air[place.id], seen[place.id] = 1, time
	return {
		seed = seed,
		swing = { high = plan.start, turn = 0, since = time, beat = plan.beat }, -- the wind moves it a little: one sees that it can
		woke = 0,
		rang = time,
		over = 0,
		who = {},
	}
end

function Bell.Tick(shelf: any, place: any, now: any, seconds: number)
	local time, id = shelf.Now(), place.id
	local x, z = pillow(place)
	local size, who = 0, {}
	for _, player in shelf.Mount:Within(x, z, Plan.WIDE) do
		local mine = shelf.Size(player)
		size = math.max(size, mine)
		if mine > 0 then
			table.insert(who, player)
		end
	end
	local news = false
	-- the sound first: the swing that has just come to its end
	local ends = Plan.turns(now.swing, seen[id], time)
	seen[id] = time
	if ends > 0 and Plan.high(now.swing, time) >= Plan.RING then
		now.woke, now.rang, news = now.woke + 1, time, true
	elseif now.woke > 0 and time - now.rang > Plan.DOZE then
		now.woke, now.rang, news = now.woke - 1, time, true
	end
	local kick = Plan.kick(size, air[id])
	air[id] = Plan.fill(air[id], size, seconds)
	if kick > 0.05 then
		now.swing, news = Plan.push(now.swing, time, kick), true
		for _, player in who do
			now.who["u" .. player.UserId] = true
		end
		if now.swing.high > Plan.OVER then
			now.swing.high = Plan.RING * 0.6
			now.over += 1
			for _, player in who do
				shelf.Oops(player, id, "over")
			end
		end
	end
	if news then
		shelf.Show(id)
	end
	if now.woke >= Plan.WAKES then
		local all = {}
		for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
			if now.who["u" .. player.UserId] then
				table.insert(all, player)
			end
		end
		shelf.Solve(id, all)
	end
end

function Bell.Idle(shelf: any, place: any, now: any)
	air[place.id], seen[place.id] = 1, shelf.Now()
	if next(now.who) then
		shelf.Again(place.id)
	end
end

function Bell.Close(_shelf: any, place: any, _now: any)
	air[place.id], seen[place.id] = nil, nil
end

function Bell.Hint(shelf: any, place: any, now: any, player: any): any
	local x, z = pillow(place)
	local at = shelf.Mount:Where(player)
	if not at then
		return { x = x, z = z, size = 1 }
	end
	local angle, speed = Plan.at(now.swing, shelf.Now())
	local near = (at.x - x) ^ 2 + (at.z - z) ^ 2 < 36
	local go = near and (air[place.id] or 0) > 0.95 and speed > 0 and math.abs(angle) < speed * 0.6
	return { x = x, z = z, size = if go then 1 else 0 }
end

return Bell
