local fs = require("@lune/fs")
local process = require("@lune/process")
local root = string.gsub(process.cwd, "\\", "/")
root = string.gsub(root, "/$", "")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(root)
local Ground = Loader.get("Systems.Land.Ground")
local Things = Loader.get("Systems.Land.Things")
local Form = Loader.get("Systems.Hills.Form")
local Forms = Loader.get("Systems.Hills.Forms")
print("loaded")
local out = {}
for z = -340, 420, 5 do
	local line = {}
	for x = -340, 340, 5 do
		table.insert(line, string.format("%.1f", Ground.Floor(x, 1300 + z)))
	end
	table.insert(out, table.concat(line, ","))
end
fs.writeFile(process.args[1] .. "/h.csv", table.concat(out, "\n"))
for k, v in Things :: any do
	if type(v) == "function" then
		print(k)
	end
end
local rows = Things.rows and Things.rows("jelly") or Things.of and Things.of("jelly")
local list = {}
for _, r in rows or {} do
	local dx, dz = r.x, r.z - 1300
	if dx * dx + dz * dz < 340 * 340 or (math.abs(dx) < 340 and dz > 0 and dz < 420) then
		table.insert(
			list,
			string.format("%s,%.0f,%.0f,%.1f,%.1f,%.1f", r.recipe, dx, dz, r.wide or 0, r.tall or 0, r.y or 0)
		)
	end
end
fs.writeFile(process.args[1] .. "/t.csv", table.concat(list, "\n"))
