-- How high is the head of the bear, and does one who is set down on it (hug, the mother's nest) stay there?
--   lune run labs/plush/head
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
	end
end
local world = { ground = Ground.Height }
for _, name in { "Floor", "Push", "Roof" } do
	world[string.lower(name)] = function(...)
		return solids[name](solids, ...)
	end
end
local cx, cz = Config.at(424, 369)
local base = Ground.Height(cx, cz)
for z = 320, 410, 10 do
	local line = {}
	for x = 370, 480, 10 do
		local wx, wz = Config.at(x, z)
		local y = solids:Floor(wx, wz, 1e4, 4)
		table.insert(line, if y then string.format("%4.0f", y - base) else "   .")
	end
	print(string.format("z %d (x 370..480): %s", z, table.concat(line, " ")))
end
for _, at in { { 424, 369, 222, 0 }, { 419, 373, 222, 0 }, { 424, 369, 222, 1 }, { 424, 369, 222, 2 } } do
	local x, z = Config.at(at[1], at[2])
	local me = Motion.new(x, base + at[3], z, 0, at[4])
	me.law = Stuffs.ById.plush.move
	local story = {}
	for i = 1, 240 do
		Motion.step(me, { x = 0, z = 0, hold = false }, 1 / 60, world)
		if i % 40 == 0 then
			table.insert(
				story,
				string.format("%.0f,%.0f y %.0f", me.x - Config.LAND.x, me.z - Config.LAND.z, me.y - base)
			)
		end
	end
	print(string.format("size %d from %d,%d: %s", at[4], at[1], at[2], table.concat(story, "  ")))
end
-- The nest as the config has it: how far each thing that lies there is over the cloth of his head (0 = on it).
local N, HUG = Config.MOTHER.nest, Config.HUG
local function over(what, dx, dz, up)
	local wx, wz = Config.at(N.x + dx, N.z + dz)
	local foot = Ground.Height(Config.at(N.x, N.z))
	local y = solids:Floor(wx, wz, 1e4, 4)
	print(string.format("%s: %.1f over the cloth", what, foot + N.up + up - (y or 0)))
end
over("little one", 0, -3, 0)
for n = 1, 3 do
	over("rider " .. n, (n - 2) * 5, 4, 0)
end
for i = 1, 10 do
	local turn = i / 10 * 2 * math.pi
	over("cloud " .. i, math.sin(turn) * N.r, math.cos(turn) * N.r, -1.5)
end
local last = Config.MOTHER.road[#Config.MOTHER.road]
local dx, dz = N.x - last[1], N.z - last[2]
local long = math.sqrt(dx * dx + dz * dz)
over("mother", dx / long * N.r * 1.2, dz / long * N.r * 1.2, 0)
local hx, hz = Config.at(HUG.to.x, HUG.to.z)
print(
	string.format(
		"after the hug: %.1f over it",
		Ground.Height(hx, hz) + HUG.up - (solids:Floor(hx, hz, 1e4, 4) or 0)
	)
)
local Pals = Loader.get("Systems.Plush.Pals")
for i = 0, 10 do
	local t = HUG.lifts + (1 - HUG.lifts) * i / 10
	local x, up, z = Pals.hug(t)
	local wx, wz = Config.at(x, z)
	local y = solids:Floor(wx, wz, 1e4, 4)
	print(
		string.format(
			"hug %.2f: at %.0f, %.0f, %.0f up, the cloth at %.0f",
			t,
			x,
			z,
			up,
			(y or 0) - Ground.Height(hx, hz)
		)
	)
end
local LIFT = Config.LIFT
for _, d in { { 0, 0 }, { -10, 0 }, { 10, 0 }, { 0, -10 }, { 0, 10 } } do
	local lx, lz = Config.at(LIFT.to.x + d[1], LIFT.to.z + d[2])
	local y, on = solids:Floor(lx, lz, 1e4, 4)
	print(
		string.format(
			"cloud of the crane %d %d: she arrives %.1f, what is there %.1f %s",
			d[1],
			d[2],
			LIFT.up,
			(y or 0) - Ground.Height(Config.at(LIFT.to.x, LIFT.to.z)),
			on and on.recipe or "-"
		)
	)
end
