-- Where is room for somebody as large as the sky? lune run labs/warm/map toon : tallest thing in each cell of 50 studs, water ~, ground height below
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Lands = Loader.get("Content.Lands")
local id = process.args[1] or "toon"
Lands.choose({ "toon", "plush", "jelly" })
local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
local land = Lands.ById[id]
local C = 50
local tall = {}
for _, row in Things.of(id) do
	local i, j = math.floor((row.x - land.x) / C), math.floor((row.z - land.z) / C)
	local k = i .. " " .. j
	tall[k] = math.max(tall[k] or 0, row.tall or 0)
end
local head = "      "
for i = -13, 12 do
	head ..= string.format("%5d", i * C)
end
print(head)
for j = -13, 12 do
	local a, b = string.format("%5d ", j * C), "      "
	for i = -13, 12 do
		local x, z = land.x + (i + 0.5) * C, land.z + (j + 0.5) * C
		local h = Ground.Floor(x, z)
		a ..= string.format("%5s", (h < 0 and "~" or "") .. math.floor(tall[i .. " " .. j] or 0))
		b ..= string.format("%5s", "." .. math.floor(h))
	end
	print(a)
	print(b)
end
if process.args[2] then
	local x, z, r = tonumber(process.args[2]), tonumber(process.args[3]), tonumber(process.args[4])
	for _, row in Things.of(id) do
		local dx, dz = row.x - land.x - x, row.z - land.z - z
		if dx * dx + dz * dz < r * r and (row.tall or 0) > 9 then
			print(
				row.recipe,
				math.floor(row.x - land.x),
				math.floor(row.z - land.z),
				math.floor(row.tall),
				row.key
			)
		end
	end
end
