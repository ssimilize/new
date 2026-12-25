--!strict
--[[
	Ledger: what every green spec file has used, so that scripts/test.luau does not run it again while all of it is the same.

	One small text file per spec in build/ledger. The worker (scripts/runtime/worker.luau) writes it when its spec is green:
		ledger 1
		base <hash>                 the runner's own files, lune and content/Release.Set (Ledger.base)
		green <cases> <seconds>
		always <why>                the spec depends on more than files, so it runs every time; one line for each reason
		<value>\t<kind>\t<name>     one line for each thing it used, with what that was
		end
	Kinds, `name` from the game folder on:
		file    a file that was read: a hash of its text; "-" when it was asked for and is not there
		path    what is there: "file", "dir" or "-"
		named   folder/Name: what a require of this name finds in the folder (a folder, Name.luau, Name.txt ...)
		list    the folders, .luau and .txt files in a folder, as scripts/runtime/Loader sees it
		names   every name in a folder (fs.readDir in a spec)
		tree    `list` for every folder the Loader reads
		side    folder:shared/Name: where this side of the system lies
		systems folder: all systems in it
		env     a variable of the environment
	No path of this PC is in it, so what was green in a copy of the game counts here as well: copy its build/ledger into this one.
	The runner works out every value again (Ledger.new():Check). One that differs, and the spec runs.

	The answer can only be too careful, as long as nothing reads a file past these: a file that scripts/runtime reads by itself must
	say so (Loader.fetch, MockPictures.Watch). core/tests/Ledger.spec.luau looks after that, scripts/ledger_proof.luau tries it all.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local task = require("@lune/task")

local Layout = require("./layout")
local together = require("./together")

local Ledger = {}
Ledger.__index = Ledger

Ledger.FOLDER = "build/ledger"
local FORMAT = "ledger 1"

export type Verdict = {
	state: "same" | "changed" | "new" | "always",
	why: string?, -- what changed, or why it always runs
	passed: number,
	seconds: number,
}

function Ledger.hash(text: string): string
	return string.sub(serde.hash("blake3", text), 1, 24)
end

-- The file of a spec in the ledger.
function Ledger.path(spec: string): string
	return Ledger.FOLDER .. "/" .. string.gsub(spec, "[/\\:]", "~") .. ".txt"
end

-- Windows says no for a moment to whoever replaces or opens a file a scanner looks at: ask again, for three seconds.
function Ledger.patient<T>(what: () -> T): (boolean, T)
	local ok, answer = false, nil :: any
	for try = 1, 60 do
		ok, answer = pcall(what)
		if ok then
			break
		elseif try < 60 then
			task.wait(0.05)
		end
	end
	return ok, answer
end

-- Writes the whole file beside it and puts it in its place, so nobody ever reads half of one.
function Ledger.put(path: string, text: string): boolean
	local new = string.format("%s.%d_%d.new", path, os.clock() * 1e6, math.random(1, 1e9))
	local ok = pcall(function()
		if not fs.isDir(Ledger.FOLDER) then
			fs.writeDir(Ledger.FOLDER)
		end
		fs.writeFile(new, text)
	end) and Ledger.patient(function()
		fs.move(new, path, true)
	end)
	if not ok then
		pcall(fs.removeFile, new)
	end
	return ok
end

-- A path from the game folder on, with / and without . and .. in it; one outside of it stays whole.
function Ledger.short(path: string, root: string): string
	path = string.gsub(path, "\\", "/")
	if not string.match(path, "^%a:/") and not string.match(path, "^/") then
		path = root .. "/" .. path
	end
	local parts = {}
	for _, part in string.split(path, "/") do
		if part == ".." and #parts > 1 then
			table.remove(parts)
		elseif part ~= "." and (part ~= "" or #parts == 0) then
			table.insert(parts, part)
		end
	end
	path = table.concat(parts, "/")
	if string.lower(string.sub(path, 1, #root + 1)) == string.lower(root) .. "/" then
		return string.sub(path, #root + 2)
	end
	return if string.lower(path) == string.lower(root) then "." else path
end

-- ─── What is written down in one word ───────────────────────────────────────────────

-- Every function here works on `list(folder)`: { [name] = "dir" | "file" }, or nil when there is no such folder.
export type Look = (string) -> { [string]: string }?
local Value = {}
Ledger.Value = Value

function Value.list(look: Look, folder: string): string
	local names, found = {}, look(folder)
	if not found then
		return "-"
	end
	for name, kind in found do
		if kind == "dir" then
			table.insert(names, name .. "/")
		elseif string.match(name, "%.luau$") or string.match(name, "%.txt$") then
			table.insert(names, name)
		end
	end
	table.sort(names)
	return Ledger.hash(table.concat(names, "\n"))
end

function Value.names(entries: { string }): string
	local names = table.clone(entries)
	table.sort(names)
	return Ledger.hash(table.concat(names, "\n"))
end

local ENDS = { ".luau", ".server.luau", ".client.luau", ".txt" }
function Value.named(look: Look, path: string): string
	local folder, name = string.match(path, "^(.*)/([^/]*)$")
	local found = look(folder :: string)
	if not found then
		return "-"
	end
	local letters = if found[name :: string] == "dir" then "d" else ""
	for index, ending in ENDS do
		if found[(name :: string) .. ending] == "file" then
			letters ..= index
		end
	end
	return if letters == "" then "-" else letters
end

function Value.tree(look: Look, tops: { string }): string
	local all = {}
	local function add(folder: string)
		local found = look(folder)
		if found then
			table.insert(all, folder .. " " .. Value.list(look, folder))
			for name, kind in found do
				if kind == "dir" then
					add(folder .. "/" .. name)
				end
			end
		end
	end
	for _, top in tops do
		add(top)
	end
	table.sort(all)
	return Ledger.hash(table.concat(all, "\n"))
end

function Value.systems(list: { Layout.System }): string
	local all = {}
	for _, system in list do
		table.insert(
			all,
			table.concat(
				{ system.id, system.name, system.shared or "-", system.server or "-", system.client or "-" },
				" "
			)
		)
	end
	return Ledger.hash(table.concat(all, "\n"))
end

function Value.side(list: { Layout.System }, side: string, name: string): string
	for _, system in list do
		if system.name == name then
			return (system :: any)[side] or "-"
		end
	end
	return "-"
end

function Value.env(name: string): string
	local value = process.env[name]
	return if value then Ledger.hash(value) else "-"
end

-- ─── The runner's own files ─────────────────────────────────────────────────────────

-- `first` and every file it requires by a path, and so on: { [path from the game folder] = its text }.
local function closure(first: { string }): { [string]: string }
	local texts: { [string]: string } = {}
	local function add(file: string)
		if texts[file] then
			return
		end
		local ok, text = Ledger.patient(function()
			return fs.readFile(file)
		end)
		assert(ok, "cannot read " .. file)
		texts[file] = text
		for want in string.gmatch(text, 'require%(?%s*"([^"]+)"') do
			if string.sub(want, 1, 5) == "@lib/" then
				add("scripts/lib/" .. string.sub(want, 6) .. ".luau")
			elseif string.sub(want, 1, 1) == "." then
				local path = Ledger.short(string.gsub(file, "[^/]*$", "") .. want .. ".luau", "")
				path = string.gsub(path, "^/", "")
				if fs.isFile(path) and string.sub(path, 1, 8) ~= "content/" then -- content/Release: its Set counts, below
					add(path)
				end
			end
		end
	end
	for _, file in first do
		add(file)
	end
	return texts
end

-- What counts for every spec, in one hash, and the files the worker is made of ({ [path] = true }).
function Ledger.base(set: string, lune: string): (string, { [string]: boolean })
	local worker = closure({ "scripts/runtime/worker.luau" })
	local all = closure({ "scripts/test.luau", "scripts/runtime/worker.luau" })
	all[".luaurc"] = if fs.isFile(".luaurc") then fs.readFile(".luaurc") else ""
	all["rokit.toml"] = if fs.isFile("rokit.toml") then fs.readFile("rokit.toml") else ""
	local lines = { FORMAT, string.match(lune, "([^/]+/[^/]+)$") or lune, set, os.date("%z") }
	local files = {}
	for file in all do
		table.insert(files, file)
	end
	table.sort(files)
	for _, file in files do
		table.insert(lines, file .. " " .. Ledger.hash(all[file]))
	end
	local own = {}
	for file in worker do
		own[file] = true
	end
	return Ledger.hash(table.concat(lines, "\n")), own
end

-- ─── The runner asks ────────────────────────────────────────────────────────────────

-- Remembers what it has looked at, so make a new one for every look.
function Ledger.new(base: string)
	return setmetatable({
		base = base,
		texts = {} :: { [string]: string }, -- [file] = hash
		folders = {} :: { [string]: any }, -- [folder] = { [name] = kind } | false
		systems = {} :: { [string]: any },
		tree = nil :: string?,
	}, Ledger)
end

local function kindOf(path: string): string
	return if fs.isFile(path) then "file" elseif fs.isDir(path) then "dir" else "-"
end

-- The same, from the list of the folder it lies in when that is known.
function Ledger.Kind(self: any, path: string): string
	local folder, name = string.match(path, "^(.*)/([^/]*)$")
	if folder and self.folders[folder] ~= nil and not string.match(folder, "^systems/[^/]+$") then
		return self.folders[folder] and self.folders[folder][name] or "-"
	end
	return kindOf(path)
end

function Ledger.File(self: any, file: string): string
	local value = self.texts[file]
	if not value then
		value = "-"
		if fs.isFile(file) then
			local ok, text = Ledger.patient(function()
				return fs.readFile(file)
			end)
			value = if ok then Ledger.hash(text) else "?" -- never the same as anything
		end
		self.texts[file] = value
	end
	return value
end

-- What is in a folder of the tree; of a system only src, as the Loader has it for a spec.
function Ledger.Look(self: any, folder: string): { [string]: string }?
	local found = self.folders[folder]
	if found == nil then
		local ok, entries = pcall(fs.readDir, folder)
		if ok then
			local lean = string.match(folder, "^systems/[^/]+$") ~= nil
			found = {}
			for _, name in entries do
				if not lean or name == "src" then
					local sure = string.match(name, "%.luau$")
						or string.match(name, "%.txt$")
						or string.match(name, "%.md$")
					found[name] = if sure then "file" else kindOf(folder .. "/" .. name)
				end
			end
		else
			found = false
		end
		self.folders[folder] = found
	end
	return found or nil
end

function Ledger.Systems(self: any, folder: string): { Layout.System }
	local list = self.systems[folder]
	if not list then
		list = Layout.systems(".", folder, {
			isDir = function(path)
				local parent, name = string.match(path, "^%./(.*)/([^/]*)$")
				if not parent then
					return fs.isDir(path)
				end
				local found = self:Look(parent)
				return found ~= nil and found[name] == "dir"
			end,
			readDir = function(path)
				local names = {}
				for name in self:Look(string.sub(path, 3)) or {} do
					table.insert(names, name)
				end
				return names
			end,
		})
		self.systems[folder] = list
	end
	return list
end

function Ledger.Now(self: any, kind: string, name: string): string
	local function look(folder)
		return self:Look(folder)
	end
	if kind == "file" then
		return self:File(name)
	elseif kind == "path" then
		return self:Kind(name)
	elseif kind == "named" then
		return Value.named(look, name)
	elseif kind == "list" then
		return Value.list(look, name)
	elseif kind == "names" then
		local ok, entries = pcall(fs.readDir, name)
		return if ok then Value.names(entries) else "-"
	elseif kind == "tree" then
		self.tree = self.tree or Value.tree(look, Layout.Tops)
		return self.tree
	elseif kind == "side" then
		local folder, side, system = string.match(name, "^(.-):(%w+)/(.*)$")
		return Value.side(self:Systems(folder), side :: string, system :: string)
	elseif kind == "systems" then
		return Value.systems(self:Systems(name))
	elseif kind == "env" then
		return Value.env(name)
	end
	return "?"
end

-- Is each of these specs still what it was when it was green?
function Ledger.CheckAll(self: any, specs: { string }): { [string]: Verdict }
	local entries: { [string]: string } = {}
	together(specs, function(spec)
		local ok, text = pcall(fs.readFile, Ledger.path(spec))
		entries[spec] = if ok then text else ""
	end)
	-- First everything they name, many at once; then one by one from memory.
	local files, folders, met = {}, {}, {}
	for _, text in entries do
		for kind, name in string.gmatch(text, "\t(%l+)\t([^\n]*)") do
			local list = if kind == "file"
				then files
				elseif kind == "list" or kind == "names" then folders
				else nil
			if list and not met[kind .. name] then
				met[kind .. name] = true
				table.insert(list, name)
			end
		end
	end
	together(files, function(file)
		self:File(file)
	end)
	together(folders, function(folder)
		self:Look(folder)
	end)
	local verdicts = {}
	for _, spec in specs do
		local ok, verdict = pcall(self.Check, self, spec, entries[spec])
		verdicts[spec] = if ok
			then verdict
			else { state = "changed", why = tostring(verdict), passed = 0, seconds = 0 }
	end
	return verdicts
end

function Ledger.Check(self: any, spec: string, text: string): Verdict
	local verdict: Verdict = { state = "new", passed = 0, seconds = 0 }
	if not string.match(text, "\nend\n$") or string.sub(text, 1, #FORMAT + 1) ~= FORMAT .. "\n" then
		return verdict
	end
	local base, passed, seconds = string.match(text, "\nbase (%x+)\ngreen (%d+) ([%d%.]+)\n")
	if not base then
		return verdict
	end
	verdict.passed, verdict.seconds = tonumber(passed) or 0, tonumber(seconds) or 0
	local always = string.match(text, "\nalways ([^\n]+)")
	if always then
		verdict.state, verdict.why = "always", always
		return verdict
	end
	verdict.state = "changed"
	if base ~= self.base then
		verdict.why = "the runner itself"
		return verdict
	end
	local itself = false
	for value, kind, name in string.gmatch(text, "\n([^\t\n]+)\t(%l+)\t([^\n]*)") do
		if self:Now(kind, name) ~= value then
			verdict.why = kind .. " " .. name
			return verdict
		end
		itself = itself or (kind == "file" and name == spec)
	end
	if itself then
		verdict.state = "same"
	else
		verdict.why = "the spec file is not in its own list"
	end
	return verdict
end

-- ─── The worker writes ──────────────────────────────────────────────────────────────

-- used: { ["kind\tname"] = value }; always: { reason }.
function Ledger.write(
	spec: string,
	base: string,
	passed: number,
	seconds: number,
	used: { [string]: string },
	always: { string }
)
	local lines, keys = { FORMAT, "base " .. base, string.format("green %d %.2f", passed, seconds) }, {}
	for _, why in always do
		table.insert(lines, "always " .. why)
	end
	for key in used do
		table.insert(keys, key)
	end
	table.sort(keys)
	for _, key in keys do
		table.insert(lines, used[key] .. "\t" .. key)
	end
	table.insert(lines, "end\n")
	return Ledger.put(Ledger.path(spec), table.concat(lines, "\n"))
end

function Ledger.forget(spec: string)
	local path = Ledger.path(spec)
	if fs.isFile(path) then
		local gone = Ledger.patient(function()
			fs.removeFile(path)
		end)
		if not gone then -- then it must say nothing
			pcall(fs.writeFile, path, "")
		end
	end
end

return Ledger
