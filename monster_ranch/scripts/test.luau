--!strict
--[[
	Spec runner. From the game root:
		lune run scripts/test                 every system and package spec
		lune run scripts/test -- <system id>  only systems/<id>/tests (use "packages" for packages)
		lune run scripts/test -- engine       only engine/*/tests (a game on Summit re-running the
		                                      pinned engine's specs; `yard check --engine`)

	Finds systems/*/tests/*.spec.luau and packages/**/*.spec.luau. Prints one line per failing
	case, one line per spec file, and always ends with
		YARD_TEST_SUMMARY {"passed":N,"failed":N,"files":N,"failures":[{"file","name","message"}]}
	Exit 0 when nothing failed, 1 otherwise. A file that fails to load counts as one failure.

	Each spec is run with luau.load under the chunk name "@<path from the game root>", so its own
	relative requires and the @lib alias (.luaurc) resolve as if it had been required. It is not
	required directly: in Lune 0.10.1 an error thrown while a required module loads can hang Lune.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local Json = require("./lib/json")
local Spec = require("@lib/spec")

local args = table.clone(process.args)
if args[1] == "--" then
	table.remove(args, 1)
end
local filter: string? = args[1]

type Failure = { file: string, name: string, message: string }
local passed, failedCount = 0, 0
local failures: { Failure } = {}
local files: { string } = {}

local function sortedDir(path: string): { string }
	local entries = fs.readDir(path)
	table.sort(entries)
	return entries
end

local function addSpecs(dir: string, recursive: boolean)
	if not fs.isDir(dir) then
		return
	end
	for _, entry in sortedDir(dir) do
		local path = dir .. "/" .. entry
		if fs.isDir(path) then
			if recursive then
				addSpecs(path, true)
			end
		elseif string.match(entry, "%.spec%.luau$") then
			table.insert(files, path)
		end
	end
end

local function fail(file: string, name: string, message: string)
	failedCount += 1
	table.insert(
		failures,
		Json.object({ file = file, name = name, message = message }, { "file", "name", "message" })
	)
	print(string.format("FAIL %s :: %s :: %s", file, name, message))
end

if filter == "engine" then
	if fs.isDir("engine") then
		for _, id in sortedDir("engine") do
			addSpecs("engine/" .. id .. "/tests", true)
		end
	end
elseif filter == nil or filter ~= "packages" then
	if fs.isDir("systems") then
		for _, id in sortedDir("systems") do
			if filter == nil or filter == id then
				addSpecs("systems/" .. id .. "/tests", false)
			end
		end
	end
end
if filter == nil or filter == "packages" then
	addSpecs("packages", true)
end

if #files == 0 then
	fail("", "discover", "no spec files found" .. (if filter then " for " .. filter else ""))
end

for _, file in files do
	Spec.reset()
	local chunk = string.gsub(file, "%.luau$", "")
	local okLoad, fn = pcall(luau.load, fs.readFile(file), { debugName = "@" .. chunk })
	local okRun, runErr = false, nil
	if okLoad then
		okRun, runErr = pcall(fn)
	end
	local filePassed, fileFailed = 0, 0
	for _, r in Spec.results() do
		if r.ok then
			filePassed += 1
		else
			fileFailed += 1
			fail(file, r.name, r.message or "")
		end
	end
	if not okLoad or not okRun then
		fileFailed += 1
		fail(file, "(load)", string.gsub(tostring(if okLoad then runErr else fn), "%s*\n%s*", " | "))
	elseif filePassed + fileFailed == 0 then
		fileFailed += 1
		fail(file, "(load)", "the file declares no cases")
	end
	passed += filePassed
	print(
		string.format(
			"%s %s  %d passed, %d failed",
			if fileFailed == 0 then "ok  " else "FAIL",
			file,
			filePassed,
			fileFailed
		)
	)
end

print("YARD_TEST_SUMMARY " .. Json.encode(Json.object({
	passed = passed,
	failed = failedCount,
	files = #files,
	failures = Json.array(failures),
}, { "passed", "failed", "files", "failures" })))
process.exit(if failedCount == 0 then 0 else 1)
