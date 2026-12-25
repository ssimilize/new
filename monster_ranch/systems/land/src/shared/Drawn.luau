--!native
--!optimize 2
--[[
	Drawn: the ground as a hand draws it. The terrain changes its colour from voxel to voxel, 4 studs wide: every road and every flower
	field has a saw for an edge, and the sand of a road runs out over the grass by a voxel or two. So near the eye the same roads, banks and fields lie on it once more, a finger high, cut out along
	their true line (marching squares over Ground.Draw) and with a line around them: ink in Toon, stitches in Plush, gold in Foil.

		Drawn.SIZE                                studs of a tile
		Drawn.tile(cx, cz, rest?) -> tile | nil   nil where nothing lies. Pure; the client makes the part (client/Drawn)
		      tile = { places, normals, paints, faces = { { a, b, c } }, low = Vector3, high = Vector3 }    x and z from the
		      middle of the tile, y from the water
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)

local noise, abs, max, min, clamp, sqrt = math.noise, math.abs, math.max, math.min, math.clamp, math.sqrt

local STUD, CELLS = 4, 32
local SIZE, W = STUD * CELLS, CELLS + 1
-- layers 0 to 7: the verge of a road, greens, blooms, prints, banks, roads, patches, their pattern; the field of blossoms (290) and the swirl
-- in it lie over the blooms, each a little higher
local LIFT = { 0.08, 0.11, 0.14, 0.2, 0.23, 0.26, 0.29, 0.33 }
local FIELD = 0.02
local INK = 0.02 -- the line lies over what it goes around
local PRINT = 280 -- the key of what is printed on the quilt (Ground.Draw)

-- The line around a thing: colour, studs wide, dashed? One for each layer: greens, blooms, prints, banks, roads.
local function line(hex: number, wide: number, dashed: boolean?): any
	return { colour = Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256), wide = wide, dashed = dashed }
end
local LINES: { [string]: { any } } = {
	toon = {
		line(0x3D8A3C, 0.5),
		line(0x2F6B3A, 0.6),
		line(0x3D8A3C, 0.5),
		line(0xB98A4A, 0.6),
		line(0x4A3524, 0.75),
	},
	jelly = {
		line(0xC9FFF0, 0.7),
		line(0xFFFFFF, 0.8),
		line(0xC9FFF0, 0.7),
		line(0xFFFFFF, 0.8),
		line(0xFF8CC0, 1),
	},
	clay = {
		line(0xA94A2C, 0.8),
		line(0xA94A2C, 0.8),
		line(0xA94A2C, 0.8),
		line(0xA9582C, 0.8),
		line(0xA9582C, 1),
	},
	plush = {
		line(0xFFF6E6, 0.55, true),
		line(0xFFF6E6, 0.6, true),
		line(0xFFF6E6, 0.55, true),
		line(0xE8789E, 0.55, true),
		line(0xE8789E, 0.7, true),
	},
	foil = {
		line(0x7C55D8, 0.5),
		line(0xFFD35A, 0.6),
		line(0x7C55D8, 0.5),
		line(0xFFF0A8, 0.6),
		line(0xFFF6C4, 0.9),
	},
	painted = {
		line(0x5FA052, 0.9),
		line(0xE0608E, 0.9),
		line(0x5FA052, 0.9),
		line(0x9A6A28, 0.9),
		line(0x9A5A2C, 1.3),
	},
	film = {
		line(0x8B867A, 0.5),
		line(0x232326, 0.6),
		line(0x8B867A, 0.5),
		line(0x232326, 0.8),
		line(0xF4EFE2, 0.8),
	},
	fluff = {
		line(0xC7B8F4, 0.6),
		line(0xFFFFFF, 0.9),
		line(0xC7B8F4, 0.6),
		line(0xF2B48E, 0.6),
		line(0xF2B48E, 0.8),
	},
	moon = {
		line(0x8A7FB4, 0.6),
		line(0xFFF8D8, 0.7),
		line(0x8A7FB4, 0.6),
		line(0xFFF8D8, 0.7),
		line(0xFFF8D8, 0.7),
	},
}

for _, lines in LINES do -- cloth is cloth in every land: a dark fold around it, a running stitch around what is sewn on
	lines[6] = line(0x8A4A3C, 0.6)
	lines[7] = line(0xFFF6E6, 0.7, true)
end

local Drawn = { SIZE = SIZE }

