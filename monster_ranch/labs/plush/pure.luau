-- Pure specs of Plush with the true loader, without a place in the queue:  lune run labs/plush/pure mother slope
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
local Expect = require("../../scripts/runtime/Expect")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local good, bad = 0, 0
for _, name in process.args do
	require("../../systems/plush/tests/" .. name .. ".spec")({
		describe = function(_, fn)
			fn()
		end,
		it = function(what, fn)
			local ok, why = pcall(fn)
			good, bad = good + (if ok then 1 else 0), bad + (if ok then 0 else 1)
			print(if ok then "ok  " else "FAIL", what, if ok then "" else tostring(why))
		end,
		expect = Expect,
		Shared = function(system, module)
			return Loader.get("Systems." .. system .. "." .. module)
		end,
		Content = function(module)
			return Loader.get("Content." .. module)
		end,
	})
end
print(good .. " passed, " .. bad .. " failed")
