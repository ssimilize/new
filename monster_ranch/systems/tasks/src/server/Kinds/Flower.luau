--[[
	The flower that shuts, server. Nobody begins it. Rules: shared/Kinds/Flower. Whoever stands too near when it is shut stands before petals:
	that is the client's wall; here only counts who is small in the middle of it while it is open.

	open[task].now = see shared; who = { [u<id>] = true } has weighed on a cushion, she or a friend she has
	set down, or slipped in
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Plan = require(Shared.Kinds.Flower)

local Flower = {}

local AROUND = 70
local outside: { [string]: { [any]: boolean } } = {} -- [task][player]: was outside a moment ago; nobody waits in it for the next round

function Flower.Open(shelf: any, place: any, seed: number): any
	outside[place.id] = {}
	return { seed = seed, round = 1, open = 0, at = shelf.Now(), lights = 0, inn = 0, who = {} }
end

function Flower.Tick(shelf: any, place: any, now: any, _seconds: number)
	local time, id = shelf.Now(), place.id
	if time - now.inn < Plan.REST then
		return
	end
	local plan = Plan.make(now.seed)
	local cushion = plan.cushions[now.round]
	local open, lights = Plan.open(now.open, now.lights, time - now.at, now.round), 0
	local slipped
	for _, player in shelf.Mount:Within(place.x, place.z, 60) do
		local at, size = shelf.Mount:Where(player), shelf.Size(player)
		local x, z = at.x - place.x, at.z - place.z
		local function weighs(bx: number, bz: number, heavy: number)
			if (bx - cushion.x) ^ 2 + (bz - cushion.z) ^ 2 < Plan.CUSHION ^ 2 and heavy > 0 then
				lights += Big.cost(heavy)
				now.who["u" .. player.UserId] = true
			end
		end
		weighs(x, z, size)
		-- a friend she has set down there holds it open for her; the next cushion lies somewhere else
		for _, row in if shelf.Friends.Out then shelf.Friends:Out(player) else {} do
			weighs(row.x - place.x, row.z - place.z, shelf.Big:Size(row.key))
		end
		local far = math.sqrt(x * x + z * z)
		if far > Plan.HEART + 1 then
			outside[id][player] = true
		elseif outside[id][player] and Plan.fits(open, size, far) then
			slipped = player
		end
	end
	if slipped then
		now.who["u" .. slipped.UserId] = true
		now.inn, now.open, now.at, now.lights = time, 0, time, 0
		outside[id] = {}
		if now.round >= Plan.ROUNDS then
			local helped = {}
			for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
				if now.who["u" .. player.UserId] then
					table.insert(helped, player)
				end
			end
			shelf.Solve(id, helped)
		else
			now.round += 1
		end
		shelf.Show(id)
	elseif lights ~= now.lights then
		now.open, now.at, now.lights = open, time, lights
		shelf.Show(id)
	end
end

function Flower.Idle(shelf: any, place: any, now: any)
	outside[place.id] = {}
	if next(now.who) then
		shelf.Again(place.id)
	end
end

function Flower.Close(_shelf: any, place: any, _now: any)
	outside[place.id] = nil
end

local going: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any

function Flower.Hint(shelf: any, place: any, now: any, player: any): any
	local at, cushion = shelf.Mount:Where(player), Plan.make(now.seed).cushions[now.round]
	if not at then
		return { x = place.x + cushion.x, z = place.z + cushion.z, size = 1 }
	end
	local open = Plan.open(now.open, now.lights, shelf.Now() - now.at, now.round)
	if open >= 1 then
		going[player] = true
	elseif open <= Plan.GAP then
		going[player] = nil
	end
	if not going[player] then
		return { x = place.x + cushion.x, z = place.z + cushion.z, size = 1 }
	end
	local x, z = at.x - place.x, at.z - place.z
	return { x = place.x, z = place.z, size = if x * x + z * z < (Plan.PETALS + 3) ^ 2 then 0 else 1 }
end

return Flower
