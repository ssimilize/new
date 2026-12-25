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
		lune run scripts/test -- seesaw --fresh    runs every file, also those that cannot have changed
		lune run scripts/test -- --check           what `yard check` takes: everything that ships within 540 seconds (--within changes
		                                           that), as many at once as there is memory. A plain run beside the queue is this one
		lune run scripts/test -- --always          only lists the files that run every time, and why; with names: what the ledger says of them

	A file that was green is not run again while everything it used is the same: each source, text and name it asked for, the
	runner itself, lune and Release.Set (the ledger: scripts/lib/ledger.luau, build/ledger). It counts as green and the run says how
	many there were. A red file always runs, and so does one that uses the clock, a process or writes files.

	--check that runs out of time is red and names the files that are open; what was green meanwhile is in the ledger, so the next
	one gets further.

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
local Ledger = require("./lib/ledger")
local Release = require("../content/Release")
local Tools = require("./lib/tools")

local TIMEOUT = 180 -- --limit changes it
local TIMES = "build/test-times.json"
local started = os.clock()

-- ─── Arguments ──────────────────────────────────────────────────────────────────────

local ids: { string } = {}
-- Beside the queue (tools/slot.py sets SLOT_HELD) a run stays small, and looks before each file whether the PC has room: on 24 Dec 2026
-- the `yard check --system` of one team started eight at once past everybody who waited, and 0.9 GB of 31 were left.
local alone = process.env.SLOT_HELD == nil
local ROOM = 2.5 -- GB
local jobs = if alone then math.min(2, Tools.cores()) else math.max(1, math.floor(Tools.cores() / 2))
local trace, all, fresh, check, always = false, false, false, false, false
local within = 540 -- seconds a --check may take; `yard check` ends it after 600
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
		elseif args[i] == "--fresh" then
			fresh = true
		elseif args[i] == "--check" then
			check = true
		elseif args[i] == "--always" then
			always = true
		elseif args[i] == "--within" then
			within = tonumber(args[i + 1]) or within
			i += 1
		elseif args[i] == "--all" then
			all = true
		elseif args[i] ~= "--" then
			table.insert(ids, args[i])
		end
		i += 1
	end
	check = check or (alone and #ids == 0 and not all)
	if check then
		jobs, TIMEOUT = math.max(1, Tools.cores() - 4), within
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

-- What cannot have changed since it was green does not run (scripts/lib/ledger.luau).
local lune = Tools.lune()
local verdicts: { [string]: Ledger.Verdict } = {}
local total, unchanged, constant = #files, 0, 0
local keeps = process.env.PET_PICTURES == nil -- pictures from elsewhere: nothing of such a run counts later
local mark = ""
if keeps and #files > 0 then
	local base = Ledger.base(Release.Set, lune)
	mark = string.format("--ledger=%s:%s:%s", base, Release.Set, lune)
	verdicts = (Ledger.new(base) :: any):CheckAll(files)
	local rest = {}
	for _, file in files do
		local verdict = verdicts[file]
		if verdict.state == "always" then
			constant += 1
			if always and #ids == 0 then
				print(string.format("%s: %s", file, verdict.why or ""))
			end
		end
		if always and #ids > 0 then
			print(string.format("%s %s %s", string.upper(verdict.state), file, verdict.why or ""))
		end
		if verdict.state == "same" and not fresh then
			unchanged += 1
			passed += verdict.passed
			if #ids > 0 and not always then
				print(
					string.format(
						"ok   %s  %d passed, unchanged since it was last green (--fresh runs it)",
						file,
						verdict.passed
					)
				)
			end
		else
			table.insert(rest, file)
			if trace and verdict.why then
				print(string.format("     %s runs: %s", file, verdict.why))
			end
		end
	end
	files = rest
end
if always then
	print(string.format("%d of %d files run every time", constant, total))
	process.exit(0)
end

local function readTimes(): { [string]: number }
	local ok, saved = pcall(function()
		return serde.decode("json", fs.readFile(TIMES))
	end)
	return if ok and type(saved) == "table" then saved :: any else {}
end
local times = readTimes()
local measured: { [string]: number } = {}
table.sort(files, function(a, b)
	local x, y = times[a] or math.huge, times[b] or math.huge -- a new file first: it may be long
	return if x ~= y then x > y else a < b
end)

-- ─── Running them ───────────────────────────────────────────────────────────────────

local children: { [string]: any } = {}
local late: { [string]: boolean } = {} -- stopped by the end of a --check, or for want of memory
local TOLD = 1.0 -- GB: with less free the PC is about to stand still, so a --check gives back what it started last

local function runFile(file: string)
	local began = os.clock()
	local words = { "run", "scripts/runtime/worker", "--", file }
	if mark ~= "" then
		table.insert(words, 4, mark)
	end
	local child = process.create(lune, words) :: any
	children[file] = child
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
	local timer = task.delay(TIMEOUT, function() -- a --check ends all at the same moment, see below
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
	children[file] = nil
	local film = okStatus and status.code == 75 -- a film is being taken in Studio: nothing was tried
	if check and film then
		late[file] = true
		task.wait(5)
	end
	if late[file] then
		return nil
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
	if keeps and not film and (not done or done.failed > 0) then
		Ledger.forget(file)
	end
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
	measured[file] = times[file]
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

local nextFile = 1
local running, most = 0, 0

local function runOne(file: string)
	local ok, result = pcall(runFile, file)
	if not ok then
		Ledger.forget(file)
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

-- A --check: as many at once as memory allows. tools/slot.py says every two seconds how much there is.
local open: { string } = {}
if check and #files > 0 then
	local free: number? = nil
	local eye: any = nil
	task.spawn(function()
		pcall(function()
			eye = process.create("python", { "tools/slot.py", "--free", "2" })
			while true do
				local text = eye.stdout:read()
				if not text then
					break
				end
				for number in string.gmatch(text, "[%d%.]+") do
					free = tonumber(number)
				end
			end
		end)
	end)
	local waiting = files
	local fresher: { { file: string, at: number } } = {} -- what runs, the latest last
	while #waiting > 0 or running > 0 do
		local now = os.clock()
		local left = within - (now - started)
		if left <= 0 then
			break
		end
		-- One that has just begun will still grow.
		local young = 0
		for _, run in fresher do
			young += math.max(0, 1 - (now - run.at) / 15)
		end
		local have = (free or 0) - 0.5 * young
		if free and free < TOLD and running > 1 then
			local last = table.remove(fresher) :: any
			late[last.file] = true
			pcall(function()
				children[last.file]:kill()
			end)
			free = nil -- wait for the next look
		elseif
			#waiting > 0
			and running < jobs
			and (
				have > ROOM
				or (running == 0 and free and free > TOLD + 0.3)
				or (running == 0 and not free and now - started > 20) -- nobody says how much there is
			)
		then
			-- The longest that will still be through in time; when none is, the shortest: times come from a busy PC.
			local pick = nil
			for index, file in waiting do
				if (times[file] or 60) < left then
					pick = index
					break
				end
			end
			local file = table.remove(waiting, pick or #waiting) :: string
			local run = { file = file, at = now }
			table.insert(fresher, run)
			running += 1
			most = math.max(most, running)
			task.spawn(function()
				runOne(file)
				running -= 1
				local at = table.find(fresher, run)
				if at then
					table.remove(fresher, at)
				end
				if late[file] then
					late[file] = nil
					table.insert(waiting, file)
				end
			end)
		end
		task.wait(0.05)
	end
	-- Time is up: what still runs or waits is open, and open is not green.
	for file, child in children do
		late[file] = true
		table.insert(open, file)
		pcall(function()
			child:kill()
		end)
	end
	for _, file in waiting do
		if not table.find(open, file) then
			table.insert(open, file)
		end
	end
	if eye then
		pcall(function()
			eye:kill()
		end)
	end
	files = {}
end

for _ = 1, math.min(jobs, #files) do
	running += 1
	task.spawn(function()
		while nextFile <= #files do
			local file = files[nextFile]
			nextFile += 1
			if alone then
				waitForRoom()
			end
			most = math.max(most, running)
			runOne(file)
		end
		running -= 1
	end)
end
while running > 0 do
	task.wait(0.01)
end

if next(measured) then
	times = readTimes() -- others measured meanwhile
	for file, seconds in measured do
		times[file] = seconds
	end
	for file in table.clone(times) do
		if not fs.isFile(file) then
			times[file] = nil
		end
	end
	Ledger.put(TIMES, Json.encode(Json.object(times)) .. "\n")
end

if #open > 0 then
	table.sort(open)
	for _, file in open do
		print("OPEN " .. file)
	end
	fail(
		"",
		"(time)",
		string.format(
			"%d of %d files are still open after %d seconds: %s. What was green is kept, the next run goes on from there",
			#open,
			total,
			within,
			table.concat(open, ", ", 1, math.min(5, #open)) .. if #open > 5 then " ..." else ""
		)
	)
end
print(
	string.format(
		"%d files, %d unchanged since they were last green, %d run%s",
		total,
		unchanged,
		total - unchanged - #open,
		if #open > 0 then string.format(", %d open", #open) else ""
	)
)
print(
	string.format(
		"%d passed, %d failed, %d files in %.1f s (%d at once)",
		passed,
		failedCount,
		total,
		os.clock() - started,
		math.max(1, most)
	)
)
print("YARD_TEST_SUMMARY " .. Json.encode(Json.object({
	passed = passed,
	failed = failedCount,
	files = total,
	unchanged = unchanged,
	open = #open,
	failures = Json.array(failures),
}, { "passed", "failed", "files", "unchanged", "open", "failures" })))
process.exit(if failedCount == 0 then 0 else 1)
