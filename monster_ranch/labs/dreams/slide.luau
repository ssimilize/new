-- Does riding let go of a wall one slides along the wrong way? A long wall ahead (z < 0), thumb forward and a little left, body moving right.
--   lune run labs/dreams/slide
local fs, luau = require("@lune/fs"), require("@lune/luau")
local loaded = {}
local function node(path)
	return setmetatable({}, {
		__index = function(_, k)
			if k == "Path" then
				return path
			end
			if k == "Parent" then
				return node(string.match(path, "^(.*)/[^/]+$"))
			end
			return node(path .. "/" .. k)
		end,
	})
end
local function load(one)
	local path = string.gsub(
		string.gsub(string.gsub(one.Path, "^RS/Content/", "content/"), "^RS/Packages/", "packages/"),
		"^RS/Systems/Mount/",
		"systems/mount/src/shared/"
	)
	if loaded[path] == nil then
		local file = if fs.isFile(path .. ".luau") then path .. ".luau" else path .. "/init.luau"
		loaded[path] = luau.load(fs.readFile(file), {
			debugName = path,
			environment = {
				game = {
					GetService = function()
						return node("RS")
					end,
				},
				script = node(path),
				require = load,
			},
		})()
	end
	return loaded[path]
end
local Motion = load(node("RS/Systems/Mount/Motion"))
for _, deg in { 85, 70, 50, 38, 20 } do
	for size = 0, 3 do
		local me = Motion.new(0, 60, 40, 0, size)
		me.vx, me.vz = 20, 0
		local world = {
			ground = function()
				return 60
			end,
			floor = function()
				return nil
			end,
			roof = function()
				return math.huge
			end,
			push = function(x, z, r)
				if z < r then
					return x, r, { id = "wall" }, r - z
				end
				return x, z, nil, 0
			end,
		}
		local a = math.rad(deg)
		local line = {}
		for i = 1, 180 do
			Motion.step(
				me,
				{ x = -math.cos(a), z = -math.sin(a), hold = false, press = false },
				1 / 60,
				world
			)
			if i % 45 == 0 then
				table.insert(line, string.format("%.1f s: x %.1f vx %.1f", i / 60, me.x, me.vx))
			end
		end
		print("thumb", deg, "off the wall, size", size, table.concat(line, "   "))
	end
end
