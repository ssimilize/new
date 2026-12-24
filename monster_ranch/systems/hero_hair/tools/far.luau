--!native
--[[
	Every hairstyle as others see it from afar, from the front and from behind, all on one page: build/shots/<name>.png.
	  lune run systems/hero_hair/tools/far <name> [rosecoil,sunwave,...]
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local draw = require("./Draw")
local name, part = process.args[1] or "far_hair", process.args[2]
local W, H = 230, 250
local cells = {}
for _, file in fs.readDir("systems/hero_hair/src/shared/Wear/hair") do
	local id = string.gsub(file, "%.luau$", "")
	if part and not string.find("," .. part .. ",", "," .. id .. ",", 1, true) then
		continue
	end
	local hero = draw.hero(draw.look("style", { HH_STYLE = id, HH_BARE = "1" }), true)
	table.insert(cells, draw.frame(hero, draw.head(150), W, H))
	table.insert(cells, draw.frame(hero, draw.head(20), W, H))
	print(string.format("%d %s %d triangles", #cells / 2, id, hero.triangles))
end
draw.page(cells, 10, W, H, "build/shots/" .. name .. ".png")
print("done")
