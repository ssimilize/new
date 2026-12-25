-- How many triangles a thing of Plush has, piece by piece, and what the kit's own judge says: lune run labs/plush/count plush/headboard
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Recipes = Loader.get("Packages.Craft.Recipes")
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	if entry.name == process.args[1] then
		local result = Recipes.compute(entry)
		print(entry.name, result.triangles, "triangles", table.concat(Recipes.judge(result), "; "))
		for i, piece in result.pieces do
			print("  piece", i, piece.mesh.triangles, piece.material)
		end
	end
end
