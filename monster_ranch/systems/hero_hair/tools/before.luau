--!native
--[[
	Every head piece as it is now, one picture each in build/shots/<folder>: the pictures for "before and after".
	  lune run systems/hero_hair/tools/before <folder> [duskfall,sharkhood,...]
	hair: front, aside, behind, below, two moments of a run and of a dive; other pieces: front, aside, side, behind.
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local draw = require("./Draw")
local V3 = draw.V3
local folder, part = process.args[1] or "before", process.args[2]
local home = "build/shots/" .. folder
if not fs.isDir(home) then
	fs.writeDir(home)
end
local W, H = 420, 460
local RUN = { yaw = 122, at = V3.new(0, 3.3, 0), tall = 7.4 }
local FLY = { yaw = 25, up = -8, at = V3.new(0, 3.3, 0), tall = 8 }
local function with(base: any, more: any): any
	base = table.clone(base)
	for key, value in more do
		base[key] = value
	end
	return base
end
for _, slot in { "hair", "hat", "glasses", "halo", "horns", "ears", "mask" } do
	for _, file in fs.readDir("systems/hero_hair/src/shared/Wear/" .. slot) do
		local id = string.gsub(file, "%.luau$", "")
		if part and not string.find("," .. part .. ",", "," .. id .. ",", 1, true) then
			continue
		end
		local began = os.clock()
		local cells = {}
		local look = if slot == "hair"
			then draw.look("style", { HH_STYLE = id, HH_BARE = "1" })
			else draw.look("try", { HH_PIECE = slot .. "/" .. id, HH_HAIR = "hair/pilotmop" })
		local hero = draw.hero(look)
		for _, yaw in { 180, 145, 90, 0 } do
			table.insert(cells, draw.frame(hero, draw.head(yaw), W, H))
		end
		if slot == "hair" then
			table.insert(cells, draw.frame(hero, with(RUN, { pose = "run", after = 1.4 }), W, H))
			table.insert(cells, draw.frame(hero, with(FLY, { pose = "fly", after = 1.4, wind = V3.new(0, 0, 22) }), W, H))
			table.insert(cells, draw.frame(hero, with(RUN, { yaw = 105, pose = "dive", after = 1.4, wind = V3.new(0, 24, 0) }), W, H))
			table.insert(cells, draw.frame(hero, draw.head(180, { pose = "power", after = 1.4, lift = 1, tall = 5, at = V3.new(0, 4.6, 0) }), W, H))
		end
		draw.page(cells, 4, W, H, home .. "/" .. slot .. "_" .. id .. ".png")
		print(string.format("%s/%s %d triangles %.1f s", slot, id, hero.triangles, os.clock() - began))
	end
end
