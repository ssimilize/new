-- The things of the train in groups, for look.sh: also counts triangles and says what is wrong with a thing.
-- lune run systems/train/tools/look -- out.json group ...
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local Loader = require("../../../scripts/runtime/Loader")
local FixedCFrame = require("../../../scripts/runtime/FixedCFrame")
local CFrame = FixedCFrame :: any
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local args = {}
for _, a in process.args do
	if a ~= "--" then
		table.insert(args, a)
	end
end
local Recipes = Loader.get("Packages.Craft.Recipes")
local GROUPS = require("./groups")
local views, used = {}, {}
for i = 2, #args do
	local group = GROUPS[args[i]]
	local things = {}
	group.put(function(name, x, y, z, turn, scale, tilt)
		used[name] = true
		local at = CFrame.new(x, y, z)
			* CFrame.Angles(0, math.rad(turn or 0), 0)
			* CFrame.Angles(math.rad(tilt or 0), 0, 0)
		table.insert(things, { name, { at:GetComponents() }, scale or 1, -1 })
	end)
	for n, eye in group.eyes do
		table.insert(views, {
			name = args[i] .. n,
			eye = eye[1],
			to = eye[2],
			fov = eye[3] or 50,
			ground = if group.floor == false
				then {}
				else {
					{
						n = 2,
						step = 300,
						x = -300,
						z = -300,
						h = { 0, 0, 0, 0, 0, 0, 0, 0, 0 },
						c = table.create(9, 0x74CC58),
					},
				},
			tiles = {},
			things = things,
		})
	end
end
local kit = {}
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	if used[entry.name] then
		local fine, made = pcall(Recipes.compute, entry)
		if not fine then
			print("BAD", entry.name, made)
			continue
		end
		if string.find(entry.name, "train/", 1, true) then
			print(entry.name, made.triangles, table.concat(Recipes.judge(made), "; "))
		end
		local pieces = {}
		for _, one in made.pieces do
			local s, c = one.shape, {}
			for k, colour in s.c do
				c[k] = if type(colour) == "number" then colour else 0
			end
			table.insert(pieces, {
				x = s.x,
				y = s.y,
				z = s.z,
				f = s.f,
				c = c,
				glow = one.light or one.material == "Neon" or nil,
				clear = one.transparency,
			})
		end
		kit[entry.name] = pieces
	end
end
fs.writeFile(args[1], serde.encode("json", { views = views, kit = kit }))
