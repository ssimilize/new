-- Is there something large on every horizon? lune run systems/land/tools/skyline [land] [nine]
-- From twelve places on the roads of each land, eye 9 studs up, in sixteen directions: how high the tallest thing between 220 and 1,800
-- studs stands over the horizon, in degrees (what is drawn at quality 2). Prints the share of directions with 3 degrees and more, and
-- the emptiest places with their empty directions (0 = east, 90 = south).
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Lands = Loader.get("Content.Lands")
if table.find(process.args, "nine") then -- also those that are folded in this build
	Lands.choose()
end
local Config = Loader.get("Systems.Land.Config")
local Dog = Loader.get("Systems.Land.Dog")
local Ground = Loader.get("Systems.Land.Ground")
local Pages = Loader.get("Systems.Land.Pages")
local Spots = Loader.get("Systems.Land.Spots")
local Things = Loader.get("Systems.Land.Things")
local Words = Loader.get("Systems.Land.Words")
local FROM, TO, WAYS, HIGH = 220, 1800, 16, 3
local all = {}
local function put(rows: { any })
	for _, row in rows do
		local size = math.max(row.wide or 0, row.tall or 0)
		if not row.on and size > 24 then
			local p = Things.place(row).Position
			local far = math.max(size * Config.REACH[2], Config.LEAST) * (if row.far then Config.FAR else 1)
			table.insert(
				all,
				{ x = p.X, z = p.Z, top = p.Y + row.foot + row.tall, half = row.wide / 2, far = far }
			)
		end
	end
end
put(Things.seams())
for _, land in Lands.List do
	put(Things.of(land.id))
	for _, hill in Spots.of(land.id, "hill") do
		table.insert(
			all,
			{ x = hill.x, z = hill.z, top = Ground.Floor(hill.x, hill.z) + 130, half = hill.r, far = 6000 }
		)
	end
end
for t = 0, 1, 0.05 do
	local x, _, z = Dog.skin(t, 0.5)
	table.insert(all, { x = x, z = z, top = 60, half = 40, far = 6000 })
end
for _, land in Lands.List do
	if not Lands.open(land.id) or Lands.ById[process.args[1] or ""] and process.args[1] ~= land.id then
		continue
	end
	local points = {}
	for _, road in Words.roads(Pages[land.id].roads) do
		for _, p in road.points do
			if math.max(math.abs(p[1]), math.abs(p[2])) < 620 then
				table.insert(points, p)
			end
		end
	end
	local good, total, poor = 0, 0, {}
	for i = 1, 12 do
		local p = points[math.floor((i - 0.5) / 12 * #points) + 1]
		local x, z = land.x + p[1], land.z + p[2]
		local eye = math.max(Ground.Height(x, z), 0) + 9
		local high = table.create(WAYS, 0)
		for _, one in all do
			local dx, dz = one.x - x, one.z - z
			local d = math.sqrt(dx * dx + dz * dz)
			if d > FROM and d < math.min(TO, one.far) then
				local angle = math.deg(math.atan2(dz, dx)) % 360
				local half = math.deg(math.atan2(one.half, d))
				local up = math.deg(math.atan2(one.top - eye, d))
				for w = 1, WAYS do
					local middle = (w - 0.5) * 360 / WAYS
					local off = math.abs((angle - middle + 180) % 360 - 180)
					if off < half + 180 / WAYS then
						high[w] = math.max(high[w], up)
					end
				end
			end
		end
		local empty = {}
		for w = 1, WAYS do
			total += 1
			if high[w] >= HIGH then
				good += 1
			else
				table.insert(empty, string.format("%d", (w - 0.5) * 360 / WAYS))
			end
		end
		if #empty > 3 then
			table.insert(poor, string.format("%.0f,%.0f (%s)", p[1], p[2], table.concat(empty, " ")))
		end
	end
	print(string.format("%-8s %3.0f %%  %s", land.id, good / total * 100, table.concat(poor, " | ")))
end
