--!strict
--[[
	Solids: what a body bumps into. Slices the real meshes of the kit into upright drums and boxes and writes them to
	systems/mount/src/shared/Shapes.luau, one short line for each recipe.

		lune run labs/body/solids -- --of WorldToon toon/      only these are made anew, the rest of the file stays
		lune run labs/body/solids -- --missing                 what stands in a land and has no line yet

	A line: "high foot x0 x1 z0 z1 | y0 y1 x z hx hz round ; ... | map", in studs of the recipe.
	  shapes   eight slices from bottom to top, y from the foot; what does not touch in a slice becomes a shape of its own (the
	           legs of a table), slices on top of each other that are nearly the same become one. round 1 = ellipse, 0 = box
	  map      how high the top is on 16 x 16 squares between x0..x1 and z0..z1, row by row along z, one letter a square:
	           "#" = nothing there, else (letter - 36) / 88 of the height. Backslash and quote are never used
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Loader = require("../../scripts/runtime/Loader")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)

local OUT = "systems/mount/src/shared/Shapes.luau"
local SLICES, CELLS = 8, 26 -- slices from bottom to top, squares along the longer side of the floor plan
local MAP, FIRST, LEVELS = 16, 36, 88
local THIN = 0.05 -- of the thing's width: a shape narrower than this is a twig nobody bumps into

local wanted, systems = {}, nil :: any
local missing: { [string]: boolean } = {}
for i, arg in process.args do
	if arg == "--of" then
		local one = Loader.game:GetService("ReplicatedStorage").Systems[process.args[i + 1]]
		systems = {
			GetChildren = function()
				return { one }
			end,
		}
	elseif arg == "--missing" then
		local Shapes, Things = Loader.get("Systems.Mount.Shapes"), Loader.get("Systems.Land.Things")
		for _, land in Loader.get("Content.Lands").List do
			for _, row in Things.of(land.id) do
				if not Shapes[row.recipe] then
					missing[row.recipe] = true
				end
			end
		end
	elseif arg ~= "--" and process.args[i - 1] ~= "--of" then
		table.insert(wanted, arg)
	end
end

local Recipes = Loader.get("Packages.Craft.Recipes")
local list = Recipes.collect(systems or Loader.game:GetService("ReplicatedStorage").Systems)

-- Which squares of which slice the skin of the thing touches: every triangle is walked in steps of half a square.
local function squares(result: any): ({ { [number]: true } }, any)
	local low, high = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
	for _, piece in result.pieces do
		local s = piece.shape
		for axis, values in { s.x, s.y, s.z } do
			for _, value in values do
				low[axis], high[axis] = math.min(low[axis], value), math.max(high[axis], value)
			end
		end
	end
	local cell = math.max(high[1] - low[1], high[3] - low[3]) / CELLS + 1e-6
	local layer = (high[2] - low[2]) / SLICES + 1e-6
	local mapx, mapz = MAP / (high[1] - low[1] + 1e-6) * cell, MAP / (high[3] - low[3] + 1e-6) * cell
	local out, map = table.create(SLICES), table.create(MAP * MAP, -1)
	for i = 1, SLICES do
		out[i] = {}
	end
	for _, piece in result.pieces do
		local sx, sy, sz, f = piece.shape.x, piece.shape.y, piece.shape.z, piece.shape.f
		for t = 1, #f, 3 do
			local a, b, c = f[t], f[t + 1], f[t + 2]
			-- in squares and slices from the corner
			local ax, ay, az = (sx[a] - low[1]) / cell, (sy[a] - low[2]) / layer, (sz[a] - low[3]) / cell
			local bx, by, bz = (sx[b] - sx[a]) / cell, (sy[b] - sy[a]) / layer, (sz[b] - sz[a]) / cell
			local cx, cy, cz = (sx[c] - sx[a]) / cell, (sy[c] - sy[a]) / layer, (sz[c] - sz[a]) / cell
			local long =
				math.max(math.abs(bx), math.abs(by), math.abs(bz), math.abs(cx), math.abs(cy), math.abs(cz))
			local n = math.max(1, math.ceil(long * 2))
			for i = 0, n do
				for j = 0, n - i do
					local u, v = i / n, j / n
					local x, y, z = ax + bx * u + cx * v, ay + by * u + cy * v, az + bz * u + cz * v
					-- on the rim it can be a hair below 0: that would be a square 1300 studs away
					out[math.clamp(y // 1 + 1, 1, SLICES)][math.max(x // 1, 0) * 100 + math.max(z // 1, 0)] =
						true
					local at = math.clamp(z * mapz // 1, 0, MAP - 1) * MAP
						+ math.clamp(x * mapx // 1, 0, MAP - 1)
						+ 1
					map[at] = math.max(map[at], y / SLICES)
				end
			end
		end
	end
	return out, { low = low, high = high, cell = cell, map = map }
end

-- The islands of one slice.
local function islands(slice: { [number]: true }, box: any): { any }
	local out, seen = {}, {}
	for start in slice do
		if seen[start] then
			continue
		end
		seen[start] = true
		local open, mine = { start }, {}
		while #open > 0 do
			local at = table.remove(open) :: number
			table.insert(mine, at)
			for dx = -1, 1 do
				for dz = -1, 1 do
					local next = at + dx * 100 + dz
					if slice[next] and not seen[next] then
						seen[next] = true
						table.insert(open, next)
					end
				end
			end
		end
		local x0, x1, z0, z1 = 99, 0, 99, 0
		for _, at in mine do
			x0, x1 = math.min(x0, at // 100), math.max(x1, at // 100 + 1)
			z0, z1 = math.min(z0, at % 100), math.max(z1, at % 100 + 1)
		end
		-- a square is half full at the rim, so a third of one goes off each side
		local x, z = (x0 + x1) / 2, (z0 + z1) / 2
		local hx, hz = math.max((x1 - x0) / 2 - 0.33, 0.3), math.max((z1 - z0) / 2 - 0.33, 0.3)
		if math.max(hx, hz) < THIN * CELLS then
			continue
		end
		local corners = 0
		for _, at in mine do
			local u, v = (at // 100 + 0.5 - x) / hx, (at % 100 + 0.5 - z) / hz
			if u * u + v * v > 1.35 then
				corners += 1
			end
		end
		table.insert(out, {
			x = box.low[1] + x * box.cell,
			z = box.low[3] + z * box.cell,
			hx = hx * box.cell,
			hz = hz * box.cell,
			round = corners < 5,
		})
	end
	return out
end

local function shapes(result: any): (string, number)
	local slices, box = squares(result)
	local foot, high = box.low[2], box.high[2] - box.low[2]
	local wide = math.max(box.high[1] - box.low[1], box.high[3] - box.low[3])
	local rows: { any }, open: { any } = {}, {}
	for i, slice in slices do
		local now = {}
		for _, one in islands(slice, box) do
			local same = nil
			for _, was in open do
				local near = 0.07 * wide
				if
					was.round == one.round
					and math.abs(was.x - one.x) < near
					and math.abs(was.z - one.z) < near
					and math.abs(was.hx - one.hx) < near
					and math.abs(was.hz - one.hz) < near
				then
					same = was
				end
			end
			if same then
				same.y1 = i / SLICES * high
				same.hx, same.hz = math.max(same.hx, one.hx), math.max(same.hz, one.hz)
				table.insert(now, same)
			else
				local row = one :: any
				row.y0, row.y1 = (i - 1) / SLICES * high, i / SLICES * high
				table.insert(rows, row)
				table.insert(now, row)
			end
		end
		open = now
	end
	local parts = {}
	local function short(value: number): string
		return (string.format("%.2f", value):gsub("%.?0+$", ""):gsub("^%-0$", "0"))
	end
	for _, row in rows do
		table.insert(
			parts,
			table.concat({
				short(row.y0),
				short(row.y1),
				short(row.x),
				short(row.z),
				short(row.hx),
				short(row.hz),
				if row.round then "1" else "0",
			}, " ")
		)
	end
	local letters = table.create(MAP * MAP)
	for i, share in box.map do
		local code = if share < 0
			then FIRST - 1
			else FIRST + math.clamp(math.floor(share * LEVELS + 0.5), 0, LEVELS)
		-- the letter after a backslash stands for it, a hair higher
		letters[i] = string.char(if code == 92 then 93 else code)
	end
	local head = {
		short(high),
		short(foot),
		short(box.low[1]),
		short(box.high[1]),
		short(box.low[3]),
		short(box.high[3]),
	}
	return `{table.concat(head, " ")}|{table.concat(parts, ";")}|{table.concat(letters)}`, #rows
end

local lines: { [string]: string } = {}
if fs.isFile(OUT) then
	for name, line in string.gmatch(fs.readFile(OUT), '%["([^"]+)"%] = "([^"]*)"') do
		lines[name] = line
	end
end
local count = 0
for _, entry in list do
	local mine = missing[entry.name] == true
	for _, word in wanted do
		mine = mine or string.find(entry.name, word, 1, true) == 1
	end
	if mine then
		local ok, result = pcall(Recipes.compute, entry)
		if ok then
			local line, rows = shapes(result)
			lines[entry.name] = line
			count += rows
			print(string.format("%-28s %2d shapes  %s", entry.name, rows, string.split(line, "|")[1]))
		else
			print("no shape for " .. entry.name .. ": " .. tostring(result))
		end
	end
end
local names = {}
for name in lines do
	table.insert(names, name)
end
table.sort(names)
local out = {
	"--!strict",
	"-- Generated by labs/body/solids.luau from the meshes of the kit. Do not edit; what a line says stands there.",
	"return {",
}
for _, name in names do
	table.insert(out, string.format('\t["%s"] = "%s",', name, lines[name]))
end
table.insert(out, "} :: { [string]: string }")
fs.writeFile(OUT, table.concat(out, "\n") .. "\n")
print(#names .. " things, " .. count .. " shapes made")
