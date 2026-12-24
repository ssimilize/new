--[[
	Writes the index of all recipes, for a place that is being built (packages/Craft/Recipes says what for):
		lune run scripts/kits -- packages/Craft/Index.luau      from the root of the tree that is built, never in the working tree:
	there every recipe file is read, so that nobody has to think of this one.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Loader = require("./runtime/Loader")

local out = process.args[#process.args]
assert(out and string.match(out, "%.luau$"), "say where to: packages/Craft/Index.luau")
assert(
	not fs.isFile("tools/slot.py") or string.match(out, "^build/"),
	"this is the working tree: an index here would hide new recipes"
)
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))

local function sorted(of: any): { string }
	local keys = {}
	for key in of do
		table.insert(keys, key)
	end
	table.sort(keys)
	return keys
end

local index = require("./lib/kits")(Loader)
local lines, count, files = { "-- Written by scripts/kits, never by hand.", "return {" }, 0, 0
for _, system in sorted(index) do
	table.insert(lines, string.format("\t[%q] = {", system))
	for _, module in sorted(index[system]) do
		local row = {}
		for _, name in sorted(index[system][module]) do
			table.insert(row, string.format("[%q] = %s", name, tostring(index[system][module][name])))
			count += 1
		end
		files += 1
		table.insert(lines, string.format("\t\t[%q] = { %s },", module, table.concat(row, ", ")))
	end
	table.insert(lines, "\t},")
end
table.insert(lines, "}\n")
fs.writeFile(out, table.concat(lines, "\n"))
print(string.format("%d recipes of %d files in %s", count, files, out))
