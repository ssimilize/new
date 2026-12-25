--[[
	Visit: one visit of a giant from the horizon to the horizon. Pure; the server steps it, everybody computes the picture from the same row.

	  Visit.due(now) -> unix, n                         the next third sunset, and the how manieth it is
	  Visit.new(giant, land, at, rng) -> visit          visit.see is what all may know:
	      { giant, land, x, z, fx, fz, at, mood, since, till, step, wish = id | false, share = 0..1, spot, glad = it was granted,
	        plates, lifts = { { on, at } } }        of the wish tower (Wishes.lift)
	      mood  "comes" | "wish" | "glad" | "joy" | "goes"
	  Visit.step(visit, now, dt, folk) -> { fact }       folk = { { user, x, z, size, lights, moved, pals = { { x, z, size } } } }:
	                                                pals = friends she has set down; a house of hers stands on a wafer as well as she does
	      { what = "wish", id } { what = "found", user, x, z } { what = "glad", id, granted } { what = "joy" } { what = "goes" } { what = "over" }
	  Visit.share(visit, user) -> 0..1                  what somebody has done
	  Visit.at(see, now) -> x, z, high, way             where he is; high = studs over the ground there; way = 1 comes, -1 goes, 0 stands
	  Visit.landed(see, was, now) -> boolean            one of his hops ended between these two moments
	  Visit.jumps(see, now) -> n, share                 in his joy: the how manieth jump, and how far it is (it ends at 1: then everybody flies)
]]

local Config = require(script.Parent.Config)
local Wishes = require(script.Parent.Wishes)
local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

local Visit = {}

local FIRST = Config.HOUR / 24 * Lands.DAY

function Visit.due(now: number): (number, number)
	local n = math.ceil((now - FIRST) / Config.EVERY)
	return n * Config.EVERY + FIRST, n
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
	-- One for a kitten and one for houses together every time, the third is another one each time; in any order.
	local list, more = table.clone(Wishes.ALWAYS), {}
	for _, row in Wishes.List do
		if not table.find(list, row.id) then
			table.insert(more, row.id)
		end
	end
	while #list < Config.WISHES do
		table.insert(list, table.remove(more, rng:Int(1, #more)))
	end
	for i = #list, 2, -1 do
		local k = rng:Int(1, i)
		list[i], list[k] = list[k], list[i]
	end
	return { see = see, list = list, work = 0, need = 1, help = {}, rng = rng }
end

local function wish(visit: any, now: number, folk: { any }, facts: { any })
	local see = visit.see
	see.step += 1
	local id = visit.list[see.step]
	local row = Wishes.ById[id]
	local people = 0
	for _, me in folk do
		if (me.x - see.x) ^ 2 + (me.z - see.z) ^ 2 < Config.NEAR ^ 2 then
			people += 1
		end
	end
	local hands = if row.alone
		then 1
		elseif id == "cherry" then (if people >= 4 then 2 else 1)
		else math.clamp(math.ceil(people * Config.HANDS), 1, Config.MOST)
	visit.work, visit.need = 0, row.need * hands
	see.wish, see.share, see.spot = id, 0, visit.rng:Int(1, Wishes.CAKES)
	-- Alone she has light for two houses: then two wafers do it.
	see.plates = if row.plates then math.clamp(people + 1, 2, 3) else nil
	see.lifts = if row.plates then {} else nil
	for i = 1, see.plates or 0 do
		see.lifts[i] = { on = false, at = 0 }
	end
	mood(see, "wish", now, Config.WISH)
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
		hands(visit, now, dt, folk, facts)
	end
	if now < see.till and see.share < 1 or see.mood ~= "wish" and now < see.till then
		return facts
	end
	if see.mood == "comes" then
		wish(visit, now, folk, facts)
	elseif see.mood == "wish" then
		see.glad = see.share >= 1
		mood(see, "glad", now, Config.GLAD)
		table.insert(facts, { what = "glad", id = see.wish, granted = see.glad })
	elseif see.mood == "glad" then
		if see.step < Config.WISHES then
			wish(visit, now, folk, facts)
		else
			see.wish = false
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

local function hop(see: any, now: number): (number, number)
	local u = math.clamp((now - see.since) / (see.till - see.since), 0, 1) * Config.HOPS
	local n = math.min(math.floor(u), Config.HOPS - 1)
	return n, u - n
end

function Visit.at(see: any, now: number): (number, number, number, number)
	local way = if see.mood == "comes" then 1 elseif see.mood == "goes" then -1 else 0
	if way == 0 then
		return see.x, see.z, 0, 0
	end
	local n, f = hop(see, now)
	-- He gathers himself, flies, and lands.
	local fly = math.clamp((f - 0.22) / 0.62, 0, 1)
	local along = (n + fly) / Config.HOPS
	local far = Config.FAR * (if way == 1 then 1 - along else along)
	return see.x + see.fx * far, see.z + see.fz * far, Config.ARC * 4 * fly * (1 - fly), way
end

function Visit.landed(see: any, was: number, now: number): boolean
	if see.mood ~= "comes" and see.mood ~= "goes" then
		return false
	end
	local a, f = hop(see, was)
	local b, g = hop(see, now)
	return a == b and f < 0.84 and g >= 0.84 or b > a and (f < 0.84 or g >= 0.84)
end

function Visit.jumps(see: any, now: number): (number, number)
	if see.mood ~= "joy" then
		return 0, 0
	end
	local t = (now - see.since) / Config.BEAT
	return math.floor(t), t % 1
end

return Visit
