--!native
--!optimize 2
--[[
	Skin: the triangles a monster is drawn with, for the tools that measure her (saddle, flank): without ink, without what is stiff
	(a cloud) and without the drawings that wait in her head.

		Skin.of(line, form, rig, firm) -> { nine numbers a triangle, 1 = body height }, holed      firm: without what goes its own way
		Skin.loose(name of a bone) -> boolean
]]
local Bodies = require("./bodies")
local floor = math.floor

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

return { of = skin, loose = loose }
