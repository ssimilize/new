-- Does a rider of every size get along the open zip, on the true shapes?   lune run labs/plush/zipground
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
local Solids, Motion = Loader.get("Systems.Mount.Solids"), Loader.get("Systems.Mount.Motion")
local Stuffs, Config = Loader.get("Content.Stuffs"), Loader.get("Systems.Plush.Config")
local solids = Solids.new()
for index, row in Things.of("plush") do
	local shape = Solids.Shape(row.recipe)
	if shape and math.abs(row.pitch or 0) < 0.35 and math.abs(row.roll or 0) < 0.35 then
		local place = Things.place(row, 1)
		local _, yaw = place:ToOrientation()
		local scale = row.scale or 1
		solids:Set("p" .. index, row.recipe, place.X, place.Y + shape.foot * scale, place.Z, yaw, scale, row)
		if string.find(row.recipe, "belly") or string.find(row.recipe, "zip") then
			print(
				row.recipe,
				string.format(
					"%.0f %.0f turn %.0f",
					place.X - Config.LAND.x,
					place.Z - Config.LAND.z,
					math.deg(yaw)
				)
			)
		end
	end
end
local world = { ground = Ground.Height }
for _, name in { "Floor", "Push", "Roof" } do
	world[string.lower(name)] = function(...)
		return solids[name](solids, ...)
	end
end
-- from the grass before the east end, along the zip to the west; hops = the jump is tapped once a second
for _, from in { { -60, -9 }, { -94, -9 }, { -60, 12 }, { -100, -110 } } do
	for size = 0, 3 do
		for _, hops in { false, true } do
			local x, z = Config.at(from[1], from[2])
			local me = Motion.new(x, Ground.Height(x, z), z, 0, size)
			me.law = Stuffs.ById.ink.move
			local story = {}
			for i = 1, 60 * 5 do
				local gx, gz = Config.at(-250, -9)
				local dx, dz = gx - me.x, gz - me.z
				local d = math.max(1, math.sqrt(dx * dx + dz * dz))
				Motion.step(
					me,
					{ x = dx / d, z = dz / d, hold = hops and i % 60 < 20, press = hops and i % 60 == 1 },
					1 / 60,
					world
				)
				if i % 50 == 0 then
					table.insert(
						story,
						string.format(
							"%.0f,%.0f y%.0f",
							me.x - Config.LAND.x,
							me.z - Config.LAND.z,
							me.y - 78
						)
					)
				end
			end
			print(
				string.format(
					"from %d,%d size %d %s",
					from[1],
					from[2],
					size,
					if hops then "hops" else "walks"
				),
				table.concat(story, "  ")
			)
		end
	end
end