function Drawn.tile(cx: number, cz: number, rest: (() -> ())?): any
	local pause = rest or function() end
	local x0, z0 = cx * SIZE + 2, cz * SIZE + 2 -- the corners of the terrain's surface lie in the middle of the voxels
	local B = W + 2
	local heights, edges = table.create(B * B), table.create(B * B)
	for i = -1, W do
		for j = -1, W do
			local h, _, edge = Ground.Fine(x0 + i * STUD, z0 + j * STUD)
			local at = (i + 1) * B + j + 2
			heights[at], edges[at] = h, edge
		end
		if i % 4 == 3 then
			pause()
		end
	end

	local layers: { [number]: { [number]: number } } = {}
	local slots: { [number]: { [number]: number } } = {}
	local some: { [number]: boolean } = {}
	local ups, east, south = table.create(W * W), table.create(W * W), table.create(W * W)
	local n = 0
	local function put(key: number, value: number, slot: number)
		local layer = layers[key]
		if not layer then
			layer = table.create(W * W, -0.05)
			layers[key], slots[key] = layer, {}
		end
		layer[n] = value
		slots[key][n] = slot
		if value > 0 then
			some[key] = true
		end
	end
	for i = 0, W - 1 do
		for j = 0, W - 1 do
			local at = (i + 1) * B + j + 2
			local dx, dz =
				(heights[at + B] - heights[at - B]) / (2 * STUD),
				(heights[at + 1] - heights[at - 1]) / (2 * STUD)
			n = i * W + j + 1
			ups[n] = Vector3.new(-dx, 1, -dz).Unit
			east[n], south[n] = dx, dz
			Ground.Draw(x0 + i * STUD, z0 + j * STUD, heights[at], max(abs(dx), abs(dz)), edges[at], put)
		end
		if i % 2 == 1 then
			pause()
		end
	end

	local places, normals, paints, faces = {}, {}, {}, {}
	local count = 0
	local half = SIZE / 2
	local function vertex(x: number, y: number, z: number, up: Vector3, paint: Color3): number
		count += 1
		places[count], normals[count], paints[count] = Vector3.new(x - half, y, z - half), up, paint
		return count
	end

	local keys = {}
	for key in some do
		table.insert(keys, key)
	end
	table.sort(keys)
	for _, key in keys do
		local values, slot = layers[key], slots[key]
		local layer = key // 100
		local print_ = key == PRINT -- printed on, not sewn on: no line around it
		local lift = LIFT[layer + 1]
			+ FIELD * (if print_ then 1 elseif layer == 2 then clamp(key % 100 - 89, 0, 3) else 0)
		local studs = layer >= 4 -- the value is a distance, not a noise
		local corners, cuts = {}, {}
		local bare = select(2, next(slot)) == 0 -- only its line is drawn

		local function paint(at: number, x: number, z: number, value: number): Color3
			local base: Color3 = (Palette.Slots[slot[at]] or Palette.Drawn[slot[at]])[3]
			if layer == 0 then
				return base -- as plain as the ground beside it: nobody sees where it ends
			end
			-- never one flat colour: broad strokes, and darker towards the rim
			local much = 0.05 * noise(x / 13, z / 13, key) + 0.04 * noise(x / 41, z / 41, key + 0.5)
			local rim = clamp(value / (if studs then 3 else 0.05), 0, 1)
			local k = 1 + much - 0.08 * (1 - rim)
			return Color3.new(min(base.R * k, 1), min(base.G * k, 1), min(base.B * k, 1))
		end
		-- On a slope the terrain is less true to its numbers than on the flat.
		local function steep(at: number): number
			return 1 + 1.5 * max(abs(east[at]), abs(south[at]))
		end
		local function covered(at: number): boolean
			for _, other in keys do
				if other // 100 > layer and layers[other][at] > 0 then
					return true
				end
			end
			return false
		end
		local function corner(i: number, j: number): number
			local at = i * W + j + 1
			local have = corners[at]
			if not have then
				local x, z = i * STUD, j * STUD
				have = vertex(
					x,
					heights[(i + 1) * B + j + 2] + lift * steep(at),
					z,
					ups[at],
					paint(at, x + x0, z + z0, values[at])
				)
				corners[at] = have
			end
			return have
		end
		local function lean(i: number, j: number): (number, number)
			local at = i * W + j + 1
			local a, b = values[at + (if i < CELLS then W else 0)], values[at - (if i > 0 then W else 0)]
			local c, d = values[at + (if j < CELLS then 1 else 0)], values[at - (if j > 0 then 1 else 0)]
			return a - b, c - d
		end
		-- Where the line crosses the side between two corners: the vertex of the filling, and one on each side of the line.
		local function cut(i1: number, j1: number, i2: number, j2: number): any
			if i1 > i2 or j1 > j2 then
				i1, j1, i2, j2 = i2, j2, i1, j1
			end
			local a, b = i1 * W + j1 + 1, i2 * W + j2 + 1
			local id = a * 2 + (if i1 == i2 then 1 else 0)
			local have = cuts[id]
			if have then
				return have
			end
			local va, vb = values[a], values[b]
			local t = clamp(va / (va - vb), 0.02, 0.98)
			local x, z = (i1 + (i2 - i1) * t) * STUD, (j1 + (j2 - j1) * t) * STUD
			local ha, hb = heights[(i1 + 1) * B + j1 + 2], heights[(i2 + 1) * B + j2 + 2]
			local y = ha + (hb - ha) * t + lift * (steep(a) * (1 - t) + steep(b) * t)
			local up = ups[a]:Lerp(ups[b], t)
			have = {
				if bare then 0 else vertex(x, y, z, up, paint(if va > 0 then a else b, x + x0, z + z0, 0)),
			}
			local one = if print_ then nil else LINES[Ground.At(x + x0, z + z0)][layer]
			if one and y > 0 and not (covered(a) and covered(b)) then
				local ax, az = lean(i1, j1)
				local bx, bz = lean(i2, j2)
				local gx, gz = ax + (bx - ax) * t, az + (bz - az) * t
				local long = max(sqrt(gx * gx + gz * gz), 1e-6)
				local wide = one.wide * (0.5 + 0.3 * noise((x + x0) / 7, (z + z0) / 7, 1.5))
				gx, gz = gx / long * wide, gz / long * wide
				local sx, sz = east[a] + (east[b] - east[a]) * t, south[a] + (south[b] - south[a]) * t
				local rise = gx * sx + gz * sz
				have[2] = vertex(x + gx, y + INK + rise, z + gz, up, one.colour)
				have[3] = vertex(x - gx, y + INK - rise, z - gz, up, one.colour)
				have[4] = one.dashed
			end
			cuts[id] = have
			return have
		end

		local ink = {}
		local ci, cj = { 0, 0, 1, 1 }, { 0, 1, 1, 0 }
		for i = 0, CELLS - 1 do
			for j = 0, CELLS - 1 do
				local at = i * W + j + 1
				local a, b, c, d = values[at], values[at + 1], values[at + W + 1], values[at + W]
				if a > 0 and b > 0 and c > 0 and d > 0 then
					if bare then
						continue
					end
					local p, q, r, s = corner(i, j), corner(i, j + 1), corner(i + 1, j + 1), corner(i + 1, j)
					-- along the shorter diagonal, as the terrain does it
					if abs(places[p].Y - places[r].Y) <= abs(places[q].Y - places[s].Y) then
						table.insert(faces, { p, q, r })
						table.insert(faces, { p, r, s })
					else
						table.insert(faces, { p, q, s })
						table.insert(faces, { q, r, s })
					end
				elseif a > 0 or b > 0 or c > 0 or d > 0 then
					local four = { a, b, c, d }
					local ring, out, first = {}, nil, nil
					for k = 1, 4 do
						local m = k % 4 + 1
						if four[k] > 0 and not bare then
							table.insert(ring, corner(i + ci[k], j + cj[k]))
						end
						if (four[k] > 0) ~= (four[m] > 0) then
							local it = cut(i + ci[k], j + cj[k], i + ci[m], j + cj[m])
							if not bare then
								table.insert(ring, it[1])
							end
							if four[k] > 0 then
								out = it
							elseif out then
								table.insert(ink, { out, it, i + j })
								out = nil
							else
								first = it
							end
						end
					end
					if out and first then
						table.insert(ink, { out, first, i + j })
					end
					for k = 3, #ring do
						table.insert(faces, { ring[1], ring[k - 1], ring[k] })
					end
				end
			end
			if i % 4 == 3 then
				pause()
			end
		end
		for _, one in ink do
			local p, q = one[1], one[2]
			if p[2] and q[2] and not (p[4] and one[3] % 2 == 0) then
				table.insert(faces, { q[2], p[2], p[3] })
				table.insert(faces, { q[2], p[3], q[3] })
			end
		end
		pause()
	end
	if #faces == 0 then
		return nil
	end

	local lx, ly, lz, hx, hy, hz = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	for i, p in places do
		lx, ly, lz = min(lx, p.X), min(ly, p.Y), min(lz, p.Z)
		hx, hy, hz = max(hx, p.X), max(hy, p.Y), max(hz, p.Z)
		if i % 1500 == 0 then
			pause()
		end
	end
	return {
		places = places,
		normals = normals,
		paints = paints,
		faces = faces,
		low = Vector3.new(lx, ly, lz),
		high = Vector3.new(hx, hy, hz),
	}
end

return Drawn
