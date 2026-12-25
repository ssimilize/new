--!native
--!optimize 2
--[[
	Fold: how a land lies that is not open yet (content/Lands.OPEN). Its cloth is folded over at the border, a bolster in the stripes of
	the land and behind it a second roll that shows the lining; what is behind them lies under cloud. One hem runs all along the open lands,
	around their corners.

		Fold.depth(x, z) -> studs, along       studs to the nearest open land, and the place along the hem (it goes on around corners)
		Fold.Height(x, z) -> studs             only where the land is folded (Ground asks)
		Fold.look(x, z, look) -> slot          look = Palette.Of[land]: `lining`, else its road, on the second roll
		Fold.draw(x, z, look, put)             the same as smooth numbers (Ground.Draw)
		Fold.back(x, z) -> wx, wz | nil        who stands in the cloud there: the way out of it, one long
		Fold.BASE     height at its foot, that of the roads at the gates       Fold.CREST, Fold.TOP   the first roll: how deep, how high
		Fold.CLOUD    studs behind the border where the cloud begins           Fold.BLANK    from here on nobody comes near: no terrain
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Palette = require(script.Parent.Palette)

local noise, abs, clamp, floor, max, min, sqrt, sin, atan2 =
	math.noise, math.abs, math.clamp, math.floor, math.max, math.min, math.sqrt, math.sin, math.atan2

local HALF = Lands.SIDE / 2
local BASE, CREST, TOP, CLOUD = 19, 54, 34, 142
local GATE = 90 -- studs beside a gate in which the cloth lies still: the needle and its thread fit there
local STRIPE = 38

local Fold = { BASE = BASE, CREST = CREST, TOP = TOP, CLOUD = CLOUD, BLANK = 330 }

local gates: { { number } } = {}
for _, seam in Lands.SEAMS do
	table.insert(gates, { seam.x, seam.z })
end

function Fold.depth(x: number, z: number): (number, number)
	local best, along = 1e9, 0
	for _, land in Lands.List do
		if Lands.OPEN[land.id] then
			local ox, oz = x - land.x, z - land.z
			local dx, dz = abs(ox) - HALF, abs(oz) - HALF
			local d = if dx > 0 and dz > 0 then sqrt(dx * dx + dz * dz) else max(dx, dz)
			if d < best then
				best = d
				if dx > 0 and dz > 0 then -- around a corner: the stripes go apart like the ribs of a fan
					local corner = land.z + (if oz > 0 then HALF else -HALF)
					along = (if ox > 0 then corner else -corner)
						+ atan2(dz, dx) * 60 * (if ox * oz > 0 then 1 else -1)
				elseif dx > dz then
					along = if ox > 0 then z else -z
				else
					along = if oz < 0 then -x else x
				end
			end
		end
	end
	return best, along
end

local function share(t: number, a: number, b: number): number
	t = clamp((t - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

local function roll(d: number, middle: number, half: number, high: number): number
	local u = (d - middle) / half
	return if u * u < 1 then high * (1 - u * u) ^ 0.62 else 0
end

-- Half balls on a loose grid, one in each square of so many studs; each loses its steep foot. seed: another set of them
local function balls(
	x: number,
	z: number,
	cell: number,
	least: number,
	most: number,
	foot: number,
	seed: number
): number
	local cx, cz = floor(x / cell), floor(z / cell)
	local best = 0
	for i = cx - 1, cx + 1 do
		for j = cz - 1, cz + 1 do
			local a = sin(i * 127.1 + j * 311.7 + seed) * 437.585
			local b = sin(i * 269.5 + j * 183.3 + seed) * 437.585
			a -= floor(a)
			b -= floor(b)
			local dx, dz = x - (i + 0.15 + 0.7 * a) * cell, z - (j + 0.15 + 0.7 * b) * cell
			local r = least + (most - least) * ((a * 7 + b * 3) % 1) ^ 1.6
			local left = r * r - dx * dx - dz * dz
			if left > 0 then
				best = max(best, sqrt(left) * 0.76 - foot)
			end
		end
	end
	return best
end

-- Heaps as large as a village, small balls on their shoulders, and valleys between them.
local function heap(x: number, z: number): number
	local large = balls(x, z, 230, 96, 178, 46, 3)
	local much = clamp(0.62 + 1.2 * noise(x / 240, z / 240, 6.6), 0.12, 1)
	return large + balls(x, z, 84, 42, 78, 20, 0) * much
end

-- The cloth does not lie as if ruled: how much it wanders here, 0 beside a gate.
local function loose(x: number, z: number): number
	local near = 1e9
	for _, gate in gates do
		near = min(near, max(abs(x - gate[1]), abs(z - gate[2])))
	end
	return share(near, GATE, GATE + 90)
end

function Fold.Height(x: number, z: number): number
	local d = Fold.depth(x, z)
	local w = loose(x, z)
	local h = BASE
	if d < CLOUD + 40 then
		d += 9 * noise(x / 96, z / 96, 4.2) * w * share(d, 10, 40)
		local first = roll(d, CREST, 32, TOP * (1 + 0.42 * noise(x / 130, z / 130, 8.1) * w))
		local second = roll(d, 112, 36, 48 * (1 + 0.4 * noise(x / 150, z / 150, 2.7) * w))
		local crease = 17 * share(d, 40, 70) -- between the two it does not go down to the ground
		h += max(first, second, crease)
	end
	local cloud = share(d, CLOUD - 14, CLOUD + 34)
	if cloud > 0 then
		h = max(h, BASE + cloud * (24 + heap(x, z)))
	end
	return h
end

local STRIPED, LINING, WHITE = 1, 2, 3
local function part(d: number): number
	return if d < 82 then STRIPED elseif d < CLOUD then LINING else WHITE
end

-- Above 0 in every second stripe, in studs to its edge. They lie askew, as on a bolster that was rolled up.
local function stripe(d: number, along: number): number
	local u = (along + d * 0.45) / STRIPE
	return (0.25 - abs(u - floor(u) - 0.5)) * STRIPE
end

function Fold.look(x: number, z: number, look: any): number
	local d, along = Fold.depth(x, z)
	local which = part(d)
	if which == STRIPED then
		return if stripe(d, along) > 2 then look.patch else look.top
	elseif which == LINING then
		return look.lining or look.road
	end
	return if heap(x, z) < 11 then Palette.Of.fluff.patch else Palette.Of.fluff.top
end

function Fold.draw(x: number, z: number, look: any, put: (number, number, number) -> ())
	local d, along = Fold.depth(x, z)
	local lining = look.lining or look.road
	if d < CLOUD + 8 then
		put(100 + look.patch, min(stripe(d, along), d - 17, 84 - d) * 0.02, look.patch)
		put(200 + lining, min(d - 82, CLOUD + 2 - d) * 0.02, lining)
	end
end

-- The rolls one may climb, for the view. The cloud behind them carries nobody.
function Fold.back(x: number, z: number): (number?, number?)
	if Lands.OPEN[Lands.at(x, z)] then
		return nil, nil
	end
	local d = Fold.depth(x, z)
	if d < CLOUD then
		return nil, nil
	end
	local wx, wz = d - Fold.depth(x + 1, z), d - Fold.depth(x, z + 1)
	local long = max(sqrt(wx * wx + wz * wz), 1e-6)
	return wx / long, wz / long
end

return Fold
