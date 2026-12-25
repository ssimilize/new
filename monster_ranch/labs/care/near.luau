-- What of the land stands round the chosen places, and the ground under them: lune run labs/care/near
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Config = Loader.get("Systems.Hills.Config")
local Ground, Things = Loader.get("Systems.Land.Ground"), Loader.get("Systems.Land.Things")
local Lands = Loader.get("Content.Lands")
local P = {
	g_toon_1 = { 30, 220 },
	g_toon_2 = { 110, 120 },
	g_toon_3 = { -110, 90 },
	g_plush_1 = { 20, 210 },
	g_plush_2 = { 100, 170 },
	g_plush_3 = { -70, 110 },
	g_jelly_1 = { 40, 220 },
	g_jelly_2 = { 130, 110 },
	g_jelly_3 = { 40, 250 },
}
for _, row in Config.Rows do
	local x, z = P[row.key][1], P[row.key][2]
	local a = math.rad(row.turn)
	local wx, wz = row.x + x * math.cos(a) + z * math.sin(a), row.z - x * math.sin(a) + z * math.cos(a)
	local land = Lands.ById[row.land]
	print(
		string.format(
			"| %s | %d | %d | 75 | the pan or tub of care before %s | care |",
			row.land,
			wx - land.x,
			wz - land.z,
			row.name
		)
	)
	for _, one in Things.of(row.land) do
		local far = math.sqrt((one.x - wx) ^ 2 + (one.z - wz) ^ 2)
		if not one.on and far < 90 + (one.wide or 0) * one.scale / 2 then
			print(
				string.format(
					"   %s %s %d wide %.0f tall %.0f far %d (%d, %d)",
					one.key or "-",
					one.recipe,
					one.natural or -1,
					(one.wide or 0) * one.scale,
					(one.tall or 0) * one.scale,
					far,
					one.x - land.x,
					one.z - land.z
				)
			)
		end
	end
end
