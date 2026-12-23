--!native
--[[ What each part of a piece weighs: lune run systems/hero_wings/tools/parts wings/sleepyking [far] ]]
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear, Looks = Loader.get("Packages.Wear"), Loader.get("Systems.Hero.Looks")
local w = Wear.new(Looks.storm.colours)
if process.args[2] == "far" then
	w:Far()
end
w:Make(Loader.get("Systems.HeroWings.Wear." .. string.gsub(process.args[1], "/", ".")), Looks.storm)
local hero = w:Finish()
local sums, order = {}, {}
for _, one in hero.pieces do
	if not sums[one.name] then
		sums[one.name] = { 0, 0, 0 }
		table.insert(order, one.name)
	end
	local sum = sums[one.name]
	sum[1] += 1
	sum[2] += one.triangles
	sum[3] += one.ink
end
for _, name in order do
	print(string.format("%-12s x%d  %5d + %5d ink", name, sums[name][1], sums[name][2], sums[name][3]))
end
