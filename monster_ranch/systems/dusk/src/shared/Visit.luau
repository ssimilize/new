--[[
	Visit: one visit of a giant from the horizon to the horizon. Pure; the server steps it, everybody computes the picture from the same row.

	  Visit.due(now) -> unix, n                         the next third sunset, and the how manieth it is
	  Visit.who(n, open, was) -> giant                  who comes the n-th time: everybody once before anybody comes again, never `was` twice
	                                                    in a row. open = { giant } whose day has come
	  Visit.new(giant, land, at, rng) -> visit          visit.see is what all may know:
	      { giant, land, x, z, fx, fz, at, mood, since, till, step, wish = id | false, share = 0..1, spot, glad = it was granted,
	        plates, lifts = { { on, at } },         of the wish tower (Wishes.lift)
	        play = what stands in shared/Own/<Wish> about a wish that only one giant has }
	      mood  "comes" | "wish" | "glad" | "joy" | "goes"
	  Visit.step(visit, now, dt, folk) -> { fact }       folk = { { user, x, z, up = studs over the ground, size, lights, pool = lights of her own, moved,
	                                                pals = { { x, z, size } } } }:
	                                                pals = friends she has set down; a house of hers stands on a wafer as well as she does
	      { what = "wish", id } { what = "found", user, x, z } and what the own wishes say, { what = "glad", id, granted } { what = "joy" } { what = "goes" } { what = "over" }
	  Visit.share(visit, user) -> 0..1                  what somebody has done
	  Visit.at(see, now) -> x, z, high, way             where he is; high = studs over the ground there; way = 1 comes, -1 goes, 0 stands
	  Visit.landed(see, was, now) -> boolean            one of his hops ended between these two moments
	  Visit.gait(see) -> row of Config
]]

local Config = require(script.Parent.Config)
local Wishes = require(script.Parent.Wishes)
local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Visit = {}

local RAN = 40 -- studs
local FIRST = Config.HOUR / 24 * Lands.DAY

function Visit.due(now: number): (number, number)
	local n = math.ceil((now - FIRST) / Config.EVERY)
	return n * Config.EVERY + FIRST, n
end

function Visit.who(n: number, open: { any }, was: string?): any
	local count = #open
	if count < 3 then
		return open[if open[n % count + 1].id == was then (n + 1) % count + 1 else n % count + 1]
	end
	-- Each round has its own order, as if they drew lots for it.
	local function round(k: number): { any }
		local list, rng = table.clone(open), Rng.new(Rng.seed("dusk", k))
		for i = count, 2, -1 do
			local j = rng:Int(1, i)
			list[i], list[j] = list[j], list[i]
		end
		return list
	end
	local k, i = n // count, n % count + 1
	local list = round(k)
	if list[1] == round(k - 1)[count] then
		list[1], list[2] = list[2], list[1]
	end
	local one = list[i]
	-- On the day a new one opens the rounds are laid out anew: then the next in line.
	return if one.id == was then list[i % count + 1] else one
end

local function mood(see: any, name: string, now: number, long: number)
	see.mood, see.since, see.till = name, now, now + long
end

