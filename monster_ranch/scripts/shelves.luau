--[[
	Writes which modules a player gets only when she needs them, for a place that is being built (packages/Shelf says what for):
		lune run scripts/shelves -- core/server/ShelfIndex.luau      from the root of the tree that is built, never in the working tree:
	there everything lies in its place, so that nobody has to think of this one.
		lune run scripts/shelves             only says what would go, and what the list wants to take but something at the start requires
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Loader = require("./runtime/Loader")

local out = process.args[#process.args]
out = if out and string.match(out, "%.luau$") then out else nil
assert(
	not out or not fs.isFile("tools/slot.py") or string.match(out, "^build/"),
	"this is the working tree: shelves here would hide modules from whoever uses rojo serve"
)
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local index, about = require("./lib/shelves")(Loader)

local keys = {}
for key in index do
	table.insert(keys, key)
end
table.sort(keys)
if out then
	local lines = { "-- Written by scripts/shelves, never by hand.", "return {" }
	for _, key in keys do
		local needs = {}
		for _, need in index[key].needs do
			table.insert(needs, string.format("%q", need))
		end
		table.insert(
			lines,
			string.format(
				"\t[%q] = { needs = { %s }%s%s },",
				key,
				table.concat(needs, ", "),
				if index[key].read then ", read = true" else "",
				if index[key].soon then ", soon = true" else ""
			)
		)
	end
	table.insert(lines, "}\n")
	fs.writeFile(out, table.concat(lines, "\n"))
else
	local stay = {}
	for unit, why in about.stays do
		table.insert(stay, "stays: " .. unit .. " (" .. why .. ")")
	end
	table.sort(stay)
	print(table.concat(stay, "\n"))
	print("only known in the game:\n  " .. table.concat(about.open, "\n  "))
end
print(string.format("%d modules on the shelves", #keys))
