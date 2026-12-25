-- Where the mouth of every giant is, in the frame of its place in the land (front +z), from its own head: lune run labs/care/mouths
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Recipes, Config, Forms =
	Loader.get("Packages.Craft.Recipes"),
	Loader.get("Systems.Hills.Config"),
	Loader.get("Systems.Hills.Forms")
local one = Loader.game:GetService("ReplicatedStorage").Systems.Hills
local list = Recipes.collect({
	GetChildren = function()
		return { one }
	end,
})
local Y = {
	bolster = 18,
	posy = 16.4,
	blot = 15.5,
	mizzle = 19,
	dowager = 18.4,
	pancake = 15,
	floe = 17,
	burble = 17,
	lamplight = 17,
}
for _, row in Config.Rows do
	for _, entry in list do
		if entry.name == row.land .. "/" .. row.form .. "_head" then
			local result = Recipes.compute(entry)
			local best
			for y = Y[row.form] - 4, Y[row.form] + 4, 2 do
				local z, nx, ny, nz = result.pieces[1].shape:Front(0, y)
				print(row.key, row.form, y, z and string.format("%.1f  n %.2f %.2f", z, ny, nz))
			end
			local x0, y0, z0, x1, y1, z1 = result.pieces[1].shape:Bounds()
			print(
				"   head",
				table.concat(Forms[row.form].head, " "),
				string.format("bounds y %.0f %.0f z %.0f %.0f x %.0f", y0, y1, z0, z1, x1)
			)
		end
	end
end
