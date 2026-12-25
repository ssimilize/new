--!strict
--[[
	The floor is soup. All together: the lawn becomes a bowl, the soup rises in four steps, and one stands on what floats in it. Everything
	that floats goes soft and small; whoever gives it lights makes it large again, so it carries more and reaches further. What has to carry too
	much goes under. At the end a ladle comes down over the middle, and everybody who stands dry within its reach is carried up.

	Things float in three rings round the middle, neighbours in opposite directions, so that there is always soon a bridge.

		Soup.level(t) -> studs over the grass           t = seconds since the round began
		Soup.thing(n, t) -> x, z                        studs from the middle
		Soup.radius(size, t) -> studs                   Soup.on(x, z, t, size(n)) -> n | nil, studs from its middle
		Soup.BEARS[size + 1]                            so much it carries; a body weighs Soup.WEIGHS[its size + 1]
		Soup.reach(t) -> 0 .. 1                         how far down the ladle is; at 1 it scoops

	now (row.now) = { saved = false | { [key] = true }, fed = { [n as text] = true }, pops = { [key] = time } }
	    fed: folk hold this one large; pops: a bubble has thrown this one out of the soup
]]
local Soup: any = {
	ROUNDS = 3,
	FOLK = 4,
	HAND = 5, -- lights of each
	LONG = 46,
	SHOW = 4.6, -- seconds the ladle carries them up
	WARN = 3, -- seconds before the first soup comes
	STEPS = { 1.3, 2.4, 3.6, 4.8 },
	EVERY = 10.5,
	SOFT = { 1, 0.88, 0.76, 0.64 }, -- so much is left of what floats, by step
	RADIUS = { 2.8, 6.2, 11 },
	BEARS = { 1, 4, 9 },
	WEIGHS = { 1, 3, 9, 27 },
	TOP = 0.8, -- studs of it over the soup
	SINKS = 1.7, -- seconds until it is under
	HOT = 2.8, -- seconds in the soup until a bubble comes
	POP = 1.2, -- seconds in the air
	REACH = 18, -- of the ladle
	LADLE = 34, -- when one sees it coming
	WADE = 0.6, -- a body stands so deep in it, as a share of its height
	THINGS = {} :: { any },
}

for ring, row in { { r = 13, n = 2, v = 1.9 }, { r = 27, n = 3, v = -2.3 }, { r = 41, n = 4, v = 2.1 } } do
	for n = 1, row.n do
		table.insert(Soup.THINGS, {
			r = row.r,
			a = n / row.n * 2 * math.pi + ring * 0.7,
			w = row.v / row.r,
			kind = (#Soup.THINGS % 4) + 1,
		})
	end
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Soup.step(t: number): number
	return math.clamp(math.floor((t - Soup.WARN) / Soup.EVERY) + 1, 0, #Soup.STEPS)
end

function Soup.level(t: number): number
	local n = Soup.step(t)
	if n == 0 then
		return 0
	end
	local from = Soup.STEPS[n - 1] or 0
	return from + (Soup.STEPS[n] - from) * smooth((t - Soup.WARN - (n - 1) * Soup.EVERY) / 1.4)
end

function Soup.thing(n: number, t: number): (number, number)
	local one = Soup.THINGS[n]
	local a = one.a + one.w * t
	return math.sin(a) * one.r, math.cos(a) * one.r
end

function Soup.radius(size: number, t: number): number
	local n = Soup.step(t)
	local from, to = Soup.SOFT[n - 1] or 1, Soup.SOFT[n] or 1
	local soft = from + (to - from) * smooth((t - Soup.WARN - (n - 1) * Soup.EVERY) / 2.5)
	return Soup.RADIUS[math.min(size, 2) + 1] * soft
end

function Soup.on(x: number, z: number, t: number, size: (number) -> number): (number?, number)
	local best, far = nil, math.huge
	for n = 1, #Soup.THINGS do
		local tx, tz = Soup.thing(n, t)
		local d = math.sqrt((x - tx) ^ 2 + (z - tz) ^ 2)
		local over = d - Soup.radius(size(n), t)
		if over < 0 and over < far then
			best, far = n, over
		end
	end
	return best, far
end

function Soup.reach(t: number): number
	return smooth((t - Soup.LADLE) / (Soup.LONG - Soup.LADLE - 1))
end

return Soup
