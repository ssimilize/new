--[[ The painted picture of the clothes of a look, as the game lays it out:
	lune run systems/hero_wear/tools/sheet surge [sheet = cloth]      -> build/tailor/<look>/sheet.png ]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
local png = require("../../hero/tools/png")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local name, which = process.args[1] or "surge", process.args[2] or "cloth"
local look = table.clone(Loader.get("Systems.HeroWings.Palettes")[name])
look.pieces = {}
for _, folder in { "hero_wear" } do
	for _, slot in fs.readDir("systems/" .. folder .. "/src/shared/Wear") do
		for _, file in fs.readDir("systems/" .. folder .. "/src/shared/Wear/" .. slot) do
			local id = string.match(file, "^(%w+)%.luau$")
			local one = Loader.get("Systems.HeroWear.Wear." .. slot .. "." .. id)
			if one.set == name then
				table.insert(look.pieces, slot .. "/" .. id)
			end
		end
	end
end
local hero = Wear.dress(look, function(path)
	return Loader.get("Systems.HeroWear.Wear." .. string.gsub(path, "/", "."))
end)
for _, why in hero.failed or {} do
	print("FAILED " .. why)
end
local sheet = hero.sheets[which]
local pixels = sheet:Paint(function(value)
	return value // 65536 / 255, value // 256 % 256 / 255, value % 256 / 255
end, function() end)
local side = math.sqrt(buffer.len(pixels) / 4) // 1
fs.writeDir("build/tailor/" .. name)
png("build/tailor/" .. name .. "/sheet.png", pixels, side, side)
print(string.format("%s: %d pixels wide, %.0f a stud", which, side, sheet.scale))
