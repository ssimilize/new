-- Runs a spec that needs no server and no client at once, without the line:  lune run labs/body/quick systems/mount/tests/sight.spec.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
local expect = require("../../scripts/runtime/Expect")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local t = { expect = expect, warnings = {}, Roblox = require("@lune/roblox") }
function t.Shared(system, module)
	return Loader.get("Systems." .. system .. "." .. module)
end
function t.Content(name)
	return Loader.get("Content." .. name)
end
function t.Core(side, path)
	return Loader.get((if side == "client" then "ClientCore." else "Core.") .. path)
end
function t.Package(name)
	return Loader.get("Packages." .. name)
end
function t.describe(_, fn)
	fn()
end
local good, bad = 0, 0
function t.it(name, fn)
	local began = os.clock()
	local ok, err = xpcall(fn, function(e)
		return tostring(e) .. "\n" .. debug.traceback()
	end)
	good += if ok then 1 else 0
	bad += if ok then 0 else 1
	print(string.format("%s %s  %.0f ms", if ok then "ok  " else "FAIL", name, (os.clock() - began) * 1000))
	if not ok then
		print(string.sub(err, 1, 900))
	end
end
local file = process.args[1]
luau.load(fs.readFile(file), { debugName = file })()(t)
print(good .. " good, " .. bad .. " bad")
