--!native
--[[ Paints every piece of a set by itself, without a picture, and says which one cannot be painted, near and far:
     python tools/slot.py view lune run systems/hero_wings/tools/paint firstcheese comet ...   (count and check only build the forms) ]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Palettes = Loader.get("Systems.HeroHair.Palettes")
local HOMES = { { "hero_wear", "HeroWear" }, { "hero_wings", "HeroWings" }, { "hero_hair", "HeroHair" } }
local bad = 0
for _, set in process.args do
	for _, home in HOMES do
		local folder = "systems/" .. home[1] .. "/src/shared/Wear"
		for _, slot in fs.readDir(folder) do
			for _, file in if fs.isDir(folder .. "/" .. slot) then fs.readDir(folder .. "/" .. slot) else {} do
				local id = string.gsub(file, "%.luau$", "")
				if not string.find(fs.readFile(folder .. "/" .. slot .. "/" .. file), 'set = "' .. set .. '"', 1, true) then
					continue
				end
				for _, far in { false, true } do
					local ok, why = pcall(function()
						local colours = Palettes[set] or Palettes.sets[set]
						local w = Wear.new(colours)
						if far then
							w:Far()
						end
						w:Make(Loader.get("Systems." .. home[2] .. ".Wear." .. slot .. "." .. id), { colours = colours })
						for _, sheet in w:Finish().sheets do
							sheet:Paint(function()
								return 0, 0, 0
							end, function() end)
						end
					end)
					bad += if ok then 0 else 1
					print(string.format("%-28s %-5s %s", slot .. "/" .. id, if far then "far" else "near", if ok then "ok" else tostring(why)))
				end
			end
		end
	end
end
print(if bad == 0 then "everything can be painted" else bad .. " FAILED")
