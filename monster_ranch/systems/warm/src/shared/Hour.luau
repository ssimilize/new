--!strict
--[[
	Hour: the rules of her hour, pure. Server, specs and bots drive the same thing.

		cold    she shivers; hands and windows give glows      soon   she is warm; the sky is not free yet (Hills:Claim)
		call    a minute for everybody to come                 rise   twelve seconds
		up      ten minutes among the stars                    down   everybody is set down softly
		nap     small and golden, asleep                       sleepy the hour is over and she was not warm: next time it goes on from there

	  Hour.at(unix) -> n, at                              the hour that runs now or comes next; at = its first second
	  Hour.land(n, open) -> land                          one open land after the other
	  Hour.wants(players) -> glows
	  Hour.new(land, stand, at, warm?) -> hour            hour.see is what everybody may know
	  Hour.give(hour, user, now, players) -> nil | why    "rest": not yet again; "over": she does not need one now
	  Hour.free(hour, user, now) -> seconds until this hand may again, 0 = now
	  Hour.step(hour, now, players) -> { fact }           facts: { what = "folk" | "warm" | "call" | "rise" | "up" | "down" | "nap" | "sleepy" | "over" }
	  Hour.claim(hour, at)                                the sky is hers from then on: the call begins (after the fact "warm")
	see = { land, x, z, r, at, till, warm = 0..1, phase, since, glows, hands, folk, call = unix | false }
]]
local Config = require(script.Parent.Config)

type Any = any

local Hour = {}

function Hour.at(unix: number): (number, number)
	local n = math.floor(unix / Config.EVERY)
	if unix >= n * Config.EVERY + Config.LONG then
		n += 1
	end
	return n, n * Config.EVERY
end

function Hour.land(n: number, open: { string }): string
	return open[n % #open + 1]
end

function Hour.wants(players: number): number
	return math.clamp(players * Config.EACH, Config.LEAST, Config.MOST)
end

function Hour.new(land: string, stand: Any, at: number, warm: number?): Any
	return {
		see = {
			land = land,
			x = stand.x,
			z = stand.z,
			r = stand.r,
			at = at,
			till = at + Config.LONG,
			warm = warm or 0,
			phase = "cold",
			since = at,
			glows = 0,
			hands = 0,
			folk = 0,
			call = false,
		},
		gave = {}, -- [user] = when
		helped = {}, -- [user] = how many
		last = -math.huge, -- when a hand was on her
		owed = 0, -- of a light out of a window
		clock = at,
	}
end

function Hour.free(hour: Any, user: number, now: number): number
	local gave = hour.gave[user]
	return if gave then math.max(0, gave + Config.REST - now) else 0
end

function Hour.give(hour: Any, user: number, now: number, players: number): string?
	local see = hour.see
	if see.phase == "call" then -- the last minute is for everybody, whoever has just given one, too
		hour.gave[user], hour.last = now, now
		hour.helped[user] = math.max(hour.helped[user] or 0, 1)
		return nil
	elseif see.phase ~= "cold" and see.phase ~= "soon" then
		return "over"
	elseif Hour.free(hour, user, now) > 0 then
		return "rest"
	end
	if not hour.helped[user] then
		see.hands += 1
	end
	hour.gave[user], hour.last = now, now
	hour.helped[user] = (hour.helped[user] or 0) + 1
	see.glows += 1
	see.warm = math.min(1, see.warm + 1 / Hour.wants(players))
	return nil
end

local function turn(hour: Any, phase: string, now: number, facts: Any)
	hour.see.phase, hour.see.since = phase, now
	table.insert(facts, { what = phase })
end

function Hour.claim(hour: Any, at: number)
	hour.see.call = at
end

local NEXT = { call = "rise", rise = "up", up = "down", down = "nap", nap = "over", sleepy = "over" }
local LONG: { [string]: number } = {
	call = Config.CALL,
	rise = Config.RISE,
	up = Config.UP,
	down = Config.DOWN,
	nap = Config.NAP,
	sleepy = Config.SLEEPY,
}

function Hour.step(hour: Any, now: number, players: number): { Any }
	local see, facts = hour.see, {}
	local dt = math.clamp(now - hour.clock, 0, 5)
	hour.clock = now
	if see.phase == "cold" then
		if now - hour.last < Config.FOLLOW then
			hour.owed += dt / 3600 * Config.FOLK * Hour.wants(players)
			while hour.owed >= 1 do
				hour.owed -= 1
				see.folk += 1
				see.warm = math.min(1, see.warm + 1 / Hour.wants(players))
				table.insert(facts, { what = "folk" })
			end
		end
		if see.warm >= 1 - 1e-6 then
			see.warm = 1
			see.phase, see.since = "soon", now
			table.insert(facts, { what = "warm" })
		elseif now >= see.till then
			turn(hour, "sleepy", now, facts)
		end
	elseif see.phase == "soon" then
		if see.call and now >= see.call then
			turn(hour, "call", now, facts)
		end
	elseif see.phase ~= "over" and now >= see.since + LONG[see.phase] then
		turn(hour, NEXT[see.phase], see.since + LONG[see.phase], facts)
	end
	return facts
end

return Hour
