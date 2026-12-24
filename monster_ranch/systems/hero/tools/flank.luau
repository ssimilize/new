--!native
--!optimize 2
--[[
	Flank: where the fur of every monster is for a hero on her own feet beside it: three cuts through it, from her hands to her
	forehead (a mane hangs further forward than a leg stands). Of a house and a hill that is four paws, each a shape of its own. Measured on the
	triangles she is drawn with, so that a hand that strokes her lies in the fur and not beside it.

		lune run systems/hero/tools/flank [line ...] [--look]      writes core/client/Hero/Fur/flank.luau
		--look      prints the shapes, writes nothing

	Of each cut up to six shapes: its middle, and how far its skin is from there in 12 directions, from her nose round over her
	right. Fur.side reads them. Before a kitten she kneels, and the cuts are at its chin, its cheeks and its ears.
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Bodies = require("./bodies")
local Skin = require("./skin")

local FILE = "core/client/Hero/Fur/flank.luau"
local ROUND = 12
local MOST = 6 -- shapes
local TALL = { 2, 8, 26, 96 }
local HIGH = { { 0.7, 1.15, 1.6 }, { 3, 3.9, 4.8 }, { 3, 3.9, 4.8 }, { 3, 3.9, 4.8 } } -- studs over the ground
local FINE = 7000 -- steps to one body height
local BASE = 88
local CELLS = 72 -- of the cut, along its longer side
local LEAST = 0.06 -- of the largest shape: smaller ones are a claw, a feather

local lines, look = {}, false
for _, word in process.args do
	if word == "--look" then
		look = true
	else
		table.insert(lines, word)
	end
end
local all = #lines == 0
if all then
	lines = Bodies.lines()
end

-- Two characters a number, without quote and backslash.
local function letter(n: number): string
	local c = 35 + n
	return string.char(if c >= 92 then c + 1 else c)
end
local function code(r: number): string
	local n = math.clamp(math.floor(r * FINE + 0.5), 0, BASE * BASE - 1)
	return letter(n // BASE) .. letter(n % BASE)
end

-- The cut at height y: { ax, az, bx, bz, ... }
local function cut(tris: { number }, y: number): { number }
	local out = {}
	for t = 0, #tris - 9, 9 do
		local ay, by, cy = tris[t + 2] - y, tris[t + 5] - y, tris[t + 8] - y
		if (ay > 0 and by > 0 and cy > 0) or (ay <= 0 and by <= 0 and cy <= 0) then
			continue
		end
		local ax, az, bx, bz, cx, cz =
			tris[t + 1], tris[t + 3], tris[t + 4], tris[t + 6], tris[t + 7], tris[t + 9]
		if (ay > 0) ~= (by > 0) then
			local u = ay / (ay - by)
			table.insert(out, ax + (bx - ax) * u)
			table.insert(out, az + (bz - az) * u)
		end
		if (by > 0) ~= (cy > 0) then
			local u = by / (by - cy)
			table.insert(out, bx + (cx - bx) * u)
			table.insert(out, bz + (cz - bz) * u)
		end
		if (cy > 0) ~= (ay > 0) then
			local u = cy / (cy - ay)
			table.insert(out, cx + (ax - cx) * u)
			table.insert(out, cz + (az - cz) * u)
		end
	end
	return out
end

-- The shapes of a cut, the largest first: { x, z (their middle), cells, has = fn(x, z) -> is that place in it, or right beside it }
local function shapes(list: { number }): { any }
	if #list < 12 then
		return {}
	end
	local lx, hx, lz, hz = math.huge, -math.huge, math.huge, -math.huge
	for i = 1, #list, 2 do
		lx, hx = math.min(lx, list[i]), math.max(hx, list[i])
		lz, hz = math.min(lz, list[i + 1]), math.max(hz, list[i + 1])
	end
	local cell = math.max(hx - lx, hz - lz) / CELLS
	local wide, deep = math.ceil((hx - lx) / cell) + 3, math.ceil((hz - lz) / cell) + 3
	local grid = table.create(wide * deep, 0) -- 1 = skin, 2 = outside
	local function at(x: number, z: number): number
		return (math.floor((z - lz) / cell) + 1) * wide + math.floor((x - lx) / cell) + 2
	end
	for i = 1, #list, 4 do
		local ax, az, bx, bz = list[i], list[i + 1], list[i + 2], list[i + 3]
		local steps = math.ceil(math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2) / cell * 2) + 1
		for s = 0, steps do
			local u = s / steps
			grid[at(ax + (bx - ax) * u, az + (bz - az) * u)] = 1
		end
	end
	-- What the outside reaches is outside; everything else belongs to a shape.
	local stack = { 1 }
	grid[1] = 2
	while #stack > 0 do
		local n = table.remove(stack) :: number
		local column = (n - 1) % wide
		for _, way in { -1, 1, -wide, wide } do
			local m = n + way
			if
				(way == -1 and column == 0)
				or (way == 1 and column == wide - 1)
				or m < 1
				or m > wide * deep
			then
				continue
			end
			if grid[m] == 0 then
				grid[m] = 2
				table.insert(stack, m)
			end
		end
	end
	local owner = table.create(wide * deep, 0)
	local found = {}
	local function place(m: number): (number, number)
		return lx + ((m - 1) % wide - 0.5) * cell, lz + ((m - 1) // wide - 0.5) * cell
	end
	local serial = 0
	-- One shape out of its cells. Two paws that touch have their middle beside them: such a one is cut in two across its longer side.
	local function add(cells: { number }, again: number)
		serial += 1
		local id, sx, sz = serial, 0, 0
		for _, m in cells do
			owner[m] = id
			local x, z = place(m)
			sx += x
			sz += z
		end
		local x, z = sx / #cells, sz / #cells
		local has = function(px: number, pz: number): boolean
			local c, l = math.floor((px - lx) / cell) + 1, math.floor((pz - lz) / cell) + 1
			return c >= 0 and c < wide and l >= 0 and l < deep and owner[l * wide + c + 1] == id
		end
		if again > 0 and #cells > 40 then
			-- How much of it one does not see from its middle.
			local hidden, xx, zz, xz = 0, 0, 0, 0
			for _, m in cells do
				local px, pz = place(m)
				xx += (px - x) ^ 2
				zz += (pz - z) ^ 2
				xz += (px - x) * (pz - z)
				for step = 0, 5 do
					if not has(x + (px - x) * step / 6, z + (pz - z) * step / 6) then
						hidden += 1
						break
					end
				end
			end
			if hidden > #cells * 0.12 then
				local a = 0.5 * math.atan2(2 * xz, xx - zz)
				local dx, dz = math.cos(a), math.sin(a)
				local one, two = {}, {}
				for _, m in cells do
					local px, pz = place(m)
					table.insert(if (px - x) * dx + (pz - z) * dz > 0 then one else two, m)
				end
				add(one, again - 1)
				add(two, again - 1)
				return
			end
		end
		table.insert(found, { x = x, z = z, cells = #cells, has = has, cell = cell })
	end
	for n = 1, wide * deep do
		if grid[n] == 2 or owner[n] ~= 0 then
			continue
		end
		local cells = {}
		stack = { n }
		owner[n] = -1
		while #stack > 0 do
			local m = table.remove(stack) :: number
			local column, line = (m - 1) % wide, (m - 1) // wide
			table.insert(cells, m)
			for dz = -1, 1 do
				for dx = -1, 1 do
					local c, l = column + dx, line + dz
					if c >= 0 and c < wide and l >= 0 and l < deep then
						local o = l * wide + c + 1
						if grid[o] ~= 2 and owner[o] == 0 then
							owner[o] = -1
							table.insert(stack, o)
						end
					end
				end
			end
		end
		add(cells, 2)
	end
	table.sort(found, function(a, b)
		return a.cells > b.cells
	end)
	return found
end

-- From (x, z) along (dx, dz): the furthest skin of this shape; where it was cut in two its edge; 0 = nothing there.
local function reach(list: { number }, shape: any, x: number, z: number, dx: number, dz: number): number
	local far = 0
	for i = 1, #list, 4 do
		local ax, az, bx, bz = list[i] - x, list[i + 1] - z, list[i + 2] - x, list[i + 3] - z
		local sa, sb = ax * dz - az * dx, bx * dz - bz * dx
		if (sa > 0) ~= (sb > 0) then
			local u = sa / (sa - sb)
			local r = (ax + (bx - ax) * u) * dx + (az + (bz - az) * u) * dz
			if r > far and shape.has(x + dx * r, z + dz * r) then
				far = r
			end
		end
	end
	if far == 0 then
		for step = 1, CELLS do
			local r = step * shape.cell
			if shape.has(x + dx * r, z + dz * r) then
				far = r
			end
		end
	end
	return far
end

local found: { [string]: { string } } = {}
for _, line in lines do
	local forms = {}
	for form = 1, 4 do
		local stage = form
		while stage > 1 and not Bodies.rig(line, stage) do
			stage -= 1
		end
		local tris = Skin.of(line, stage, Bodies.rig(line, stage), form > 1)
		local text = {}
		for _, studs in HIGH[form] do
			local list = cut(tris, studs / TALL[form])
			local all_ = shapes(list)
			local count = 0
			for i, shape in all_ do
				if i > MOST or shape.cells < all_[1].cells * LEAST then
					break
				end
				count += 1
			end
			table.insert(text, letter(count))
			for i = 1, count do
				local shape, shown = all_[i], {}
				table.insert(text, code(shape.x + 0.55) .. code(shape.z + 0.55))
				for k = 0, ROUND - 1 do
					local a = k / ROUND * 2 * math.pi
					local far = reach(list, shape, shape.x, shape.z, math.sin(a), -math.cos(a))
					table.insert(text, code(far))
					table.insert(shown, string.format("%.1f", far * TALL[form]))
				end
				if look then
					print(
						string.format(
							"%s %d, %.1f up, at %.1f %.1f: %s",
							line,
							form,
							studs,
							shape.x * TALL[form],
							shape.z * TALL[form],
							table.concat(shown, " ")
						)
					)
				end
			end
		end
		forms[form] = table.concat(text)
	end
	found[line] = forms
end

if not look then
	if not all and fs.isFile(FILE) then
		for line, forms in require("../../../" .. string.gsub(FILE, "%.luau$", "")) :: any do
			if type(forms) == "table" then
				found[line] = found[line] or forms
			end
		end
	end
	local names = {}
	for line in found do
		table.insert(names, line)
	end
	table.sort(names)
	local rows = { "-- Generated by systems/hero/tools/flank.luau. Fur.side reads it.", "return {" }
	for _, line in names do
		table.insert(rows, "\t" .. line .. " = {")
		for _, text in found[line] do
			table.insert(rows, string.format('\t\t"%s",', text))
		end
		table.insert(rows, "\t},")
	end
	table.insert(rows, "}")
	fs.writeFile(FILE, table.concat(rows, "\n") .. "\n")
	print("wrote", FILE, #names, "lines")
end
