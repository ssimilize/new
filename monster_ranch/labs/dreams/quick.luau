-- Runs pure specs of dreams without the mock of the engine: seconds instead of a place in the queue. The real run stays scripts/test.
--   lune run labs/dreams/quick solver plan ride          only=river: just the tests with this in their name
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local roblox = require("@lune/roblox")
local loaded = {}
local function node(path)
	return setmetatable({}, {
		__index = function(_, key)
			if key == "Path" then
				return path
			end
			if key == "Name" then
				return string.match(path, "[^/]+$")
			end
			if key == "Parent" then
				return node(string.match(path, "^(.*)/[^/]+$"))
			end
			return node(path .. "/" .. key)
		end,
	})
end
local function file(path)
	path = string.gsub(path, "^RS/Content/", "content/")
	path = string.gsub(path, "^RS/Packages/", "packages/")
	path = string.gsub(path, "^RS/Systems/(%u)([%w_]*)/", function(a, b)
		return "systems/" .. string.lower(a) .. b .. "/src/shared/"
	end)
	for _, tail in { ".luau", "/init.luau" } do
		if fs.isFile(path .. tail) then
			return path .. tail
		end
	end
	error("no module " .. path)
end
local function load(one)
	local path = one.Path
	if loaded[path] == nil then
		loaded[path] = luau.load(fs.readFile(file(path)), {
			debugName = path,
			environment = {
				game = {
					GetService = function()
						return node("RS")
					end,
				},
				script = node(path),
				require = load,
				Color3 = roblox.Color3,
				Vector3 = roblox.Vector3,
				Vector2 = roblox.Vector2,
				CFrame = roblox.CFrame,
				Enum = roblox.Enum,
			},
			codegenEnabled = true,
		})()
	end
	return loaded[path]
end
local passed, failed = 0, 0
local only
for _, one in process.args do
	only = string.match(one, "^only=(.+)$") or only
end
for _, name in process.args do
	if string.find(name, "=") then
		continue
	end
	local spec = luau.load(
		fs.readFile(
			"systems/"
				.. (string.match(name, "^(.+)/") or "dreams")
				.. "/tests/"
				.. string.match(name, "[^/]+$")
				.. ".spec.luau"
		),
		{ debugName = name, codegenEnabled = true }
	)()
	spec({
		describe = function(_, fn)
			fn()
		end,
		it = function(what, fn)
			if only and not string.find(what, only, 1, true) then
				return
			end
			local start = os.clock()
			local ok, why = xpcall(fn, function(e)
				return tostring(e)
			end)
			if ok then
				passed += 1
			else
				failed += 1
			end
			print(
				string.format(
					"%s %s (%.1f s)%s",
					if ok then "ok  " else "FAIL",
					what,
					os.clock() - start,
					if ok then "" else "\n" .. string.sub(why, 1, 1200)
				)
			)
		end,
		expect = function(value)
			local function same(a, b)
				if type(a) ~= "table" or type(b) ~= "table" then
					return a == b
				end
				for k, v in a do
					if not same(v, b[k]) then
						return false
					end
				end
				for k in b do
					if a[k] == nil then
						return false
					end
				end
				return true
			end
			return {
				toBe = function(want)
					if value ~= want then
						error(`expected {value} to be {want}`, 2)
					end
				end,
				toEqual = function(want)
					if not same(value, want) then
						error("not equal", 2)
					end
				end,
			}
		end,
		Shared = function(system, module)
			return load(node("RS/Systems/" .. system .. "/" .. module))
		end,
		Content = function(module)
			return load(node("RS/Content/" .. module))
		end,
		Package = function(module)
			return load(node("RS/Packages/" .. module))
		end,
	})
end
print(passed .. " passed, " .. failed .. " failed")
