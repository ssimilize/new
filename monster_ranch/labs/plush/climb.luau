-- How far does plush climb up her sole and up the three friends, from eight sides, with the true riding rules and shapes?
--   lune run labs/plush/climb            heights over the ground of the land there
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
local Solids, Motion = Loader.get("Systems.Mount.Solids"), Loader.get("Systems.Mount.Motion")
local Stuffs, Config = Loader.get("Content.Stuffs"), Loader.get("Systems.Plush.Config")
-- What is not in the generated file yet: build/plush/Shapes.luau, a copy with its line (labs/body/solids).
local Shapes, fs = Loader.get("Systems.Mount.Shapes"), require("@lune/fs")
for _, name in { "plush/scarf", "plush/plaster" } do
	if not Shapes[name] and fs.isFile("build/plush/Shapes.luau") then
		Shapes[name] = string.match(fs.readFile("build/plush/Shapes.luau"), '"' .. name .. '"%] = "([^"]*)"')
	end
end
local solids = Solids.new()
do
	local x, z = Config.at(330, -380)
	local shape = Solids.Shape("plush/scarf")
	solids:Set("scarf", "plush/scarf", x, Ground.Height(x, z) + shape.foot, z, math.pi, 1, nil)
end
for index, row in Things.of("plush") do
	local shape = Solids.Shape(row.recipe)
	if shape then
		local place = Things.place(row, 1)
		local _, yaw = place:ToOrientation()
		local scale = row.scale or 1
		solids:Set("p" .. index, row.recipe, place.X, place.Y + shape.foot * scale, place.Z, yaw, scale, row)
		if row.recipe == "plush/foot" and row.z < Config.LAND.z then
			local on = Solids.Shape("plush/plaster")
			solids:Set("plaster", "plush/plaster", place.X, place.Y + on.foot, place.Z, yaw, 1, nil)
		end
	end
end
local world = {
	ground = function(x, z)
		return Ground.Height(x, z)
	end,
}
for _, name in { "Floor", "Push", "Roof" } do
	world[string.lower(name)] = function(...)
		return solids[name](solids, ...)
	end
end
-- From `far` studs outside towards the middle, always on; says the way up as heights with what she is on.
local function climb(x, z, angle, far, size, seconds, stuff)
	local dx, dz = math.sin(angle), math.cos(angle)
	local sx, sz = Config.at(x - dx * far, z - dz * far)
	local gx, gz = Config.at(x, z)
	local base = world.ground(gx, gz)
	local me = Motion.new(sx, world.ground(sx, sz), sz, 0, size)
	me.law = Stuffs.ById[stuff or "plush"].move
	local top, when, story, on = 0, 0, {}, nil
	for i = 1, seconds * 60 do
		if process.args[1] == "trace" and i % 60 == 0 then
			print(
				string.format(
					"  %2d s  x %.1f z %.1f y %.0f%s",
					i / 60,
					me.x - gx,
					me.z - gz,
					me.y - base,
					if me.air then " air" else ""
				)
			)
		end
		local wx, wz = gx - me.x, gz - me.z
		local d = math.max(1, math.sqrt(wx * wx + wz * wz))
		for _, what in Motion.step(me, { x = wx / d, z = wz / d, hold = false }, 1 / 60, world) do
			local thing = type(what[2]) == "table" and what[2]
			if (what[1] == "climbs" or what[1] == "over") and #story < 9 then
				table.insert(
					story,
					string.format(
						"%s%s %.0f",
						what[1],
						if thing then " " .. string.gsub(thing.recipe, "plush/", "") else "",
						me.y - base
					)
				)
			end
		end
		if me.y - base > top + 0.5 then
			top, when = me.y - base, i / 60
		end
	end
	return top, when, table.concat(story, ", "), me.x - Config.LAND.x, me.z - Config.LAND.z