function Visit.new(giant: string, land: string, at: number, rng: any): any
	local stand = Config.Stands[land]
	local see = {
		giant = giant,
		land = land,
		x = stand.x,
		z = stand.z,
		fx = stand.fx,
		fz = stand.fz,
		at = at,
		step = 0,
		wish = false,
		share = 0,
		spot = 1,
		glad = false,
	}
	mood(see, "comes", at, Config.COMES)
	-- One for somebody small and one for large ones together every time; what else, says the seed.
	local row, list = Config.ById[giant], {}
	for i, some in row.order do
		list[i] = some[rng:Int(1, #some)]
	end
	if row.mixed then
		for i = #list, 2, -1 do
			local k = rng:Int(1, i)
			list[i], list[k] = list[k], list[i]
		end
	end
	return { see = see, list = list, work = 0, need = 1, help = {}, ran = {}, rng = rng, mem = {} }
end

local function wish(visit: any, now: number, folk: { any }, facts: { any })
	local see = visit.see
	see.step += 1
	local id = visit.list[see.step]
	local people, pool = 0, 0
	for _, me in folk do
		if (me.x - see.x) ^ 2 + (me.z - see.z) ^ 2 < Config.NEAR ^ 2 then
			people += 1
			pool += me.pool or me.lights
		end
	end
	-- A hill and a house at the same time need eleven lights. Who has fewer is asked for something else.
	if (Wishes.ById[id].pool or 0) > pool then
		id = Wishes.ById[id].other
	end
	local row = Wishes.ById[id]
	local hands = if row.alone
		then 1
		elseif row.few then (if people >= 4 then row.few else 1)
		else math.clamp(math.ceil(people * Config.HANDS), 1, Config.MOST)
	visit.work, visit.need = 0, row.need * hands
	see.wish, see.share, see.spot = id, 0, visit.rng:Int(1, Wishes.CAKES)
	-- Alone she has light for two houses: then two wafers do it.
	see.plates = if row.plates then math.clamp(people + 1, 2, 3) else nil
	see.lifts = if row.plates then {} else nil
	for i = 1, see.plates or 0 do
		see.lifts[i] = { on = false, at = 0 }
	end
	see.play, visit.mem = nil, {}
	table.clear(visit.ran)
	mood(see, "wish", now, Config.WISH)
	if row.begin then
		see.play = {}
		row.begin(visit, now, folk)
	end
	table.insert(facts, { what = "wish", id = id })
end

local function helps(visit: any, user: number, much: number)
	visit.help[user] = (visit.help[user] or 0) + much
end

-- A wafer rises under each house. When there is one on every wafer, and all are up, they are as tall as he is. Whoever has put a house there
-- helps, and so does everybody who stands at the foot of it and holds it.
local function tower(visit: any, now: number, dt: number, folk: { any })
	local see = visit.see
	local row, on, who, full = Wishes.ById.tower, {}, {}, true
	for _, me in folk do
		for _, body in { me, table.unpack(me.pals or {}) } do
			local _, i = row.hands(see, body, dt)
			if i and body.size == row.size then
				on[i], who[me.user] = true, true
			end
		end
	end
	for i, lift in see.lifts do
		if (on[i] == true) ~= lift.on then
			see.lifts[i] = { on = on[i] == true, at = now }
			visit.moved = true
		end
		full = full
			and on[i] == true
			and Wishes.lift(see, i, now) >= Wishes.up(see) * (i - 1) / (see.plates - 1) - 0.5
	end
	if full then
		visit.work += dt
		local x, z = Wishes.plate(see, 2)
		for _, me in folk do
			if who[me.user] then
				helps(visit, me.user, dt * 3)
			elseif (me.x - x) ^ 2 + (me.z - z) ^ 2 < 75 ^ 2 then
				helps(visit, me.user, dt)
			end
		end
	end
	see.share = math.min(1, visit.work / visit.need)
end

local function hands(visit: any, now: number, dt: number, folk: { any }, facts: { any })
	local see = visit.see
	local row = Wishes.ById[see.wish]
	if row.plates then
		tower(visit, now, dt, folk)
		return
	elseif row.step then
		visit.work += row.step(visit, now, dt, folk, facts, helps)
		see.share = math.min(1, visit.work / visit.need)
		return
	end
	-- Where nobody is a hill, eight lights in any bodies are as good.
	local lights, held = 0, {}
	for _, me in folk do
		if row.size == 3 and me.size < 3 and row.hands(see, me, dt, now) > 0 then
			lights += me.lights
			table.insert(held, me)
		end
		if me.size == row.size then
			local work = row.hands(see, me, dt, now)
			if work > 0 then
				visit.work += work
				helps(visit, me.user, if row.id == "cherry" then 10 else work * (if row.alone then 2 else 1))
				if row.id == "cherry" then
					local x, z = Wishes.cake(see, see.spot)
					table.insert(facts, { what = "found", user = me.user, x = x, z = z })
					see.spot = (see.spot + visit.rng:Int(1, Wishes.CAKES - 1) - 1) % Wishes.CAKES + 1
				end
			end
		end
	end
	if lights >= 8 then
		visit.work += dt
		for _, me in held do
			helps(visit, me.user, dt * 2)
		end
	end
	see.share = math.min(1, visit.work / visit.need)
end

function Visit.step(visit: any, now: number, dt: number, folk: { any }): { any }
	local see, facts = visit.see, {}
	if see.mood == "wish" then
		for _, me in folk do
			if (me.x - see.x) ^ 2 + (me.z - see.z) ^ 2 < Config.NEAR ^ 2 then
				visit.ran[me.user] = (visit.ran[me.user] or 0) + me.moved
			end
		end
		hands(visit, now, dt, folk, facts)
	end
	if now < see.till and see.share < 1 or see.mood ~= "wish" and now < see.till then
		return facts
	end
	if see.mood == "comes" then
		wish(visit, now, folk, facts)
	elseif see.mood == "wish" then
		see.glad = see.share >= 1
		-- With twenty a wish is granted before everybody had her turn: whoever ran along for it has a small part in it, whoever only stood
		-- there has none.
		for user, far in if see.glad then visit.ran else {} do
			if far > RAN then
				helps(visit, user, 1)
			end
		end
		mood(see, "glad", now, Config.GLAD)
		table.insert(facts, { what = "glad", id = see.wish, granted = see.glad })
	elseif see.mood == "glad" then
		if see.step < Config.WISHES then
			wish(visit, now, folk, facts)
		else
			see.wish, see.play = false, nil
			mood(see, "joy", now, Config.JOY)
			table.insert(facts, { what = "joy" })
		end
	elseif see.mood == "joy" then
		mood(see, "goes", now, Config.GOES)
		table.insert(facts, { what = "goes" })
	else
		visit.over = true
		table.insert(facts, { what = "over" })
	end
	return facts
end

function Visit.share(visit: any, user: number): number
	return math.min(1, (visit.help[user] or 0) / Config.PAR)
end

function Visit.gait(see: any): any
	return Config.ById[see.giant].gait
end

local function hop(see: any, now: number): (number, number)
	local hops = Visit.gait(see).hops
	local u = math.clamp((now - see.since) / (see.till - see.since), 0, 1) * hops
	local n = math.min(math.floor(u), hops - 1)
	return n, u - n
end

local FLIES = 0.84 -- of a hop: then he is down again

function Visit.at(see: any, now: number): (number, number, number, number)
	local way = if see.mood == "comes" then 1 elseif see.mood == "goes" then -1 else 0
	if way == 0 then
		return see.x, see.z, 0, 0
	end
	local gait = Visit.gait(see)
	local n, f = hop(see, now)
	-- He gathers himself, flies, and lands.
	local fly = math.clamp((f - gait.rest) / (FLIES - gait.rest), 0, 1)
	local along = (n + fly) / gait.hops
	local far = Config.FAR * (if way == 1 then 1 - along else along)
	return see.x + see.fx * far, see.z + see.fz * far, gait.arc * 4 * fly * (1 - fly), way
end

function Visit.landed(see: any, was: number, now: number): boolean
	if see.mood ~= "comes" and see.mood ~= "goes" then
		return false
	end
	local a, f = hop(see, was)
	local b, g = hop(see, now)
	return a == b and f < FLIES and g >= FLIES or b > a and (f < FLIES or g >= FLIES)
end

return Visit
