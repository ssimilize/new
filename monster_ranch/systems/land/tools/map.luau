--[[
	The Patchwork from straight above, without Studio: the same function that makes the terrain, painted with its colours.

		lune run systems/land/tools/map -- [toon | all] [studs a point] [out.ppm]      then: python tools/look.py out.ppm
]]
local fs = require("@lune/fs")
local process = require("@lune/process")

local Loader = require("../../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Lands = Loader.get("Content.Lands")
if table.find(process.args, "nine") then -- also those that are folded in this build
	Lands.choose()
end
local Ground = Loader.get("Systems.Land.Ground")
local Palette = Loader.get("Systems.Land.Palette")

local args = {}
for _, arg in process.args do
	if arg ~= "--" then
		table.insert(args, arg)
	end
end
local what, step = args[1] or "toon", tonumber(args[2]) or 2
local out = args[3] or "build/labs/map_" .. what .. ".ppm"
local x0, z0, size = -Lands.HALF - 90, -Lands.HALF - 90, 2 * Lands.HALF + 180
if Lands.ById[what] then
	size = Lands.SIDE + 160
	x0, z0 = Lands.ById[what].x - size / 2, Lands.ById[what].z - size / 2
end
local n = math.floor(size / step)

local began = os.clock()
local heights, roads = table.create(n * n), table.create(n * n)
for j = 0, n - 1 do
	for i = 0, n - 1 do
		local h, road = Ground.Fine(x0 + (i + 0.5) * step, z0 + (j + 0.5) * step)
		heights[j * n + i + 1], roads[j * n + i + 1] = h, road
	end
end
local spent = os.clock() - began

local picture = buffer.create(n * n * 3)
local low, high, steep = math.huge, -math.huge, 0
for j = 0, n - 1 do
	for i = 0, n - 1 do
		local at = j * n + i + 1
		local h = heights[at]
		local e, w = heights[j * n + math.min(i + 1, n - 1) + 1], heights[j * n + math.max(i - 1, 0) + 1]
		local s, u = heights[math.min(j + 1, n - 1) * n + i + 1], heights[math.max(j - 1, 0) * n + i + 1]
		local dx, dz = (e - w) / (2 * step), (s - u) / (2 * step)
		local slope = math.max(math.abs(dx), math.abs(dz))
		steep += if slope > 1.05 then 1 else 0
		low, high = math.min(low, h), math.max(high, h)
		local slot = Ground.Look(x0 + (i + 0.5) * step, z0 + (j + 0.5) * step, h, slope, roads[at])
		local colour = Palette.Slots[slot][3]
		-- light from the upper left; a thin line every ten studs of height
		local light = math.clamp(0.86 + (dx + dz) * 0.42 / math.sqrt(1 + dx * dx + dz * dz), 0.35, 1.25)
		if math.floor(h / 10) ~= math.floor(e / 10) or math.floor(h / 10) ~= math.floor(s / 10) then
			light *= 0.86
		end
		local r, g, b = colour.R * light, colour.G * light, colour.B * light
		if
			h < 0
			and math.max(math.abs(x0 + (i + 0.5) * step), math.abs(z0 + (j + 0.5) * step)) > Lands.HALF
		then
			r, g, b = 0.93, 0.95, 1 -- nothing: clouds
		elseif h < 0 then
			local deep = math.clamp(0.45 - h / 40, 0, 0.9)
			r, g, b = r + (0.1 - r) * deep, g + (0.45 - g) * deep, b + (0.8 - b) * deep
		end
		for k, value in { r, g, b } do
			buffer.writeu8(picture, (at - 1) * 3 + k - 1, math.clamp(math.floor(value * 255), 0, 255))
		end
	end
end
fs.writeFile(out, string.format("P6 %d %d 255\n", n, n) .. buffer.tostring(picture))
print(
	string.format(
		"%s: %d points, %.2f us each, height %.0f to %.0f, %.1f %% cliff -> %s",
		what,
		n * n,
		spent / (n * n) * 1e6,
		low,
		high,
		steep / (n * n) * 100,
		out
	)
)