end
if process.args[1] == "near" then -- what is solid beside the scarf, from 180 up
	local x, z = Config.at(330, -294)
	for y = 180, 380, 10 do
		local list = {}
		solids:Near(x, z, 60, function(thing)
			if thing.y < y + 34 and thing.y + thing.tall > y + 24 then
				table.insert(list, thing.recipe)
			end
		end)
		local px, pz, hit, most = solids:Push(x, z, 1.5, y + 24, y + 28, 4)
		local roof, by = solids:Roof(x, z, 1.5, y + 24, 4)
		print(
			y,
			string.format("%.1f %.1f %.1f", px - x, pz - z, most),
			hit and hit.recipe or "-",
			"roof",
			roof - 24,
			by and by.recipe or "-",
			table.concat(list, " ")
		)
	end
	return
end
if process.args[1] == "round" then -- on which side does it hang best? The scarf hangs to +x before it is turned
	local x, z = Config.at(330, -380)
	local shape = Solids.Shape("plush/scarf")
	for turn = 0, 345, 15 do
		local yaw = math.rad(turn)
		solids:Set("scarf", "plush/scarf", x, Ground.Height(x, z) + shape.foot, z, yaw, 1, nil)
		local out = {}
		for size = 0, 2 do
			-- from where it hangs: +x turned by yaw is (cos, -sin); one runs the other way
			local top, when = climb(330, -380, math.atan2(-math.cos(yaw), math.sin(yaw)), 118, size, 45)
			table.insert(out, string.format("%3.0f in %2.0f s", top, when))
		end
		print(turn, table.concat(out, " | "))
	end
	return
end
if process.args[1] == "toe" then -- put down where the toe is, run up and down as the client spec does: where does she go?
	for _, spot in
		{
			{ 372, -62, 1 },
			{ 372, -92, 1 },
			{ Config.ById.line_spools.x, Config.ById.line_spools.z - 5, 1 },
			{ Config.ById.whisker.x, Config.ById.whisker.z, 1 },
		}
	do
		local x, z = Config.at(spot[1], spot[2])
		local me = Motion.new(x, world.ground(x, z), z, 0, spot[3])
		local line = {}
		for i = 1, 420 do
			local dx = if i % 60 < 30 then 1 else -1
			for _, what in
				Motion.step(me, { x = if i < 60 then 0 else dx, z = 0, hold = false }, 1 / 60, world)
			do
				table.insert(
					line,
					what[1] .. (type(what[2]) == "table" and what[2].recipe and " " .. what[2].recipe or "")
				)
			end
			if i % 60 == 0 then
				table.insert(
					line,
					string.format("[%.0f %.0f %.0f]", me.x - Config.LAND.x, me.y, me.z - Config.LAND.z)
				)
			end
		end
		print(spot[1], spot[2], table.concat(line, " "))
	end
	return
end
if process.args[1] == "sole" then -- the profile along x under and beside the foot, and who gets up from the east
	local _, z = Config.at(0, -62)
	for x = 340, 500, 8 do
		local wx = Config.at(x, 0)
		local top, thing = solids:Floor(wx, z, 400, 4)
		print(
			x,
			string.format("ground %.0f", Ground.Height(wx, z)),
			top and string.format("top %.0f %s", top, thing.recipe) or ""
		)
	end
	for size = 0, 2 do
		for _, dz in { -14, 0, 14 } do
			print(size, dz, climb(436, -62 + dz, -math.pi / 2, 50, size, 16))
		end
	end
	return
end
for _, spot in
	{
		{ "sole", 440, -62, 50, 14, { 0, 2, 4, 6 } },
		{ "scarf", 330, -380, 118, 70, { 2 } }, -- from the west, where it hangs
	}
do
	for size = 0, 2 do
		for _, side in spot[6] do
			local top, when, story, x, z = climb(spot[2], spot[3], side * math.pi / 4, spot[4], size, spot[5])
			print(
				string.format(
					"%s size %d from %3d: %3.0f high after %.0f s, ends %.0f %.0f  %s",
					spot[1],
					size,
					side * 45,
					top,
					when,
					x,
					z,
					story
				)
			)
		end
	end
end
