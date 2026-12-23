--[[
	Plays the real servers and says when pieces are found: the first hour in one go, then a week.
		lune run systems/hero_studio/tools/pace -- hour       60 minutes in one go
		lune run systems/hero_studio/tools/pace -- week       20 minutes a day, seven days
	A third word is the seed.
]]
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
local MockAdapters = require("../../../scripts/runtime/MockAdapters")
local TestKernel = require("../../../scripts/runtime/TestKernel")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local warned = {}
Loader.setGlobal("warn", function(...)
	table.insert(warned, tostring((select(1, ...))))
end)

local args = process.args
local first = if args[1] == "--" then 2 else 1
local week, seed = args[first] == "week", tonumber(args[first + 1]) or 1

local t: any = {
	MockAdapters = MockAdapters,
	TestKernel = setmetatable({
		new = function(options)
			for _, name in { "decor", "hero_studio" } do
				table.insert(options.systems, name)
			end
			return TestKernel.new(options)
		end,
	}, { __index = TestKernel }),
	Package = function(name)
		return Loader.get("Packages." .. name)
	end,
	Content = function(name)
		return Loader.get("Content." .. name)
	end,
	Shared = function(system, module)
		return Loader.get("Systems." .. system .. "." .. module)
	end,
}
local Player = require("../../../core/tests/Player")(t)
local Rows = t.Shared("HeroStudio", "Rows")
local Rules = t.Shared("HeroStudio", "Rules")

local parcels, whole, flights = 0, {}, 0
Player.play({
	minutes = if week then 140 else 60,
	thumb = "USUAL",
	seed = seed,
	rejoin = if week then 20 else nil,
	away = if week then 86400 - 1200 else nil,
	row = function(row, run)
		flights += 1
		local save = run.h:Section(run.player, "HeroStudio")
		while #save.bag > 0 do
			local path = save.bag[1]
			local fine, answer = run.h:Invoke(run.player, "HeroStudio.Unpack")
			if not fine then
				if answer == "TooFast" then
					run.h:Advance(1)
					continue
				end
				error(answer)
			end
			parcels += 1
			print(
				string.format(
					"%s  flight %3d  parcel %2d  %s",
					if week then "day " .. (run.breaks + 1) else string.format("%4.1f min", row.at / 60),
					flights,
					parcels,
					path
				)
			)
		end
		for _, set in Rows.Sets do
			local found, all = Rules.set(save, set.id)
			if found == all and not whole[set.id] then
				whole[set.id] = true
				print("       the whole set: " .. set.name .. " (" .. all .. " pieces)")
			end
		end
	end,
})
print(flights .. " flights, " .. parcels .. " parcels; warnings " .. #warned)
