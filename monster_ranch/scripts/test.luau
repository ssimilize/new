--!strict
--[[
	Spec runner. From the game root:
		lune run scripts/test                      every spec of the game that ships (content/Release.luau)
		lune run scripts/test -- --all             the ones of the other game in this tree as well (its systems, core/tests/sky)
		lune run scripts/test -- seesaw pets core  these systems; core = packages/ and core/
		lune run scripts/test -- --jobs 3          how many processes at once (default half the cores; two beside the queue)
		lune run scripts/test -- Laws flight/judge single spec files by name; their path does as well
		lune run scripts/test -- seesaw --trace    failures with their full traceback
		lune run scripts/test -- seesaw --limit 420   more seconds for a file, on a PC where many work at once

	Every spec file runs in a process of its own (scripts/runtime/worker.luau), the longest first, by the
	times of the last run (build/test-times.json). A file that dies or runs for more than 180 seconds is
	one failure and never holds up the rest.

	Prints one line per failing case and always ends with
		YARD_TEST_SUMMARY {"passed":N,"failed":N,"files":N,"failures":[{"file","name","message"}]}
	Exit 0 when nothing failed, 1 otherwise.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local task = require("@lune/task")

local Json = require("./lib/json")
local Release = require("../content/Release")
local Tools = require("./lib/tools")

local TIMEOUT = 180 -- --limit changes it
local TIMES = "build/test-times.json"

-- ─── Arguments ──────────────────────────────────────────────────────────────────────

local ids: { string } = {}
-- Beside the queue (tools/slot.py sets SLOT_HELD) a run stays small, and looks before each file whether the PC has room: on 24 Dec 2026
-- the `yard check --system` of one team started eight at once past everybody who waited, and 0.9 GB of 31 were left.
local alone = process.env.SLOT_HELD == nil
local ROOM = 2.5 -- GB
local jobs = if alone then math.min(2, Tools.cores()) else math.max(1, math.floor(Tools.cores() / 2))
local trace, all = false, false
do
	local args = process.args
	local i = 1
	while i <= #args do
		if args[i] == "--jobs" then
			jobs = math.max(1, math.floor(tonumber(args[i + 1]) or jobs))
			i += 1
		elseif args[i] == "--limit" then
			TIMEOUT = math.max(10, tonumber(args[i + 1]) or TIMEOUT)
			i += 1
		elseif args[i] == "--trace" then
			trace = true
		elseif args[i] == "--all" then
			all = true
		elseif args[i] ~= "--" then
			table.insert(ids, args[i])
		end
		i += 1
	end
end

-- ─── Which files ────────────────────────────────────────────────────────────────────

local function findSpecs(dir: string, out: { string })
	if not fs.isDir(dir) then
		return
	end
	local entries = fs.readDir(dir)
	table.sort(entries)
	for _, entry in entries do
		local path = dir .. "/" .. entry
		if fs.isDir(path) then
			findSpecs(path, out)
		elseif string.match(entry, "%.spec%.luau$") then
			table.insert(out, path)
		end
	end
end

type Failure = { file: string, name: string, message: string }
local passed, failedCount = 0, 0
local failures: { Failure } = {}

local function oneLine(text: string): string
	return (string.gsub(string.gsub(text, "^%s+", ""), "%s*\n%s*", " | "))
end

local function fail(file: string, name: string, message: string)
	failedCount += 1
	-- The message, and the line of the spec it came through when the message does not name it.
	local first = message
	if not trace then
		first = string.match(message, "^[^\n]*") or message
		local stem = string.gsub(file, "%.luau$", "")
		if stem ~= "" and not string.find(first, stem, 1, true) then
			for line in string.gmatch(message, "[^\n]+") do
				local at = string.find(line, stem, 1, true)
				local number = at and string.match(line, "%d+", at + #stem)
				if number then
					first ..= " (" .. stem .. ":" .. number .. ")"
					break
				end
			end
		end
	end
	local shown = oneLine(first)
	table.insert(
		failures,
		Json.object({ file = file, name = name, message = shown }, { "file", "name", "message" })
	)
	print(string.format("FAIL %s :: %s :: %s", file, name, if trace then "\n" .. message else shown))
end

local files: { string } = {}
-- What core has only for the old game, the tower of worlds, lies in core/tests/sky: by its name, or with --all.
local function findCore()
	local found: { string } = {}
	findSpecs("packages", found)
	findSpecs("core", found)
	for _, file in found do
		if all or Release.Set == "sky" or not string.find(file, "core/tests/sky/", 1, true) then
			table.insert(files, file)
		end
	end
end
if #ids == 0 then
	findCore()
	for _, system in fs.readDir("systems") do
		local name = string.gsub("_" .. system, "_(%w)", string.upper)
		local other = false -- of the game that is switched off
		for set, names in Release.Only do
			other = other or set ~= Release.Set and table.find(names, name) ~= nil
		end
		if all or not other then
			findSpecs("systems/" .. system, files)
		end
	end
	if #files == 0 then
		fail("", "discover", "no spec files found")
	end
end
for _, id in ids do
	local before, given = #files, (string.gsub(id, "\\", "/"))
	-- systems/flight/tests/judge.spec.luau, flight/tests/judge and flight/judge are the same file.
	id = string.gsub(string.gsub(id, "%.spec%.luau$", ""), "/tests/", "/")
	id = string.gsub(string.gsub(id, "^systems/", ""), "/$", "")
	if fs.isFile(given) then -- its whole path: exactly this one
		table.insert(files, given)
	elseif id == "core" then
		findCore()
	elseif fs.isDir("systems/" .. id) then
		findSpecs("systems/" .. id, files)
	else -- one file by its name: Laws for core/tests/Laws.spec.luau, flight/judge for one of a system
		local all: { string } = {}
		for _, dir in { "packages", "core", "systems" } do
			findSpecs(dir, all)
		end
		for _, file in all do
			local system, name = string.match(file, "([^/]*)/tests/([^/]+)%.spec%.luau$")
			name = name or string.match(file, "([^/]+)%.spec%.luau$")
			if name == id or (system and system .. "/" .. name == id) then
				table.insert(files, file)
			end
		end
	end
	if #files == before then
		fail("", "discover", "no spec files found for " .. id)
	end
end

do -- a file named twice, or a folder in two spellings (Windows finds both), runs once
	local known, once = {}, {}
	for _, file in files do
		local key = string.lower(file)
		if not known[key] then
			known[key] = true
			table.insert(once, file)
		end
	end
	files = once
end

local times: { [string]: number } = {}
if fs.isFile(TIMES) then
	local ok, saved = pcall(serde.decode, "json", fs.readFile(TIMES))
	if ok and type(saved) == "table" then
		times = saved :: any
	end
end
table.sort(files, function(a, b)
	local x, y = times[a] or math.huge, times[b] or math.huge -- a new file first: it may be long
	return if x ~= y then x > y else a < b
end)

-- ─── Running them ───────────────────────────────────────────────────────────────────

local lune = Tools.lune()

local function runFile(file: string)
	local began = os.clock()
	local child = process.create(lune, { "run", "scripts/runtime/worker", "--", file }) :: any
	local out, err = "", ""
	local errDone = false
	task.spawn(function() -- both pipes at once: a full one would block the child
		local ok, text = pcall(function()
			return child.stderr:readToEnd()
		end)
		err = if ok then text else ""
		errDone = true
	end)
	local timedOut = false
	local timer = task.delay(TIMEOUT, function()
		timedOut = true
		child:kill()
	end)
	local okRead, text = pcall(function()
		return child.stdout:readToEnd()
	end)
	out = if okRead then text else ""
	local okStatus, status = pcall(function()
		return child:status()
	end)
	if not timedOut then
		task.cancel(timer)
	end
	while not errDone do
		task.wait()
	end

	local done: any = nil
	local other: { string } = {}
	for line in string.gmatch(string.gsub(out, "\r", ""), "[^\n]+") do
		local case = string.match(line, "^#case (.+)$")
		local summary = string.match(line, "^#done (.+)$")
		if case then
			local failure = serde.decode("json", case) :: any
			fail(file, failure.name, failure.message)
		elseif summary then
			done = serde.decode("json", summary)
		else
			table.insert(other, line)
		end
	end
	local seconds = os.clock() - began
	if done then
		passed += done.passed
	else
		local code = if okStatus then tostring(status.code) else "?"
		local tail = table.concat(other, "\n") .. "\n" .. string.gsub(err, "\r", "")
		fail(
			file,
			if timedOut then "(timeout)" else "(died)",
			if timedOut
				then string.format("no answer after %d seconds", TIMEOUT)
				else oneLine(
					string.format("the process ended with code %s: %s", code, string.sub(tail, -800))
				)
		)
	end
	times[file] = math.floor(seconds * 100 + 0.5) / 100
	return done
end

local function waitForRoom()
	for _ = 1, 60 do
		local ok, said = pcall(process.exec, "python", { "tools/slot.py", "--free" })
		local free = if ok and said.ok then tonumber(string.match(said.stdout, "[%d%.]+")) else nil
		if not free or free > ROOM then
			return
		end
		task.wait(3)
	end
end

local began = os.clock()
local nextFile = 1
local running = 0
for _ = 1, math.min(jobs, #files) do
	running += 1
	task.spawn(function()
		while nextFile <= #files do
			local file = files[nextFile]
			nextFile += 1
			if alone then
				waitForRoom()
			end
			local ok, result = pcall(runFile, file)
			if not ok then
				fail(file, "(runner)", tostring(result))
			elseif #ids > 0 and result then
				print(
					string.format(
						"%s %s  %d passed, %d failed, %.1f s",
						if result.failed == 0 then "ok  " else "FAIL",
						file,
						result.passed,
						result.failed,
						times[file]
					)
				)
			end
		end
		running -= 1
	end)
end
while running > 0 do
	task.wait(0.01)
end

if #files > 0 then
	for file in table.clone(times) do
		if not fs.isFile(file) then
			times[file] = nil
		end
	end
	if not fs.isDir("build") then
		fs.writeDir("build")
	end
	fs.writeFile(TIMES, Json.encode(Json.object(times)) .. "\n")
end

print(
	string.format(
		"%d passed, %d failed, %d files in %.1f s (%d at once)",
		passed,
		failedCount,
		#files,
		os.clock() - began,
		math.min(jobs, math.max(1, #files))
	)
)
print("YARD_TEST_SUMMARY " .. Json.encode(Json.object({
	passed = passed,
	failed = failedCount,
	files = #files,
	failures = Json.array(failures),
}, { "passed", "failed", "files", "failures" })))
process.exit(if failedCount == 0 then 0 else 1)
