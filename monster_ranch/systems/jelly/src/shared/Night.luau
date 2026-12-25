--[[
	Night: by day eight small jellyfish sleep in the shallows round the octopus. When it gets dark they rise one after the other, drift over
	the lagoon and go round Medusa as lamps; in the morning each is back in its place. Everything follows from the time, all see the same.

	  Night.share(n, dark) -> 0..1                 how far the n-th has come out: not all at once
	  Night.lamp(n, count, t, share, home) -> Vector3       where it is, from Medusa's middle; home = where it sleeps
	  Night.pool(high) -> scale, strength          its light on the water: the higher, the wider and the fainter
	  Night.heart(n, dark, pulse, lamps) -> 0..1   how strongly the n-th light in her shines: with the pulse of her song, and more when a
	                                               lamp stands beside it; lamps = { Vector3 } from her middle
	  Night.kitten(n, t, near) -> degrees, glow    a kitten of light asleep in the hook of a cane: how it swings; near = seconds since somebody
	                                               has touched it, or nil
]]

local Night = {
	SHALLOWS = { x = -235, z = 117, r = 115 }, -- from her middle
	LOW = 13,
	HIGH = 60,
	RING = 158, -- studs from her middle
	ROUND = 260, -- seconds once round her
	CANDY = { x = 520, z = 170, r = 95 },
	-- The lights in her: over her brow and at both her sides, where neither eyes nor mouth are.
	HEARTS = {
		{ x = 0, z = 34, r = 66, colour = 0xFF86D2 },
		{ x = -82, z = -4, r = 27, colour = 0xFF86D2 },
		{ x = 82, z = -4, r = 27, colour = 0xFF86D2 },
	},
	WAKES = 9, -- seconds a kitten of light looks at whoever woke it
}

local TAU = 2 * math.pi

local function soft(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

function Night.share(n: number, dark: number): number
	return soft(dark * 1.9 - (n - 1) * 0.1)
end

function Night.lamp(n: number, count: number, t: number, share: number, home: Vector3): Vector3
	local a = n / count * TAU + t / Night.ROUND * TAU
	local r = Night.RING + 22 * math.sin(t * 0.11 + n * 2.4)
	local middle, half = (Night.LOW + Night.HIGH) / 2, (Night.HIGH - Night.LOW) / 2
	local y = middle + half * math.sin(t * 0.17 + n * 1.9)
	-- up first, and only then over to her
	local over, up = soft(share * 1.6 - 0.6), soft(share * 1.8)
	return Vector3.new(
		home.X + (math.sin(a) * r - home.X) * over,
		home.Y + (y - home.Y) * up,
		home.Z + (math.cos(a) * r - home.Z) * over
	)
end

function Night.pool(high: number): (number, number)
	local u = math.clamp(high / Night.HIGH, 0, 1)
	return 0.8 + 0.9 * u, 1 - 0.55 * u
end

function Night.heart(n: number, dark: number, pulse: number, lamps: { Vector3 }): number
	local one, near = Night.HEARTS[n], 0
	for _, lamp in lamps do
		local far = math.sqrt((lamp.X - one.x) ^ 2 + (lamp.Z - one.z) ^ 2) - one.r
		near = math.max(near, soft(1 - (far - 20) / 90))
	end
	return soft(dark * 1.4 - 0.3) * (0.34 + 0.3 * pulse + 0.36 * near)
end

function Night.kitten(n: number, t: number, near: number?): (number, number)
	local swing = 5 * math.sin(t * 0.9 + n * 1.3)
	if near and near < Night.WAKES then
		return swing + 26 * math.exp(-near * 0.7) * math.sin(near * 5), 1
	end
	return swing, 0.55 + 0.12 * math.sin(t * 1.4 + n)
end

return Night
