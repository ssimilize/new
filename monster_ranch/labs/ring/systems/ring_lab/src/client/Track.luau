--[[
	Track: small pieces of motion as pure functions of time. No state, so any moment of a clash can be looked at.
		Track.at(t, { t0, v0, "out", t1, v1, "in", t2, v2 })    a number or a vector; the word says how the next is reached
		words: line, in, out, both (default), back (a little too far), hold
]]
local Track = {}

local ways = {
	line = function(u)
		return u
	end,
	["in"] = function(u)
		return u * u
	end,
	out = function(u)
		return 1 - (1 - u) * (1 - u)
	end,
	both = function(u)
		return u * u * (3 - 2 * u)
	end,
	back = function(u)
		local v = u - 1
		return 1 + 2.7 * v * v * v + 1.7 * v * v
	end,
	hold = function(u)
		return if u >= 1 then 1 else 0
	end,
}

function Track.at(t: number, keys: { any }): any
	local time, value = keys[1], keys[2]
	if t <= time then
		return value
	end
	local i = 3
	while i <= #keys do
		local way = "both"
		if type(keys[i]) == "string" then
			way = keys[i]
			i += 1
		end
		local nextTime, nextValue = keys[i], keys[i + 1]
		if t < nextTime then
			return value + (nextValue - value) * ways[way]((t - time) / (nextTime - time))
		end
		time, value = nextTime, nextValue
		i += 2
	end
	return value
end

-- A hop: 0 at both ends, 1 in the middle.
function Track.arc(u: number): number
	return if u <= 0 or u >= 1 then 0 else 4 * u * (1 - u)
end

-- Rings out like jelly: starts at 1, ends at 0. times = swings
function Track.wobble(u: number, times: number): number
	return if u <= 0 or u >= 1 then 0 else math.cos(u * times * 2 * math.pi) * (1 - u) ^ 2
end

return Track
