--!native
--!optimize 2
--[[
	Saddle: where a hero sits on every monster in every size, and how her fur runs around that place. Measured on the
	triangles she is drawn with, so that hands lie on her and feet do not go through her.

		lune run systems/hero/tools/saddle [line ...] [--look]      writes core/client/Hero/Fur/<line>.luau
		--look      prints the outline of each back with the seat in it, writes nothing

	The workshop says where a rider sits on each form (Kit/Forms: saddle); the seat is the best place near it: level, with
	room for a rider's chest and head behind her own head. Whoever has no back (she stands upright, she is a ball) carries him
	on top of her head. So do a kitten (between her ears), a house and a hill, where one sees where one goes.

	The map: a box around the seat, in studs of the rider (one stud = 1/8 of a kitten or a horse, 1/26 of a house, 1/96 of a
	hill), one character a cell: how far the skin is, below zero inside her. From the horse on, ears, wings, tails and what else goes
	its own way are not in it: at a gallop the ears lie back, and a hand that holds on to one would hang in the air. The kitten's are:
	there she hugs an ear.
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Bodies = require("./bodies")
local CFrame, V3 = require("../../../scripts/runtime/FixedCFrame"), require("@lune/roblox").Vector3
local Forms = Loader.get("ClientCore.Critters.Kit.Forms")
local Solver = Loader.get("ClientCore.Critters.Kit.Solver")(CFrame, V3)

local STUD = { 1 / 8, 1 / 8, 1 / 26, 1 / 96 } -- one stud of the rider in body heights
-- The box in studs of the rider: from, cells, size of a cell.
local LOW, COUNT, CELL = { -2.4, -2.4, -3.2 }, { 13, 12, 14 }, 0.4
local MOST = 1.6 -- studs; what is further away is only "far"

local lines, look = {}, false
for _, word in process.args do
	if word == "--look" then
		look = true
	else
		table.insert(lines, word)
	end
end
if #lines == 0 then
	lines = Bodies.lines()
end

local abs, floor, min, max, sqrt, huge = math.abs, math.floor, math.min, math.max, math.sqrt, math.huge

-- Forms that hang together, by the places they share. Some lines bring their ink along as a hull inside out: its volume is
-- below zero, so it gives itself away.
-- true: hull and skin hang together, both are still in there (map asks each ray only for its next crossings).
local function whole(tris: { number }): ({ number }, boolean)
	local ids, above, count = {}, {}, 0
	local function id(t: number): number
		local x, y, z = tris[t + 1], tris[t + 2], tris[t + 3]
		local key = (floor(x * 5000 + 0.5) + 20000) * 1e10
			+ (floor(y * 5000 + 0.5) + 20000) * 1e5
			+ floor(z * 5000 + 0.5)
			+ 20000
		local one = ids[key]
		if not one then
			count += 1
			one = count
			ids[key], above[one] = one, one
		end
		return one
	end
	local function find(a: number): number
		while above[a] ~= a do
			above[a] = above[above[a]]
			a = above[a]
		end
		return a
	end
	local first = {}
	for t = 0, #tris - 9, 9 do
		local a, b, c = find(id(t)), find(id(t + 3)), find(id(t + 6))
		above[b] = a
		above[find(c)] = find(a)
		first[t // 9 + 1] = a
	end
	local volume = {}
	for i, a in first do
		local t = (i - 1) * 9
		local ax, ay, az = tris[t + 1], tris[t + 2], tris[t + 3]
		local bx, by, bz = tris[t + 4], tris[t + 5], tris[t + 6]
		local cx, cy, cz = tris[t + 7], tris[t + 8], tris[t + 9]
		local root = find(a)
		volume[root] = (volume[root] or 0)
			+ ax * (by * cz - bz * cy)
			+ ay * (bz * cx - bx * cz)
			+ az * (bx * cy - by * cx)
	end
	local out = {}
	for i, a in first do
		if volume[find(a)] > -1e-7 then
			table.move(tris, i * 9 - 8, i * 9, #out + 1, out)
		end
	end
	if #out < #tris * 0.5 then
		return tris, true
	end
	return out, false
end

-- Bones that go their own way, without number and side.
local LOOSE = {}
for name in
	string.gmatch(
		"ear tail wing birdW bird chick feel lure whip weed flag scarf scarfA scarfB cape tenL_ tenR_ fluke ray rayb rayc rayd drip",
		"%S+"
	)
do
	LOOSE[name] = true
end
local function loose(name: string): boolean
	return LOOSE[name] or LOOSE[(string.gsub(string.gsub(name, "%d", ""), "[LR]$", ""))] == true
end

-- All triangles of her skin as nine numbers each; no ink, no stiff parts (a cloud), no drawings that wait in her head.
-- firm: without what is loose.
local function skin(line: string, stage: number, rig: any, firm: boolean): ({ number }, boolean)
	local out = {}
	for _, part in Bodies.parts(line, stage) do
		if part.rigid then
			continue
		end
		local places, faces, bones, weights = part.places, part.faces, part.bones, part.weights
		local count = part.skin
		for i = 1, count do
			local face = faces[i]
			local first = face[1]
			local most, whose = 0, 0
			if bones then
				for k, bone in bones[first] do
					if weights[first][k] > most then
						most, whose = weights[first][k], bone
					end
				end
			end
			if whose > 0 and (rig.hidden[whose] or firm and loose(rig.bones[whose].name)) then
				continue
			end
			for k = 1, 3 do
				local p = places[face[k]]
				local n = #out
				out[n + 1], out[n + 2], out[n + 3] = p.X, p.Y, p.Z
			end
		end
	end
	return whole(out)
end

-- Where a ray through (u, v) along axis `a` meets the triangles: { place on the axis, +1 = the skin looks along the axis }
local function crossings(tris: { number }, a: number, u: number, v: number, list: { number }?): { any }
	local b, c = a % 3 + 1, (a + 1) % 3 + 1
	local hits = {}
	local function one(t: number)
		local ub, uc = tris[t + b], tris[t + c]
		local vb, vc = tris[t + 3 + b], tris[t + 3 + c]
		local wb, wc = tris[t + 6 + b], tris[t + 6 + c]
		if (ub > u and vb > u and wb > u) or (ub < u and vb < u and wb < u) then
			return
		end
		local e0 = (vb - ub) * (v - uc) - (vc - uc) * (u - ub)
		local e1 = (wb - vb) * (v - vc) - (wc - vc) * (u - vb)
		local e2 = (ub - wb) * (v - wc) - (uc - wc) * (u - wb)
		if (e0 >= 0 and e1 >= 0 and e2 >= 0) or (e0 <= 0 and e1 <= 0 and e2 <= 0) then
			local all = e0 + e1 + e2
			if abs(all) > 1e-12 then
				local at = (tris[t + a] * e1 + tris[t + 3 + a] * e2 + tris[t + 6 + a] * e0) / all
				table.insert(hits, { at, if all > 0 then 1 else -1 })
			end
		end
	end
	if list then
		for _, t in list do
			one(t)
		end
	else
		for t = 0, #tris - 9, 9 do
			one(t)
		end
	end
	return hits
end

-- Triangles by the cells they cover along one axis, so that a ray asks only a few of them.
local function buckets(tris: { number }, a: number, step: number)
	local b, c = a % 3 + 1, (a + 1) % 3 + 1
	local map: { [number]: { number } } = {}
	for t = 0, #tris - 9, 9 do
		local lb = floor(min(tris[t + b], tris[t + 3 + b], tris[t + 6 + b]) / step)
		local hb = floor(max(tris[t + b], tris[t + 3 + b], tris[t + 6 + b]) / step)
		local lc = floor(min(tris[t + c], tris[t + 3 + c], tris[t + 6 + c]) / step)
		local hc = floor(max(tris[t + c], tris[t + 3 + c], tris[t + 6 + c]) / step)
		for i = lb, hb do
			for k = lc, hc do
				local key = i * 4096 + k
				local list = map[key]
				if list then
					list[#list + 1] = t
				else
					map[key] = { t }
				end
			end
		end
	end
	return function(u: number, v: number): { any }
		local list = map[floor(u / step) * 4096 + floor(v / step)]
		return if list then crossings(tris, a, u, v, list) else {}
	end
end

-- Squared distance from a point to a triangle (Ericson, Real-Time Collision Detection).
local function distance(px: number, py: number, pz: number, T: { number }, t: number): number
	local ax, ay, az = T[t + 1], T[t + 2], T[t + 3]
	local abx, aby, abz = T[t + 4] - ax, T[t + 5] - ay, T[t + 6] - az
	local acx, acy, acz = T[t + 7] - ax, T[t + 8] - ay, T[t + 9] - az
	local apx, apy, apz = px - ax, py - ay, pz - az
	local d1, d2 = abx * apx + aby * apy + abz * apz, acx * apx + acy * apy + acz * apz
	local qx, qy, qz
	if d1 <= 0 and d2 <= 0 then
		qx, qy, qz = 0, 0, 0
	else
		local bpx, bpy, bpz = apx - abx, apy - aby, apz - abz
		local d3, d4 = abx * bpx + aby * bpy + abz * bpz, acx * bpx + acy * bpy + acz * bpz
		if d3 >= 0 and d4 <= d3 then
			qx, qy, qz = abx, aby, abz
		else
			local vc = d1 * d4 - d3 * d2
			if vc <= 0 and d1 >= 0 and d3 <= 0 then
				local v = d1 / max(d1 - d3, 1e-20)
				qx, qy, qz = abx * v, aby * v, abz * v
			else
				local cpx, cpy, cpz = apx - acx, apy - acy, apz - acz
				local d5, d6 = abx * cpx + aby * cpy + abz * cpz, acx * cpx + acy * cpy + acz * cpz
				if d6 >= 0 and d5 <= d6 then
					qx, qy, qz = acx, acy, acz
				else
					local vb = d5 * d2 - d1 * d6
					if vb <= 0 and d2 >= 0 and d6 <= 0 then
						local w = d2 / max(d2 - d6, 1e-20)
						qx, qy, qz = acx * w, acy * w, acz * w
					else
						local va = d3 * d6 - d5 * d4
						if va <= 0 and d4 - d3 >= 0 and d5 - d6 >= 0 then
							local w = (d4 - d3) / max((d4 - d3) + (d5 - d6), 1e-20)
							qx, qy, qz = abx + (acx - abx) * w, aby + (acy - aby) * w, abz + (acz - abz) * w
						else
							local denom = 1 / max(va + vb + vc, 1e-20)
							local v, w = vb * denom, vc * denom
							qx, qy, qz = abx * v + acx * w, aby * v + acy * w, abz * v + acz * w
						end
					end
				end
			end
		end
	end
	local x, y, z = apx - qx, apy - qy, apz - qz
	return x * x + y * y + z * z
end

local function boneAt(rig: any, name: string): { number }?
	for _, bone in rig.bones do
		if bone.name == name then
			return bone.at
		end
	end
	return nil
end

-- What of a rider must have room, in his studs over the seat: { up, ahead, half as wide }: chest, head.
local ROOM =
	{ { 1.3, 0.05, 0.45 }, { 1.9, 0.05, 0.45 }, { 2.4, 0.15, 0.7 }, { 3.1, 0.2, 0.8 }, { 2.2, 1.2, 0.6 } }

-- Where the workshop sets a rider, and the top of her head: bone, x, y, z.
local function known(rig: any): (any, any)
	local solver = Forms.tune(Solver.new(rig), rig.form)
	local hands = Forms.hands(solver, rig.form)
	local bone = if solver.at[hands.saddle.bone] then hands.saddle.bone else "head"
	local crown = rig.marks.crown
	local at = solver.at[bone] + (hands.saddle.at or V3.zero)
	if Forms.of(rig.form).saddle and (bone == "head" or bone == "crown") then
		crown = { at.X, at.Y, at.Z }
		hands.touch = nil
	end
	return { bone = bone, at = at },
		if hands.touch and hands.touch.top
			then solver.at.head + hands.touch.top
			else V3.new(crown[1], crown[2], crown[3])
end

local ONHEAD = { head = true, crown = true }

local seat
function seat(tris: { number }, rig: any, form: number, asked: string?): (any, any)
	local saddle, crown = known(rig)
	local onHead = form ~= 2 or ONHEAD[saddle.bone] == true or asked == "head"
	-- A step further back than the workshop has it: there she is not in films but at full gallop, and leans forward.
	local want: any = if onHead then crown else saddle.at + V3.new(0, 0, 0.045)
	local stud = STUD[form]
	local down = buckets(tris, 2, 0.05) -- u = z, v = x
	local low, high, front, back = huge, -huge, huge, -huge
	for t = 0, #tris - 9, 3 do
		low, high = min(low, tris[t + 2]), max(high, tris[t + 2])
		front, back = min(front, tris[t + 3]), max(back, tris[t + 3])
	end
	local memo = {}
	local function top(x: number, z: number): number
		local key = floor(x * 500 + 0.5) * 100000 + floor(z * 500 + 0.5)
		if memo[key] == nil then
			local best = -huge
			for _, hit in down(z, x) do
				if hit[1] > best then
					best = hit[1]
				end
			end
			memo[key] = best
		end
		return memo[key]
	end
	local profile = {}
	local best, bestCost = nil, huge
	local wide = stud * 0.28
	local far = if onHead then 0.14 else 0.16 -- from what the workshop says
	for z = front, back, 0.0125 do
		local y = top(0, z)
		if y == -huge then
			continue
		end
		table.insert(profile, { z, y })
		if abs(z - want.Z) > far then
			continue
		end
		local reach = if form >= 3 then 0.035 else stud * 0.35
		local side = if form >= 3 then 0.03 else wide
		local l, r = top(-side, z), top(side, z)
		local f, b = top(0, z - reach), top(0, z + reach)
		if l == -huge or r == -huge or f == -huge or b == -huge then
			continue
		end
		local cost = abs(f - b) / (2 * reach) * 1.1 + abs(l - r) / (2 * side) * 0.8
		cost += max(0, max(l, r, f, b) - y) / stud * 0.6 -- not in a hole
		cost += abs(z - want.Z) * (if onHead then 2.5 else 4)
		if form >= 3 then
			-- Two feet apart want to stand there, not one on a tuft.
			for _, x in { -0.75, 0.75 } do
				for _, ahead in { -0.3, 0.3 } do
					local under = top(x * stud, z + ahead * stud)
					cost += min(abs(under - y) / stud, 3) * 0.16
				end
			end
		end
		cost += max(0, want.Y - y) * 3 + max(0, y - want.Y - 0.12) * 4
		if not onHead then
			for _, one in ROOM do
				for _, x in { -one[3], 0, one[3] } do
					for _, ahead in { one[2] - one[3], one[2] + one[3] } do
						local over = top(x * stud, z - ahead * stud) - (y + one[1] * stud)
						if over > 0 then
							cost += 0.1 + min(over / stud, 1) * 0.25
						end
					end
				end
			end
		end
		if cost < bestCost then
			best, bestCost = z, cost
		end
	end
	if not onHead and bestCost > 1.35 then
		return seat(tris, rig, form, "head") -- something stands on her back, or it is a slide
	end
	best = best or want.Z
	local y = top(0, best :: number)
	if y == -huge then
		y = want.Y
	end
	-- What he sits on is as high as the middle of a small cushion, not as one tuft of hair.
	local sum, count = 0, 0
	for dx = -1, 1 do
		for dz = -1, 1 do
			local h = top(dx * wide * 0.7, (best :: number) + dz * wide * 0.7)
			if h > -huge and abs(h - y) < stud * 0.4 then
				sum += h
				count += 1
			end
		end
	end
	if count > 0 then
		y = sum / count
	end
	local reach = stud * 0.4
	local f, b = top(0, (best :: number) - reach), top(0, (best :: number) + reach)
	local slope = if f > -huge and b > -huge then math.clamp((f - b) / (2 * reach), -0.7, 0.7) else 0
	-- Her ears, as he sees them from there.
	local ears = {}
	for _, bone in rig.bones do
		local side = string.match(bone.name, "^ear.*([LR])$")
		if side and bone.tip and not ears[side] and bone.name == "ear" .. side then
			local out = {}
			for _, p in { bone.at, bone.tip } do
				table.insert(out, (p[1] or 0) / stud)
				table.insert(out, (p[2] - y) / stud)
				table.insert(out, (p[3] - (best :: number)) / stud)
			end
			ears[side] = out
		end
	end
	return {
		at = { 0, y, best },
		bone = if onHead then "head" else (if boneAt(rig, saddle.bone) then saddle.bone else "spine"),
		cost = bestCost,
		slope = slope,
		ears = ears,
	},
		profile
end

-- The map around a place.
local function map(tris: { number }, both: boolean, at: { number }, stud: number): (string, number)
	local reach = MOST * stud
	local lx, ly, lz = at[1] + LOW[1] * stud, at[2] + LOW[2] * stud, at[3] + LOW[3] * stud
	local cell = CELL * stud
	local hx, hy, hz = lx + COUNT[1] * cell, ly + COUNT[2] * cell, lz + COUNT[3] * cell
	local near = {}
	for t = 0, #tris - 9, 9 do
		if
			max(tris[t + 1], tris[t + 4], tris[t + 7]) > lx - reach
			and min(tris[t + 1], tris[t + 4], tris[t + 7]) < hx + reach
			and max(tris[t + 2], tris[t + 5], tris[t + 8]) > ly - reach
			and min(tris[t + 2], tris[t + 5], tris[t + 8]) < hy + reach
			and max(tris[t + 3], tris[t + 6], tris[t + 9]) > lz - reach
			and min(tris[t + 3], tris[t + 6], tris[t + 9]) < hz + reach
		then
			table.insert(near, t)
		end
	end
	local rays = {}
	for a = 1, 3 do
		rays[a] = buckets(tris, a, 0.05)
	end
	local letters, inside = {}, 0
	for iy = 0, COUNT[2] - 1 do
		for iz = 0, COUNT[3] - 1 do
			for ix = 0, COUNT[1] - 1 do
				-- a hair beside the middle, so that no ray runs along the seam of a mirrored body
				local x, y, z = lx + ix * cell + 1.3e-4, ly + iy * cell + 1.1e-4, lz + iz * cell + 0.7e-4
				local votes = 0
				for a, ray in rays do
					local hits = if a == 1 then ray(y, z) elseif a == 2 then ray(z, x) else ray(x, y)
					local here = if a == 1 then x elseif a == 2 then y else z
					local above, below = 0, 0
					if both then
						local up, down = huge, -huge
						for _, hit in hits do
							if hit[1] > here and hit[1] < up then
								up, above = hit[1], hit[2]
							elseif hit[1] <= here and hit[1] > down then
								down, below = hit[1], -hit[2]
							end
						end
					else
						for _, hit in hits do
							if hit[1] > here then
								above += hit[2]
							else
								below -= hit[2]
							end
						end
					end
					votes += (if above > 0 then 1 else -1) + (if below > 0 then 1 else -1)
				end
				local best = reach * reach
				for _, t in near do
					-- too far along one axis already?
					local ty = min(tris[t + 2], tris[t + 5], tris[t + 8])
					if ty - y > reach then
						continue
					end
					local d = distance(x, y, z, tris, t)
					if d < best then
						best = d
					end
				end
				local d = sqrt(best) / stud
				if votes > 0 then
					d = -d
					inside += 1
				end
				-- 0 = 1.6 deep inside, 32 = the skin, 64 = far
				table.insert(letters, string.char(48 + floor(math.clamp(d / MOST, -1, 1) * 32 + 32.5)))
			end
		end
	end
	return table.concat(letters), inside
end

local function n(value: number): string
	return (string.gsub(string.gsub(string.format("%.4f", value), "0+$", ""), "%.$", ""))
end

-- What is loose does not carry him: a crown of rays goes past his legs, he sits on the head under it.
local function sits(place: any, tris: { number }, stud: number)
	local down = buckets(tris, 2, 0.05)
	local sum, count = 0, 0
	for dx = -1, 1 do
		for dz = -1, 1 do
			local best = -huge
			for _, hit in down(place.at[3] + dz * stud * 0.2, dx * stud * 0.2) do
				best = max(best, hit[1])
			end
			if best > place.at[2] - stud * 1.4 then
				sum += best
				count += 1
			end
		end
	end
	if count >= 5 then
		local under = place.at[2] - sum / count
		if under > stud * 0.12 then
			print(string.format("  loose things under the seat: %.2f studs lower", under / stud))
			place.at[2] -= under
		end
	end
end

for _, line in lines do
	local began = os.clock()
	local out = {
		"-- Made by systems/hero/tools/saddle.luau from the triangles of "
			.. line
			.. ". Do not write in here.",
		"return {",
	}
	local cache = {}
	for form = 1, 4 do
		local stage = form
		while stage > 1 and not Bodies.rig(line, stage) do
			stage -= 1
		end
		local rig = Bodies.rig(line, stage)
		if not cache[stage] then
			local tris, both = skin(line, stage, rig, false)
			cache[stage] = { tris = tris, both = both }
			if form > 1 then
				tris, both = skin(line, stage, rig, true)
				cache[stage].firm = { tris = tris, both = both }
			end
		end
		local tris = cache[stage].tris
		local place, profile = seat(tris, rig, form)
		if cache[stage].firm then
			sits(place, cache[stage].firm.tris, STUD[form])
		end
		if look then
			print(
				string.format(
					"%s %d (%d): %s at y %.3f z %.3f slope %.2f cost %.2f, %d triangles",
					line,
					form,
					stage,
					place.bone,
					place.at[2],
					place.at[3],
					place.slope,
					place.cost,
					#tris // 9
				)
			)
			if form == 2 then
				for row = 20, 0, -1 do
					local text = {}
					for _, one in profile do
						if #text < 200 then
							local mine = abs(one[1] - place.at[3]) < 0.0126
							table.insert(
								text,
								if floor(one[2] * 20 + 0.5) == row then (if mine then "O" else "#") else " "
							)
						end
					end
					print("  " .. table.concat(text))
				end
			end
		else
			local held = cache[stage]
			if form > 1 and not held.firm then -- a horse that has only the body of the kitten
				held.firm = {}
				held.firm.tris, held.firm.both = skin(line, stage, rig, true)
			end
			held = if form > 1 then held.firm else held
			local letters, inside = map(held.tris, held.both, place.at, STUD[form])
			local ears = ""
			for _, side in { "L", "R" } do
				local one = place.ears[side]
				if one and form < 3 then
					local text = {}
					for i, value in one do
						text[i] = string.format("%.2f", value)
					end
					ears ..= string.format(" ear%s = { %s },", side, table.concat(text, ", "))
				end
			end
			table.insert(
				out,
				string.format(
					'\t{ stage = %d, bone = "%s", at = { %s, %s, %s }, slope = %s,%s map = [==[%s]==] },',
					stage,
					place.bone,
					n(place.at[1]),
					n(place.at[2]),
					n(place.at[3]),
					n(place.slope),
					ears,
					letters
				)
			)
			print(
				string.format(
					"%s %d %s cost %.2f, %d of %d cells inside",
					line,
					form,
					place.bone,
					place.cost,
					inside,
					#letters
				)
			)
		end
	end
	table.insert(out, "}")
	if not look then
		fs.writeDir("core/client/Hero/Fur")
		fs.writeFile("core/client/Hero/Fur/" .. line .. ".luau", table.concat(out, "\n") .. "\n")
	end
	print(string.format("%s: %.1f s", line, os.clock() - began))
end
