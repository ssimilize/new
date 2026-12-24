--[[
	What pieces weigh alone, near and far, as the piece specs count it (triangles with ink), in a second:

		lune run systems/hero/tools/weigh hand            all pieces of a slot, the heaviest first
		lune run systems/hero/tools/weigh hand/comet more only this one, each of its parts
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Looks = Loader.get("Systems.Hero.Looks")

local want, more = process.args[1] or "hand", process.args[2] ~= nil
local slot, only = string.match(want, "^(%w+)/?(%w*)$")
local rows = {}
for _, system in fs.readDir("systems") do
	local home = "systems/" .. system .. "/src/shared/Wear/" .. slot
	if string.sub(system, 1, 4) ~= "hero" or not fs.isDir(home) then
		continue
	end
	local name = string.gsub("_" .. system, "_(%l)", string.upper)
	for _, file in fs.readDir(home) do
		local id = string.match(file, "^(%w+)%.luau$")
		if not id or (only ~= "" and id ~= only) then
			continue
		end
		local row = { id = id, parts = {} }
		for _, far in { false, true } do
			local w = Wear.new(Looks.storm.colours)
			w.flat = "cloth"
			if far then
				w:Far()
			end
			local good, why = pcall(function()
				w:Make(Loader.get("Systems." .. name .. ".Wear." .. slot .. "." .. id), Looks.storm)
				local sum = 0
				for _, own in w:Finish().pieces do
					sum += own.triangles + own.ink
					if not far then
						table.insert(row.parts, own)
					end
				end
				row[if far then "far" else "near"] = sum
			end)
			if not good then
				row.why = why
			end
		end
		table.insert(rows, row)
	end
end
table.sort(rows, function(a, b)
	return (a.near or 0) > (b.near or 0)
end)
for _, row in rows do
	print(
		string.format(
			"%-14s near %5d  far %5d  %s",
			row.id,
			row.near or 0,
			row.far or 0,
			tostring(row.why or "")
		)
	)
	if more then
		for _, own in row.parts do
			print(string.format("    %-12s %5d and ink %5d", tostring(own.name), own.triangles, own.ink))
		end
	end
end
