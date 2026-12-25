--[[
	Loader: runs Roblox-style code (instance-based `require(script.Parent.X)`,
	`game:GetService("ReplicatedStorage").Packages`) inside Lune, straight from the source
	folders, laid out as scripts/lib/layout.luau says. It builds lightweight "instance proxies" over the filesystem using Rojo's
	naming rules:
	  folder/                 → Folder (or ModuleScript if it has init.luau)
	  Name.luau               → ModuleScript "Name"
	  Name.server.luau        → Script "Name"      (never required)
	  Name.client.luau        → LocalScript "Name" (never required)
	  Name.txt                → StringValue "Name", its text in Value

	Only what server/shared code needs is emulated: Name, Parent, FindFirstChild,
	WaitForChild, GetChildren, IsA, GetFullName and child access by name. The datatypes (Color3,
	Vector3, Enum, ...) are Lune's own, so a Config may hold a Color3.

		Loader.init(root)                      once
		Loader.mount("core/tests/fixtures")    adds the systems in another folder (kept from then on)
		Loader.texts()                         reads the .txt files; before that they have no Value
		Loader.get("Packages.Rng")             also "Content.X", "Systems.Seesaw.Rules",
		                                       "Core.Kernel", "ServerSystems.Seesaw", "ClientCore.Steps"
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local task = require("@lune/task")

local FixedCFrame = require("./FixedCFrame")
local Layout = require("../lib/layout")
local together = require("../lib/together")

local Loader = {}

local ROOT = "" -- set by Loader.init
Loader.Lean = false -- before Loader.init: of a system only src, not its specs, tools and previews (a third of all files)

local proxyCache = {}
local moduleCache = {}
local loading = {}

-- Lune's fs calls yield, and yielding is not allowed inside metamethods, so the whole
-- source tree is scanned once in Loader.init and every lookup afterwards is in memory.
-- Many files at once (`together`): one after the other took 5 to 10 seconds on the busy PC, so it takes less than one.
local DIRS = {} -- path -> { names of the folders, .luau and .txt files in it }
-- path -> a StringValue of Lune's with the file in it. Sources are 25 MB and the packed bodies 60: there they lie outside of
-- what the garbage collector counts (it lets everything grow to twice its size), and Value makes a string when somebody asks.
local FILES: { [string]: any } = {}
local TEXTS: { [string]: any } = {} -- the .txt files; false until Loader.texts()

local function keep(text: string): any
	local value = roblox.Instance.new("StringValue") :: any
	value.Value = text
	return value
end

-- What a file says, or nil when it is gone. Others write in this tree while we read: Windows then says no for a moment.
local function read(path: string): string?
	for try = 1, 40 do
		local ok, text = pcall(fs.readFile, path)
		if ok then
			return text
		elseif not fs.isFile(path) then
			return nil
		elseif try == 40 then
			error(text, 0)
		end
		task.wait(0.05)
	end
	return nil
end

local function scan(top: string)
	local level, sources = { top }, {}
	while #level > 0 do
		local deeper = {}
		together(level, function(path)
			local ok, entries = pcall(fs.readDir, path)
			if not ok then
				if fs.isDir(path) then
					entries = fs.readDir(path)
				else
					return -- a file of another kind
				end
			end
			if Loader.Lean and string.match(string.sub(path, #ROOT + 2), "^systems/[^/]+$") then
				entries = if table.find(entries, "src") then { "src" } else {}
			end
			DIRS[path] = entries
			for _, entry in entries do
				local full = path .. "/" .. entry
				if string.match(entry, "%.luau$") then
					table.insert(sources, full)
				elseif string.match(entry, "%.txt$") then
					TEXTS[full] = TEXTS[full] or false
				else
					table.insert(deeper, full)
				end
			end
		end)
		level = deeper
		if #level == 0 then
			together(sources, function(path)
				local text = read(path)
				if text then
					FILES[path] = keep(text)
				elseif fs.isDir(path) then
					table.insert(level, path)
				end
			end)
			sources = {}
		end
	end
	-- Only what a game can hold stays in the lists, sorted.
	for path, entries in DIRS do
		if path == top or string.sub(path, 1, #top + 1) == top .. "/" then
			local kept = {}
			for _, entry in entries do
				local full = path .. "/" .. entry
				if DIRS[full] or FILES[full] or TEXTS[full] ~= nil then
					table.insert(kept, entry)
				end
			end
			table.sort(kept)
			DIRS[path] = kept
		end
	end
end

local function isDir(path: string): boolean
	return DIRS[path] ~= nil
end

-- What the running code asked this tree for, for the ledger of the test runner (scripts/lib/ledger.luau says what each means and
-- scripts/runtime/worker.luau writes it down). What a spec set itself (Loader.setSource) is not of the tree.
local used = {
	files = {}, -- [path] = the text it had: its source or .txt was read
	there = {}, -- [path] = true: whether there is such a source
	named = {}, -- [folder/Name] = true: what has this name in the folder
	lists = {}, -- [folder] = true: all names in it
	sides = {}, -- ["shared/Name"] = true: where this side of a system lies
	systems = false, -- all systems
	whole = false, -- all names of the whole tree
}
Loader.used = used
local OWN: { [string]: boolean } = {}

local function isFile(path: string): boolean
	if not OWN[path] then
		used.there[path] = true
	end
	return FILES[path] ~= nil
end

local function sourceOf(path: string): string?
	local kept = FILES[path]
	if not kept then
		isFile(path)
		return nil
	end
	if not OWN[path] and not used.files[path] then
		used.files[path] = kept
	end
	return kept.Value
end

local function stripName(file: string): (string?, string?)
	local base = string.match(file, "^(.+)%.server%.luau$")
	if base then
		return base, "Script"
	end
	base = string.match(file, "^(.+)%.client%.luau$")
	if base then
		return base, "LocalScript"
	end
	base = string.match(file, "^(.+)%.luau$")
	if base then
		return base, "ModuleScript"
	end
	base = string.match(file, "^(.+)%.txt$")
	if base then
		return base, "StringValue"
	end
	return nil, nil
end

local makeProxy

local function childrenOf(node)
	if node.children then
		return node.children
	end
	local children = {}
	if node.mount then
		for name, target in node.mount do
			children[name] = if type(target) == "table"
				then makeProxy(node.path .. "/" .. name, name, node.proxy, "mount", nil, target)
				else makeProxy(target, name, node.proxy, "dir")
		end
	elseif node.kind == "dir" then
		for _, entry in DIRS[node.path] or {} do
			local full = node.path .. "/" .. entry
			if isDir(full) then
				children[entry] = makeProxy(full, entry, node.proxy, "dir")
			else
				local name, className = stripName(entry)
				if name and name ~= "init" and className then
					children[name] = makeProxy(full, name, node.proxy, "file", className)
				end
			end
		end
	end
	node.children = children
	return children
end

local SIDES: { [any]: string } = {} -- the three mounts of the systems

local function childOf(node, name: any): any
	if node.kind == "dir" then
		used.named[node.path .. "/" .. tostring(name)] = true
	elseif SIDES[node.mount] then
		used.sides[SIDES[node.mount] .. "/" .. tostring(name)] = true
	end
	return childrenOf(node)[name]
end

local function className(node): string
	if node.className then
		return node.className
	end
	if node.kind == "file" or isFile(node.path .. "/init.luau") then
		return "ModuleScript"
	end
	return "Folder"
end

-- mount: for kind "mount", { [child name] = source folder | another mount }
function makeProxy(path: string, name: string, parent, kind: string, cls: string?, mount: any?)
	local cacheKey = path .. "::" .. name
	if proxyCache[cacheKey] then
		return proxyCache[cacheKey]
	end
	local node = { path = path, name = name, parent = parent, kind = kind, className = cls, mount = mount }
	local proxy = setmetatable({}, {
		__index = function(_, key)
			if key == "Name" then
				return node.name
			elseif key == "Parent" then
				return node.parent
			elseif key == "ClassName" then
				return className(node)
			elseif key == "Value" and node.className == "StringValue" then
				return Loader.text(node.path).Value
			elseif key == "FindFirstChild" then
				return function(_, childName)
					return childOf(node, childName)
				end
			elseif key == "WaitForChild" then
				return function(_, childName)
					local child = childOf(node, childName)
					if not child then
						error(
							string.format("Infinite yield: %s is not a child of %s", childName, node.name),
							2
						)
					end
					return child
				end
			elseif key == "GetChildren" then
				return function()
					if node.kind == "dir" then
						used.lists[node.path] = true
					elseif SIDES[node.mount] then
						used.systems = true
					end
					local list = {}
					for _, child in childrenOf(node) do
						table.insert(list, child)
					end
					return list
				end
			elseif key == "IsA" then
				return function(_, cls)
					return className(node) == cls
				end
			elseif key == "GetFullName" then
				return function()
					return node.path
				end
			end
			local child = childOf(node, key)
			if child == nil then
				error(string.format("%s is not a valid member of %s", tostring(key), node.name), 2)
			end
			return child
		end,
		__tostring = function()
			return node.name
		end,
	})
	node.proxy = proxy
	proxyCache[cacheKey] = proxy
	Loader._nodes[proxy] = node
	return proxy
end

Loader._nodes = setmetatable({}, { __mode = "k" })

local services = {}
local game

local function sourcePathOf(proxy): string
	local node = Loader._nodes[proxy]
	assert(node, "require expects a module proxy")
	if node.kind == "dir" then
		local init = node.path .. "/init.luau"
		assert(isFile(init), "folder is not a module: " .. node.path)
		return init
	end
	return node.path
end

local environmentExtras = {}

local DATATYPES = {
	"BrickColor",
	"CFrame",
	"Color3",
	"ColorSequence",
	"ColorSequenceKeypoint",
	"Content",
	"Enum",
	"Font",
	"NumberRange",
	"NumberSequence",
	"NumberSequenceKeypoint",
	"PhysicalProperties",
	"Rect",
	"UDim",
	"UDim2",
	"Vector2",
	"Vector3",
}

-- Reads what is not read yet. Yields, so it is called where a world is made and not where a text is asked for.
function Loader.texts()
	local missing = {}
	for path, text in TEXTS do
		if not text then
			table.insert(missing, path)
		end
	end
	together(missing, function(path)
		TEXTS[path] = keep(read(path) or error(path .. " is gone", 0))
	end)
end

-- The StringValue that holds a .txt file.
function Loader.text(path: string): any
	local text = TEXTS[path] or error("call Loader.texts() before " .. path .. " is needed", 2)
	used.files[path] = text
	return text
end

-- The same for somebody who may never look at its Value: only who does has used the file.
local later: { [string]: any } = {}
function Loader.later(path: string): any
	assert(TEXTS[path], "call Loader.texts() first")
	local text = later[path]
	if not text then
		text = setmetatable({}, {
			__index = function(_, key)
				return Loader.text(path)[key]
			end,
		})
		later[path] = text
	end
	return text
end

-- Compiled once per process: a client harness runs the same files again for every world.
local bytecode = {}
function Loader.bytecode(path: string): string
	local code = bytecode[path]
	if not code then
		code = luau.compile(sourceOf(path) :: string)
		bytecode[path] = code
	end
	return code
end
Loader.files = setmetatable(
	{},
	{ -- [path] = source; made anew each time, so ask Loader.has whether there is one
		__index = function(_, path)
			return sourceOf(path)
		end,
	}
)
Loader.dirs = setmetatable(
	{},
	{ -- [path] = names in this folder: folders, .luau and .txt; or all of them in a loop
		__index = function(_, path)
			used.lists[path] = true
			return DIRS[path]
		end,
		__iter = function()
			used.whole = true
			return next, DIRS
		end,
	}
)
Loader.has = isFile

-- Runs a file with these names as the engine's globals. A chunk with an environment table of its own runs without
-- Luau's fast calls, many times slower; so the names a file uses stand in front of it as locals instead. Loader.Loose
-- holds the paths (from the root) of files whose environment a spec wants to change.
-- A file is loaded twice at most. The first world runs it as it stands. All later worlds share a second one and call it with their
-- own values, which makes new functions and new tables; loading it anew for each left its machine code behind, some 15 MB a world
-- that nothing gives back. That second one stands in a loop, because Luau keeps a function over values of the top level in the
-- code that made it, to use it again: it would hold on to the whole world that came first. Out of a loop it keeps none.
Loader.Loose = {}
-- Machine code is large: 80 MB for a client with everything, and only 13 of them make it fast (packages). A program that holds
-- many systems says which folders get it (Loader.Only); without a list every file that asks with --!native does.
local natives: { string }? = nil
function Loader.Only(file: string) -- packages, the core and the system this spec or scene belongs to
	natives = { "packages/", "core/", string.match(string.gsub(file, "\\", "/"), "systems/[%w_]+/") }
end
local function native(name: string, source: string): boolean
	if not string.find(source, "^%-%-!native") then
		return false
	end
	for _, folder in natives or { "" } do
		if string.sub(name, 1, #folder) == folder then
			return true
		end
	end
	return false
end
local fast: { [string]: any } = {}
-- What Luau itself gives to a file. A client has its own (its clock); the server, which runs the same file later, has these.
local BUILTIN: { [string]: any } = { os = os, debug = debug, print = print, warn = warn }
function Loader.chunk(path: string, env: { [string]: any }): () -> any
	local name = Loader.chunkName(path)
	if Loader.Loose[name] then
		return luau.load(Loader.bytecode(path), { debugName = name, environment = env })
	end
	local made = fast[path]
	if not made then
		local source, names, met = sourceOf(path) :: string, {}, {}
		for word in string.gmatch(source, "[%a_][%w_]*") do
			if not met[word] then
				met[word] = true
				if env[word] ~= nil then
					table.insert(names, word)
				end
			end
		end
		made = {
			names = names,
			native = native(name, source),
			head = if #names > 0 then "local " .. table.concat(names, ",") .. "=... " else "",
		}
		fast[path] = made
	end
	local run = made.shared
	if not run then
		local body = made.head .. FILES[path].Value
		if made.met then
			body = "for _ = 1, 1 do " .. body .. "\nend"
		end
		run = luau.load(
			luau.compile(body, { optimizationLevel = 2 }),
			{ debugName = name, codegenEnabled = made.native }
		)
		if made.met then
			made.shared = run
		end
		made.met = true
	end
	local values = {}
	for index, key in made.names do
		local value = env[key]
		values[index] = if value == nil then BUILTIN[key] else value
	end
	return function()
		return run(table.unpack(values, 1, #made.names))
	end
end

-- Specs of the boot scripts: pretend a file says something else.
function Loader.setSource(path: string, source: string)
	OWN[path] = true
	FILES[path] = keep(source)
	bytecode[path] = nil
	fast[path] = nil
	moduleCache[path] = nil
end

-- Reads a source from outside of the tree (a path from the root) into it. Yields.
function Loader.fetch(file: string): string
	local path = ROOT .. "/" .. file
	if not FILES[path] then
		FILES[path] = keep(fs.readFile(path))
	end
	return path
end

-- The name a file has in errors: its path from the root.
function Loader.chunkName(path: string): string
	return string.sub(path, #ROOT + 2)
end

local function makeEnv(scriptProxy)
	local env = {
		script = scriptProxy,
		game = game,
		workspace = nil,
		task = task,
		require = Loader.require,
		-- Loader.chunk remembers the names of whoever runs a file first; the client harness has one of its own.
		typeof = typeof,
	}
	for _, name in DATATYPES do
		env[name] = (roblox :: any)[name]
	end
	env.CFrame = FixedCFrame
	for k, v in environmentExtras do
		env[k] = v
	end
	return env
end

function Loader.require(proxy)
	if type(proxy) == "string" then
		error("string requires are not used in game code: " .. proxy, 2)
	end
	local path = sourcePathOf(proxy)
	if moduleCache[path] ~= nil then
		return moduleCache[path]
	end
	if loading[path] then
		error("cyclic require: " .. path, 2)
	end
	loading[path] = true
	local ok, result = xpcall(Loader.chunk(path, makeEnv(proxy)), function(err)
		return err
	end)
	loading[path] = nil
	if not ok then
		error(result, 0)
	end
	if result == nil then
		error("Module code did not return exactly one value: " .. Loader.chunkName(path), 2)
	end
	moduleCache[path] = result
	return result
end

-- Drops the server modules of every system. TestKernel calls this so every test kernel gets fresh
-- system modules: systems keep module-level state (ctx, provider lists) that must not leak between
-- tests. Packages, content, shared rules and the kernel stay cached.
function Loader.resetSystems()
	for path in moduleCache do
		if string.find(path, "/src/server/", #ROOT + 1, true) then
			moduleCache[path] = nil
		end
	end
end

-- Extra globals (e.g. warn capture) injected into every loaded module.
function Loader.setGlobal(name: string, value: any)
	environmentExtras[name] = value
end

Loader.disk = { -- the tree as it was read, for scripts/lib/layout
	isDir = isDir,
	readDir = function(path: string): { string }
		return table.clone(DIRS[path])
	end,
}

local systems: { Layout.System } = {} -- the game's own and every mounted fixture
local mounted: { [string]: boolean } = {}
Loader.mounted = mounted -- [folder] = true, besides the game's own
local sharedMount, serverMount, clientMount = {}, {}, {} -- [system Name] = source folder
SIDES[sharedMount], SIDES[serverMount], SIDES[clientMount] = "shared", "server", "client"
local tree = {} -- service name -> mount

local function addSystem(system: Layout.System)
	for _, other in systems do
		assert(other.name ~= system.name, "two systems are named " .. system.name)
	end
	table.insert(systems, system)
	sharedMount[system.name] = system.shared and ROOT .. "/" .. system.shared
	serverMount[system.name] = system.server and ROOT .. "/" .. system.server
	clientMount[system.name] = system.client and ROOT .. "/" .. system.client
end

-- Adds the systems in another folder (relative to the root) to the tree.
function Loader.mount(folder: string)
	if mounted[folder] then
		return
	end
	mounted[folder] = true
	scan(ROOT .. "/" .. folder)
	for _, system in Layout.systems(ROOT, folder, Loader.disk) do
		addSystem(system)
	end
	for _, node in Loader._nodes do
		if node.kind == "mount" then
			node.children = nil -- look again
		end
	end
end

-- Every system in the tree, fixtures included (see Layout.systems).
function Loader.systems(): { Layout.System }
	used.systems = true
	return systems
end

function Loader.init(root: string)
	ROOT = root
	Loader.root = root
	for _, folder in Layout.Tops do
		scan(root .. "/" .. folder)
	end
	for _, system in Layout.systems(root, nil, Loader.disk) do
		addSystem(system)
	end
	tree = {
		ReplicatedStorage = {
			Packages = root .. "/" .. Layout.Packages,
			Content = root .. "/" .. Layout.Content,
			Systems = sharedMount,
		},
		ServerScriptService = {
			Core = root .. "/" .. Layout.CoreServer,
			Boot = root .. "/" .. Layout.BootServer,
			Systems = serverMount,
		},
		StarterPlayer = {
			StarterPlayerScripts = {
				Core = root .. "/" .. Layout.CoreClient,
				Boot = root .. "/" .. Layout.BootClient,
				Systems = clientMount,
			},
		},
	}
	game = setmetatable({}, {
		__index = function(_, key)
			if key == "GetService" then
				return function(_, name)
					local proxy = services[name]
					if not proxy then
						local mount = tree[name]
						if not mount then
							error(
								"GetService('"
									.. name
									.. "') is not available in Lune tests; go through ctx.Services",
								2
							)
						end
						proxy = makeProxy(root .. "/<" .. name .. ">", name, nil, "mount", nil, mount)
						services[name] = proxy
					end
					return proxy
				end
			end
			error("game." .. tostring(key) .. " is not available in Lune tests", 2)
		end,
	})
	Loader.game = game
end

-- Convenience: require a module by dotted path from one of these places.
local PLACES = {
	Packages = { "ReplicatedStorage", "Packages" },
	Content = { "ReplicatedStorage", "Content" },
	Systems = { "ReplicatedStorage", "Systems" },
	Core = { "ServerScriptService", "Core" },
	ServerSystems = { "ServerScriptService", "Systems" },
	ClientCore = { "StarterPlayer", "StarterPlayerScripts", "Core" },
}

function Loader.get(path: string)
	local parts = string.split(path, ".")
	local place = PLACES[parts[1]]
	assert(place, "Loader.get: unknown place " .. parts[1])
	local node = game:GetService(place[1])
	for i = 2, #place do
		node = node[place[i]]
	end
	for i = 2, #parts do
		node = node[parts[i]]
	end
	return Loader.require(node)
end

-- Runs a Script or LocalScript (boot/server/Main) as the engine would, with the given extra globals.
function Loader.run(proxy, extra: { [string]: any }?)
	local path = Loader._nodes[proxy].path
	local env = makeEnv(proxy)
	for key, value in extra or {} do
		env[key] = value
	end
	Loader.chunk(path, env)()
end

return Loader
