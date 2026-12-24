--[[
	The picnic, server. It begins when somebody comes near, and once more from the start when nothing is left on the cloth. Rules: shared/Kinds/Picnic.

	open[task].now = see shared; who = { [u<id>] = true } has sent an ant flying
	Oops "shake": the cake hopped, one thing lies on its face        Oops "eaten": nothing is left, they come again
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Picnic)

local Picnic = {}

local STARTS = 40 -- studs from which it begins
local AROUND = 80
local small: { [string]: { [any]: number } } = {} -- [task][player] = the size she had a moment ago

function Picnic.Open(_shelf: any, place: any, seed: number): any
	small[place.id] = {}
	return {
		seed = seed,
		since = false,
		off = {},
		took = {},
		cakes = table.create(Plan.CAKES, "there"),
		who = {},
	}
end

-- The thing it wants, or the next one that is still there.
local function choose(now: any, wish: number): number?
	for step = 0, Plan.CAKES - 1 do
		local n = (wish + step - 1) % Plan.CAKES + 1
		if now.cakes[n] == "there" then
			return n
		end
	end
	return nil
end

local function thumps(shelf: any, place: any, now: any, plan: any, age: number): boolean
	local before, here, news = small[place.id], {}, false
	for _, player in shelf.Mount:Within(place.x, place.z, Plan.FROM + 30) do
		local size, was = shelf.Size(player), before[player]
		here[player] = size
		if not was or size <= was then
			continue
		end
		local at = shelf.Mount:Where(player)
		local x, z, reach = at.x - place.x, at.z - place.z, Plan.thump(size)
		for n, ant in plan.ants do
			if not now.off[n] and age > ant.at then
				local took = now.took[n]
				local ax, az = Plan.ant(ant, age, took and took.at)
				if (ax - x) ^ 2 + (az - z) ^ 2 < reach * reach then
					now.off[n], news = age, true
					now.who["u" .. player.UserId] = true
					if took and took.cake and now.cakes[took.cake] == "away" then
						now.cakes[took.cake] = "there"
					end
				end
			end
		end
		if Plan.shakes(size, math.sqrt(x * x + z * z)) then
			local n = choose(now, now.seed % Plan.CAKES + 1)
			if n then
				now.cakes[n], news = "flat", true
				shelf.Oops(player, place.id, "shake")
			end
		end
	end
	small[place.id] = here
	return news
end

local function walks(now: any, plan: any, age: number): boolean
	local news = false
	for n, ant in plan.ants do
		if now.off[n] or age < ant.at then
			continue
		end
		local took = now.took[n]
		if not took and age >= Plan.reaches(ant) then
			local cake = choose(now, ant.cake)
			took = { at = age, cake = cake or false }
			now.took[n], news = took, true
			if cake then
				now.cakes[cake] = "away"
			end
		elseif took then
			local _, _, home = Plan.ant(ant, age, took.at)
			if home then
				now.off[n], news = age, true
				if took.cake and now.cakes[took.cake] == "away" then
					now.cakes[took.cake] = "gone"
				end
			end
		end
	end
	return news
end

function Picnic.Tick(shelf: any, place: any, now: any, _seconds: number)
	local time, id = shelf.Now(), place.id
	if not now.since then
		if #shelf.Mount:Within(place.x, place.z, STARTS) > 0 then
			now.since = time + Plan.WAIT
			shelf.Show(id)
		end
		return
	end
	local plan, age = Plan.make(now.seed), time - now.since
	local news = thumps(shelf, place, now, plan, age)
	news = walks(now, plan, age) or news
	local left, over = 0, true
	for _, cake in now.cakes do
		left += if cake == "there" or cake == "away" then 1 else 0
	end
	for n in plan.ants do
		over = over and now.off[n] ~= nil
	end
	if left == 0 then
		for _, player in shelf.Mount:Within(place.x, place.z, STARTS) do
			shelf.Oops(player, id, "eaten")
		end
		shelf.Again(id)
	elseif over then
		local helped = {}
		for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
			if now.who["u" .. player.UserId] then
				table.insert(helped, player)
			end
		end
		shelf.Solve(id, helped)
	elseif news then
		shelf.Show(id)
	end
end

function Picnic.Idle(shelf: any, place: any, now: any)
	small[place.id] = {}
	if now.since then
		shelf.Again(place.id)
	end
end

function Picnic.Close(_shelf: any, place: any, _now: any)
	small[place.id] = nil
end

function Picnic.Hint(shelf: any, place: any, now: any, player: any): any
	local at = shelf.Mount:Where(player)
	if not at or not now.since then
		return { x = place.x, z = place.z + Plan.CLOTH + 8, size = if at then 0 else 1 }
	end
	local plan, age = Plan.make(now.seed), shelf.Now() - now.since
	local best, least = nil, math.huge
	for n, ant in plan.ants do
		if not now.off[n] and age > ant.at - 1 then
			local took = now.took[n]
			-- the one that is home with something first, then the one that is there first
			local due = if took then took.at + (Plan.FROM - Plan.CLOTH) / 5 else Plan.reaches(ant)
			if due < least then
				local x, z = Plan.ant(ant, age, took and took.at)
				best, least = { x = x, z = z }, due
			end
		end
	end
	if not best then
		return { x = at.x, z = at.z, size = 0 }
	end
	-- outside the shaking, on the line between the cloth and them
	local far = math.max(0.1, math.sqrt(best.x ^ 2 + best.z ^ 2))
	local r = math.max(Plan.CLOTH + 5, far)
	local x, z = place.x + best.x / far * r, place.z + best.z / far * r
	local near = (at.x - x) ^ 2 + (at.z - z) ^ 2 < 25 and math.abs(far - r) < 8
	return { x = x, z = z, size = if near then 1 else 0 }
end

return Picnic
