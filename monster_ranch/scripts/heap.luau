--[[
	Who holds the Lua memory of the open world, headless: every module that keeps more than half a megabyte once it is loaded,
	on the server and on one client, and what is there after the start and after the first seconds.
		lune run scripts/heap                    the set of content/Release
		lune run scripts/heap -- --set sky       the old game
		lune run scripts/heap -- --side server   one side only
		lune run scripts/heap -- --modules yes   the modules of the client, too (many minutes)

		lune run scripts/heap -- --walk yes      what a client that plays holds, code and data, by folder (lib/weighed)

	Pictures and meshes are mocks here: this is tables, strings and buffers of our own, not what the engine draws. Budgets:
	budgets.json, luau_heap_mb. In Studio labs/play says the same for each side as `heap`.
]]

local process = require("@lune/process")

local Layout = require("./lib/layout")
local Loader = require("./runtime/Loader")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
Loader.setGlobal("print", function() end)
Loader.setGlobal("warn", function() end)

local options: any = { seconds = 5 }
local index = if process.args[1] == "--" then 2 else 1
while process.args[index] do
	local name = string.match(process.args[index], "^%-%-(%w+)$")
	assert(name, "unknown argument " .. process.args[index])
	options[name] = tonumber(process.args[index + 1]) or process.args[index + 1]
	index += 2
end

-- Lune cannot collect: make garbage until a probe is gone, three times over, and take the least there was, which is right
-- after a sweep. In MB.
local function heap(): number
	if options.walk then
		return gcinfo() / 1024 -- with garbage: --walk counts what is held by itself
	end
	local least = math.huge
	for _ = 1, 3 do
		local probe = setmetatable({}, { __mode = "k" })
		probe[{}] = true
		while next(probe) ~= nil do
			local _garbage = table.create(1000, 0)
			least = math.min(least, gcinfo())
		end
	end
	return least / 1024
end

