--[[
	Sketch: Blot's Hollow as numbers, in the frame of shared/Hollow (+z is the way out). Inside him everything is paper, and nobody has painted it
	yet. In the way lies his ink pot, tipped over: whoever comes through has ink on her paws. What she runs round gets up. Pure.

		Sketch.height(x, z) -> y            the page; its edge curls up
		Sketch.wets(x, z) -> boolean        stands in the ink
		Sketch.loop(points) -> { kind, x, z, r, from } | nil     points = { { x, z } }, the newest last: has she just come round to her own line?
		                                    small = chick, larger = bunny, very large = whale, long and narrow = worm
		Sketch.panel(n) -> CFrame           the six pictures along the wall, 1 on the left; each gets its colours from one that jumps in
		Sketch.PUDDLE, EASEL, KINDS, INK = studs one goes with wet paws, LASTS = seconds a drawing stays with her outside
		Sketch.Throws, Shy, Crumbs, ROOF    as in shared/Deep
]]

type Any = any

local Sketch = {
	WALL = 57.4,
	ROOF = 44,
	PUDDLE = { x = 0, z = 21, r = 7 },
	EASEL = { x = 0, z = -30 },
	KINDS = { "chick", "bunny", "whale", "worm" },
	INK = 170,
	LASTS = 900,
	WIDE = 32, -- one picture
	TALL = 29,
}

function Sketch.height(x: number, z: number): number
	local far = math.sqrt(x * x + z * z)
	local curl = math.clamp((far - 45) / 12, 0, 1) * math.clamp((38 - z) / 14, 0, 1)
	return 2.6 * curl * curl
end

function Sketch.over(): boolean
	return false
end

function Sketch.wets(x: number, z: number): boolean
	local p = Sketch.PUDDLE
	return (x - p.x) ^ 2 + (z - p.z) ^ 2 < p.r * p.r
end

local NEAR = 2.6 -- so close to her own line it is closed

function Sketch.loop(points: { { number } }): Any
	local n = #points
	local last = points[n]
	if not last then
		return nil
	end
	for i = n - 7, 1, -1 do
		local p = points[i]
		if (p[1] - last[1]) ^ 2 + (p[2] - last[2]) ^ 2 < NEAR * NEAR then
			local area, round, x, z = 0, 0, 0, 0
			for k = i, n do
				local a, b = points[k], points[if k == n then i else k + 1]
				area += (a[1] * b[2] - b[1] * a[2]) / 2
				round += math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
				x += a[1]
				z += a[2]
			end
			area = math.abs(area)
			if area < 9 then
				continue -- there and back again is only a thick line
			end
			local many, r = n - i + 1, math.sqrt(area / math.pi)
			local full = 4 * math.pi * area / (round * round) -- 1 = a circle
			local kind = if full < 0.45
				then "worm"
				elseif r < 5 then "chick"
				elseif r < 10.5 then "bunny"
				else "whale"
			return { kind = kind, x = x / many, z = z / many, r = r, from = i }
		end
	end
	return nil
end

function Sketch.panel(n: number): CFrame
	local a = math.rad((n - 3.5) * 34)
	return CFrame.new(math.sin(a) * 53, 1.5, -math.cos(a) * 53)
		* CFrame.Angles(0, -a, 0)
		* CFrame.Angles(math.rad(3), 0, 0)
end

-- What he has crumpled up, and his rubber: soft. In the form of Hollow.things.
Sketch.Throws = {
	{ x = -25, z = 24, r = 8, high = 5, throw = 60, turn = 20 },
	{ x = 26, z = 22, r = 8, high = 5, throw = 60, turn = 140 },
	{ x = -33, z = -4, r = 7, high = 4.5, throw = 66, turn = 80 },
	{ x = 34, z = -6, r = 7, high = 4.5, throw = 66, turn = 260 },
}
Sketch.Shy = { { x = -17, z = -36 }, { x = 17, z = -36 } }
Sketch.Crumbs = {
	{ "sketch/pencil", -45, 26, 30, 1 },
	{ "sketch/pencil_blue", 47, 22, -40, 1 },
	{ "sketch/pencil_gold", 41, 33, -60, 0.8 },
	{ "sketch/pot", 9, 28, -35, 1 },
	{ "sketch/scrap", -13, 6, 25, 1 },
	{ "sketch/scrap", 17, -12, 140, 0.9 },
	{ "sketch/scrap", -20, -19, 250, 1.1 },
	{ "sketch/clip", 13, 4, 70, 1 },
	{ "sketch/clip", -38, 13, 200, 1.2 },
} :: { Any }

function Sketch.names(): { string }
	local out, seen = {}, {}
	for _, name in { "walls", "page", "ink", "puddle", "easel", "canvas", "canvas_us", "arm", "moon" } do
		table.insert(out, "sketch/" .. name)
	end
	for _, kind in Sketch.KINDS do
		table.insert(out, "sketch/" .. kind)
	end
	for n = 1, 6 do
		table.insert(out, "sketch/wall" .. n)
		table.insert(out, "sketch/wall" .. n .. "_on")
	end
	for _, row in Sketch.Crumbs do
		if not seen[row[1]] then
			seen[row[1]] = true
			table.insert(out, row[1])
		end
	end
	return out
end

return Sketch
