--!strict
--[[
	What the scripts of a place really are for a player: source, compiled, compressed, and which systems weigh most.
	The budget `script_bytes` counts source text; what is sent is compiled and compressed, about a third of it.

	First what a player gets at joining, then everything she could ever ask for; what lies between them is on the shelves (packages/Shelf).

		lune run scripts/weigh                       build/game.rbxl
		lune run scripts/weigh -- build/other.rbxl
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local path = "build/game.rbxl"
for _, word in process.args do
	if word ~= "--" then
		path = word
	end
end

local players, server = { n = 0, source = 0, code = 0 }, { n = 0, source = 0, code = 0 }
local joining = { n = 0, source = 0, code = 0 }
local groups: { [string]: { number } } = {}
local compiled, first = {}, {}
local place = roblox.deserializePlace(fs.readFile(path))
local shelved, built = require("./lib/shelved")(place)
for _, one: any in place:GetDescendants() do
	if one:IsA("LuaSourceContainer") then
		local name = one:GetFullName()
		local ok, code = pcall(luau.compile, one.Source, { optimizationLevel = 1, debugLevel = 1 })
		if not ok then
			print("does not compile: " .. name)
			continue
		end
		local into = if string.find(name, "^Server") then server else players
		into.n += 1
		into.source += #one.Source
		into.code += #code
		if into == players then
			table.insert(compiled, code)
			if shelved(name) then
				continue
			end
			table.insert(first, code)
			joining.n += 1
			joining.source += #one.Source
			joining.code += #code
			local key = table.concat({ table.unpack(string.split(name, "."), 1, 3) }, ".")
			local row = groups[key] or { 0, 0 }
			groups[key] = row
			row[1] += #one.Source
			row[2] += #code
		end
	end
end

local text = "%s: %d scripts, source %.2f MB, compiled %.2f MB"
local function packed(codes: { string }): number
	return #serde.compress("zstd", table.concat(codes)) / 1e6
end
if not built then
	print(
		"this place has no shelves yet: at joining it sends everything; with them (scripts/shelves, a release build):"
	)
end
print(string.format(text, "sent at joining", joining.n, joining.source / 1e6, joining.code / 1e6))
print(string.format("compressed (zstd): %.2f MB", packed(first)))
print(string.format(text, "sent in all, when asked for", players.n, players.source / 1e6, players.code / 1e6))
print(string.format(text, "server only", server.n, server.source / 1e6, server.code / 1e6))
print(string.format("compressed (zstd): %.2f MB", packed(compiled)))
print("at joining, the heaviest:")
local list = {}
for key, row in groups do
	table.insert(list, { key = key, source = row[1], code = row[2] })
end
table.sort(list, function(a, b)
	return a.code > b.code
end)
for i = 1, math.min(14, #list) do
	local one = list[i]
	print(string.format("%6.2f MB source %6.2f MB compiled  %s", one.source / 1e6, one.code / 1e6, one.key))
end
