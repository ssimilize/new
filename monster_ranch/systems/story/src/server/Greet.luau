--[[
	Greet: nobody is in a match all of a sudden (seen by eye on 24 Dec: she ran after her light, and there was a ring around her). Whoever
	waits for her in the story sees her first, turns to her and hops with joy. The match begins when she comes up to it; if she stands there and
	looks, it asks a little later by itself. So nothing waits for something that can fail.

		Greet.ready(Mount, Wild, player, who, place, now) -> boolean      who = { key, sees } of the one that waits: sees is kept here;
		                                                                  place = { x, z }. true: now it may begin
		Greet.over(who)                                                   she has gone away, or it has begun: next time from the start
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)

local Greet = {}

function Greet.ready(Mount: any, Wild: any, player: any, who: any, place: any, now: number): boolean
	if not who.sees then
		who.sees = now
		local at = Mount:Where(player)
		if Wild and who.key and at then
			Wild:Face(who.key, at.x, at.z)
			Wild:Tell(who.key, "hop", Config.STARES + 1)
		end
		return false
	end
	local waited = now - who.sees
	return waited >= Config.STARES
		or waited >= Config.GREETS and Mount:Near(player, place.x, place.z, Config.UP_TO)
end

function Greet.over(who: any)
	who.sees = nil
end

return Greet
