--[[
	Runs the cases of a spec that need no kernel, at once and without the line; those that boot one are left out.

		lune run labs/hollow/pure core/tests/bug3_hills.spec.luau [words of a case]
]]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
local expect = require("../../scripts/runtime/Expect")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))

local BOOTS = "needs a kernel"
local boots = setmetatable({}, {
	__index = function()
		error(BOOTS, 0)
	end,
})
local t = {
	expect = expect,
	warnings = {},
	Roblox = require("@lune/roblox"),
	TestKernel = boots,
	ClientHarness = boots,
	Shared = function(system, module)
		return Loader.get("Systems." .. system .. "." .. module)
	end,
	Server = function(system, module)
		return Loader.get("ServerSystems." .. system .. "." .. module)
	end,
	Content = function(name)
		return Loader.get("Content." .. name)
	end,
	Package = function(name)
		return Loader.get("Packages." .. name)
	end,
	describe = function(_, fn)
		fn()
	end,
}

local file, words = process.args[1], process.args[2]
local function read(path: string): any
	local env = {
		require = function(name: string)
			local at = string.gsub(name, "^[%./]+", "")
			at = if string.sub(name, 1, 2) == "./" then string.gsub(path, "[^/]+$", "") .. at else at
			return read(at .. ".luau")
		end,
	}
	return luau.load(fs.readFile(path), { debugName = path, environment = env })()
end

local good, bad, left = 0, 0, 0
function t.it(name, fn)
	if words and not string.find(name, words, 1, true) then
		return
	end
	local began = os.clock()
	local ok, err = xpcall(fn, function(e)
		return if e == BOOTS then BOOTS else tostring(e) .. "\n" .. debug.traceback()
	end)
	if err == BOOTS then
		left += 1
		return
	end
	good += if ok then 1 else 0
	bad += if ok then 0 else 1
	print(string.format("%s %s  %.0f ms", if ok then "ok  " else "FAIL", name, (os.clock() - began) * 1000))
	if not ok then
		print(string.sub(err, 1, 900))
	end
end
read(file)(t)
print(good .. " good, " .. bad .. " bad, " .. left .. " need a kernel")
