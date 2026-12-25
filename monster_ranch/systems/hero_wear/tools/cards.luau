--[[
	Every set as the game sews it three times: near, far, and "card" (far with the hair of the near one, for a small picture
	of her head). Names what fails; the specs sew only near and far. About a minute for all of them.
		lune run systems/hero_wear/tools/cards [sets]
]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
Loader.setGlobal("warn", function() end)
local Wear = Loader.get("Packages.Wear")
local PALETTES = Loader.get("Systems.HeroWings.Palettes")
local home, sets = {}, {}
for _, folder in fs.readDir("systems") do
	local root = "systems/" .. folder .. "/src/shared/Wear"
	if string.sub(folder, 1, 4) == "hero" and fs.isDir(root) then
		local system = string.gsub("_" .. folder, "_(%l)", string.upper)
		for _, slot in fs.readDir(root) do
			if table.find({ "aura", "awakening", "entrance", "trail", "steps" }, slot) then
				continue
			end
			for _, file in if fs.isDir(root .. "/" .. slot) then fs.readDir(root .. "/" .. slot) else {} do
				local id = string.match(file, "^(%w+)%.luau$")
				if id then
					local place = "Systems." .. system .. ".Wear." .. slot .. "." .. id
					home[slot .. "/" .. id] = place
					local set =
						string.match(fs.readFile(root .. "/" .. slot .. "/" .. file), '\n\tset = "(%w+)"')
					if set then
						sets[set] = sets[set] or {}
						table.insert(sets[set], slot .. "/" .. id)
					end
				end
			end
		end
	end
end
local names = {}
for name in sets do
	if #process.args == 0 or table.find(process.args, name) then
		table.insert(names, name)
	end
end
table.sort(names)
for _, name in names do
	local look = table.clone(PALETTES[name] or PALETTES.stillwet)
	look.pieces = sets[name]
	for _, far in { false, true, "card" } do
		local fine, hero = pcall(Wear.dress, look, function(path)
			return Loader.get(home[path])
		end, far)
		if not fine then
			print(name, far, "NO HERO: " .. tostring(hero))
		else
			for _, why in hero.failed or {} do
				print(name, far, "FAILED " .. why)
			end
		end
	end
end
print(#names .. " sets")
