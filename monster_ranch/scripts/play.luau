--[[
	Plays the core loop on the real servers and prints what happened, beside what the design promised.
		lune run scripts/play -- --minutes 10                     every flight in a table
		lune run scripts/play -- --minutes 240 --thumb GOOD --seed 2 --brief      beats only
		lune run scripts/play -- --minutes 10 --out previews/reports/core_loop.md
	--thumb NEW USUAL GOOD BEST NONE     --rejoin minutes between two breaks of an hour
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Loader = require("./runtime/Loader")
local MockAdapters = require("./runtime/MockAdapters")
local TestKernel = require("./runtime/TestKernel")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
local warnings = {}
Loader.setGlobal("warn", function(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	table.insert(warnings, table.concat(parts, " "))
end)
Loader.setGlobal("print", function() end)

local options = { minutes = 10, thumb = "USUAL", seed = 1 }
local index = if process.args[1] == "--" then 2 else 1
while process.args[index] do
	local name = string.match(process.args[index], "^%-%-(%w+)$")
	assert(name, "unknown argument " .. process.args[index])
	if name == "brief" then
		options.brief = true
	else
		index += 1
		options[name] = tonumber(process.args[index]) or process.args[index]
	end
	index += 1
end

local t = {
	TestKernel = TestKernel,
	MockAdapters = MockAdapters,
	Loader = Loader,
	Root = ROOT,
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

local function clock(seconds: number): string
	return if seconds < 3600
		then string.format("%d:%02d", seconds // 60, seconds % 60)
		else string.format("%.1f h", seconds / 3600)
end
local function short(value: number): string
	return if value < 1e4 then string.format("%d", value) else string.format("%.3g", value)
end

local ok, err = xpcall(function()
	local Player = require("../core/tests/Player")(t)
	local lines = {}
	local function say(text: string)
		table.insert(lines, text)
	end
	local run = Player.play(options)

	say(
		string.format(
			"# %d minutes of the core loop, headless\n\nReal servers of pets, worlds, eggs, flight, seesaw and ranch on a test kernel; a pilot with a %s thumb, seed %d. `lune run scripts/play -- --minutes %d --thumb %s --seed %d`\n",
			options.minutes,
			options.thumb,
			options.seed,
			options.minutes,
			options.thumb,
			options.seed
		)
	)
	say(
		string.format(
			"%d flights, %d lines, %d wishes granted, %d jumps of Big Mama, %d breaks. Stars earned %s, eaten %s, spent on places %s, in the jar %s. Warnings of the servers: %d.\n",
			#run.rows,
			#run.h:System("Pets"):Lines(run.player),
			run.wishes,
			run.mamas,
			run.breaks,
			short(run.stars.earned),
			short(run.stars.eaten),
			short(run.stars.spent),
			short(run.h:System("Pets"):Stars(run.player)),
			#warnings
		)
	)
	for _, warning in warnings do
		say("- WARNING " .. warning)
	end

	say("| Beat | Reached | Designed |\n|---|---|---|")
	for _, row in serde.decode("json", fs.readFile("design/fathom/spine.json")).beats do
		local name = Player.BEATS[row.marker]
		if name then
			local at = run.beats[name]
			say(string.format("| %s | %s | %s |", row.id, if at then clock(at) else "", row.at))
		end
	end
	if not options.brief then
		say(
			"\n| Time | By | Height | Place | Rings | Fevers | Glow | Stars | Egg | Lines |\n|---|---|---|---|---|---|---|---|---|---|"
		)
		for _, row in run.rows do
			say(
				string.format(
					"| %s | %s | %s m%s | %d | %d | %d | %d%s | %s | %s%s%s | %d |",
					clock(row.at),
					row.by,
					short(row.metres),
					if row.record then " *" else "",
					row.place,
					row.rings,
					row.fevers,
					row.glow,
					if row.bullseye then " B" else "",
					short(row.stars),
					row.line or "none",
					if row.new then " NEW" else "",
					if row.coat then " " .. row.coat else "",
					row.lines
				)
			)
		end
	end
	local text = table.concat(lines, "\n") .. "\n"
	if options.out then
		fs.writeFile(options.out, text)
		print("written " .. options.out)
	else
		print(text)
	end
end, function(err)
	return debug.traceback(tostring(err), 2)
end)
if not ok then
	print(err)
	process.exit(1)
end
process.exit(0)
