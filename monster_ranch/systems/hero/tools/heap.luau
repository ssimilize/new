--[[
	What of her stays in the Lua memory: the kit, the pieces a look asks for, and what a dressed hero leaves behind, in MB. Without
	pictures and meshes of the engine: buffers and tables of our own.

		lune run systems/hero/tools/heap [heroes] [pixels]        default 12 heroes thrown by the dice of users 1 to 12, 512
]]
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local fs = require("@lune/fs")

local function heap(): number
	local least = math.huge
	for _ = 1, 3 do
		local probe = setmetatable({}, { __mode = "k" })
		probe[{}] = true
		while next(probe) ~= nil do
			local _garbage = table.create(1000, 0)
			least = math.min(least, gcinfo())
		end
		least = math.min(least, gcinfo())
	end
	return least / 1024
end

local last = heap()
local function say(what: string)
	local now = heap()
	print(string.format("%-44s %+8.2f MB   %8.2f", what, now - last, now))
	last = now
end

local Wear = Loader.get("Packages.Wear")
say("the kit (packages/Wear)")
local Look = Loader.get("Systems.HeroStudio.Look")
say("the studio's looks")
local systems = {}
for _, folder in fs.readDir("systems") do
	if string.sub(folder, 1, 4) == "hero" and fs.isDir("systems/" .. folder .. "/src/shared/Wear") then
		table.insert(systems, folder)
	end
end
local function piece(path: string): any
	for _, system in systems do
		if fs.isFile("systems/" .. system .. "/src/shared/Wear/" .. path .. ".luau") then
			local name = string.gsub("_" .. system, "_(%l)", string.upper)
			return Loader.get("Systems." .. name .. ".Wear." .. string.gsub(path, "/", "."))
		end
	end
	error("no system hero* has a piece " .. path, 0)
end
local many, pixels = tonumber(process.args[1]) or 12, tonumber(process.args[2]) or 512
local keep = {}
for user = 1, many do
	local hero: any = Wear.dress(Look.dress(Look.born(user)), piece, user > 1, pixels)
	keep[user] = hero
	hero = nil
	if user <= 2 or user == many then
		say(
			if user == 1
				then "my hero, sewn and kept"
				elseif user == 2 then "one far hero, kept"
				else (many - 2) .. " more, kept"
		)
	end
end
table.clear(keep)
say("all of them let go")
