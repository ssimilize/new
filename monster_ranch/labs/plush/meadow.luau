-- Where the great slope ends: ground and solids of Toon around its last studs.   lune run labs/plush/meadow
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
local Config = Loader.get("Systems.Plush.Config")
for x = 640, 860, 20 do
	local list = {}
	for z = -40, 40, 20 do
		table.insert(list, string.format("%.0f", Ground.Height(Config.at(x, z))))
	end
	print(x, table.concat(list, " "))
end
for _, land in { "plush", "toon" } do
	for _, row in Things.of(land) do
		local x, z = row.x - Config.LAND.x, row.z - Config.LAND.z
		if x > 520 and x < 900 and math.abs(z) < 70 then
			print(
				land,
				row.recipe,
				math.floor(x),
				math.floor(z),
				"wide " .. tostring(row.wide and math.floor(row.wide)),
				"tall " .. tostring(row.tall and math.floor(row.tall))
			)
		end
	end
end
