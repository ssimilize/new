--!strict
--[[
	Nests, pure rules: server and client use the same. No clock, no dice of their own.

	  egg = { line, coat = false | id, way, at, seed, warm = { [land] = seconds }, likes = { [land] = n },
	          bed = false | stuff, till = 0 | unix, of? = { id, id },
	          sits? = n, wish? = false | size, ask? = unix }         the last three: only an egg that hops (way lostEgg)

	  Rules.shared(a, b) -> n                    memories two friends have in common
	  Rules.child(a, b) -> { line, coat }        the family of the first, the coat of the second. No dice
	  Rules.nests(step) -> 1..4                  how many nests a home of that step has
	  Rules.free(laid, step, now) -> index | nil, when      a nest that has rested; else when the next one has
	  Rules.heat({ { size, away } }) -> times    the warmest body whose fur reaches it; 0: nobody does
	  Rules.warm(egg, land, seconds, times)      ... and it is warmer
	  Rules.leading(egg) -> land | nil, share    where it has been warmed most
	  Rules.ready(egg, land, now) -> stuff | nil what it hatches as, here and now
	  Rules.like(egg, land, spots) -> spot | nil the place it wants to see next in this land
	  Rules.knocks(away) -> seconds | nil        between two knocks: the nearer, the faster. nil: it hears nothing
	  Rules.stage(share) -> 0..3                 how much of the shell is already what the land is made of
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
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

function Rules.free(laid: { number }, step: number, now: number): (number?, number?)
	local soonest
	for index = 1, Rules.nests(step) do
		local at = (laid[index] or 0) + Config.REST
		if not laid[index] or at <= now then
			return index, nil
		end
		soonest = math.min(soonest or at, at)
	end
	return nil, soonest
end

function Rules.heat(bodies: { { size: number, away: number } }): number
	local most = 0
	for _, body in bodies do
		if body.away <= Config.REACH[body.size + 1] then
			most = math.max(most, Config.HEAT[body.size + 1])
		end
	end
	return most
end

function Rules.warm(egg: Any, land: string, seconds: number, times: number)
	egg.warm[land] = math.min(Config.WARM, (egg.warm[land] or 0) + seconds * times)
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
	return best, most / Config.WARM
end

function Rules.ready(egg: Any, land: string?, now: number): string?
	if egg.bed then
		return if now >= egg.till then egg.bed else nil
	elseif not land then
		return nil
	elseif egg.sits then
		return if egg.sits >= Config.LOST.sits then Lands.ById[land].stuff else nil
	end
	return if (egg.warm[land] or 0) >= Config.WARM then Lands.ById[land].stuff else nil
end

-- Every egg has a taste of its own: the same places in another order, the same one never twice.
function Rules.like(egg: Any, land: string, spots: { Any }): Any
	local n = egg.likes[land] or 0
	if n >= Config.LIKES.most or #spots == 0 or n >= #spots then
		return nil
	end
	local rng = Rng.new(Rng.seed("likes", egg.seed, land))
	local left = table.clone(spots)
	for _ = 1, n do
		table.remove(left, rng:Int(1, #left))
	end
	return left[rng:Int(1, #left)]
end

function Rules.knocks(away: number): number?
	if away > Config.LIKES.hear then
		return nil
	end
	local near = 1 - math.max(0, away - Config.LIKES.reach) / (Config.LIKES.hear - Config.LIKES.reach)
	return 6.5 - 5.9 * near * near
end

function Rules.stage(share: number): number
	return if share >= 1 then 3 elseif share >= 0.66 then 2 elseif share >= 0.3 then 1 else 0
end

return Rules
