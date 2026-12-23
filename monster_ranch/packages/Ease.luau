--!strict
--[[
	Ease: curves from 0 to 1 for everything that moves, and the few helpers that go with them.

		Ease.outBack(u)         overshoots a little and settles      Ease.outBounce, Ease.outElastic ...
		Ease.lerp(a, b, u)      numbers, Vector3, Vector2: anything with + - *
		Ease.map(x, a, b, c, d) x from the range a-b into c-d, clamped
		Ease.bell(u)            0 at both ends, 1 in the middle
		Ease.squash(u, amount)  height factor of a body that lands at u = 0: flat, tall, at rest
		Ease.keys(t, { { 0, 1 }, { 0.2, 1.4, "outQuad" }, { 1, 1, "inOutSine" } })   value of a small track
]]

local Ease = {}

local function clamp01(u: number): number
	return math.clamp(u, 0, 1)
end
Ease.clamp01 = clamp01

function Ease.linear(u: number): number
	return clamp01(u)
end

-- in: slow start; out: slow end; inOut: both
local function family(name: string, curve: (number) -> number)
	local lib = Ease :: any
	lib["in" .. name] = function(u: number): number
		return curve(clamp01(u))
	end
	lib["out" .. name] = function(u: number): number
		return 1 - curve(1 - clamp01(u))
	end
	lib["inOut" .. name] = function(u: number): number
		u = clamp01(u)
		return if u < 0.5 then curve(2 * u) / 2 else 1 - curve(2 - 2 * u) / 2
	end
end

family("Sine", function(u)
	return 1 - math.cos(u * math.pi / 2)
end)
family("Quad", function(u)
	return u * u
end)
family("Cubic", function(u)
	return u * u * u
end)
family("Quart", function(u)
	return u * u * u * u
end)
family("Expo", function(u)
	return if u <= 0 then 0 else (2 ^ (10 * u) - 1) / 1023
end)
family("Back", function(u)
	return u * u * (2.70158 * u - 1.70158)
end)
family("Elastic", function(u)
	if u <= 0 or u >= 1 then
		return clamp01(u)
	end
	return -(2 ^ (10 * u - 10)) * math.sin((u * 10 - 10.75) * 2 * math.pi / 3)
end)
family("Bounce", function(u)
	local v = 1 - u
	local value
	if v < 1 / 2.75 then
		value = 7.5625 * v * v
	elseif v < 2 / 2.75 then
		v -= 1.5 / 2.75
		value = 7.5625 * v * v + 0.75
	elseif v < 2.5 / 2.75 then
		v -= 2.25 / 2.75
		value = 7.5625 * v * v + 0.9375
	else
		v -= 2.625 / 2.75
		value = 7.5625 * v * v + 0.984375
	end
	return 1 - value
end)

function Ease.lerp<T>(a: T, b: T, u: number): T
	return (a :: any) + ((b :: any) - (a :: any)) * u
end

function Ease.map(x: number, fromLow: number, fromHigh: number, toLow: number, toHigh: number): number
	local span = fromHigh - fromLow
	local u = if span == 0 then 0 else clamp01((x - fromLow) / span)
	return toLow + (toHigh - toLow) * u
end

function Ease.bell(u: number): number
	return math.sin(clamp01(u) * math.pi)
end

-- How tall a landing body is, as a factor: flat at once, a little too tall, then at rest. The width that
-- keeps its volume is 1 / sqrt(factor).
function Ease.squash(u: number, amount: number): number
	if u <= 0 or u >= 1 then
		return 1
	end
	return 1 - amount * math.cos(u * math.pi * 3) * (1 - u) ^ 2
end

-- The value of a track of keys { time, value, curve into this key? } at a time; keys in order.
function Ease.keys(time: number, keys: { { any } }): any
	local last = keys[1]
	if time <= last[1] then
		return last[2]
	end
	for index = 2, #keys do
		local key = keys[index]
		if time < key[1] then
			local curve = (Ease :: any)[key[3] or "inOutSine"]
			return Ease.lerp(last[2], key[2], curve((time - last[1]) / (key[1] - last[1])))
		end
		last = key
	end
	return last[2]
end

return (Ease :: any) :: {
	clamp01: (number) -> number,
	linear: (number) -> number,
	lerp: <T>(T, T, number) -> T,
	map: (number, number, number, number, number) -> number,
	bell: (number) -> number,
	squash: (number, number) -> number,
	keys: (number, { { any } }) -> any,
	[string]: (number) -> number,
}
