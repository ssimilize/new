--!strict
--[[
	Body: Uncle Bob as numbers: how high he is under one's feet, how far he reaches. The mesh is made from the same (Kit), so nobody sinks into
	him or hangs over him. His own frame: he swims towards -z (his head is there, his toes at +z), +x is right of him, the water stands at 0.

	  Body.top(x, z) -> studs | nil           his skin at rest; nil beside him
	  Body.inside(x, z, more?) -> boolean     over him, or not further than `more` beside him
	  Body.out(x, z) -> studs                 how far outside of his rim a place is, below 0 on him (a good guess, for ramps and lines)
	  Body.rim(x, z) -> x, z                  the nearest place on his rim
	  Body.floor(pose, x, z) -> studs | nil   where feet stand now: he breathes, leans, sags, and gives way under who is heavy
	  Body.pose() -> pose                     { breath, roll, pitch, sag, bob, dents = { { x, z, deep, wide } }, apron, low }
	                                          apron: so wide a ramp leads up to him on all sides, from `low` (the water one swims in, the sand)
	  Body.NAVEL, NOSE, HAT, PAWS, TOES       places on him
]]

local sqrt, abs, max, min, exp = math.sqrt, math.abs, math.max, math.min, math.exp

local Body = {}

-- Soft domes that melt into each other: x, z, half his width there, half the length, height.
Body.DOMES = {
	{ 0, -1, 31, 36, 19 }, -- belly
	{ 0, -27, 28, 19, 13 }, -- chest
	{ 0, 26, 26, 19, 11.5 }, -- hips
	{ -16.5, 43, 11, 15, 10.5 },
	{ 16.5, 43, 11, 15, 10.5 },
}
Body.FEET = { -- his soles stand up; in the mesh they are balls
	{ -17.5, 53.5, 9, 7, 19 },
	{ 17.5, 53.5, 9, 7, 19 },
}
-- His head lies against his chest, the face up and towards his belly: one climbs over chin and nose to the hat.
Body.HEAD = { x = 0, y = 13, z = -49, r = 19 }
Body.PAWS = { { -9.5, -13.5 }, { 9.5, -13.5 } } -- they lie folded on his chest
Body.PAW = { r = 7, y = 18, up = 4.6 }
Body.ARM = { { 24, 5, -36 }, { 23, 12.5, -28 }, { 17.5, 16.4, -20 }, { 10.5, 18, -14 } } -- the right one: x, y, z; the left the other way round
Body.HAT = { x = 0, y = 30.8, z = -51.2, r = 15, tilt = 20 } -- degrees: over his eyes
Body.NAVEL = Vector3.new(0, 18.2, 10)
Body.NOSE = Vector3.new(0, 26, -34)
Body.TOES = Vector3.new(0, 7, 56)
Body.LONG, Body.WIDE = 68, 31 -- half of him

local MELT, HOLD = 5, 0.62 -- as in Hills.Form
local HEAD = Body.HEAD

local function domes(x: number, z: number): number
	local sum = 0
	for _, list in { Body.DOMES, Body.FEET } do
		for _, d in list do
			local u, v = (x - d[1]) / d[3], (z - d[2]) / d[4]
			local r = u * u + v * v
			if r < 1 then
				sum += (d[5] * (1 - r) ^ HOLD) ^ MELT
			end
		end
	end
	return if sum > 0 then sum ^ (1 / MELT) else 0
end
Body.domes = domes

local LIFTS = math.tan(math.rad(Body.HAT.tilt))

local function head(x: number, z: number): number
	local dx, dz = x - HEAD.x, z - HEAD.z
	local r = sqrt(dx * dx + dz * dz) / HEAD.r
	-- Round on top, and its side no steeper than one can climb.
	local y = if r >= 1 then 0 else min(HEAD.y + HEAD.r * sqrt(1 - r * r), (1 - r) * HEAD.r * 3.4)
	-- the hat: up over the brim, and over the crown
	local hat = Body.HAT
	local hx, hz = x - hat.x, z - hat.z
	local far = sqrt(hx * hx + hz * hz)
	if far < hat.r then
		local brim = hat.y - hz * LIFTS + 1
		local crown = 7.4 * sqrt(max(0, 1 - (far / 9.6) ^ 2))
		y = max(y, min(brim + crown, y + (hat.r - far) * 1.6))
	end
	return y
end

-- Arms and paws lie on him.
local function limbs(x: number, z: number, y: number): number
	local ax = abs(x)
	for i = 1, #Body.ARM - 1 do
		local a, b = Body.ARM[i], Body.ARM[i + 1]
		local dx, dz = b[1] - a[1], b[3] - a[3]
		local t = math.clamp(((ax - a[1]) * dx + (z - a[3]) * dz) / (dx * dx + dz * dz), 0, 1)
		local px, pz = ax - a[1] - dx * t, z - a[3] - dz * t
		local wide = 5.9 - (i - 1 + t) * 0.35
		local r = (px * px + pz * pz) / (wide * wide)
		if r < 1 then
			y = max(y, a[2] + (b[2] - a[2]) * t + wide * sqrt(1 - r))
		end
	end
	for _, p in Body.PAWS do
		local dx, dz = x - p[1], z - p[2]
		local r = (dx * dx + dz * dz) / (Body.PAW.r * Body.PAW.r)
		if r < 1 then
			y = max(y, Body.PAW.y + Body.PAW.up * sqrt(1 - r))
		end
	end
	return y
end

function Body.top(x: number, z: number): number?
	if abs(x) > 34 or abs(z) > 72 then
		return nil
	end
	local y = domes(x, z)
	local h = head(x, z)
	if y <= 0 and h <= 0 then
		return nil
	end
	return max(if y > 0 then limbs(x, z, y) else 0, h)
