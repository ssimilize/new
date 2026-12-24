--!strict
--[[
	Nests, pure rules: server and client use the same. No clock, no dice of their own.

	  egg = { line, coat = false | id, way, at, seed, warm = { [land] = seconds }, likes = { [land] = n },
	          bed = false | stuff, till = 0 | unix, lap? = how warm it lies there, of? = { id, id }, ask = unix: when it thinks of something by itself,
	          wish = false | { kind, land, at = false | { x, z }, coat? = the weather it wants to see (kind sky) }, granted = n, seen = { [kind] = n },
	          sky = { [coat] = seconds }, dyed = false | "sky" | "jar", under = false | land where the sky did it,
	          sits? = n }      only an egg that hops (way lostEgg): its wishes are { kind = "sit", size }

	  Rules.shared(a, b) -> n                    memories two friends have in common
	  Rules.child(a, b) -> { line, coat }        the family of the first, the coat of the second. No dice
	  Rules.nests(step) -> 1..4                  how many nests a home of that step has
	  Rules.pair(a, b) -> "m1 m4"                the two, whoever comes first
	  Rules.news(a, b, last) -> boolean          each of them has lived something new since their last egg
	  Rules.heat({ { size, away } }) -> times    the warmest body whose fur reaches it; 0: nobody does
	  Rules.need(egg) -> seconds                 so warm it has to become: by family, less for each wish
	  Rules.warm(egg, land, seconds, times)      ... and it is warmer
	  Rules.leading(egg) -> land | nil, share    where it has been warmed most
	  Rules.ready(egg, land, now) -> stuff | nil what it hatches as, here and now
	  Rules.like(egg, land, spots) -> spot | nil the place it leans to next in this land
	  Rules.wish(egg, may) -> kind | nil         what it wants to see next: what it has seen least. may = { [kind] = true }
	  Rules.cots(eggs) -> { id }                 the eggs in bed, by their cradles (Config.COTS)
	  Rules.lap({ { size, away } }) -> number    beside whom it sleeps: the larger, the more; then the nearer
	  Rules.nights(eggs, now) -> { id }          sets `till`: one egg a night, the warmest first; these have changed
	  Rules.order(id) -> number                  the older one first
	  Rules.nearest(spots, x, z) -> spot | nil
	  Rules.weather(egg) -> coat                 which of the ten skies it would love to see: never the one it wears
	  Rules.sky(egg, coat, seconds, land) -> boolean      carried under a weather; true: from now on it wears it
	  Rules.capped(egg) -> boolean               may it be given a cap        Rules.grant(egg)   a wish has come true
	  Rules.lying(save) -> n                     how many eggs lie in her nests
	  Rules.calls(n) -> count, seconds           the n-th call of a warm egg: it knocks once, twice, impatiently, and rests
	  Rules.knocks(away) -> seconds | nil        between two knocks: the nearer, the faster. nil: it hears nothing
	  Rules.stage(share) -> 0..3                 how much of the shell is already what the land is made of
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

type Any = any

local Rules = {}

function Rules.shared(a: Any, b: Any): number
	local n = 0
	for kind in a.memories do
		if b.memories[kind] then
			n += 1
		end
	end
	return n
end

function Rules.child(a: Any, b: Any): { line: string, coat: string | false }
	return { line = a.line, coat = b.coat or a.coat or false }
end

function Rules.nests(step: number): number
	return math.clamp(1 + step // 3, 1, 4)
end

function Rules.pair(a: string, b: string): string
	return if a < b then a .. " " .. b else b .. " " .. a
end

local function count(list: { [string]: Any }): number
	local n = 0
	for _ in list do
		n += 1
	end
	return n
end

-- lived[pair] = how many first times each of the two had when they laid the last one, in the order of the pair.
function Rules.news(a: Any, b: Any, last: Any): boolean
	return not last or (count(a.memories) > last[1] and count(b.memories) > last[2])
end
Rules.count = count

function Rules.heat(bodies: { { size: number, away: number } }): number
	local most = 0
	for _, body in bodies do
		if body.away <= Config.REACH[body.size + 1] then
			most = math.max(most, Config.HEAT[body.size + 1])
		end
	end
	return most
end

function Rules.need(egg: Any): number
	local all = Config.WARM[Lines.ById[egg.line].rarity]
	return all * (1 - Config.WISH.less * math.min(Config.WISH.most, egg.granted or 0))
end

function Rules.warm(egg: Any, land: string, seconds: number, times: number)
	egg.warm[land] = math.min(Config.WARM[4], (egg.warm[land] or 0) + seconds * times)
end

-- A cap (work of the place that fetches) goes on once, and only while there is a wish left that it can count for.
function Rules.capped(egg: Any): boolean
	return not egg.cap and egg.granted < Config.WISH.most
end

-- One more wish is granted; the first one under a cap counts twice.
function Rules.grant(egg: Any)
	local twice = egg.cap == "new"
	egg.granted = math.min(Config.WISH.most, egg.granted + if twice then 2 else 1)
	if twice then
		egg.cap = "worn"
	end
end

-- How many lie in the nests: not the one on her back, and not the one that hops after her.
function Rules.lying(save: Any): number
	local n = 0
	for id in save.eggs do
		n += if id ~= save.carry and id ~= save.tail then 1 else 0
	end
	return n
end

-- The n-th call of a warm egg: how often it knocks, and seconds until the next one.
function Rules.calls(n: number): (number, number)
	local which = (n - 1) % 3 + 1
	return which, if which == 3 then Config.CALLS.rest else Config.CALLS.every
end

function Rules.leading(egg: Any): (string?, number)
	local best, most = nil, 0
	-- in the order of the lands, so that two equal ones give the same answer on both sides
	for _, land in Lands.List do
		local warm = egg.warm[land.id] or 0
		if warm > most then
			best, most = land.id, warm
		end
	end
	return best, math.min(1, most / Rules.need(egg))
end

function Rules.ready(egg: Any, land: string?, now: number): string?
	if egg.bed then
		return if now >= egg.till then egg.bed else nil
	elseif not land then
		return nil
	elseif egg.sits then
		return if egg.sits >= Config.LOST.sits then Lands.ById[land].stuff else nil
	end
	return if (egg.warm[land] or 0) >= Rules.need(egg) then Lands.ById[land].stuff else nil
end

-- Every egg has a taste of its own: the same places in another order.
function Rules.like(egg: Any, land: string, spots: { Any }): Any
	if #spots == 0 then
		return nil
	end
	local n = (egg.likes[land] or 0) % #spots -- when it has seen them all it begins again
	local rng = Rng.new(Rng.seed("likes", egg.seed, land))
	local left = table.clone(spots)
	for _ = 1, n do
		table.remove(left, rng:Int(1, #left))
	end
	return left[rng:Int(1, #left)]
end

function Rules.wish(egg: Any, may: { [string]: boolean }): string?
	if egg.granted >= Config.WISH.most then
		return nil
	end
	local best, least = nil, math.huge
	local rng = Rng.new(Rng.seed("wish", egg.seed, egg.granted))
	for _, kind in Config.WISH.kinds do
		-- a little of its own taste among those it knows equally well
		local known = (egg.seen[kind] or 0) + rng:Next() * 0.9
		if may[kind] and known < least then
			best, least = kind, known
		end
	end
	return best
end

function Rules.weather(egg: Any): string
	local rng = Rng.new(Rng.seed("weather", egg.seed, egg.granted))
	local at = rng:Int(1, #Coats.List)
	local coat = Coats.List[at].id
	return if coat == egg.coat then Coats.List[at % #Coats.List + 1].id else coat
end

function Rules.nearest(spots: { Any }, x: number, z: number): Any
	local best, least = nil, math.huge
	for _, spot in spots do
		local away = (spot.x - x) ^ 2 + (spot.z - z) ^ 2
		if away < least then
			best, least = spot, away
		end
	end
	return best
end

-- The first weather that had a whole minute stays; only a jar changes it again.
function Rules.sky(egg: Any, coat: string, seconds: number, land: string): boolean
	if egg.dyed then
		return false
	end
	egg.sky[coat] = (egg.sky[coat] or 0) + seconds
	if egg.sky[coat] < Config.SKY then
		return false
	end
	egg.coat, egg.dyed, egg.under, egg.sky = coat, "sky", land, {}
	return true
end

-- The eggs in bed, in the order of their cradles.
function Rules.cots(eggs: { [string]: Any }): { string }
	local list = {}
	for id, egg in eggs do
		if egg.bed then
			table.insert(list, id)
		end
	end
	table.sort(list, function(a, b)
		return Rules.order(a) < Rules.order(b)
	end)
	return list
end

function Rules.order(id: string): number
	return tonumber(string.sub(id, 2)) or 0
end

-- How warm it lies: the largest body whose fur reaches it, and of two eggs beside the same body the nearer one.
function Rules.lap(bodies: { { size: number, away: number } }): number
	local most = 0
	for _, body in bodies do
		if body.away <= Config.REACH[body.size + 1] then
			most = math.max(most, (body.size + 1) * 1000 - math.floor(body.away * 4))
		end
	end
	return most
end

-- One egg a night: the one that lies warmest tonight, the next one tomorrow. What is ready stays ready.
function Rules.nights(eggs: { [string]: Any }, now: number): { string }
	local waiting, changed = {}, {}
	for _, id in Rules.cots(eggs) do
		if eggs[id].till > now then
			table.insert(waiting, id)
		end
	end
	table.sort(waiting, function(a, b)
		local one, two = eggs[a].lap or 0, eggs[b].lap or 0
		return if one == two then Rules.order(a) < Rules.order(b) else one > two
	end)
	local night, first = Config.BED.night, Config.BED.morning
	local morning = ((now - first) // night + 1) * night + first
	for index, id in waiting do
		local till = morning + (index - 1) * night
		if eggs[id].till ~= till then
			eggs[id].till = till
			table.insert(changed, id)
		end
	end
	return changed
end

function Rules.knocks(away: number): number?
	if away > Config.WISH.hear then
		return nil
	end
	local near = 1 - math.max(0, away - Config.WISH.reach) / (Config.WISH.hear - Config.WISH.reach)
	return 6.5 - 5.9 * near * near
end

function Rules.stage(share: number): number
	return if share >= 1 then 3 elseif share >= 0.66 then 2 elseif share >= 0.3 then 1 else 0
end

return Rules
