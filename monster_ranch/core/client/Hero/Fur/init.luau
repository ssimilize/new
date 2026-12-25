--!native
--!optimize 2
--[[
	Fur: where a rider sits on a monster, and how her skin runs around that place, so that hands lie in the fur and no knee is
	in her belly. Measured once by systems/hero/tools/saddle.luau (run it again for a line whose shape has changed); a line's
	numbers are loaded when somebody first rides her.

		Fur.of(line, form) -> fur?          form 1 to 4: kitten, horse, house, hill. nil: nobody measured her
		    fur = { bone = name, at = Vector3 (1 = body height), slope, ears = { L, R: { base, tip } }? }
		Fur.frame(critter, fur) -> CFrame, number      the seat in the world, turned as that bone is, and how many studs of the
		                                    world one stud of the map is now
		Fur.skin(fur, p) -> number, Vector3   how far the skin is from p (below 0: p is inside her) and the way out;
		                                    p in studs of the rider, seen from the seat
		Fur.near(fur, p) -> Vector3, Vector3  the place on her skin that is next to p, and the way out of it there

		Fur.side(critter, at) -> Vector3?, Vector3, number      for whoever stands beside her on the ground: the place on her fur next to
		                                    `at`, between a hand and a forehead high; the way out of it; and how far her fur is
		                                    from `at` along the ground, wherever that is least. All in the world. Measured by
		                                    systems/hero/tools/flank.luau; nil: nobody measured her

	A stud of the map is a stud of a rider of that size: 1/8 of a kitten or a horse, 1/26 of a house, 1/96 of a hill.
]]

local Shelf = require(game:GetService("ReplicatedStorage").Packages.Shelf)
local Pose = require(script.Parent.Parent.Critters.Pose)

type Any = any

local Fur = {}

local V3 = Vector3.new
local clamp, floor, sqrt = math.clamp, math.floor, math.sqrt
local read = buffer.readu8

-- As in tools/saddle.luau.
local STUD = { 1 / 8, 1 / 8, 1 / 26, 1 / 96 }
local LOW, NX, NY, NZ, CELL = V3(-2.4, -2.4, -3.2), 13, 12, 14, 0.4
local MOST = 1.6
Fur.STUD = STUD

local known: { [string]: Any } = {}

function Fur.of(line: string, form: number): Any
	local all = known[line]
	if all == nil then
		local module = script:FindFirstChild(line)
		if not module and Shelf.has(script, line) then
			return nil -- it comes with her own body (Critters.Here)
		end
		all = if module then require(module) :: any else false
		known[line] = all
	end
	local one = all and all[form]
	if not one then
		return nil
	end
	if type(one.map) == "string" then
		one.map = buffer.fromstring(one.map)
		one.at = V3(one.at[1], one.at[2], one.at[3])
		one.stud = STUD[form]
		one.mark = { bones = {}, shares = { 1 }, at = one.at }
		for _, side in { "L", "R" } do
			local ear = one["ear" .. side]
			if ear then
				one.ears = one.ears or {}
				one.ears[side] = { base = V3(ear[1], ear[2], ear[3]), tip = V3(ear[4], ear[5], ear[6]) }
			end
		end
	end
	return one
end

function Fur.frame(critter: Any, fur: Any): (CFrame, number)
	local body = critter.body
	local rig = body.rig
	local bone = rig.index[fur.bone] or rig.head
	if not table.find(rig.core, bone) then
		table.insert(rig.core, bone) -- from now on she works out this one too, also when she is far away
	end
	if not body.at[bone] then
		bone = rig.head
	end
	fur.mark.bones[1] = bone
	return critter.place * Pose.mark(body, fur.mark), fur.stud * body.k * body.scale.Y
end

function Fur.skin(fur: Any, p: Vector3): (number, Vector3)
	local map = fur.map
	local q = (p - LOW) / CELL
	local x, y, z = clamp(q.X, 0, NX - 1.001), clamp(q.Y, 0, NY - 1.001), clamp(q.Z, 0, NZ - 1.001)
	local beyond = (q - V3(x, y, z)) * CELL
	local ix, iy, iz = floor(x), floor(y), floor(z)
	local fx, fy, fz = x - ix, y - iy, z - iz
	local at = (iy * NZ + iz) * NX + ix
	local up, on = NZ * NX, NX
	local a000, a100 = read(map, at), read(map, at + 1)
	local a001, a101 = read(map, at + on), read(map, at + on + 1)
	local a010, a110 = read(map, at + up), read(map, at + up + 1)
	local a011, a111 = read(map, at + up + on), read(map, at + up + on + 1)
	-- between the eight: first along x, then z, then y
	local b00, b01 = a000 + (a100 - a000) * fx, a001 + (a101 - a001) * fx
	local b10, b11 = a010 + (a110 - a010) * fx, a011 + (a111 - a011) * fx
	local c0, c1 = b00 + (b01 - b00) * fz, b10 + (b11 - b10) * fz
	local value = (c0 + (c1 - c0) * fy - 80) / 32 * MOST
	local gy = c1 - c0
	local gz = (b01 - b00) * (1 - fy) + (b11 - b10) * fy
	local gx = ((a100 - a000) * (1 - fz) + (a101 - a001) * fz) * (1 - fy)
		+ ((a110 - a010) * (1 - fz) + (a111 - a011) * fz) * fy
	local long = sqrt(gx * gx + gy * gy + gz * gz)
	local out = if long > 1e-3 then V3(gx, gy, gz) / long else V3(0, 1, 0)
	local rest = beyond.Magnitude
	if rest > 1e-4 then
		value += rest
	end
	return value, out
