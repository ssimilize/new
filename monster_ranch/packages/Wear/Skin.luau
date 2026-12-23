--!native
--!optimize 2
--[[
	Skin: an even net of triangles over a field (Field.luau), as a Shape. Surface nets: one vertex in every cell the
	surface passes, pulled exactly onto it, so the outline is round however few triangles there are. The normals come from
	the field itself and are smoother than any the triangles could give.

		Skin.over(field, { low x, y, z, high x, y, z }, cell, options) -> Shape
		    cell     studs between two vertices
		    colour   a number, or function(x, y, z, nx, ny, nz) -> number
		    crisp    degrees: edges sharper than this stay hard (cut hems, soles). Default none
		    even     rounds of evening out the triangles (default 2)
		    keep     function(x, y, z) -> boolean: false leaves the triangles there out (skin under a jacket)
		    rim      how much wider the net of its ink is (1)
		    net      with w.Skin: its share of `cell`, instead of what the hero says (Wear.NET near, more from afar)
]]

local Shape = require(script.Parent.Parent.Shape)

type Any = any
type Field = (number, number, number) -> number

local Skin = {}

local sqrt, abs, max = math.sqrt, math.abs, math.max

-- Cells are looked at in blocks of BLOCK: where the middle is farther from the surface than the block reaches, all of
-- it is skipped. Fields may be up to SLACK steeper or flatter than true distances.
local BLOCK = 4
local SLACK = 1.35

