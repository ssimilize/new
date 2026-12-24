-- lune run labs/openland/map [size] [seed]: height, zones and ways as a picture-less summary, and the speed of the numbers.
local luau, fs, process, roblox =
	require("@lune/luau"), require("@lune/fs"), require("@lune/process"), require("@lune/roblox")
local size, seed = tonumber(process.args[1]) or 2048, tonumber(process.args[2]) or 7
local env = setmetatable({ Color3 = roblox.Color3 }, { __index = getfenv() })
local Land = luau.load(
	luau.compile(fs.readFile("labs/openland/shared/Land.luau"), { optimizationLevel = 2 }),
	{ environment = { Color3 = roblox.Color3 }, codegenEnabled = true }
)()
local land = Land.new(size, seed)
local t, n, low, high, wet, steep, way = os.clock(), 0, 1e9, -1e9, 0, 0, 0
for x = -size / 2 + 8, size / 2 - 8, 8 do
	for z = -size / 2 + 8, size / 2 - 8, 8 do
		local h = land.Height(x, z)
		n += 1
		low, high = math.min(low, h), math.max(high, h)
		wet += if h < 0 then 1 else 0
		steep += if math.abs(land.Height(x + 4, z) - h) > 4.6 then 1 else 0
		way += if land.Path(x, z) > 0.5 then 1 else 0
	end
end
print(
	string.format(
		"%d columns, %.2f us each; height %.0f to %.0f; %.1f %% water, %.1f %% cliff, %.1f %% way",
		n,
		(os.clock() - t) / n / 2 * 1e6,
		low,
		high,
		wet / n * 100,
		steep / n * 100,
		way / n * 100
	)
)
local step = size / 64
for z = -size / 2 + step / 2, size / 2, step * 2 do
	local row = ""
	for x = -size / 2 + step / 2, size / 2, step do
		local h = land.Height(x, z)
		row ..= if land.Path(x, z) > 0.5
			then "+"
			elseif h < 0 then "~"
			else string.sub(" .:-=*#%@", math.clamp(h // 16 + 1, 1, 9), math.clamp(h // 16 + 1, 1, 9))
	end
	print(row)
end
print("middle", land.Height(0, 0))