end

-- What she is like where somebody on foot stands beside her (tools/flank): of every size three cuts, from the hands to the forehead;
-- in each up to six shapes: how many, then of each its middle and 12 places round it, from her nose over her right, two letters a number.
local ROUND, BASE, FINE, ASIDE = 12, 88, 7000, 0.55
local TALL = { 2, 8, 26, 96 }
local HIGH = { { 0.7, 1.15, 1.6 }, { 3, 3.9, 4.8 }, { 3, 3.9, 4.8 }, { 3, 3.9, 4.8 } } -- studs over the ground
local STEP = 2 * math.pi / ROUND
local flanks: Any = nil

local function letter(text: string, i: number): number
	local c = string.byte(text, i)
	return if c > 92 then c - 36 else c - 35
end

local function cuts(line: string, form: number): Any
	if flanks == nil then
		local file = script:FindFirstChild("flank")
		flanks = file and { texts = require(file) :: any, read = {} } or false
	end
	local texts = flanks and flanks.texts[line]
	if not texts then
		return nil
	end
	local key = line .. form
	local all = flanks.read[key]
	if not all then
		all = {}
		local text = texts[form]
		local at = 0
		local function number(): number
			at += 2
			return (letter(text, at - 1) * BASE + letter(text, at)) / FINE
		end
		for level, high in HIGH[form] do
			at += 1
			local list = { y = high / TALL[form] }
			for i = 1, letter(text, at) do
				local one = { x = number() - ASIDE, z = number() - ASIDE }
				for k = 1, ROUND do
					one[k] = number()
				end
				list[i] = one
			end
			all[level] = list
		end
		flanks.read[key] = all
	end
	return all
end

local function skin(one: Any, y: number, a: number): Vector3
	local at = a / STEP % ROUND
	local i = floor(at)
	local near, far = one[i % ROUND + 1], one[(i + 1) % ROUND + 1]
	local r = near + (far - near) * (at - i)
	return V3(one.x + math.sin(a) * r, y, one.z - math.cos(a) * r)
end

function Fur.side(critter: Any, at: Vector3): (Vector3?, Vector3, number)
	local all = cuts(critter.line, clamp(critter.form or 1, 1, 4))
	if not all then
		return nil, V3(0, 1, 0), 0
	end
	local place, tall = critter.place, critter.height
	local p = place:PointToObjectSpace(at) / tall
	-- In every cut the shape whose skin is nearest: of a house that is a paw.
	local gap = math.huge
	local spots, along = {}, {}
	for _, list in all do
		local best, angle, near = nil, 0, math.huge
		for _, one in ipairs(list) do
			local a = math.atan2(p.X - one.x, one.z - p.Z)
			local spot = skin(one, list.y, a)
			local far = math.sqrt((p.X - one.x) ^ 2 + (p.Z - one.z) ^ 2)
				- math.sqrt((spot.X - one.x) ^ 2 + (spot.Z - one.z) ^ 2)
			if far < near then
				best, angle, near = one, a, far
			end
		end
		if best then
			gap = math.min(gap, near)
			table.insert(spots, skin(best, list.y, angle))
			table.insert(along, skin(best, list.y, angle + 0.25) - skin(best, list.y, angle - 0.25))
		end
	end
	if #spots == 0 then
		return nil, V3(0, 1, 0), 0
	end
	-- And of the way from one cut up to the next the place that is nearest.
	local spot, side, up, way = spots[1], along[1], V3(0, 1, 0), math.huge
	for i = 1, #spots - 1 do
		local rise = spots[i + 1] - spots[i]
		local u = clamp((p - spots[i]):Dot(rise) / rise:Dot(rise), 0, 1)
		local here = spots[i] + rise * u
		local far = (p - here).Magnitude
		if far < way then
			spot, side, up, way = here, along[i]:Lerp(along[i + 1], u), rise, far
		end
	end
	-- Out of the fur: across what lies beside it, and up where she gets thinner above; never into the ground.
	local out = up:Cross(side)
	out = if out.Magnitude > 1e-6 then out.Unit else V3(0, 0, -1)
	return place * (spot * tall), place:VectorToWorldSpace(out), gap * tall
end

function Fur.near(fur: Any, p: Vector3): (Vector3, Vector3)
	local out = V3(0, 1, 0)
	for _ = 1, 4 do
		local d, n = Fur.skin(fur, p)
		p -= n * d * 0.9
		out = n
		if d < 0.02 and d > -0.02 then
			break
		end
	end
	return p, out
end

return Fur
