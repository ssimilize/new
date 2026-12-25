--[[
	Leaves out of a place that is being built what nobody can reach in it yet: clothes, furniture, rows and recipes of lands that are
	closed, and what is left of the old game (lib/closed has the rules and says how a land brings its things back: by itself).
	From the root of the copy, never in the working tree, before scripts/kits and scripts/shelves write their lists:
		lune run scripts/closed -- --out        takes the files away, and writes into content/Release.luau of the copy that what opens
		                                        later (Release.Later) is not in it. Run scripts/project once more afterwards
		lune run scripts/closed                 only says how much it would be, folder by folder
		lune run scripts/closed -- --why Decor  why each of these files stays
		... --everything                        what opens later stays in: for films and plays of it
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Loader = require("./runtime/Loader")
local strip = require("./lib/strip")

local out = table.find(process.args, "--out") ~= nil
local why = table.find(process.args, "--why")
assert(not out or not fs.isFile("tools/slot.py"), "this is the working tree: only a copy may lose files")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local everything = table.find(process.args, "--everything") ~= nil
local gone, about = require("./lib/closed")(Loader, if everything then nil else { late = false })

if why then
	local lines = {}
	for key, by in about.stays do
		if string.find(key, process.args[why + 1], 1, true) then
			table.insert(lines, key .. "  <- " .. by)
		end
	end
	table.sort(lines)
	print(table.concat(lines, "\n"))
	return
end

if out and not everything then
	local at = "content/Release.luau"
	local text, count = string.gsub(fs.readFile(at), "\nlocal Late = true\n", "\nlocal Late = false\n")
	assert(count == 1, at .. " has no line `local Late = true`")
	fs.writeFile(at, text)
end

local project = fs.readFile("default.project.json")
local sums, files, bytes = {}, 0, 0
for key, path in gone do
	local own = string.sub(path, #Loader.root + 2)
	local system = string.match(own, "^(systems/[^/]+/src/%w+)")
	-- The halves of the old game that are in no place at all do not count.
	if not system or string.find(project, '"' .. system .. '"', 1, true) then
		local size = #strip.text(Loader.files[path])
		local at = string.match(key, "^(.*)%.[^.]+$") or key
		files, bytes = files + 1, bytes + size
		sums[at] = (sums[at] or 0) + size
		if out then
			fs.removeFile(own)
		end
	end
end
local list = {}
for at, size in sums do
	table.insert(list, { at, size })
end
table.sort(list, function(a, b)
	return a[2] > b[2]
end)
print(string.format("%d scripts nobody can reach yet, %.2f MB:", files, bytes / 1e6))
for i, one in list do
	if i <= (if out then 12 else 60) then
		print(string.format("  %4.0f kB  %s", one[2] / 1000, one[1]))
	end
end
