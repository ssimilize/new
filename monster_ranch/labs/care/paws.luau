-- Where the paws of the sleeping Hills lie, how high one stands on them, and the way up from the toe. lune run labs/care/paws
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Config = Loader.get("Systems.Hills.Config")
local Form, Forms = Loader.get("Systems.Hills.Form"), Loader.get("Systems.Hills.Forms")
local Site = Loader.get("Systems.Care.Site")
for _, row in Config.Rows do
	local form, site = Forms[row.form], Site.of(row.key)
	local tx, tz = Site.hill(site, site.x, site.z)
	print(
		row.key,
		row.form,
		"reach",
		form.reach,
		"tub",
		math.floor(tx),
		math.floor(tz),
		"grips",
		row.spots and #row.spots
	)
	for n, p in form.paws do
		local s = ""
		for d = -30, 50, 8 do
			s ..= string.format("%3.0f ", Form.feet(form, p[1], p[3] + d))
		end
		local w = ""
		for d = -30, 30, 10 do
			w ..= string.format("%3.0f ", Form.feet(form, p[1] + d, p[3]))
		end
		print(string.format("  paw%d %.0f %.0f %.0f along %s across %s", n, p[1], p[2], p[3], s, w))
	end
end
