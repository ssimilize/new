--[[
	The spec of the pieces (systems/hero/tests/Pieces.luau), asked only for the clothes, backs and heads of a few sets: seconds instead of
	minutes, and little memory. The whole spec still has the last word.
		lune run systems/hero_wear/tools/check encore foxlantern
	A piece without a set is asked for by its own name: ... check weathercrown
]]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../../scripts/runtime/Loader")
local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
Loader.setGlobal("warn", function() end)
local expect = require("../../../scripts/runtime/Expect")

local begin = os.clock()
local sets = {}
for _, name in process.args do
	sets[name] = true
end
-- Only these systems and files are there.
local dirs = { [ROOT .. "/systems"] = {} }
local many = 0
for _, system in { "hero_wear", "hero_wings", "hero_hair" } do
	local home = ROOT .. "/systems/" .. system .. "/src/shared/Wear"
	local slots = {}
	for _, slot in Loader.dirs[home] do
		local mine = {}
		for _, file in Loader.dirs[home .. "/" .. slot] or {} do
			local source = Loader.files and Loader.files[home .. "/" .. slot .. "/" .. file]
			if type(source) ~= "string" then
				source = fs.readFile(home .. "/" .. slot .. "/" .. file)
			end
			if
				sets[string.match(source, 'set = "(%w+)"') or ""] or sets[string.gsub(file, "%.luau$", "")]
			then
				table.insert(mine, file)
				many += 1
			end
		end
		if #mine > 0 then
			table.insert(slots, slot)
			dirs[home .. "/" .. slot] = mine
		end
	end
	if #slots > 0 then
		table.insert(dirs[ROOT .. "/systems"], system)
		dirs[home] = slots
	end
end

local passed, failed = 0, 0
local skip = false
local t = {
	expect = expect,
	Loader = setmetatable({ dirs = dirs }, { __index = Loader }),
	Roblox = roblox,
	Root = ROOT,
}
function t.Package(name: string): any
	return Loader.get("Packages." .. name)
end
function t.Shared(system: string, module: string): any
	return Loader.get("Systems." .. system .. "." .. module)
end
function t.describe(name: string, fn: () -> ())
	skip = name ~= "Pieces" and name ~= "Hair"
	fn()
end
function t.it(name: string, fn: () -> ())
	if skip or name == "are there" then
		return
	end
	local ok, err = pcall(fn)
	if ok then
		passed += 1
	else
		failed += 1
		print("FAIL " .. name .. ": " .. string.gsub(tostring(err), "\n.*", ""))
	end
end
local file = "systems/hero/tests/Pieces"
luau.load(fs.readFile(file .. ".luau"), { debugName = "@" .. file })()(t, 1, 1)
print(string.format("%d pieces: %d passed, %d failed, %.0f s", many, passed, failed, os.clock() - begin))
process.exit(if failed > 0 then 1 else 0)
