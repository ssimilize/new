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

		Fur.side(critter, at) -> Vector3?, Vector3      for whoever stands beside her on the ground: the place on her fur next to `at`, at the
		                                    height of a hand, and the way out of it, all in the world. Measured by
		                                    systems/hero/tools/flank.luau; nil: nobody measured her

	A stud of the map is a stud of a rider of that size: 1/8 of a kitten or a horse, 1/26 of a house, 1/96 of a hill.
]]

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

-- What the cut at the height of a hand looks like (tools/flank): of every size up to six shapes, each its middle and two rings of 12
-- places round it, from her nose over her right, two letters a number.
local ROUND, BASE, FINE, ASIDE = 12, 88, 7000, 0.55
local TALL = { 2, 8, 26, 96 }
local HIGH = { { 0.9, 1.4 }, { 3, 4 }, { 3, 4 }, { 3, 4 } } -- studs over the ground
local STEP = 2 * math.pi / ROUND
local flanks: Any = nil

local function letter(text: string, i: number): number
	local c = string.byte(text, i)
	return if c > 92 then c - 36 else c - 35
end

local function shapes(line: string, form: number): Any
	if flanks == nil then
		local file = script:FindFirstChild("flank")
		flanks = file and { texts = require(file) :: any, read = {} } or false
	end
	local texts = flanks and flanks.texts[line]
	if not texts then
		return nil
	end
	local key = line .. form
	local list = flanks.read[key]
	if not list then
		list = {}
		local text = texts[form]
		local at = 0
		local function number(): number
			at += 2
			return (letter(text, at - 1) * BASE + letter(text, at)) / FINE
		end
		while at < #text do
			local one = { x = number() - ASIDE, z = number() - ASIDE, low = {}, top = {} }
			for i = 1, ROUND do
				one.low[i] = number()
			end
			for i = 1, ROUND do
				one.top[i] = number()
			end
			table.insert(list, one)
		end
		flanks.read[key] = list
	end
	return list
end

local function ring(list: { number }, a: number): number
	local at = a / STEP % ROUND
	local i = floor(at)
	local one, two = list[i % ROUND + 1], list[(i + 1) % ROUND + 1]
	return one + (two - one) * (at - i)
end

function Fur.side(critter: Any, at: Vector3): (Vector3?, Vector3)
	local form = clamp(critter.form or 1, 1, 4)
	local list = shapes(critter.line, form)
	if not list or #list == 0 then
		return nil, V3(0, 1, 0)
	end
	local place, tall = critter.place, critter.height
	local p = place:PointToObjectSpace(at) / tall
	local low, top = HIGH[form][1] / TALL[form], HIGH[form][2] / TALL[form]
	local high = clamp((p.Y - low) / (top - low), 0, 1)
	-- The one whose skin is nearest: of a house that is a paw.
	local best, angle, near = nil, 0, math.huge
	for _, one in list do
		local x, z = p.X - one.x, p.Z - one.z
		local a = math.atan2(x, -z)
		local r = ring(one.low, a) * (1 - high) + ring(one.top, a) * high
		local gap = math.sqrt(x * x + z * z) - r
		if gap < near then
			best, angle, near = one, a, gap
		end
	end
	local function skin(a: number): (Vector3, number)
		local under, over = ring(best.low, a), ring(best.top, a)
		local r = under + (over - under) * high
		return V3(best.x + math.sin(a) * r, low + (top - low) * high, best.z - math.cos(a) * r), over - under
	end
	local spot, wider = skin(angle)
	-- The way out: across what lies beside it, and up where she gets thinner above.
	local along = (skin(angle + 0.25)) - (skin(angle - 0.25))
	local out = V3(-along.Z, 0, along.X)
	out = if out.Magnitude > 1e-5 then out.Unit else V3(math.sin(angle), 0, -math.cos(angle))
	out = (out - V3(0, clamp(wider / (top - low), -1.5, 1.5), 0)).Unit
	return place * (spot * tall), place:VectorToWorldSpace(out)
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
