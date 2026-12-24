-- Where in Toon Meadows is an empty, level piece of ground for the toy meadow (190 x 240 studs)?  lune run labs/body/free
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Ground = Loader.get("Systems.Land.Ground")
local Things = Loader.get("Systems.Land.Things")
local rows = Things.of("toon")
local list = {}
for x = -620, 430, 30 do
	for z = -620, 380, 30 do
		local low, high = math.huge, -math.huge
		for i = 0, 6 do
			for j = 0, 8 do
				local y = Ground.Height(x + i * 31, z + j * 30)
				low, high = math.min(low, y), math.max(high, y)
			end
		end
		if high - low < 14 and low > 0.5 then
			local n = 0
			for _, row in rows do
				if
					row.x > x - 8
					and row.x < x + 198
					and row.z > z - 8
					and row.z < z + 248
					and (row.wide or 0) * (row.scale or 1) > 3
				then
					n += 1
				end
			end
			table.insert(list, { x = x, z = z, n = n, by = high - low })
		end
	end
end
table.sort(list, function(a, b)
	return a.n * 3 + a.by < b.n * 3 + b.by
end)
for i = 1, math.min(#list, 8) do
	local one = list[i]
	print(string.format("%d,%d  things %d  uneven %.1f", one.x, one.z, one.n, one.by))
end
