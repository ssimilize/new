-- lune run systems/hero_hair/tools/outline [ids,...]: the outline of every head of hair from behind and from the side, 60 pixels tall, as text for outline.py
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local PALETTES = Loader.get("Systems.HeroWings.Palettes")
-- With "sets" instead of ids: whole outfits, hat, hair, clothes and wings together, as one meets them from behind.
local whole = process.args[1] == "sets"
local N = 60
local WIDE = if whole then 9 else 5.4
local TOP = if whole then 8 else 7.2
local only = if whole then process.args[2] else process.args[1]
local out = {}

-- The outline of these pieces, worn together: { place in the game, ... }.
local function measure(id: string, set: string, pieces: { any })
	local look = table.clone(PALETTES[set] or PALETTES.stillwet)
	look.pieces = {}
	for _, piece in pieces do
		table.insert(look.pieces, piece.slot .. "/" .. piece.id)
	end
	local w = Wear.new(look.colours, true)
	local masks = { buffer.create(N * N), buffer.create(N * N) }
	getmetatable(w).__index._add = function(_, shape: any, _: any, _: any, kind: any)
		if kind == "ink" then
			return
		end
		local x, y, z, f = shape.x, shape.y, shape.z, shape.f
		for m, u in { x, z } do
			local mask = masks[m]
			for i = 1, #f, 3 do
				local ax, ay = (u[f[i]] / WIDE + 0.5) * N, (TOP - y[f[i]]) / WIDE * N
				local bx, by = (u[f[i + 1]] / WIDE + 0.5) * N, (TOP - y[f[i + 1]]) / WIDE * N
				local cx, cy = (u[f[i + 2]] / WIDE + 0.5) * N, (TOP - y[f[i + 2]]) / WIDE * N
				local area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
				if area == 0 then
					continue
				end
				for py = math.max(0, math.floor(math.min(ay, by, cy))), math.min(N - 1, math.ceil(math.max(ay, by, cy))) do
					for px = math.max(0, math.floor(math.min(ax, bx, cx))), math.min(N - 1, math.ceil(math.max(ax, bx, cx))) do
						local qx, qy = px + 0.5, py + 0.5
						local e1 = ((bx - ax) * (qy - ay) - (by - ay) * (qx - ax)) / area
						local e2 = ((cx - bx) * (qy - by) - (cy - by) * (qx - bx)) / area
						local e3 = ((ax - cx) * (qy - cy) - (ay - cy) * (qx - cx)) / area
						if e1 >= -0.02 and e2 >= -0.02 and e3 >= -0.02 then
							buffer.writeu8(mask, py * N + px, 1)
						end
					end
				end
			end
		end
	end
	for _, piece in pieces do
		local good, why = pcall(function()
			w:Make(piece, look)
		end)
		if not good then
			print("FAILED", id, piece.slot, piece.id, why)
		end
	end
	local text = {}
	for m = 1, 2 do
		for i = 0, N * N - 1 do
			table.insert(text, tostring(buffer.readu8(masks[m], i)))
		end
	end
	table.insert(out, id .. " " .. set .. " " .. table.concat(text))
end

local ORDER = { "hat", "hair", "top", "bottom", "shoes", "gloves", "neck", "cape", "wings" }
local sets: { [string]: { any } } = {}
for _, folder in fs.readDir("systems") do
	local root = "systems/" .. folder .. "/src/shared/Wear"
	if string.sub(folder, 1, 4) ~= "hero" or not fs.isDir(root) then
		continue
	end
	local system = string.gsub("_" .. folder, "_(%l)", string.upper)
	for _, slot in if whole then ORDER else { "hair" } do
		for _, file in if fs.isDir(root .. "/" .. slot) then fs.readDir(root .. "/" .. slot) else {} do
			local id = string.match(file, "^(%w+)%.luau$")
			if
				not id
				or not whole and only and not string.find("," .. only .. ",", "," .. id .. ",", 1, true)
			then
				continue
			end
			local piece = Loader.get("Systems." .. system .. ".Wear." .. slot .. "." .. id)
			if not whole then
				measure(id, piece.set or "-", { piece })
			elseif
				piece.set and (not only or string.find("," .. only .. ",", "," .. piece.set .. ",", 1, true))
			then
				sets[piece.set] = sets[piece.set] or {}
				table.insert(sets[piece.set], piece)
			end
		end
	end
end
for set, pieces in sets do
	table.sort(pieces, function(a, b)
		return (table.find(ORDER, a.slot) or 0) < (table.find(ORDER, b.slot) or 0)
	end)
	measure(set, set, pieces)
end
fs.writeFile("build/hero_outline.txt", table.concat(out, "\n"))
print(#out .. if whole then " outfits" else " heads")
