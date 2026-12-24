-- Where a tailor's shop has room:   lune run systems/hero_studio/tools/place -- plush -480 322 13 [how far to look, 200]
--   dry, level, off the road, away from every spot of the land and from every thing in it; nearest first: x z (from the middle of the land),
--   world x z, rise, studs to the next road
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local args = {}
for _, a in process.args do
	if a ~= "--" then
		table.insert(args, a)
	end
end
local id, cx, cz, r, far =
	args[1], tonumber(args[2]), tonumber(args[3]), tonumber(args[4]), tonumber(args[5] or 200)
local Lands = Loader.get("Content.Lands")
Lands.choose()
local Ground = Loader.get("Systems.Land.Ground")
local Things = Loader.get("Systems.Land.Things")
local land = Lands.ById[id]
local found, others = {}, {}
for _, row in Things.of(id) do
	if row.wide > 7 and not row.up then
		table.insert(others, row) -- grass and pebbles make room (a "clear" spot of the land)
	end
end
for x = cx - far, cx + far, 4 do
	for z = cz - far, cz + far, 4 do
		local wx, wz = land.x + x, land.z + z
		if Things.free(id, wx, wz, r, others) then
			local low, high, bad, near = math.huge, -math.huge, false, 999
			for a = 0, 345, 15 do
				local dx, dz = math.cos(math.rad(a)), math.sin(math.rad(a))
				for _, k in { 0.5, 1 } do
					local h, road = Ground.Fine(wx + dx * r * k, wz + dz * r * k)
					bad = bad or h < 2 or road > 0
					low, high = math.min(low, h), math.max(high, h)
				end
				for d = r, r + 60, 4 do
					if d < near and Ground.Road(wx + dx * d, wz + dz * d) > 0.5 then
						near = d
					end
				end
			end
			if not bad and high - low < 2 and near < 60 then
				local away = math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2)
				table.insert(found, { away, x, z, wx, wz, high - low, near })
			end
		end
	end
end
table.sort(found, function(a, b)
	return a[1] < b[1]
end)
for i = 1, math.min(24, #found) do
	local f = found[i]
	print(
		string.format(
			"%3d away   %d %d   world %d %d   rise %.1f   road %d",
			f[1],
			f[2],
			f[3],
			f[4],
			f[5],
			f[6],
			f[7]
		)
	)
end
print(#found .. " possible")