end

-- His outline as four overlapping ellipses; the distance to an ellipse is guessed from its gradient.
local RIMS = {
	{ 0, -2, 31, 35 },
	{ 0, -27, 28, 19 },
	{ 0, 26, 26, 19 },
	{ 0, HEAD.z, HEAD.r, HEAD.r },
	{ -16, 45, 11, 16 },
	{ 16, 45, 11, 16 },
	{ -23.6, -32, 6.2, 10 }, -- his shoulders
	{ 23.6, -32, 6.2, 10 },
}

function Body.out(x: number, z: number): number
	local best = math.huge
	for _, e in RIMS do
		local dx, dz = x - e[1], z - e[2]
		local u, v = dx / e[3], dz / e[4]
		local r = sqrt(u * u + v * v)
		local far
		if r < 1e-3 then
			far = -min(e[3], e[4])
		else
			local gx, gz = u / e[3], v / e[4]
			far = (r - 1) * r / sqrt(gx * gx + gz * gz)
		end
		best = min(best, far)
	end
	return best
end

function Body.inside(x: number, z: number, more: number?): boolean
	return Body.out(x, z) <= (more or 0)
end

function Body.rim(x: number, z: number): (number, number)
	for _ = 1, 6 do
		local far = Body.out(x, z)
		if abs(far) < 0.05 then
			break
		end
		local gx = Body.out(x + 0.2, z) - Body.out(x - 0.2, z)
		local gz = Body.out(x, z + 0.2) - Body.out(x, z - 0.2)
		local g = sqrt(gx * gx + gz * gz)
		if g < 1e-4 then
			gx, g = if x < 0 then -1 else 1, 1
		end
		x -= gx / g * far
		z -= gz / g * far
	end
	return x, z
end

export type Pose = {
	breath: number, -- times his height
	roll: number, -- radians: his right side up
	pitch: number, -- radians: his head up
	sag: number,
	bob: number,
	dents: { { number } },
	apron: number,
	low: number,
}

function Body.pose(): Pose
	return { breath = 1, roll = 0, pitch = 0, sag = 0, bob = 0, dents = {}, apron = 2, low = -1.2 }
end

-- What feet follow: his shape with every wall laid down to a slope one can run up, half of it before the wall and half behind, so there is
-- no step anywhere on him. Made once, for one of his sides; the other is the same.
local CELL, STEEP = 1.25, 3
local COLS, ROWS = 32, 120 -- from the middle out, and from head to toe
local LONGEST = (ROWS - 1) * CELL / 2
local grid: { number }?

local function slopes(rest: { number }, sign: number): { number }
	local out = table.clone(rest)
	local near, across = STEEP * CELL, STEEP * CELL * math.sqrt(2)
	local function look(n: number, other: number, more: number)
		local y = out[other] + more * sign
		if (y - out[n]) * sign < 0 then
			out[n] = y
		end
	end
	for _ = 1, 2 do
		for turn = 1, 2 do
			local first, last, by = 0, ROWS - 1, 1
			if turn == 2 then
				first, last, by = last, first, -1
			end
			for row = first, last, by do
				local back = row - by
				local open = back >= 0 and back < ROWS
				for col = 0, COLS - 1 do
					local n, o = row * COLS + col + 1, back * COLS + col + 1
					if open then
						look(n, o, near)
						if col > 0 then
							look(n, o - 1, across)
						end
						if col < COLS - 1 then
							look(n, o + 1, across)
						end
					end
					if col > 0 then
						look(n, n - 1, near)
					end
				end
				for col = COLS - 2, 0, -1 do
					local n = row * COLS + col + 1
					look(n, n + 1, near)
				end
			end
		end
	end
	return out
end

local function made(): { number }
	local rest = table.create(COLS * ROWS, 0)
	for row = 0, ROWS - 1 do
		for col = 0, COLS - 1 do
			rest[row * COLS + col + 1] = Body.top(col * CELL, row * CELL - LONGEST) or 0
		end
	end
	local low, high = slopes(rest, 1), slopes(rest, -1)
	for n in rest do
		rest[n] = (low[n] + high[n]) / 2
	end
	return rest
end

-- The ground on him at rest, 0 where there is only water.
local function rest(x: number, z: number): number
	local all = grid or made()
	grid = all
	local u, v = abs(x) / CELL, (z + LONGEST) / CELL
	if u >= COLS - 1 or v < 0 or v >= ROWS - 1 then
		return 0
	end
	local col, row = u // 1, v // 1
	u -= col
	v -= row
	local n = row * COLS + col + 1
	local a, b = all[n] + (all[n + 1] - all[n]) * u, all[n + COLS] + (all[n + COLS + 1] - all[n + COLS]) * u
	return a + (b - a) * v
end

function Body.floor(pose: Pose, x: number, z: number): number?
	local out, y = Body.out(x, z), rest(x, z)
	if out >= pose.apron and y < 0.02 then
		return nil
	end
	-- how he lies just now
	local lies = x * pose.roll - z * pose.pitch + pose.bob - pose.sag
	for _, d in pose.dents do
		local dx, dz = x - d[1], z - d[2]
		lies -= d[3] * exp(-(dx * dx + dz * dz) / (d[4] * d[4]))
	end
	y *= pose.breath
	if out <= 0 then
		return max(y + lies, pose.low)
	end
	-- and the ramp up to him out of the water
	local share = 1 - min(out / pose.apron, 1)
	return y + pose.low + (max(lies, pose.low) - pose.low) * share
end

return Body
