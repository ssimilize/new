-- The leaves of the beanstalk as the body sees them: how high each is, outwards from the stem.  lune run labs/body/leafs
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Things = Loader.get("Systems.Land.Things")
local Solids = Loader.get("Systems.Mount.Solids")
for index, row in Things.of("toon") do
	if string.find(row.recipe, "toon/leaf", 1, true) and (row.x + 380) ^ 2 + (row.z + 85) ^ 2 < 70 ^ 2 then
		local solids = Solids.new()
		local place = Things.place(row, 1)
		local _, yaw = place:ToOrientation()
		local shape = Solids.Shape(row.recipe)
		solids:Set(
			"a",
			row.recipe,
			place.X,
			place.Y + shape.foot * (row.scale or 1),
			place.Z,
			yaw,
			row.scale or 1,
			row
		)
		local dx, dz = place.X + 380, place.Z + 85
		local d = math.sqrt(dx * dx + dz * dz)
		local line = {}
		for out = 0, 88, 8 do
			local y = solids:Floor(-380 + dx / d * out, -85 + dz / d * out, 1e4, 2)
			table.insert(line, y and string.format("%3.0f", y) or "  .")
		end
		print(
			string.format(
				"%3d %s at %4.0f %4.0f %4.0f x%.1f  %.0f from the stem | %s",
				index,
				row.recipe,
				place.X,
				place.Y,
				place.Z,
				row.scale or 1,
				d,
				table.concat(line, " ")
			)
		)
	end
end
