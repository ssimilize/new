--[[
	Paint that gets lost on the way: lune run systems/hero_wear/tools/lost [ids ...]   (without ids: every piece of clothes, hats, wings ...)

	What is painted on a piece (Cut in a painted slot) is a rule, asked for every pixel in the space the shape had then. `Shape:Add(shape, place)`
	moves the corners and leaves the rules behind: craters, glints and eyes are gone, no spec fails, and only a picture shows it. This names every
	line that does it. The way out: HeroHair.Build.Small.move(w, shape, place), or Small.join(into, shape, place) for a part of something larger, or `on` and `at`
	in w:Put. A piece that copies the rules by hand after the Add (berryberet, tapedfingers) is named too, and is right.
]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Shape = Loader.get("Packages.Shape")
local PALETTES = Loader.get("Systems.HeroWings.Palettes")
local SKIP = { "aura", "awakening", "entrance", "trail", "steps", "hair" }

local KNOW = { "move", "join", "at" }

local lost: { [string]: boolean } = {}
local add = Shape.Add
Shape.Add = function(self: any, other: any, ...: any): any
	if type(other) == "table" and other.rules and #other.rules > 0 then
		local from, line = debug.info(2, "sl")
		-- (The kit itself knows what it does: it hands the rules on.)
		if
			not string.find(from, "Packages.Wear", 1, true)
			and not string.find(from, "packages/Wear", 1, true)
		then
			local upper, above = debug.info(3, "sl")
			-- (Small.move, Small.join and Puff.at take them along.)
			if table.find(KNOW, debug.info(2, "n")) then
				return add(self, other, ...)
			end
			lost[string.format("%s:%d  (from %s:%d)", from, line, tostring(upper), above or 0)] = true
		end
	end
	return add(self, other, ...)
end

local count = 0
for _, folder in fs.readDir("systems") do
	local root = "systems/" .. folder .. "/src/shared/Wear"
	if string.sub(folder, 1, 4) ~= "hero" or not fs.isDir(root) then
		continue
	end
	local system = string.gsub("_" .. folder, "_(%l)", string.upper)
	for _, slot in fs.readDir(root) do
		if table.find(SKIP, slot) or not fs.isDir(root .. "/" .. slot) then
			continue
		end
		for _, file in fs.readDir(root .. "/" .. slot) do
			local id = string.match(file, "^(%w+)%.luau$")
			if not id or (#process.args > 0 and not table.find(process.args, id)) then
				continue
			end
			local good, piece = pcall(Loader.get, "Systems." .. system .. ".Wear." .. slot .. "." .. id)
			if not good then
				print("DOES NOT LOAD", id, piece)
				continue
			end
			local look = table.clone(PALETTES[piece.set] or PALETTES.stillwet)
			look.pieces = { slot .. "/" .. id }
			local fine, why = pcall(Wear.dress, look, function()
				return piece
			end, false)
			if not fine then
				print("FAILED", id, why)
			end
			count += 1
		end
	end
end
local list = {}
for text in lost do
	table.insert(list, text)
end
table.sort(list)
print(count .. " pieces, " .. #list .. " places where paint is left behind")
for _, text in list do
	print("  " .. text)
end
