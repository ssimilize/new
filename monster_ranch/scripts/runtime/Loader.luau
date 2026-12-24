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
		Loader.get("Packages.Rng")             also "Content.X", "Systems.Seesaw.Rules",
		                                       "Core.Kernel", "ServerSystems.Seesaw", "ClientCore.Steps"
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local task = require("@lune/task")

local FixedCFrame = require("./FixedCFrame")
local Layout = require("../lib/layout")

local Loader = {}

local ROOT = "" -- set by Loader.init

local proxyCache = {}
local moduleCache = {}
local loading = {}

-- Lune's fs calls yield, and yielding is not allowed inside metamethods, so the whole
-- source tree is scanned once in Loader.init and every lookup afterwards is in memory.
local DIRS = {} -- path -> { entry names }
local FILES = {} -- path -> source

local function scan(path: string)
	if not fs.isDir(path) then
		return
	end
	local entries = fs.readDir(path)
	table.sort(entries)
	DIRS[path] = entries
	for _, entry in entries do
		local full = path .. "/" .. entry
		if fs.isDir(full) then
			scan(full)
		elseif string.match(entry, "%.luau$") or string.match(entry, "%.txt$") then
			FILES[full] = fs.readFile(full)
		end
	end
end

local function isDir(path: string): boolean
	return DIRS[path] ~= nil
end

local function isFile(path: string): boolean
	return FILES[path] ~= nil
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
				return FILES[node.path]
			elseif key == "FindFirstChild" then
				return function(_, childName)
					return childrenOf(node)[childName]
				end
			elseif key == "WaitForChild" then
				return function(_, childName)
					local child = childrenOf(node)[childName]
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
			local child = childrenOf(node)[key]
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

-- Compiled once per process: a client harness runs the same files again for every world.
local bytecode = {}
function Loader.bytecode(path: string): string
	local code = bytecode[path]
	if not code then
		code = luau.compile(FILES[path])
		bytecode[path] = code
	end
	return code
end
Loader.files, Loader.dirs = FILES, DIRS -- the scanned sources, for ClientHarness

-- Runs a file with these names as the engine's globals. A chunk with an environment table of its own runs without
-- Luau's fast calls, many times slower; so the names a file uses stand in front of it as locals instead. Loader.Loose
-- holds the paths (from the root) of files whose environment a spec wants to change.
Loader.Loose = {}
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
		local source, names, met = FILES[path], {}, {}
		for word in string.gmatch(source, "[%a_][%w_]*") do
			if not met[word] then
				met[word] = true
				if env[word] ~= nil then
					table.insert(names, word)
				end
			end
		end
		local head = if #names > 0 then "local " .. table.concat(names, ",") .. "=... " else ""
		made = {
			names = names,
			native = string.find(source, "^%-%-!native") ~= nil,
			code = luau.compile(head .. source, { optimizationLevel = 2 }),
		}
		fast[path] = made
	end
	local values = {}
	for index, key in made.names do
		local value = env[key]
		values[index] = if value == nil then BUILTIN[key] else value
	end
	local run = luau.load(made.code, { debugName = name, codegenEnabled = made.native })
	return function()
		return run(table.unpack(values, 1, #made.names))
	end
end

-- Specs of the boot scripts: pretend a file says something else.
function Loader.setSource(path: string, source: string)
	FILES[path] = source
	bytecode[path] = nil
	fast[path] = nil
	moduleCache[path] = nil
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

local systems: { Layout.System } = {} -- the game's own and every mounted fixture
local mounted: { [string]: boolean } = {}
local sharedMount, serverMount, clientMount = {}, {}, {} -- [system Name] = source folder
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
	for _, system in Layout.systems(ROOT, folder) do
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
	return systems
end

function Loader.init(root: string)
	ROOT = root
	Loader.root = root
	for _, folder in { "packages", "content", "core/server", "core/client", "boot", "systems" } do
		scan(root .. "/" .. folder)
	end
	for _, system in Layout.systems(root) do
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