function Skin.over(field: Field, box: { number }, cell: number, options: Any): Any
	options = options or {}
	Shape.Rest()
	local lx, ly, lz = box[1] - cell, box[2] - cell, box[3] - cell
	local nx = math.ceil((box[4] - box[1]) / cell) + 3
	local ny = math.ceil((box[5] - box[2]) / cell) + 3
	local nz = math.ceil((box[6] - box[3]) / cell) + 3
	-- Corner (i, j, k) has the number i + (j + k * wy) * wx.
	local wx, wy = nx + 1, ny + 1
	local wxy = wx * wy
	local value: { [number]: number } = {}
	local cells: { number } = {}
	local reach = cell * BLOCK * 0.5 * sqrt(3) * SLACK
	local half = BLOCK * 0.5
	for bk = 0, nz - 1, BLOCK do
		for bj = 0, ny - 1, BLOCK do
			for bi = 0, nx - 1, BLOCK do
				local middle =
					field(lx + (bi + half) * cell, ly + (bj + half) * cell, lz + (bk + half) * cell)
				if abs(middle) > reach then
					continue
				end
				for k = bk, math.min(bk + BLOCK, nz) do
					for j = bj, math.min(bj + BLOCK, ny) do
						local row = (j + k * wy) * wx
						for i = bi, math.min(bi + BLOCK, nx) do
							if not value[row + i] then
								local v = field(lx + i * cell, ly + j * cell, lz + k * cell)
								value[row + i] = if v == 0 then 1e-9 else v
							end
						end
					end
				end
				for k = bk, math.min(bk + BLOCK, nz) - 1 do
					for j = bj, math.min(bj + BLOCK, ny) - 1 do
						for i = bi, math.min(bi + BLOCK, nx) - 1 do
							table.insert(cells, i + (j + k * wy) * wx)
						end
					end
				end
			end
		end
		Shape.Rest()
	end

	-- One vertex in every cell the surface passes: the middle of where it crosses the cell's edges.
	local corners = { 0, 1, wx, wx + 1, wxy, wxy + 1, wxy + wx, wxy + wx + 1 }
	-- stylua: ignore
	local EDGES = { 1, 2, 3, 4, 5, 6, 7, 8,  1, 3, 2, 4, 5, 7, 6, 8,  1, 5, 2, 6, 3, 7, 4, 8 }
	local CX, CY, CZ = { 0, 1, 0, 1, 0, 1, 0, 1 }, { 0, 0, 1, 1, 0, 0, 1, 1 }, { 0, 0, 0, 0, 1, 1, 1, 1 }
	local x, y, z = {}, {}, {}
	local of: { [number]: number } = {}
	local v = table.create(8, 0)
	local crossed: { number } = {}
	for _, at in cells do
		local inside = 0
		for c = 1, 8 do
			local here = value[at + corners[c]]
			v[c] = here
			if here < 0 then
				inside += 1
			end
		end
		if inside == 0 or inside == 8 then
			continue
		end
		local sx, sy, sz, many = 0, 0, 0, 0
		for e = 1, 24, 2 do
			local a, b = EDGES[e], EDGES[e + 1]
			local p, q = v[a], v[b]
			if (p < 0) ~= (q < 0) then
				local t = p / (p - q)
				sx += CX[a] + (CX[b] - CX[a]) * t
				sy += CY[a] + (CY[b] - CY[a]) * t
				sz += CZ[a] + (CZ[b] - CZ[a]) * t
				many += 1
			end
		end
		local i = at % wx
		local rest = at // wx
		local index = #x + 1
		x[index] = lx + (i + sx / many) * cell
		y[index] = ly + (rest % wy + sy / many) * cell
		z[index] = lz + (rest // wy + sz / many) * cell
		of[at] = index
		table.insert(crossed, at)
	end

	-- Every edge of the grid the surface crosses is the middle of four cells: a quad.
	local quads: { number } = {}
	for _, at in crossed do
		local here = value[at]
		local i, j, k = at % wx, at // wx % wy, at // wxy
		for axis = 1, 3 do
			local step = if axis == 1 then 1 elseif axis == 2 then wx else wxy
			local there = value[at + step]
			if (here < 0) ~= (there < 0) then
				local p = if axis == 1 then wx elseif axis == 2 then wxy else 1
				local q = if axis == 1 then wxy elseif axis == 2 then 1 else wx
				if
					(axis == 1 and (j == 0 or k == 0))
					or (axis == 2 and (k == 0 or i == 0))
					or (axis == 3 and (i == 0 or j == 0))
				then
					continue
				end
				local a, b, c, d = of[at], of[at - p], of[at - p - q], of[at - q]
				if a and b and c and d then
					local n = #quads
					if here < 0 then
						quads[n + 1], quads[n + 2], quads[n + 3], quads[n + 4] = a, b, c, d
					else
						quads[n + 1], quads[n + 2], quads[n + 3], quads[n + 4] = a, d, c, b
					end
				end
			end
		end
	end
	Shape.Rest()

	local count = #x
	local gx, gy, gz = table.create(count, 0), table.create(count, 0), table.create(count, 0)
	local e = cell * 0.12
	local function lean(n: number)
		local px, py, pz = x[n], y[n], z[n]
		-- Four samples at the corners of a tetrahedron.
		local a = field(px + e, py - e, pz - e)
		local b = field(px - e, py - e, pz + e)
		local c = field(px - e, py + e, pz - e)
		local d = field(px + e, py + e, pz + e)
		local ax, ay, az = a - b - c + d, -a - b + c + d, -a + b - c + d
		local size = sqrt(ax * ax + ay * ay + az * az)
		if size < 1e-9 then
			return 0, 1, 0, 1
		end
		return ax / size, ay / size, az / size, size / (4 * e)
	end
	local most = cell * 0.6
	local function onto(rounds: number)
		for n = 1, count do
			if n % 64 == 0 then
				Shape.Rest()
			end
			for _ = 1, rounds do
				local far = field(x[n], y[n], z[n])
				if abs(far) < 1e-4 then
					break
				end
				local ax, ay, az, slope = lean(n)
				local step = math.clamp(far / max(slope, 0.2), -most, most)
				x[n] -= ax * step
				y[n] -= ay * step
				z[n] -= az * step
			end
		end
	end
	onto(2)
	for _ = 1, options.even or 2 do
		-- Every vertex to the middle of its neighbours, along the surface only.
		local mx, my, mz, many =
			table.create(count, 0), table.create(count, 0), table.create(count, 0), table.create(count, 0)
		for q = 1, #quads, 4 do
			for s = 0, 3 do
				local a, b = quads[q + s], quads[q + (s + 1) % 4]
				mx[a] += x[b]
				my[a] += y[b]
				mz[a] += z[b]
				many[a] += 1
				mx[b] += x[a]
				my[b] += y[a]
				mz[b] += z[a]
				many[b] += 1
			end
		end
		for n = 1, count do
			if n % 64 == 0 then
				Shape.Rest()
			end
			if many[n] > 0 then
				local dx, dy, dz = mx[n] / many[n] - x[n], my[n] / many[n] - y[n], mz[n] / many[n] - z[n]
				local ax, ay, az = lean(n)
				local d = dx * ax + dy * ay + dz * az
				x[n] += (dx - ax * d) * 0.6
				y[n] += (dy - ay * d) * 0.6
				z[n] += (dz - az * d) * 0.6
			end
		end
		onto(1)
	end
	for n = 1, count do
		if n % 64 == 0 then
			Shape.Rest()
		end
		gx[n], gy[n], gz[n] = lean(n)
	end
	Shape.Rest()

	local out = Shape.new()
	out.x, out.y, out.z = x, y, z
	local crisp = options.crisp
	if not crisp then
		out.u, out.v, out.w = gx, gy, gz
	end
	local owner = out:Part("ball")
	local crease = if crisp then math.cos(math.rad(crisp)) else -1
	local colour = options.colour or 0xFFFFFF
	local fixed = if type(colour) == "function" then 0xFFFFFF else Shape.Colour.of(colour)
	local keep = options.keep
	for q = 1, #quads, 4 do
		local a, b, c, d = quads[q], quads[q + 1], quads[q + 2], quads[q + 3]
		if
			keep
			and not (
				keep(x[a], y[a], z[a])
				or keep(x[b], y[b], z[b])
				or keep(x[c], y[c], z[c])
				or keep(x[d], y[d], z[d])
			)
		then
			continue
		end
		out:Quad(a, b, c, d, fixed, crease, owner)
	end
	out:Touch()
	if type(colour) == "function" then
		out:Paint(function(px, py, pz, ax, ay, az)
			return colour(px, py, pz, ax, ay, az)
		end)
	end
	-- The ink around it: the same form a little larger. Its rim is the outline of the hero against the sky, so its net is as
	-- fine as that of the form.
	out._hull = function(line: number): Any
		return Skin.over(
			function(px: number, py: number, pz: number): number
				return field(px, py, pz) - line
			end,
			{ box[1] - line, box[2] - line, box[3] - line, box[4] + line, box[5] + line, box[6] + line },
			cell * (options.rim or 1),
			{ even = 1, keep = keep }
		)
	end
	return out
end

return Skin
