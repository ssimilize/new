--!native
--!optimize 2
--[[
	Drawn: the ground as a hand draws it. The terrain changes its colour from voxel to voxel, 4 studs wide: every road and every flower
	field has a saw for an edge, and the sand of a road runs out over the grass by a voxel or two. So near the eye the same roads, banks and fields lie on it once more, a finger high, cut out along
	their true line (marching squares over Ground.Draw) and with a line around them: ink in Toon, stitches in Plush, gold in Foil. Between two sides of a cell an edge goes
	over a third point, so it is a curve and no polygon.

	From a hill one sees two lands at once, and far away the terrain has no edges at all, only smears. So there are coarse tiles for the
	distance as well: the same rule asked every 8 or 16 studs, wider lines, no small things, and the plain meadow all over, for a colour
	of the terrain runs out by as much as its voxels are wide there. They lie some studs higher: far away the terrain is less true too.

		Drawn.SIZE                                       studs of a tile
		Drawn.tile(cx, cz, rest?, grain?) -> tile | nil  nil where nothing lies. Pure; the client makes the part (client/Drawn)
		      grain = 1, 2 or 4: so many times as large and as coarse, and cx, cz count tiles of that size
		Drawn.around(x, z, near, middle, far, fn)        which tiles lie around a place: fn(grain, cx, cz, studs, open) for each square, the
		      large ones first; open: too close for it, its four quarters follow. Up to `near` they are fine, up to `middle` grain 2 at
		      most. far = 0: only the fine ones, up to near
		Drawn.off(x, z, grain, cx, cz) -> studs          to that square
		      tile = { places, normals, paints, faces = { { a, b, c } }, low = Vector3, high = Vector3 }    x and z from the
		      middle of the tile, y from the water; no faces where only one of the two below is there
		      tile.foam = nil | a list of the same: the white lines on the water along its shore, from the bank outwards, and small waves
		      out on it (coarse: only the first)
		      tile.sewn = nil | the same for its threads alone: by night they are a light of their own (client/Drawn)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)

local noise, abs, max, min, clamp, sqrt = math.noise, math.abs, math.max, math.min, math.clamp, math.sqrt

local VOXEL, CELLS = 4, 32
local TILE, W = VOXEL * CELLS, CELLS + 1
-- layers 0 to 7: the verge of a road, greens, blooms, prints, banks, roads, patches, their pattern; the field of blossoms (290) and the swirl
-- in it lie over the blooms, each a little higher
local LIFT = { 0.08, 0.11, 0.14, 0.2, 0.23, 0.26, 0.29, 0.33 }
local FIELD = 0.02
local INK = 0.02 -- the line lies over what it goes around
local LAWN, STRIPE = 198, 12 -- the keys of the line around a lawn, and of the stripes that lie on it
local PRINT = 280 -- the key of what is printed on the quilt (Ground.Draw)
local BEND = 0.22 -- studs: an edge that bends less than this between two sides of a cell stays straight there
local STITCH, GAP = 2.7, 1.7 -- studs: of a running stitch, and up to the next one
-- By grain: studs a tile lies over the ground, how far apart its skins are, how wide its lines, and studs around a corner in which a road
-- or a brook is still found (between two corners 16 studs apart one of 12 would be lost and come back as a row of beads).
local RISE, APART, WIDE, FIND = { 0, 0.6, 1.4, 2.2 }, { 1, 2.5, 5, 7 }, { 1, 1.7, 2.5, 3.2 }, { 0, 0, 0, 3 }
local STEEP = 0.78 -- how far up a cloth has to look to be sewn in any direction: on a wall only along it, or the threads hang like rags
-- The corners of a cell in turn: 0,0  0,1  1,1  1,0; and the two triangles of it, folded along the one diagonal or the other.
local ACROSS, ALONG = { { 1, 2, 3 }, { 1, 3, 4 } }, { { 1, 2, 4 }, { 2, 3, 4 } }
local THREAD = 0.05 -- a stitch is a thread: higher in its middle
-- The foam lies on the water, higher than its waves are: keys from FOAM on, each a line so many studs off the bank.
local FOAM, AFLOAT, OFF = 800, 0.14, { 0.5, 2.7, 5.2 }
-- Further out there are small waves, one in so many cells: two bows side by side, as one draws a sea. They are in the second and the
-- third line of the foam, so they come and go with it.
local OUT, SPARSE = 8, 17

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

local WAVES = { line(0xFFFFFF, 1), line(0xFFFFFF, 0.75), line(0xF2FFFF, 0.55) } -- the lines of the foam

for _, lines in LINES do -- cloth is cloth in every land: a dark fold around it, a running stitch around what is sewn on
	lines[6] = line(0x8A4A3C, 0.6)
	lines[7] = line(0xFFF6E6, 0.7, true)
end

-- What nobody can make out from there, or what the wide grid only cuts into splinters: threads sewn into the cloth, prints, and further
-- off the stripes of a lawn, patterns and banks too.
local function small(key: number, grain: number): boolean
	local layer = key // 100
	return key >= 292 and key < 300
		or key == PRINT
		or layer == 3
		or key > FOAM
		or grain > 2 and (key == STRIPE or key == 291 or layer == 7 or layer == 4)
end

local Drawn = { SIZE = TILE }

-- Studs from a place to a square, 0 inside it.
function Drawn.off(x: number, z: number, grain: number, cx: number, cz: number): number
	local size = TILE * grain
	local x0, z0 = cx * size + 2, cz * size + 2
	local dx, dz = max(x0 - x, x - x0 - size, 0), max(z0 - z, z - z0 - size, 0)
	return sqrt(dx * dx + dz * dz)
end

function Drawn.around(
	x: number,
	z: number,
	near: number,
	middle: number,
	far: number,
	fn: (number, number, number, number, boolean) -> ()
)
	local function look(grain: number, cx: number, cz: number)
		local d = Drawn.off(x, z, grain, cx, cz)
		local open = grain == 4 and d < middle or grain == 2 and d < near
		fn(grain, cx, cz, d, open)
		if open then
			for i = 0, 1 do
				for j = 0, 1 do
					look(grain // 2, cx * 2 + i, cz * 2 + j)
				end
			end
		end
	end
	local grain, reach = if far > near then 4 else 1, max(far, near)
	local size = TILE * grain
	for cx = math.floor((x - 2 - reach) / size), math.floor((x - 2 + reach) / size) do
		for cz = math.floor((z - 2 - reach) / size), math.floor((z - 2 + reach) / size) do
			if Drawn.off(x, z, grain, cx, cz) < reach then
				look(grain, cx, cz)
			end
		end
	end
end

function Drawn.tile(cx: number, cz: number, rest: (() -> ())?, grain_: number?): any
	local pause = rest or function() end
	local grain = grain_ or 1
	local STUD, SIZE = VOXEL * grain, TILE * grain
	local find, wider = FIND[grain], WIDE[grain]
	local bend, dash, gap = BEND * grain, STITCH * wider, GAP * wider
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
	local born: { [number]: number }, births = {}, 0 -- in which order Ground.Draw spoke of them
	local ups, east, south = table.create(W * W), table.create(W * W), table.create(W * W)
	local n = 0
	local function put(key: number, value: number, slot: number)
		if grain > 1 and small(key, grain) then
			return
		end
		local layer = layers[key]
		if not layer then
			layer = table.create(W * W, -0.05)
			layers[key], slots[key] = layer, {}
			births += 1
			born[key] = if key == LAWN then 0 else births
		end
		layer[n] = value
		slots[key][n] = slot
		if value > 0 then
			some[key] = true
		end
	end
	-- How far from the bank a place in the water is: its depth over the steepness of the ground, about.
	local function shore(h: number, slope: number)
		if h < 14 then
			local far = -h / clamp(slope, 0.35, 3)
			for i, off in OFF do
				put(FOAM + i - 1, far - off * grain, 0)
			end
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
			local x, z = x0 + i * STUD, z0 + j * STUD
			if grain == 1 then
				local slope = max(abs(dx), abs(dz))
				Ground.Draw(x, z, heights[at], slope, edges[at], put)
				shore(heights[at], slope)
			else -- the slope is that of the place, not of the whole cell
				local h, edge = heights[at], edges[at]
				local hx = Ground.Fine(x + VOXEL, z)
				local hz = Ground.Fine(x, z + VOXEL)
				local slope = max(abs(hx - h), abs(hz - h)) / VOXEL
				if find > 0 then
					h = min(h, hx, hz) -- a brook stays a brook
				end
				Ground.Draw(x, z, h, slope, edge - find, put, grain > 2)
				shore(h, slope)
			end
		end
		if i % 2 == 1 then
			pause()
		end
	end

	if grain > 1 then -- between two corners the ground bulges: so much higher they lie, or it looks through
		local over = table.clone(heights)
		for i = 0, W - 1 do
			for j = 0, W - 1 do
				local at = (i + 1) * B + j + 2
				local h = heights[at]
				local bulge = max(2 * h - heights[at - B] - heights[at + B], 0)
					+ max(2 * h - heights[at - 1] - heights[at + 1], 0)
				over[at] = h + RISE[grain] + min(bulge / 8, RISE[grain])
			end
		end
		heights = over
	end

	local places, normals, paints, faces = {}, {}, {}, {}
	local sewn: any = { places = {}, normals = {}, paints = {}, faces = {} }
	local count, knots = 0, 0
	local half = SIZE / 2
	local function vertex(x: number, y: number, z: number, up: Vector3, paint: Color3): number
		count += 1
		places[count], normals[count], paints[count] = Vector3.new(x - half, y, z - half), up, paint
		return count
	end

	local function knot(x: number, y: number, z: number, up: Vector3, paint: Color3): number
		knots += 1
		sewn.places[knots], sewn.normals[knots], sewn.paints[knots] =
			Vector3.new(x - half, y, z - half), up, paint
		return knots
	end

	-- A running stitch along these points, evenly, whole ones only.
	local function stitch(points: { any })
		local far = table.create(#points, 0)
		for i = 2, #points do
			local p, q = points[i - 1], points[i]
			far[i] = far[i - 1] + sqrt((q.x - p.x) ^ 2 + (q.z - p.z) ^ 2)
		end
		local long = far[#points]
		local many = math.floor(long / (dash + gap) + 0.5)
		if many < 1 then
			return
		end
		local step, i = long / many, 2
		local function at(d: number): (number, number, number, Vector3)
			while i < #points and far[i] < d do
				i += 1
			end
			local p, q = points[i - 1], points[i]
			local t = clamp((d - far[i - 1]) / max(far[i] - far[i - 1], 1e-6), 0, 1)
			return p.x + (q.x - p.x) * t, p.y + (q.y - p.y) * t, p.z + (q.z - p.z) * t, p.up
		end
		local one = points[1].one
		local colour, wide = one.colour, one.wide * 0.5 * wider
		for nth = 0, many - 1 do
			local from = (nth + 0.5) * step - dash / 2
			local x1, y1, z1, up = at(from)
			local x2, y2, z2 = at(from + dash)
			local dx, dy, dz = x2 - x1, y2 - y1, z2 - z1
			local size = sqrt(dx * dx + dy * dy + dz * dz)
			if size > 0.8 and (up.Y > STEEP or abs(dy) < 0.35 * size) then
				dx, dy, dz = dx / size, dy / size, dz / size
				-- flat on the cloth, however it hangs
				local across = Vector3.new(dx, dy, dz):Cross(up).Unit * wide
				local ox, oy, oz = up.X * INK, up.Y * INK, up.Z * INK
				local tx, ty, tz = up.X * (INK + THREAD), up.Y * (INK + THREAD), up.Z * (INK + THREAD)
				-- pointed at both ends, where it goes through the cloth
				local tip = knot(x1 + ox, y1 + oy, z1 + oz, up, colour)
				local other = knot(x2 + ox, y2 + oy, z2 + oz, up, colour)
				local side = min(0.55 * wider, size * 0.25)
				local a = knot(
					x1 + dx * side + across.X + tx,
					y1 + dy * side + across.Y + ty,
					z1 + dz * side + across.Z + tz,
					up,
					colour
				)
				local b = knot(
					x1 + dx * side - across.X + tx,
					y1 + dy * side - across.Y + ty,
					z1 + dz * side - across.Z + tz,
					up,
					colour
				)
				local c = knot(
					x2 - dx * side + across.X + tx,
					y2 - dy * side + across.Y + ty,
					z2 - dz * side + across.Z + tz,
					up,
					colour
				)
				local d = knot(
					x2 - dx * side - across.X + tx,
					y2 - dy * side - across.Y + ty,
					z2 - dz * side - across.Z + tz,
					up,
					colour
				)
				table.insert(sewn.faces, { tip, a, b })
				table.insert(sewn.faces, { a, c, b })
				table.insert(sewn.faces, { b, c, d })
				table.insert(sewn.faces, { d, c, other })
			end
		end
	end

	-- A small wave: two bows, thick in their middle, pointed at both ends.
	local function wave(x: number, z: number, a: number, b: number)
		local long = 1.7 + 1.2 * (noise(a * 0.37, b * 0.37, 3.3) + 0.5)
		local turn = 0.5 * noise(a * 0.11, b * 0.11, 8.8)
		local cx, cz = math.cos(turn), math.sin(turn)
		local function at(u: number, v: number): number
			return vertex(x + u * cx - v * cz, AFLOAT, z + u * cz + v * cx, Vector3.yAxis, WAVES[1].colour)
		end
		for side = -1, 1, 2 do
			local tip = at(math.min(side, 0) * 2 * long, 0)
			local upper, under = tip, tip
			for n = 1, 4 do
				local u = (math.min(side, 0) * 2 + n / 2) * long
				local bow = 1 - (n / 2 - 1) ^ 2
				if n == 4 then
					table.insert(faces, { upper, under, at(u, 0) })
				else
					local up, down =
						at(u, -0.62 * long * bow - 0.24 * bow), at(u, -0.62 * long * bow + 0.28 * bow)
					table.insert(faces, { upper, down, up })
					if upper ~= under then
						table.insert(faces, { upper, under, down })
					end
					upper, under = up, down
				end
			end
		end
	end

	local keys = {}
	for key in some do
		table.insert(keys, key)
	end
	table.sort(keys)
	local main, foam = { places, normals, paints, faces } :: any, {}
	for _, key in keys do
		local flat = key >= FOAM
		if flat then -- a skin of its own: the client lets it come and go
			places, normals, paints, faces, count = {}, {}, {}, {}, 0
			table.insert(foam, { places = places, normals = normals, paints = paints, faces = faces })
		end
		local values, slot = layers[key], slots[key]
		local layer = key // 100
		local print_ = key == PRINT -- printed on, not sewn on: no line around it
		local lift = (LIFT[layer + 1] or 0)
			+ FIELD
				* (if print_ or key == STRIPE then 1 elseif layer == 2 then clamp(key % 100 - 89, 0, 3) else 0)
		lift *= APART[grain]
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
				if other // 100 > layer and other < FOAM and layers[other][at] > 0 then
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
		-- Half as wide as the line is there: a pen presses and lets go, a thread does not.
		local function press(one: any, x: number, z: number): number
			if one.dashed then
				return one.wide * wider * 0.5
			end
			return one.wide * wider * clamp(0.44 + 0.75 * noise(x / 11, z / 11, 1.5), 0.15, 0.85)
		end
		-- One vertex on each side of the line.
		local function rim(at: any)
			local wx, wz = at.gx * at.wide, at.gz * at.wide
			local rise = wx * at.sx + wz * at.sz
			at.a = vertex(at.x + wx, at.y + INK + rise, at.z + wz, at.up, at.one.colour)
			at.b = vertex(at.x - wx, at.y + INK - rise, at.z - wz, at.up, at.one.colour)
		end
		-- The edge is a curve: between two sides of a triangle it goes over a third point, where a curve with these two directions would be. For
		-- a kitten a cell is twice as long as she is. east_, south_: how the triangle leans.
		local function between(p: any, q: any, east_: number, south_: number): any
			local dx, dz = q.x - p.x, q.z - p.z
			local long = sqrt(dx * dx + dz * dz)
			if long < 0.4 then
				return nil
			end
			local ux, uz = dx / long, dz / long
			local px, pz, qx, qz = -p.gz, p.gx, -q.gz, q.gx
			local along, on = px * ux + pz * uz, qx * ux + qz * uz
			if along < 0 then
				px, pz, along = -px, -pz, -along
			end
			if on < 0 then
				qx, qz, on = -qx, -qz, -on
			end
			if along < 0.35 or on < 0.35 then -- a corner, not a curve
				px, pz, qx, qz = ux, uz, ux, uz
			end
			local k = long / 8
			if abs((px - qx) * uz - (pz - qz) * ux) * k < bend then
				return nil
			end
			local up = (p.up + q.up).Unit
			local x, z = (p.x + q.x) / 2 + (px - qx) * k, (p.z + q.z) / 2 + (pz - qz) * k
			local gx, gz = p.gx + q.gx, p.gz + q.gz
			local size = max(sqrt(gx * gx + gz * gz), 1e-6)
			local sx, sz = (p.sx + q.sx) / 2, (p.sz + q.sz) / 2
			local y = (p.y + q.y) / 2 + (x - (p.x + q.x) / 2) * east_ + (z - (p.z + q.z) / 2) * south_
			local mid: any =
				{ x = x, y = y, z = z, up = up, gx = gx / size, gz = gz / size, sx = sx, sz = sz }
			if p.colour then
				mid.fill = vertex(x, y, z, up, (p.colour :: Color3):Lerp(q.colour, 0.5))
			end
			if p.one and q.one then
				mid.one, mid.wide = p.one, (p.wide + q.wide) / 2
				if not p.one.dashed then
					rim(mid)
				end
			end
			return mid
		end
		-- Where the line crosses the side between two corners: the vertex of the filling, and one on each side of the line.
		local function cut(i1: number, j1: number, i2: number, j2: number): any
			if i1 > i2 or i1 == i2 and j1 > j2 then
				i1, j1, i2, j2 = i2, j2, i1, j1
			end
			local a, b = i1 * W + j1 + 1, i2 * W + j2 + 1
			local id = a * 4 + (if i1 == i2 then 3 else j2 - j1 + 1) -- a side, or one of the two diagonals
			local have = cuts[id]
			if have then
				return have
			end
			local va, vb = values[a], values[b]
			local t = clamp(va / (va - vb), 0.02, 0.98)
			local x, z = (i1 + (i2 - i1) * t) * STUD, (j1 + (j2 - j1) * t) * STUD
			local ax, az = lean(i1, j1)
			local bx, bz = lean(i2, j2)
			local gx, gz = ax + (bx - ax) * t, az + (bz - az) * t
			local long = max(sqrt(gx * gx + gz * gz), 1e-6)
			gx, gz = gx / long, gz / long
			local ha, hb = heights[(i1 + 1) * B + j1 + 2], heights[(i2 + 1) * B + j2 + 2]
			local y = if flat
				then AFLOAT + RISE[grain]
				else ha + (hb - ha) * t + lift * (steep(a) * (1 - t) + steep(b) * t)
			local up = if flat then Vector3.yAxis else ups[a]:Lerp(ups[b], t)
			local colour = if bare then nil else paint(if va > 0 then a else b, x + x0, z + z0, 0)
			have = {
				fill = if colour then vertex(x, y, z, up, colour) else 0,
				colour = colour,
				x = x,
				y = y,
				z = z,
				up = up,
				gx = gx, -- towards the inside, one stud long
				gz = gz,
				sx = if flat then 0 else east[a] + (east[b] - east[a]) * t,
				sz = if flat then 0 else south[a] + (south[b] - south[a]) * t,
			}
			local one = if print_
				then nil
				elseif flat then WAVES[key - FOAM + 1]
				else LINES[Ground.At(x + x0, z + z0)][layer]
			if one and y > 0 and not (covered(a) and covered(b)) then
				have.one, have.wide = one, press(one, x + x0, z + z0)
				if not one.dashed then
					rim(have)
				end
			end
			cuts[id] = have
			return have
		end

		-- Does this skin end here because another one begins (Ground.Draw: the first one wins)? Then that one draws the line, not both.
		local earlier = {}
		for _, other in keys do
			if other ~= key and born[other] < born[key] then
				table.insert(earlier, layers[other])
			end
		end
		local function theirs(at: number): boolean
			for _, there in earlier do
				for _, n in { at, at + 1, at + W, at + W + 1 } do
					local mine = values[n]
					if mine <= 0 and mine > -4 and there[n] == -mine then
						return true
					end
				end
			end
			return false
		end

		-- Does another skin cover this whole cell?
		local function hidden(at: number): boolean
			for _, other in keys do
				if other // 100 > layer and select(2, next(slots[other])) ~= 0 then
					local there = layers[other]
					if
						there[at] > 0
						and there[at + 1] > 0
						and there[at + W] > 0
						and there[at + W + 1] > 0
					then
						return true
					end
				end
			end
			return false
		end

		local ink = {}
		local ci, cj = { 0, 0, 1, 1 }, { 0, 1, 1, 0 }
		for i = 0, CELLS - 1 do
			for j = 0, CELLS - 1 do
				local at = i * W + j + 1
				local a, b, c, d = values[at], values[at + 1], values[at + W + 1], values[at + W]
				if a <= 0 and b <= 0 and c <= 0 and d <= 0 then
					continue
				end
				-- The terrain folds a cell along its shorter diagonal, and so do these.
				local ya, yb = heights[(i + 1) * B + j + 2], heights[(i + 1) * B + j + 3]
				local yd, yc = heights[(i + 2) * B + j + 2], heights[(i + 2) * B + j + 3]
				local across = abs(ya - yc) <= abs(yb - yd)
				if a > 0 and b > 0 and c > 0 and d > 0 then
					if bare or grain > 1 and hidden(at) then
						continue
					end
					local p, q, r, s = corner(i, j), corner(i, j + 1), corner(i + 1, j + 1), corner(i + 1, j)
					if across then
						table.insert(faces, { p, q, r })
						table.insert(faces, { p, r, s })
					else
						table.insert(faces, { p, q, s })
						table.insert(faces, { q, r, s })
					end
				else -- each of the two triangles is cut for itself, or on a slope the ground looks through
					local four, silent = { a, b, c, d }, theirs(at)
					for half_, three in if across then ACROSS else ALONG do
						local east_ = (if across == (half_ == 1) then yc - yb else yd - ya) / STUD
						local south_ = (if half_ == 1 then yb - ya else yc - yd) / STUD
						if flat then
							east_, south_ = 0, 0
						end
						-- From the side where the line leaves the triangle, over the corners inside, to the side where it comes in.
						local first, many = 0, 0
						for n = 1, 3 do
							if four[three[n]] > 0 then
								many += 1
								if four[three[(n + 1) % 3 + 1]] <= 0 then
									first = n
								end
							end
						end
						if many == 3 then
							if not bare then
								local p, q, r = three[1], three[2], three[3]
								table.insert(faces, {
									corner(i + ci[p], j + cj[p]),
									corner(i + ci[q], j + cj[q]),
									corner(i + ci[r], j + cj[r]),
								})
							end
						elseif many > 0 then
							local k, l, m = three[first], three[first % 3 + 1], three[(first + 1) % 3 + 1]
							local last, next_ = if many == 2 then l else k, if many == 2 then m else l
							local back = cut(i + ci[m], j + cj[m], i + ci[k], j + cj[k])
							local out = cut(i + ci[last], j + cj[last], i + ci[next_], j + cj[next_])
							local mid = between(out, back, east_, south_)
							if not silent then
								table.insert(ink, { out, back, mid })
							end
							if not bare then
								-- a fan from the bow of the curve: from there every corner is to be seen, whichever way it bends
								local one, from =
									corner(i + ci[k], j + cj[k]), if mid then mid.fill else back.fill
								if mid then
									table.insert(faces, { from, back.fill, one })
								end
								if many == 2 then
									local two = corner(i + ci[l], j + cj[l])
									table.insert(faces, { from, one, two })
									one = two
								end
								table.insert(faces, { from, one, out.fill })
							end
						end
					end
				end
			end
			if i % 4 == 3 then
				pause()
			end
		end
		if key > FOAM then
			for i = 0, CELLS - 1 do
				for j = 0, CELLS - 1 do
					local at = i * W + j + 1
					local a, b = (x0 + i * STUD) // STUD, (z0 + j * STUD) // STUD
					if
						values[at] > OUT
						and values[at + W + 1] > OUT
						and (a * 73856093 + b * 19349663 + a * b) % SPARSE == 0
						and (a + b) % 2 == key % 2
					then
						wave(i * STUD, j * STUD, a, b)
					end
				end
			end
		end
		local after, before = {}, {} -- of a seam: what comes next, and does something come before
		for _, one in ink do
			local p, q, mid = one[1], one[2], one[3]
			if p.a and q.a then
				local from = p
				for _, to in { mid or q, if mid then q else nil } do
					table.insert(faces, { to.a, from.a, from.b })
					table.insert(faces, { to.a, from.b, to.b })
					from = to
				end
			elseif p.one and q.one and p.one.dashed then
				after[p], before[q] = one, true
			end
		end
		local function sew(first: any)
			local points, at = { first }, first
			while after[at] do
				local one = after[at]
				after[at] = nil
				if one[3] then
					table.insert(points, one[3])
				end
				table.insert(points, one[2])
				at = one[2]
			end
			stitch(points)
		end
		for p in table.clone(after) do
			if not before[p] then
				sew(p)
			end
		end
		pause()
		for p in table.clone(after) do -- and the rings
			if after[p] then
				sew(p)
			end
		end
		pause()
	end
	places, normals, paints, faces = main[1], main[2], main[3], main[4]
	local tile: any = { places = places, normals = normals, paints = paints, faces = faces }
	for i = #foam, 1, -1 do
		if #foam[i].faces == 0 then
			table.remove(foam, i)
		end
	end
	for _, it in { tile, sewn, table.unpack(foam) } do
		local lx, ly, lz, hx, hy, hz = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
		for i, p in it.places do
			lx, ly, lz = min(lx, p.X), min(ly, p.Y), min(lz, p.Z)
			hx, hy, hz = max(hx, p.X), max(hy, p.Y), max(hz, p.Z)
			if i % 1500 == 0 then
				pause()
			end
		end
		it.low, it.high = Vector3.new(lx, ly, lz), Vector3.new(hx, hy, hz)
	end
	tile.sewn = if knots > 0 then sewn else nil
	tile.foam = if #foam > 0 then foam else nil
	if #faces == 0 and not tile.sewn and not tile.foam then
		return nil
	end
	return tile
end

return Drawn
