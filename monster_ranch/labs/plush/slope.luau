-- What stands in the way of the great slope: ground and tops along z = 0, every 24 studs, 36 to both sides.   lune run labs/plush/slope
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
local Solids, Config = Loader.get("Systems.Mount.Solids"), Loader.get("Systems.Plush.Config")
local solids = Solids.new()
for index, row in Things.of("plush") do
	local shape = Solids.Shape(row.recipe)
	if shape then
		local place = Things.place(row, 1)
		local _, yaw = place:ToOrientation()
		local scale = row.scale or 1
		solids:Set("p" .. index, row.recipe, place.X, place.Y + shape.foot * scale, place.Z, yaw, scale, row)
	end
end
local line = {}
for x = -480, 700, 20 do
	local ground, top, what = -1e4, -1e4, "-"
	for z = -36, 36, 6 do
		local wx, wz = Config.at(x, z)
		ground = math.max(ground, Ground.Height(wx, wz))
		local high, thing = solids:Floor(wx, wz, 600, 4)
		if high and high > top then
			top, what = high, thing.recipe
		end
	end
	table.insert(
		line,
		string.format(
			"%d: %.0f%s",
			x,
			ground,
			if top > ground then string.format(" (%s %.0f)", what, top) else ""
		)
	)
end
print(table.concat(line, "\n"))
for _, x in { 400, 420, 430, 440, 450, 460 } do -- how far the sock hangs in
	local list = {}
	for z = -40, 44, 4 do
		local wx, wz = Config.at(x, z)
		local high = solids:Floor(wx, wz, 600, 4)
		if high and high > 40 then
			table.insert(list, z)
		end
	end
	print(x, table.concat(list, " "))
end
