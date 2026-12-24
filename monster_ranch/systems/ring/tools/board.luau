-- The signs of shared/Kit/Signs as numbers, for board.py: lune run systems/ring/tools/board <out.txt> [part of a name]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
local Storage = Loader.game:GetService("ReplicatedStorage")
Loader.get("Packages.Shape")
local Recipes = Loader.get("Packages.Craft.Recipes")
local one = Storage.Systems.Ring
local list = Recipes.collect({
	GetChildren = function()
		return { one }
	end,
})
local out = {}
local Toon = nil
for _, entry in list do
	if
		string.find(entry.name, "sign_") and (not process.args[2] or string.find(entry.name, process.args[2]))
	then
		Toon = Toon or Loader.get("Systems.HeroFx.Build.Toon")
		Toon.Fit = false
		local mesh = Recipes.compute(entry).pieces[1].shape
		table.insert(out, "@ " .. string.sub(entry.name, 11))
		for i = 1, #mesh.f do
			local n = mesh.f[i]
			table.insert(out, string.format("%.3f %.3f %.3f %d", mesh.x[n], mesh.y[n], mesh.z[n], mesh.c[i]))
		end
	end
end
fs.writeFile(process.args[1], table.concat(out, "\n"))
print(#out, "lines")
