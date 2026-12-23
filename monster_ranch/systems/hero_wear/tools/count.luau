--[[ Every part of the clothes of a look with its triangles: lune run systems/hero_wear/tools/count surge ]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local name = process.args[1] or "surge"
local look = table.clone(Loader.get("Systems.HeroWings.Palettes")[name])
look.pieces = {}
for _, slot in fs.readDir("systems/hero_wear/src/shared/Wear") do
	for _, file in fs.readDir("systems/hero_wear/src/shared/Wear/" .. slot) do
		local id = string.match(file, "^(%w+)%.luau$")
		if Loader.get("Systems.HeroWear.Wear." .. slot .. "." .. id).set == name then
			table.insert(look.pieces, slot .. "/" .. id)
		end
	end
end
local function of(path: string): any
	return Loader.get("Systems.HeroWear.Wear." .. string.gsub(path, "/", "."))
end
for _, far in { false, true } do
	local start = os.clock()
	local hero = Wear.dress(look, of, far)
	print(
		string.format(
			"%s: %d triangles, %.2f s",
			if far then "far" else "near",
			hero.triangles,
			os.clock() - start
		)
	)
	for _, why in hero.failed or {} do
		print("  FAILED " .. why)
	end
	local sums, order = {}, {}
	for _, one in hero.pieces do
		local key = tostring(one.piece) .. " " .. one.name
		if not sums[key] then
			sums[key] = { 0, 0 }
			table.insert(order, key)
		end
		sums[key][1] += one.triangles
		sums[key][2] += one.ink
	end
	for _, key in order do
		print(string.format("  %-34s %5d + %5d ink", key, sums[key][1], sums[key][2]))
	end
end
