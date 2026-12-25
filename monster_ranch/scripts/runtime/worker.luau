--[[
	Runs one spec file in this process; scripts/test.luau starts one worker per file.
		lune run scripts/runtime/worker -- core/tests/Kernel.spec.luau
	When it is green and scripts/test.luau asks for it (--ledger=<hash>), it writes down what the spec used: scripts/lib/ledger.luau.

	A spec returns function(t) and uses:
	  t.describe(name, fn)   t.it(name, fn)   t.expect(value)
	  t.Package("Rng")                packages/Rng.luau
	  t.Content("Release")            content/Release.luau
	  t.Shared("Seesaw", "Rules")     systems/seesaw/src/shared/Rules.luau
	  t.Server("Seesaw")              its server module; t.Server("Seesaw", "Part") a module beside it
	  t.Core("server"|"client", path) core/<side>/<path>.luau (client modules without a service only)
	  t.TestKernel, t.ClientHarness, t.MockAdapters, t.Loader, t.Roblox   see scripts/runtime/
	  t.Quiet                         time budgets that hold on a busy PC: scripts/runtime/Quiet.luau
	  t.Collect()                     runs the garbage collector to the end (for leak checks)
	  t.Root                          the game folder
	  t.warnings                      what server and shared code warned in this case

	Prints one "#case <json>" line per failing case and one "#done <json>" line at the end; the parent
	treats a file without the second as dead.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

-- A run past the queue takes memory away from whoever waits for it in tools/slot.py, which holds one of these files open meanwhile.
if not process.env.SLOT_HELD then
	for name, why in
		{
			quiet = "a film is being taken in Studio, ten minutes at most",
			first = "the queue waits for memory, and single runs have taken it all",
		}
	do
		local held = (process.env.TEMP or "") .. "/monster_ranch_slots/" .. name .. ".lock"
		if fs.isFile(held) and not pcall(fs.removeFile, held) then
			print(
				"again later: "
					.. why
					.. ". Or put it into your line: python tools/line.py <lane> + test <spec>"
			)
			process.exit(75)
		end
	end
end

local Json = require("../lib/json")
local Ledger = require("../lib/ledger")
local Loader = require("./Loader")
local Watch = require("./Watch")

local began = os.clock()
local file = process.args[#process.args]
local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
-- The numbers of math.random are the same in every run of a spec: green once is green again, and so is red.
do
	local seed = 7
	for i = 1, #file do
		seed = (seed * 31 + string.byte(file, i)) % 2147483647
	end
	math.randomseed(seed)
end
Loader.Lean = true
Loader.init(ROOT)
Loader.Only(file)

local ClientHarness = require("./ClientHarness")
local expect = require("./Expect")
local MockAdapters = require("./MockAdapters")
local MockAssets = require("./MockAssets")
local Quiet = require("./Quiet")
local TestKernel = require("./TestKernel")

local base, set, lune -- what the runner's own files were when it started this process
for _, arg in process.args do
	base, set, lune = string.match(arg, "^%-%-ledger=(%x+):([^:]*):(.*)$")
	if base then
		break
	end
end
local now, own = Ledger.base(set or "", lune or "")
local watch = Watch.new(ROOT, own)

ClientHarness.SmallSkies = true
MockAssets.Keep = false

-- The real clock: what a spec measures is another number tomorrow. (Steps.Clock of a client harness is the real one as well; it
-- only says when a slice of loading ends, no spec can see it.)
local meter = Quiet.Meter
function Quiet.Meter(clock)
	if not clock then
		watch.always("Quiet.Meter")
	end
	return meter(clock)
end
-- For these the clock stands still: they only measure how long they take, for a figure in Stats(), and nearly every spec with a whole
-- game would run every time for it. Only add one whose rules never see the number. The text: the specs that judge it have the real clock.
local MEASURES: { [string]: string } = {
	['[string "systems/wild/src/server/init.luau"]'] = "nobody",
	['[string "systems/hills/src/server/init.luau"]'] = "systems/hills/",
}
do
	local clock = setmetatable({}, { __index = os })
	for _, name in { "clock", "time", "date" } do
		clock[name] = function(...)
			local judge = MEASURES[debug.info(2, "s")]
			if judge and name == "clock" and not string.find(file, judge, 1, true) then
				return 0
			end
			if name == "clock" or select("#", ...) < (if name == "time" then 1 else 2) then
				watch.always("os." .. name .. " in " .. (debug.info(2, "s") or "?"))
			end
			return (os :: any)[name](...)
		end
	end
	Loader.setGlobal("os", clock)
end

local warnings: { string } = {}
Loader.setGlobal("warn", function(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	table.insert(warnings, table.concat(parts, " "))
end)
Loader.setGlobal("print", function() end) -- the kernel says when it starts

local passed, failed = 0, 0

local function fail(name: string, err: string)
	failed += 1
	print("#case " .. Json.encode(Json.object({ name = name, message = err }, { "name", "message" })))
end

local stack = {}
local t = {
	expect = expect,
	warnings = warnings,
	TestKernel = TestKernel,
	ClientHarness = ClientHarness,
	MockAdapters = MockAdapters,
	Quiet = Quiet,
	Loader = Loader,
	Roblox = roblox,
	Root = ROOT,
}

function t.Package(name: string): any
	return Loader.get("Packages." .. name)
end

function t.Content(name: string): any
	return Loader.get("Content." .. name)
end

function t.Shared(system: string, module: string): any
	return Loader.get("Systems." .. system .. "." .. module)
end

function t.Server(system: string, module: string?): any
	return Loader.get("ServerSystems." .. system .. (if module then "." .. module else ""))
end

function t.Core(side: string, path: string): any
	return Loader.get((if side == "client" then "ClientCore." else "Core.") .. path)
end

-- Lune has no collectgarbage("collect"): make garbage until a probe is gone, three times over, so the
-- collector has gone round fully after the call began.
function t.Collect()
	for _ = 1, 3 do
		local probe = setmetatable({}, { __mode = "k" })
		probe[{}] = true
		while next(probe) ~= nil do
			local _garbage = table.create(1000, 0)
		end
	end
end

function t.describe(name: string, fn: () -> ())
	table.insert(stack, name)
	fn()
	table.remove(stack)
end

-- World:Run collects a fault instead of throwing it: a case that never looks at world.errors is green although it has done nothing.
-- So every client a case has made is asked at its end. Whoever expects a fault clears it (c:ClearProblems()).
local made = {}
do
	local new = ClientHarness.new
	ClientHarness.new = function(...)
		local c = new(...)
		table.insert(made, c)
		return c
	end
end

function t.it(name: string, fn: () -> ())
	table.clear(warnings)
	table.clear(made)
	local ok, err = xpcall(fn, function(err)
		return debug.traceback(tostring(err), 2)
	end)
	for _, c in made do
		if ok and #c.world.errors > 0 then
			ok, err = false, "a fault nobody asked for: " .. tostring(c.world.errors[1])
		end
	end
	if ok then
		passed += 1
	else
		table.insert(stack, name)
		fail(table.concat(stack, " > "), err)
		table.remove(stack)
	end
end

-- Watch loads it, not require: an error while a required module loads can hang Lune 0.10.1.
local ok, err = xpcall(function()
	local spec = watch.run(file)
	assert(type(spec) == "function", "a spec file must return function(t) ... end")
	spec(t)
end, function(err)
	return debug.traceback(tostring(err), 2)
end)
if not ok then
	fail("(load)", err)
elseif passed + failed == 0 then
	fail("(load)", "the file declares no cases")
end
if base and failed == 0 then
	local good, why = pcall(function()
		local used, spoilt = watch.finish()
		if used and now == base then
			assert(Ledger.write(file, base, passed, os.clock() - began, used, watch.reasons), "no place")
		elseif spoilt then
			print("#ledger " .. spoilt)
		end
	end)
	if not good then
		print("#ledger " .. tostring(why))
	end
end
print("#done " .. Json.encode(Json.object({ passed = passed, failed = failed }, { "passed", "failed" })))
process.exit(0)
