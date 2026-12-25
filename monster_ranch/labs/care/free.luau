-- The nine places of care in the world, beside the free ones the land has offered. lune run labs/care/free (needs nothing)
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Config, Site = Loader.get("Systems.Care.Config"), Loader.get("Systems.Care.Site")
local FREE = {
	toon = {
		{ 158, 7, 34 },
		{ 322, -167, 34 },
		{ -317, 469, 34 },
		{ -60, -260, 72 },
		{ 0, -72, 14 },
		{ -200, -430, 24 },
	},
	plush = {
		{ 325, 193, 34 },
		{ -276, -245, 34 },
		{ 407, -458, 34 },
		{ -200, -500, 72 },
		{ -30, -205, 14 },
		{ -70, 0, 24 },
	},
	jelly = { { -54, -364, 34 }, { 248, 354, 34 }, { 385, 205, 72 }, { 288, 30, 14 } },
}
local Lands = Loader.get("Content.Lands")
for key in Config.PLACE do
	local site = Site.of(key)
	local land = Lands.ById[site.row.land]
	local x, z = site.x - (land.x or 0), site.z - (land.z or 0)
	local best, at = math.huge, nil
	for _, one in FREE[site.row.land] do
		local d = math.sqrt((one[1] - x) ^ 2 + (one[2] - z) ^ 2)
		if d < best then
			best, at = d, one
		end
	end
	print(
		key,
		string.format("%.0f %.0f", x, z),
		"nearest free",
		at[1],
		at[2],
		"r",
		at[3],
		string.format("%.0f away", best)
	)
end
