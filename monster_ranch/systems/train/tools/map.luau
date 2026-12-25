--[[
	What a rail has to keep clear of, as numbers for map.py: lune run systems/train/tools/map -- toon build/labs/train_toon.json
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Lands = Loader.get("Content.Lands")
local Ground = Loader.get("Systems.Land.Ground")
local Spots = Loader.get("Systems.Land.Spots")
local Things = Loader.get("Systems.Land.Things")
local Tasks = Loader.get("Systems.Tasks.Config")

local args = {}
for _, arg in process.args do
	if arg ~= "--" then
		table.insert(args, arg)
	end
end
local land = Lands.ById[args[1] or "toon"]
local STEP = 5
local out: any = { step = STEP, over = {}, h = {}, road = {}, things = {}, spots = {}, tasks = {}, way = {} }
for z = -650, 650, STEP do
	for x = -650, 650, STEP do
		local h, road = Ground.Fine(land.x + x, land.z + z)
		table.insert(out.h, math.floor(h * 10) / 10)
		-- what lies there and is ridden over: the dog of Toon, a bridge, a bell
		table.insert(out.over, math.floor(Ground.Height(land.x + x, land.z + z) - h))
		table.insert(out.road, if road > 0.5 then 1 else 0)
	end
end
for _, row in Things.of(land.id) do
	if row.wide > 5 then
		table.insert(out.things, {
			key = row.key or "",
			recipe = row.recipe,
			x = row.x - land.x,
			z = row.z - land.z,
			wide = row.wide,
			tall = row.tall,
			natural = row.natural or -1,
		})
	end
end
for _, kind in
	{
		"home",
		"hill",
		"bed",
		"champion",
		"hole",
		"task",
		"square",
		"clear",
		"door",
		"gate",
		"seesaw",
		"bath",
		"print",
	}
do
	for _, spot in Spots.of(land.id, kind) do
		table.insert(
			out.spots,
			{
				kind = kind,
				id = spot.id or spot.name or "",
				x = spot.x - land.x,
				z = spot.z - land.z,
				r = spot.r or 6,
			}
		)
	end
end
for _, place in Tasks.PLACES[land.id] do
	table.insert(out.tasks, { id = place.id, kind = place.kind, x = place.x, z = place.z })
end
local ok, Way = pcall(Loader.get, "Systems.Train.Way")
if ok and Way.of(land.id) then
	local way = Way.of(land.id)
	for s = 0, way.long, 5 do
		local at = way:At(s)
		table.insert(out.way, { at.Position.X - land.x, at.Position.Y, at.Position.Z - land.z })
	end
end
fs.writeFile(args[2], serde.encode("json", out))
