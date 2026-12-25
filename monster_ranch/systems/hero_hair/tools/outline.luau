-- lune run systems/hero_hair/tools/outline [ids,...]: the outline of every head of hair from behind and from the side, 60 pixels tall, as text for outline.py
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local PALETTES = Loader.get("Systems.HeroWings.Palettes")
local N, WIDE = 60, 5.4
local only = process.args[1]
local out = {}
for _, folder in { "hero", "hero_hair" } do
	local root = "systems/" .. folder .. "/src/shared/Wear/hair"
	if not fs.isDir(root) then
		continue
	end
	local system = if folder == "hero" then "Hero" else "HeroHair"
	for _, file in fs.readDir(root) do
		local id = string.match(file, "^(%w+)%.luau$")
		if not id or only and not string.find("," .. only .. ",", "," .. id .. ",", 1, true) then
			continue
		end
		local piece = Loader.get("Systems." .. system .. ".Wear.hair." .. id)
		local look = table.clone(PALETTES[piece.set or "stillwet"] or PALETTES.stillwet)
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
					local ax, ay = (u[f[i]] / WIDE + 0.5) * N, (7.2 - y[f[i]]) / WIDE * N
					local bx, by = (u[f[i + 1]] / WIDE + 0.5) * N, (7.2 - y[f[i + 1]]) / WIDE * N
					local cx, cy = (u[f[i + 2]] / WIDE + 0.5) * N, (7.2 - y[f[i + 2]]) / WIDE * N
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
		local good, why = pcall(function()
			w:Make(piece, look)
		end)
		if not good then
			print("FAILED", id, why)
			continue
		end
		local text = {}
		for m = 1, 2 do
			for i = 0, N * N - 1 do
				table.insert(text, tostring(buffer.readu8(masks[m], i)))
			end
		end
		table.insert(out, id .. " " .. (piece.set or "-") .. " " .. table.concat(text))
	end
end
fs.writeFile("build/hero_outline.txt", table.concat(out, "\n"))
print(#out .. " heads")
