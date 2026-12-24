-- Every cord that springs, let go by turning small at its end: how high and how far, with the true riding rules on flat ground.   lune run labs/plush/fling
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Motion, Config, Pull =
	Loader.get("Systems.Mount.Motion"), Loader.get("Systems.Plush.Config"), Loader.get("Systems.Plush.Pull")
local flat = {
	ground = function()
		return 0
	end,
}
for _, row in Config.Cords do
	if row.springs then
		local out = {}
		for was = 1, 3 do
			for size = 0, was - 1 do
				local reach = Pull.reach(row, Config.FORCE[was + 1])
				local up, along = Pull.fling(row, reach, Config.FORCE[was + 1], Config.FORCE[size + 1], size)
				if up then
					local t, g = 0, Loader.get("Systems.Mount.Config").GRAVITY
					t = 2 * up / g
					table.insert(
						out,
						string.format("%d>%d %.0f up %.0f far", was, size, up * up / 2 / g, along * t)
					)
				end
			end
		end
		print(row.id, table.concat(out, "   "))
	end
end