-- What a module keeps, without the modules it loads itself. Compiled code is held by the loader and not counted.
local rows: { [string]: number } = {}
local inner = { 0 } -- what those inside have taken, by depth
local side = "server"
local clean = heap() -- at the last full round
local known: { [string]: boolean } = {}
local loaded: { [string]: { count: number, bytes: number } } = {} -- what a side has required so far, by folder
local function measured(path: string?, load: () -> any): any
	if not path or known[side .. path] then
		return load()
	end
	known[side .. path] = true
	local short = string.sub(path, #ROOT + 2)
	local folder = side
		.. "  "
		.. (
			string.match(short, "^content/[^/]+") -- all pets, all tables
			or string.match(short, "^[^/]+/[^/]+/[^/]+/[^/]+")
			or short
		)
	local sum = loaded[folder] or { count = 0, bytes = 0 }
	sum.count, sum.bytes = sum.count + 1, sum.bytes + #(Loader.files[path] or "")
	loaded[folder] = sum
	local before, raw = clean, gcinfo()
	table.insert(inner, 0)
	local result = load()
	local inside = table.remove(inner) :: number
	local mine = 0
	-- Worth a full round of the collector? On the client it goes over the whole mock engine: only when somebody asks (--modules yes).
	if (side == "server" or options.modules) and (gcinfo() - raw > 512 or gcinfo() < raw) then
		clean = heap()
		mine = clean - before
	end
	inner[#inner] += mine
	if mine - inside > 0.5 then
		rows[side .. "  " .. string.sub(path, #ROOT + 2)] = mine - inside
	end
	return result
end
local load = Loader.require
function Loader.require(target)
	local node = type(target) ~= "string" and Loader._nodes[target]
	return measured(node and node.path, function()
		return load(target)
	end)
end

local TestKernel = require("./runtime/TestKernel")

local Release = Loader.get("Content.Release")
if options.set then
	Release.choose(options.set)
end
local function names(of: string): { string }
	local list = {}
	for _, system in Layout.systems(ROOT) do
		local source = Loader.files[string.format("%s/systems/%s/src/%s/init.luau", ROOT, system.id, of)]
		local whole = source and string.find(source, 'Name = "', 1, true) -- somebody is writing it just now
		if (system :: any)[of] and whole and not Release.Off[system.name] then
			table.insert(list, system.name)
		end
	end
	return list
end

-- The folders whose code a side holds, the largest first.
local function told(what: string)
	local sorted, count, bytes = {}, 0, 0
	for folder, sum in loaded do
		if string.find(folder, side, 1, true) == 1 then
			table.insert(sorted, { folder = folder, count = sum.count, bytes = sum.bytes })
			count += sum.count
			bytes += sum.bytes
		end
	end
	table.sort(sorted, function(a, b)
		return a.bytes > b.bytes
	end)
	print(string.format("%s: %d modules, %.1f MB of source", what, count, bytes / 1e6))
	for i = 1, math.min(30, #sorted) do
		local row = sorted[i]
		print(string.format("%7.0f KB in %3d  %s", row.bytes / 1e3, row.count, row.folder))
	end
end

-- As in a built place: a recipe file is read when the first thing of it is made.
Loader.get("Packages.Craft.Recipes").Index = require("./lib/kits")(Loader)

local start = heap()
local h = TestKernel.new({ systems = names("server"), mayFail = true, startTime = 86400 * 20000 + 17 * 3600 })
local served = heap()
local player = h:Join()
h:Advance(options.seconds)
print(
	string.format(
		"server: %.1f MB after the start, %.1f MB with one player after %d s",
		served - start,
		heap() - start,
		options.seconds
	)
)

if options.side ~= "server" then
	local ClientHarness = require("./runtime/ClientHarness")
	local RobloxMock = require("./runtime/RobloxMock")
	local fetch = ClientHarness.require
	function ClientHarness:require(target)
		local record = RobloxMock.records[target]
		return measured(record and record.extra and record.extra.source, function()
			return fetch(self, target)
		end)
	end
	side = "client"
	local before = heap()
	clean = before
	local c = ClientHarness.new(h, player, { clients = names("client"), ground = Release.Set == "sky" })
	local begun = heap()
	told("loaded by the client at the start")
	c:Advance(options.seconds)
	print(
		string.format(
			"client: %.1f MB after the start, %.1f MB after %d s (the mock engine included)",
			begun - before,
			heap() - before,
			options.seconds
		)
	)
	if options.walk then
		-- A finished picture or mesh is the engine's; only the mock keeps its pixels in a table.
		local MockAssets = require("./runtime/MockAssets")
		local sorted, total, _, modules = require("./lib/weighed")(Loader, c, function(value)
			return RobloxMock.isInstance(value) or MockAssets.isContent(value)
		end)
		local code, data = 0, 0
		for _, row in sorted do
			code += row.code
			data += row.data
		end
		print(
			string.format(
				"\nthe client holds %.1f MB that can be seen: code %.1f, data %.1f",
				total,
				code,
				data
			)
		)
		for i = 1, math.min(45, #sorted) do
			local row = sorted[i]
			print(
				string.format(
					"%6.2f MB  code %5.2f  data %6.2f  %4d modules  %s",
					row.code + row.data,
					row.code,
					row.data,
					row.count,
					row.name
				)
			)
			for n = 1, math.min(9, #row.holds) do
				print(string.format("              %6.2f  %s", row.holds[n][2], row.holds[n][1]))
			end
		end
		print("\nthe largest modules by code:")
		for i = 1, math.min(60, #modules) do
			print(string.format("%6.0f KB  %s", modules[i][2] / 1024, modules[i][1]))
		end
	end
end

local list = {}
for name, mb in rows do
	table.insert(list, { name = name, mb = mb })
end
table.sort(list, function(a, b)
	return a.mb > b.mb
end)
for i = 1, math.min(40, #list) do
	print(string.format("%7.1f MB  %s", list[i].mb, list[i].name))
end
process.exit(0)
