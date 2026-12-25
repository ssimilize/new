--!native
--!optimize 2
--[[
	Snow: what lies on a land while it snows there (Plush: stuffing out of a burst seam), as a mesh a square at a time. It is a sheet that
	comes up through the ground: first it fills the seams and hollows, and only when it is all there it covers the tops of the cushions,
	but for a few that look out. Roads, water, cliffs and other lands stay free, so that one still sees where the ways go.

		Snow.LANDS[id] = colours       the lands that have it: { on the heights, in the hollows, at the rim }
		Snow.SIZE                      studs of a square
		Snow.RISE                      studs: so far below its place it is when nothing has fallen yet
		Snow.tile(cx, cz, grain, rest) -> tile | nil      for client/Mesh, x and z from its middle, y in the world; nil: nothing lies there.
		                               grain: 4 studs from one point to the next, or 8 for what is far away
		Snow.deep(x, z) -> studs       how much lies there when all of it has fallen; 0 where it stays free
]]

local Ground = require(script.Parent.Ground)

local noise, clamp, max, min = math.noise, math.clamp, math.max, math.min

local SIZE = 128
local RISE = 1.7
local SPREAD = 10 -- studs around a point that say whether it lies in a hollow
-- Studs on a cushion, and at most: a kitten is two high and has to look out of it. What is knee-deep for a horse are the heaps on it (client/Snow).
local LEAST, MOST = 0.44, 0.85
local OVER = 0.3 -- studs of the ground's own drawing over the ground (Drawn): what is thinner is not seen
local BANK = 5 -- studs beside a road in which it runs out

local Snow = {
	SIZE = SIZE,
	RISE = RISE,
	LANDS = {
		plush = {
			Color3.fromRGB(244, 240, 247),
			Color3.fromRGB(206, 212, 246),
			Color3.fromRGB(240, 214, 238),
		},
	} :: { [string]: { Color3 } },
}

-- How much lies at a point with height h, when the ground around it is as high as `round` in the middle. Below 0: none, so much under it.
local function lies(
	x: number,
	z: number,
	h: number,
	round: number,
	road: number,
	edge: number,
	steep: number
): number
	local much = LEAST
		+ 0.6 * (round - h)
		+ 0.4 * noise(x / 19, z / 19, 7.1)
		+ 0.15 * noise(x / 6.5, z / 6.5, 2.9)
	much = min(much, MOST)
	much = min(much, (if road > 0 then -0.6 else (edge - 1.2) / BANK * 2.2)) -- a way is swept
	much = min(much, (h - 0.7) * 1.1) -- it stops at the water
	much = min(much, (1.15 - steep) * 4) -- and slides off what is steep
	return much
end

local function free(x: number, z: number): boolean
	return Snow.LANDS[Ground.At(x, z)] == nil or Ground.Patch(x, z)
end

function Snow.deep(x: number, z: number): number
	if free(x, z) then
		return 0
	end
	local h, road, edge = Ground.Fine(x, z)
	local sum = 0
	for k = 0, 7 do
		sum += Ground.Floor(x + SPREAD * math.cos(k * 0.785), z + SPREAD * math.sin(k * 0.785))
	end
	return max(0, lies(x, z, h, sum / 8, road, edge, Ground.Slope(x, z)))
end

function Snow.tile(cx: number, cz: number, grain: number, rest: () -> ()): any
	local x0, z0 = cx * SIZE, cz * SIZE
	local many, wide = SIZE // grain, math.ceil(SPREAD / grain)
	local colours = nil
	for i = 0, 2 do
		for j = 0, 2 do
			colours = colours or Snow.LANDS[Ground.At(x0 + i * SIZE / 2, z0 + j * SIZE / 2)]
		end
	end
	if not colours then
		return nil
	end
	local floor: { { number } } = {}
	for i = -wide, many + wide do
		local line = {}
		for j = -wide, many + wide do
			line[j] = Ground.Floor(x0 + i * grain, z0 + j * grain)
		end
		floor[i] = line
		rest()
	end
	local count = (2 * wide + 1) ^ 2
	local top, much = {}, {}
	local any = false
	for i = 0, many do
		top[i], much[i] = {}, {}
		for j = 0, many do
			local x, z = x0 + i * grain, z0 + j * grain
			local h, road, edge = Ground.Fine(x, z)
			local sum = 0
			for a = i - wide, i + wide do
				local line = floor[a]
				for b = j - wide, j + wide do
					sum += line[b]
				end
			end
			local steep = max(
				math.abs(floor[i + 1][j] - floor[i - 1][j]),
				math.abs(floor[i][j + 1] - floor[i][j - 1])
			) / (2 * grain)
			local deep = if free(x, z) then -1.2 else lies(x, z, h, sum / count, road, edge, steep)
			deep = clamp(deep, -1.2, MOST)
			any = any or deep > 0
			much[i][j], top[i][j] = deep, h + (if deep > 0 then OVER + deep else deep)
		end
		rest()
	end
	if not any then
		return nil
	end

	local places, normals, paints, faces = {}, {}, {}, {}
	local low, high = Vector3.one * 1e5, Vector3.one * -1e5
	local n = 0
	local at: { { number } } = {}
	local half = SIZE / 2
	local function put(i: number, j: number): number
		local line = at[i]
		if not line then
			line = {}
			at[i] = line
		end
		if line[j] then
			return line[j]
		end
		n += 1
		line[j] = n
		local p = Vector3.new(i * grain - half, top[i][j], j * grain - half)
		low, high = low:Min(p), high:Max(p)
		local a, b = max(i - 1, 0), min(i + 1, many)
		local c, d = max(j - 1, 0), min(j + 1, many)
		places[n] = p
		normals[n] = Vector3.new(
			(top[a][j] - top[b][j]) / ((b - a) * grain),
			1,
			(top[i][c] - top[i][d]) / ((d - c) * grain)
		).Unit
		local deep = much[i][j]
		paints[n] = if deep < 0.08
			then colours[3]
			else colours[1]:Lerp(colours[2], clamp((deep - LEAST) / (MOST - LEAST), 0, 1))
		return n
	end
	for i = 0, many - 1 do
		for j = 0, many - 1 do
			local a, b, c, d = much[i][j], much[i][j + 1], much[i + 1][j + 1], much[i + 1][j]
			if max(a, b, c, d) > 0 then
				local p, q, r, s = put(i, j), put(i, j + 1), put(i + 1, j + 1), put(i + 1, j)
				-- along the shorter diagonal, as the ground folds
				if math.abs(top[i][j] - top[i + 1][j + 1]) <= math.abs(top[i][j + 1] - top[i + 1][j]) then
					table.insert(faces, { p, q, r })
					table.insert(faces, { p, r, s })
				else
					table.insert(faces, { p, q, s })
					table.insert(faces, { q, r, s })
				end
			end
		end
		rest()
	end
	return { places = places, normals = normals, paints = paints, faces = faces, low = low, high = high }
end

return Snow
