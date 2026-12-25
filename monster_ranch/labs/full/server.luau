--[[
	What a full server costs, headless: labs/full/Crowd in numbers, by name.
		lune run labs/full/server -- --players 12 --seconds 600 --seed 1
		                                          writes build/full/<n>.json and prints the table
		--visitors 30    so many newcomers come and go afterwards: what each of them leaves behind
		--look 1         which calls inside the timers take the time (slower, a run of its own)
		--vandal 1       a second run of 60 seconds with one who sends rubbish 200 times a second
	Milliseconds are Lune's on this PC, without native code and beside other programs: compare lines with each other, not with Roblox.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Layout = require("../../scripts/lib/layout")
local Loader = require("../../scripts/runtime/Loader")
local MockAdapters = require("../../scripts/runtime/MockAdapters")
local TestKernel = require("../../scripts/runtime/TestKernel")
local Crowd = require("./Crowd")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
local warnings: { [string]: number } = {}
Loader.setGlobal("warn", function(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	local text = string.sub(string.gsub(table.concat(parts, " "), "\n.*", ""), 1, 220)
	warnings[text] = (warnings[text] or 0) + 1
end)
Loader.setGlobal("print", function() end)

local options: any = { players = 12, seconds = 600, seed = 1, visitors = 20, vandal = 1 }
local index = if process.args[1] == "--" then 2 else 1
while process.args[index] do
	local name = string.match(process.args[index], "^%-%-(%w+)$")
	assert(name, "unknown argument " .. process.args[index])
	options[name] = tonumber(process.args[index + 1]) or process.args[index + 1]
	index += 2
end

local function say(text: string, ...)
	print(string.format(text, ...))
end

local ok, err = xpcall(function()
	Loader.get("Content.Release").choose("wild")
	local Release = Loader.get("Content.Release")
	local systems = {}
	for _, system in Layout.systems(ROOT) do
		local file = string.format("%s/systems/%s/src/server/init.luau", ROOT, system.id)
		-- a folder somebody has only just begun has no Name yet
		if
			system.server
			and not Release.Off[system.name]
			and string.find(fs.readFile(file), 'Name = "', 1, true)
		then
			table.insert(systems, system.id)
		end
	end
	local save
	for _, entry in serde.decode("json", fs.readFile("build/evening/bed.json")).store do
		save = save or entry.data
	end
	local began = os.clock()
	local crowd = Crowd.new(
		{ Loader = Loader, TestKernel = TestKernel, MockAdapters = MockAdapters, systems = systems },
		{ players = options.players, seed = options.seed, save = save }
	)
	say("started in %.0f s; not running: %s", os.clock() - began, table.concat(crowd.failed, " "))
	crowd:Run(30)
	if options.look then
		crowd:Look()
	end
	crowd:Reset()
	crowd.gong = 60
	local heap0 = crowd:Heap()
	crowd:Run(options.seconds)
	local report = crowd:Report()
	report.heap0, report.heap = heap0, crowd:Heap()
	say("%d s of play in %.0f s", options.seconds, os.clock() - began)

	if options.vandal == 1 then
		local rng, actions = crowd.rng, {}
		for name in crowd.kernel.Contracts.Actions do
			table.insert(actions, name)
		end
		table.sort(actions)
		local junk =
			{ false, 0 / 0, "x", string.rep("a", 5000), {}, { x = 0 / 0 }, { key = {} }, -1, math.huge }
		crowd:Reset()
		local vandal = { UserId = 777777, Name = "V", DisplayName = "V" }
		crowd.adapters._onAdded(vandal)
		local spent, sent, warned = 0, 0, 0
		for _, n in warnings do
			warned += n
		end
		crowd:Run(60, function()
			for _ = 1, 200 / 30 do
				sent += 1
				local t0 = os.clock()
				crowd.kernel.Net:Invoke(vandal, rng:Pick(actions), rng:Pick(junk))
				crowd.kernel.Net:Invoke(vandal, "Mount.Walk", { x = 0, y = 0, z = 0, r = 0 })
				spent += os.clock() - t0
			end
		end)
		crowd.adapters._onRemoving(vandal)
		local later = 0
		for _, n in warnings do
			later += n
		end
		report.vandal = {
			sent = sent * 2,
			us = spent / sent / 2 * 1e6,
			warnings = later - warned,
			step = crowd:Report().step,
			refused = crowd:Report().bad,
		}
	end
	if options.visitors > 0 then
		report.visitors = crowd:Visitors(options.visitors)
	end
	report.warnings = warnings
	for _, dir in { "build", "build/full" } do
		if not fs.isDir(dir) then
			fs.writeDir(dir)
		end
	end
	fs.writeFile(
		"build/full/" .. options.players .. (if options.look then "_look" else "") .. ".json",
		serde.encode("json", report, true)
	)

	local s = report.step
	say(
		"n %d | step mean %.2f median %.2f p99 %.2f worst %.1f ms | with requests %.2f p99 %.2f | %.0f ms a second",
		options.players,
		s.mean,
		s.median,
		s.p99,
		s.worst,
		s.frame,
		s.frame99,
		s.perSecond
	)
	say(
		"requests %.0f/s (%d refused) | out %.1f KB/s, %.2f KB/s a player, worst second %.1f KB | snapshot %.0f KB",
		report.requests,
		report.bad,
		report.out / 1024,
		report.each / 1024,
		report.peak / 1024,
		report.snapshot / 1024
	)
	say("usual work %.1f ms a second = %.2f ms in each of 60 frames", report.usual, report.usual / 60)
	say("heap %.1f -> %.1f MB", report.heap0, report.heap)
	if report.visitors then
		say(
			"a visitor leaves %.0f KB, %d of %d still held",
			report.visitors.mb * 1024,
			report.visitors.alive,
			options.visitors
		)
	end
	if report.vandal then
		say(
			"vandal: %d calls, %.1f us each, %d warnings, step mean %.2f",
			report.vandal.sent,
			report.vandal.us,
			report.vandal.warnings,
			report.vandal.step.mean
		)
	end
	local function rows(name: string, list: { any }, most: number, line: (any) -> string)
		print("--- " .. name)
		for i = 1, math.min(most, #list) do
			print(line(list[i]))
		end
	end
	local function work(row)
		local peaks = {}
		for _, peak in row.peaks do
			table.insert(peaks, string.format("%.0f@%d", peak.s * 1000, peak.at))
		end
		return string.format(
			"%8.2f ms/s (all %.2f) 90%% < %.2f ms %7.1f calls/s  %s  longest %s",
			row.calm * 1000 / report.seconds,
			row.total * 1000 / report.seconds,
			row.usual * 1000,
			row.calls / report.seconds,
			row.name,
			table.concat(peaks, " ")
		)
	end
	rows("timers", report.jobs, 25, work)
	rows("this PC, always the same work", report.pc, 1, work)
	if report.within then
		rows("inside the timers", report.within, 60, work)
	end
	rows("actions", report.actions, 15, work)
	rows("sent", report.sends, 25, function(row)
		return string.format(
			"%8.0f B/s a player %7.1f/s %6.0f B each  %s %s",
			row.bytes / report.seconds / options.players,
			row.count / report.seconds,
			row.bytes / row.count,
			row.kind,
			row.name
		)
	end)
	rows("sent whole (to one player)", report.waste, 15, function(row)
		return string.format(
			"%7.0f B  %5d times, %d values sent, %d new  %s",
			row.bytes,
			row.count,
			row.all,
			row.changed,
			row.name
		)
	end)
	print("--- done")
	for name, n in report.scenes do
		print(n, name)
	end
	print("--- refused")
	for name, n in report.refused do
		print(n, name)
	end
	print("--- warnings")
	for name, n in warnings do
		print(n, name)
	end
end, function(problem)
	return debug.traceback(tostring(problem), 2)
end)
if not ok then
	print(err)
	process.exit(1)
end
process.exit(0)
