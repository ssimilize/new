--[[
	Night: when one may lie down at the lantern, and how long it is until morning. Pure.

		Night.on(hour) -> boolean
		Night.minutes(hour, world?) -> number      real minutes until TILL. world: her first evening has a clock of its own (Story:Hour), half as
		                                           quick as the world's, until both show the same; then it is the world's hour
	The clock belongs to everybody on the server, so nobody can skip a night: one sleeps through it, or gets up.
]]
local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

local Night = {}

Night.FROM = 19.5 -- the sun is down
Night.TILL = 5.6 -- it comes up
Night.OWN = 0.5 -- of the world's pace: the clock of her first evening (Story, Rules.hour)

local HOURS = 24 * 60 / Lands.DAY -- in a real minute

function Night.on(hour: number): boolean
	return hour >= Night.FROM or hour < Night.TILL
end

function Night.minutes(hour: number, world: number?): number
	local left = (Night.TILL - hour) % 24
	if not world then
		return left / HOURS
	end
	local slow = HOURS * Night.OWN
	local meet = ((hour - world) % 24) / (HOURS - slow)
	local alone = left / slow
	return if meet >= alone then alone else meet + (left - slow * meet) / HOURS
end

return Night
