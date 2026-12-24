--!native
--[[
	Which colours her hand and her sleeve have (packages/Wear/Wrist), for one look or for the gloves and tops of the game.

		lune run systems/hero/tools/wrist <look of preview/looks>        lune run systems/hero/tools/wrist gloves | top | outer
]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
local Wear = Loader.get("Packages.Wear")
local Looks = Loader.get("Systems.Hero.Looks")

local places: { [string]: string } = {}
for _, system in fs.readDir("systems") do
	local base = "systems/" .. system .. "/src/shared/Wear"
	if string.sub(system, 1, 4) == "hero" and fs.isDir(base) then
		for _, slot in fs.readDir(base) do
			if not fs.isDir(base .. "/" .. slot) then
				continue
			end
			for _, file in fs.readDir(base .. "/" .. slot) do
				local id = string.match(file, "^(%w+)%.luau$")
				if id then
					places[slot .. "/" .. id] = "Systems."
						.. string.gsub(string.gsub("_" .. system, "_(%l)", string.upper), "_", "")
						.. ".Wear."
						.. slot
						.. "."
						.. id
				end
			end
		end
	end
end
local function find(path: string): any
	return Loader.get((assert(places[path], "no piece " .. path)))
end

local function say(name: string, look: any)
	local began = os.clock()
	local hero = Wear.dress(look, find, false, 64)
	local why = if #hero.failed > 0 then "  FAILED " .. hero.failed[1] else ""
	print(
		string.format(
			"%-24s hand %06X  sleeve %06X  %.2f s%s",
			name,
			hero.hands.hand,
			hero.hands.sleeve,
			os.clock() - began,
			why
		)
	)
end

local what = process.args[1] or "storm"
if Looks[what] then
	say(what, Looks[what])
else
	local list = {}
	for path in places do
		if string.match(path, "^%w+") == what then
			table.insert(list, path)
		end
	end
	table.sort(list)
	for n, path in list do
		if n > (tonumber(process.args[2]) or 99) then
			break
		end
		say(path, { colours = Looks.storm.colours, pieces = { path } })
	end
end
