--[[
	Watch: runs a spec file and the helpers it requires, and writes down everything they use (scripts/lib/ledger.luau says why).

		local watch = Watch.new(ROOT, own)       own: the files the worker itself is made of; they stay the worker's, one of each
		watch.run("core/tests/Kernel.spec.luau")  loads the file and gives back what it returns
		watch.finish()                            the list { ["kind\tname"] = value }, or nil and why there is none
		watch.always("the clock")                 the spec depends on more than files: it runs every time

	What it does: `require` in these files is its own. A path loads the file here (once, as Lune's own does), so the files that one
	requires are seen, too; "@lune/fs" and "@lune/process" come with a pen; what reaches further (net, datetime, a process, a file
	written) makes the spec run always, and so does a word in their text that asks the real clock.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local Layout = require("../lib/layout")
local Ledger = require("../lib/ledger")
local Loader = require("./Loader")

local Watch = {}

local HARMLESS =
	{ ["@lune/luau"] = true, ["@lune/regex"] = true, ["@lune/roblox"] = true, ["@lune/serde"] = true }
HARMLESS["@lune/stdio"], HARMLESS["@lune/task"] = true, true

-- Words in a spec or its helper that make it run always. %f: not c.globals.os.clock, that one is the clock of the mock.
local WORDS = {
	{ "%f[%w_%.]os%.clock%f[^%w_]", "os.clock" },
	{ "%f[%w_%.]os%.time%f[^%w_]", "os.time" },
	{ "%f[%w_%.]os%.date%f[^%w_]", "os.date" },
	{ "%f[%w_%.]getfenv%f[^%w_]", "getfenv" },
	{ "%f[%w_%.]setfenv%f[^%w_]", "setfenv" },
	{ "%f[%w_%.]loadstring%f[^%w_]", "loadstring" },
}

function Watch.new(root: string, own: { [string]: boolean })
	local watch = {}
	local used: { [string]: string } = {}
	local reasons: { [string]: boolean }, order = {}, {}
	local spoilt: string? = nil -- the tree changed while the spec ran: what it proved is of neither

	local function note(kind: string, name: string, value: string)
		local key = kind .. "\t" .. name
		if used[key] and used[key] ~= value then
			spoilt = name .. " changed while it ran"
		end
		used[key] = value
	end

	function watch.always(why: string)
		if not reasons[why] then
			reasons[why] = true
			table.insert(order, why)
		end
	end

	local function short(path: string): string
		return Ledger.short(path, root)
	end

	-- ─── Files ──────────────────────────────────────────────────────────────────────

	local pen = table.clone(fs) :: any
	function pen.readFile(path: string): string
		local ok, text = pcall(fs.readFile, path)
		note("file", short(path), if ok then Ledger.hash(text) else "-")
		if not ok then
			if fs.isFile(path) then
				watch.always("could not read " .. short(path))
			end
			error(text, 2)
		end
		return text
	end
	function pen.readDir(path: string): { string }
		local ok, entries = pcall(fs.readDir, path)
		note("names", short(path), if ok then Ledger.Value.names(entries) else "-")
		if not ok then
			error(entries, 2)
		end
		return entries
	end
	local function look(path: string): string
		local kind = if fs.isFile(path) then "file" elseif fs.isDir(path) then "dir" else "-"
		note("path", short(path), kind)
		return kind
	end
	function pen.isFile(path: string): boolean
		return look(path) == "file"
	end
	function pen.isDir(path: string): boolean
		return look(path) == "dir"
	end
	for name, fn in fs :: any do
		if not table.find({ "readFile", "readDir", "isFile", "isDir" }, name) then
			pen[name] = function(...)
				watch.always("fs." .. name)
				return fn(...)
			end
		end
	end

	-- ─── The process, code from text, the layout ────────────────────────────────────

	local env = setmetatable({}, {
		__index = function(_, name)
			note("env", name, Ledger.Value.env(name))
			return process.env[name]
		end,
		__newindex = function(_, name, value)
			watch.always("sets process.env");
			(process.env :: any)[name] = value
		end,
		__iter = function()
			watch.always("reads all of process.env")
			return next, process.env
		end,
	})
	local machine = setmetatable({}, {
		__index = function(_, name)
			if name == "env" then
				return env
			elseif not table.find({ "args", "arch", "cwd", "endianness", "exit", "os" }, name) then
				watch.always("process." .. tostring(name))
			end
			return (process :: any)[name]
		end,
	})

	local code = table.clone(luau) :: any
	function code.load(source: string, options: any): any
		local own = options and options.environment and options.environment.require
		if string.find(source, "require", 1, true) and not own then
			watch.always("luau.load of code that requires")
		end
		return luau.load(source, options)
	end

	local layout = table.clone(Layout) :: any
	function layout.systems(at: string, folder: string?, from: any): any
		local list = Layout.systems(at, folder, from)
		if from or short(at) ~= "." then
			watch.always("systems of another tree")
		else
			note("systems", folder or "systems", Ledger.Value.systems(list))
		end
		return list
	end

	-- ─── require ────────────────────────────────────────────────────────────────────

	local loaded: { [string]: any } = {}
	local loading: { [string]: boolean } = {}
	local load

	-- As if the file itself had asked Lune.
	local function native(from: string, want: string): any
		local name = "@" .. string.gsub(from, "%.luau$", "")
		return luau.load(string.format("return require(%q)", want), { debugName = name })()
	end

	local function find(from: string, want: string): string?
		local path
		if string.sub(want, 1, 5) == "@lib/" then
			path = "scripts/lib/" .. string.sub(want, 6)
		elseif string.match(want, "^%.%.?/") and not string.match(from, "init%.luau$") then
			path = short(string.gsub(from, "[^/]*$", "") .. want)
		else
			return nil
		end
		local file, folder = path .. ".luau", path .. "/init.luau"
		local one, other = fs.isFile(file), fs.isFile(folder)
		if one == other then
			return nil -- neither, or both: Lune says what is wrong
		end
		note("path", if one then folder else file, "-")
		return if one then file else folder
	end

	local function asker(from: string): (string) -> any
		return function(want: string): any
			if type(want) ~= "string" then
				error("a spec requires by a path", 2)
			elseif want == "@lune/fs" then
				return pen
			elseif want == "@lune/process" then
				return machine
			elseif want == "@lune/luau" then
				return code
			elseif HARMLESS[want] then
				return native(from, want)
			end
			local file = find(from, want)
			if file == "scripts/lib/layout.luau" then
				return layout
			elseif not file or own[file] then
				if not file then
					watch.always(want)
				end
				return native(from, want)
			end
			if loaded[file] == nil then
				if loading[file] then
					error("cyclic require: " .. file, 2)
				end
				loading[file] = true
				-- Lune makes machine code of what is required, so here as well.
				loaded[file] = load(file, true)()
				loading[file] = nil
				if loaded[file] == nil then
					error("Module code did not return exactly one value: " .. file, 2)
				end
			end
			return loaded[file]
		end
	end

	-- The file as a function. Its `require` stands in front of its first line, so the numbers of the lines stay.
	function load(file: string, fast: boolean): () -> any
		local text = fs.readFile(file)
		note("file", file, Ledger.hash(text))
		for _, word in WORDS do
			if string.find(text, word[1]) then
				watch.always(word[2])
			end
		end
		local run = luau.load("local require=... " .. text, {
			debugName = "@" .. string.gsub(file, "%.luau$", ""),
			codegenEnabled = fast,
		})
		return function()
			return run(asker(file))
		end
	end

	function watch.run(file: string): any
		return load(short(file), false)()
	end

	-- ─── The end ────────────────────────────────────────────────────────────────────

	function watch.finish(): ({ [string]: string }?, string?)
		local Value, disk, had = Ledger.Value, Loader.disk, Loader.used
		local function names(folder: string): { [string]: string }?
			local path = root .. "/" .. folder
			if not disk.isDir(path) then
				return nil
			end
			local out = {}
			for _, name in disk.readDir(path) do
				out[name] = if disk.isDir(path .. "/" .. name) then "dir" else "file"
			end
			return out
		end
		for path, text in had.files do
			note("file", short(path), Ledger.hash(text.Value))
		end
		for path in had.there do
			local folder, name = string.match(short(path), "^(.*)/([^/]*)$")
			local found = names(folder :: string)
			note("path", short(path), found and found[name :: string] or "-")
		end
		for path in had.named do
			note("named", short(path), Value.named(names, short(path)))
		end
		for path in had.lists do
			note("list", short(path), Value.list(names, short(path)))
		end
		if had.whole then
			note("tree", "", Value.tree(names, Layout.Tops))
		end
		local folders = { "systems" }
		for folder in Loader.mounted do
			table.insert(folders, folder)
		end
		local listed = had.systems -- asking for them below counts as asking
		local every = Loader.systems()
		for _, folder in folders do
			local list = {}
			for _, system in every do
				if system.dir == folder .. "/" .. system.id then
					table.insert(list, system)
				end
			end
			for key in had.sides do
				local side, name = string.match(key, "^(%w+)/(.*)$")
				note("side", folder .. ":" .. key, Value.side(list, side :: string, name :: string))
			end
			if listed then
				note("systems", folder, Value.systems(list))
			end
		end
		return if spoilt then nil else used, spoilt
	end

	watch.reasons = order
	return watch
end

return Watch
