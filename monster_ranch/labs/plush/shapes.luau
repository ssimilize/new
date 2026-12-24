local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
local Solids, Config = Loader.get("Systems.Mount.Solids"), Loader.get("Systems.Plush.Config")
for index, row in Things.of("plush") do
	if
		string.find(row.recipe, "pal_")
		or string.find(row.recipe, "plush/foot")
		or string.find(row.recipe, "knitting")
		or string.find(row.recipe, "plush/needle")
		or row.recipe == "plush/bear"
	then
		local shape, place = Solids.Shape(row.recipe), Things.place(row, 1)
		local look = place.LookVector * -1
		print(
			row.recipe,
			string.format(
				"at %.0f %.0f %.0f over ground %.0f, +z looks %.1f %.1f, scale %s, solid %s",
				place.X - Config.LAND.x,
				place.Y,
				place.Z - Config.LAND.z,
				place.Y - Ground.Height(place.X, place.Z),
				look.X,
				look.Z,
				tostring(row.scale),
				tostring(shape ~= nil)
			)
		)
	end
end
local solids = Solids.new()
for _, row in Things.of("plush") do
	if row.recipe == "plush/foot" and row.z < Config.LAND.z then
		local shape, place = Solids.Shape(row.recipe), Things.place(row, 1)
		local _, yaw = place:ToOrientation()
		local thing = solids:Set("a", row.recipe, place.X, place.Y + shape.foot, place.Z, yaw, 1, row)
		print("soft", thing.soft, "deck", thing.deck, "yaw", yaw, "foot", thing.y)
		for x = 330, 480, 10 do
			local wx, wz = Config.at(x, -62)
			local a, _, hit = solids:Push(wx, wz, 1, thing.y + 25, thing.y + 28, 4)
			local top = solids:Floor(wx, wz, 200, 4)
			print(x, "push at 25 to", a - Config.LAND.x, hit ~= nil, "top", top)
		end
	end
end
