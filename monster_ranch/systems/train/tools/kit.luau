-- The shapes of all things in the shots of dry.spec as triangles, once each: lune run systems/train/tools/kit -- <folder> <out.json>
local fs, process, serde = require("@lune/fs"), require("@lune/process"), require("@lune/serde")
local Vector3 = (require("@lune/roblox") :: any).Vector3
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local args = {}
for _, a in process.args do
	if a ~= "--" then
		table.insert(args, a)
	end
end
local used, kit = {}, {}
if fs.isFile(args[2]) then -- those of others do not change while I look at mine
	for name, pieces in serde.decode("json", fs.readFile(args[2])) do
		if string.sub(name, 1, 6) ~= "train/" then
			kit[name] = pieces
		end
	end
end
for _, file in fs.readDir(args[1]) do
	for _, thing in serde.decode("json", fs.readFile(args[1] .. "/" .. file)).things do
		used[thing[1]] = true
	end
end
local Recipes, Shape = Loader.get("Packages.Craft.Recipes"), Loader.get("Packages.Shape")
local function flat(s, glow, clear)
	local c = {}
	for k, colour in s.c do
		c[k] = if type(colour) == "number" then colour else 0
	end
	return { x = s.x, y = s.y, z = s.z, f = s.f, c = c, glow = glow, clear = clear }
end
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	if used[entry.name] and not kit[entry.name] then
		local fine, made = pcall(Recipes.compute, entry)
		if fine then
			kit[entry.name] = {}
			for _, one in made.pieces do
				table.insert(
					kit[entry.name],
					flat(one.shape, one.light or one.material == "Neon" or nil, one.transparency)
				)
			end
		else
			print("BAD", entry.name, made)
		end
	end
end
-- She, one high, looking along -z: only to see how large and where.
local her = Shape.ball(Vector3.new(0.62, 0.56, 0.72), 3):Paint(0xFFB347):Move(0, 0.36, 0.06)
her:Add(Shape.ball(Vector3.new(0.6, 0.52, 0.54), 3):Paint(0xFFC46B), 0, 0.66, -0.24)
for side = -1, 1, 2 do
	her:Add(Shape.ball(Vector3.new(0.14, 0.26, 0.1), 2):Paint(0xE8863A), side * 0.2, 0.94, -0.18)
	her:Add(Shape.ball(Vector3.new(0.09, 0.12, 0.05), 1):Paint(0x2A2140), side * 0.13, 0.68, -0.5)
	for deep = -1, 1, 2 do
		her:Add(Shape.ball(Vector3.new(0.2, 0.24, 0.22), 1):Paint(0xE8863A), side * 0.18, 0.1, deep * 0.2)
	end
end
kit["zz/her"] = { flat(her) }
fs.writeFile(args[2], serde.encode("json", kit))
