-- Rides every road of the lands on a horse (60 studs a second) and says where nothing new asks for attention:
--   lune run systems/land/tools/ride [land] [seconds, 6]
-- Something new: a thing as large as a house or larger, a place of the page, a hole, a champion, a task, a door, a bath that comes
-- within REACH of the rider for the first time on this ride. Prints the stretches longer than that: road, from x,z to x,z, seconds.
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Lands = Loader.get("Content.Lands")
Lands.choose() -- all nine, also those that are folded in this build
local Pages = Loader.get("Systems.Land.Pages")
local Spots = Loader.get("Systems.Land.Spots")
local Things = Loader.get("Systems.Land.Things")
local Words = Loader.get("Systems.Land.Words")
local SPEED, REACH, STEP = 60, 60, 6
local only, limit = process.args[1], tonumber(process.args[2]) or 6

for _, land in Lands.List do
	if only and only ~= "all" and only ~= land.id then
		continue
	end
	local calls = {}
	for _, row in Things.of(land.id) do
		local size = math.max(row.wide or 0, row.tall or 0)
		if
			not row.on
			and (size > 17 or (row.natural or 0) >= 2)
			and not row.float
			and (row.up or 0) < 120
		then
			table.insert(
				calls,
				{ x = row.x - land.x, z = row.z - land.z, r = REACH + math.min(size, 120) * 0.5 }
			)
		end
	end
	for _, kind in
		{ "bath", "hill", "print", "champion", "hole", "place", "task", "door", "gate", "seesaw", "square" }
	do
		for _, spot in Spots.of(land.id, kind) do
			table.insert(
				calls,
				{ x = spot.x - land.x, z = spot.z - land.z, r = REACH + math.min(spot.r or 0, 60) * 0.5 }
			)
		end
	end
	local long, out = 0, {}
	for _, road in Words.roads(Pages[land.id].roads) do
		local seen, quiet, start, last = {}, 0, nil, nil
		local function done(x: number, z: number)
			if quiet / SPEED > limit and start then
				table.insert(
					out,
					string.format(
						"%s %.0f,%.0f to %.0f,%.0f %.0f s",
						road.name,
						start[1],
						start[2],
						x,
						z,
						quiet / SPEED
					)
				)
			end
			quiet, start = 0, nil
		end
		local points = road.points
		for i = 1, #points - 1 do
			local a, b = points[i], points[i + 1]
			local far = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
			local steps = math.max(1, math.floor(far / STEP + 0.5))
			for k = 1, steps do
				local x, z = a[1] + (b[1] - a[1]) * k / steps, a[2] + (b[2] - a[2]) * k / steps
				long += far / steps
				quiet += far / steps
				start, last = start or { x, z }, { x, z }
				local new = false
				for n, call in calls do
					if not seen[n] and (call.x - x) ^ 2 + (call.z - z) ^ 2 < call.r * call.r then
						seen[n], new = true, true
					end
				end
				if new then
					done(x, z)
				end
			end
		end
		if last then
			done(last[1], last[2])
		end
	end
	print(
		string.format(
			"%-8s %.0f studs of road, %.0f s | %s",
			land.id,
			long,
			long / SPEED,
			if #out > 0 then table.concat(out, " | ") else "no stretch longer than " .. limit .. " s"
		)
	)
end
