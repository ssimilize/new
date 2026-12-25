-- One thing of Plush from all sides, written down for the painter of systems/land/tools/glance (no engine, no slot):
--   lune run labs/plush/thing plush/headboard <dir>/build/labs/glance.json, then in <dir>: python .../glance.py x --keep --out x.jpg
local fs, process, serde = require("@lune/fs"), require("@lune/process"), require("@lune/serde")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Recipes = Loader.get("Packages.Craft.Recipes")
local name, kit = process.args[1], {}
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	if entry.name == name then
		local pieces, result = {}, Recipes.compute(entry)
		print(name, result.triangles, "triangles", table.concat(Recipes.judge(result), "; "))
		for _, one in result.pieces do
			local s, c = one.shape, {}
			for i, k in s.c do
				c[i] = if type(k) == "number" then k else 0
			end
			table.insert(pieces, { x = s.x, y = s.y, z = s.z, f = s.f, c = c })
		end
		kit[name] = pieces
	end
end
local things = { { name, { 0, 200, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, 1, -1 } }
local function view(words, from, to)
	return { name = words, eye = from, to = to, fov = 60, things = things, ground = {}, tiles = {} }
end
fs.writeFile(
	process.args[2],
	serde.encode("json", {
		kit = kit,
		views = {
			view("front", { 60, 300, 260 }, { 0, 285, 0 }),
			view("front, close", { -50, 250, 95 }, { -10, 275, 0 }),
			view("back", { -60, 300, -260 }, { 0, 285, 0 }),
			view("back, close", { 45, 285, -110 }, { 0, 290, 0 }),
		},
	})
)
