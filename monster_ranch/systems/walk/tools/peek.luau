-- For peek.py: his pieces as numbers and where they stand in each picture.   lune run systems/walk/tools/peek -- out.json scene scene ...
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local get = Loader.get
local roblox = require("@lune/roblox")
local CFrame, Vector3 = require("../../../scripts/runtime/FixedCFrame") :: any, roblox.Vector3
local Recipes = get("Packages.Craft.Recipes")
local Scenes = require("./scenes")(get, CFrame, Vector3)

local args = {}
for _, a in process.args do
	if a ~= "--" then
		table.insert(args, a)
	end
end
local out, views, used = args[1], {}, {}
for i = 2, #args do
	local made = Scenes[args[i]] or error("no scene " .. args[i])
	for _, view in made() do
		local v = {
			name = view.name,
			eye = { view.eye.X, view.eye.Y, view.eye.Z },
			to = { view.to.X, view.to.Y, view.to.Z },
			fov = view.fov or 40,
			floor = view.floor,
			things = {},
		}
		for _, one in view.things do
			used[one[1]] = true
			table.insert(v.things, { one[1], { one[2]:GetComponents() }, one[3] or 1 })
		end
		table.insert(views, v)
	end
end
local all: { [string]: any } = {}
for _, system in { "Walk", "Home", "Hills", "Decor", "WorldToon", "World_toon" } do
	local ok, kit = pcall(get, "Systems." .. system .. ".Kit")
	if ok and type(kit) == "table" then
		for name, recipe in kit do
			all[name] = recipe
		end
	end
end
for name in used do
	if not all[name] and name ~= "ground" then -- somebody else's: look everywhere
		for _, entry in (Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems)) do
			all[entry.name] = all[entry.name] or entry
		end
		break
	end
end
all["peek/hill"] = { -- what he sleeps round, for these pictures only
	landmark = true,
	make = function(make)
		local hill = make.Shape.lathe({
			{ 0, 0 },
			{ 42, 0, true },
			{ 45, 0.6 },
			{ 47, 0 },
			{ 50, 0 },
			{ 56, -2 },
			{ 66, -9 },
			{ 72, -11 },
			{ 76, -11.2 },
		}, { sides = 48, smooth = 1, colour = 0x7DD957 })
		for i = 0, 27 do
			local a = i / 28 * 2 * math.pi
			if math.abs(a - math.pi / 2) > 0.24 then
				hill:Add(
					make.Shape.ball(Vector3.new(8, 6, 6), 1):Paint(if i % 2 == 0 then 0xE9DDC8 else 0xCFC3D8),
					math.cos(a) * 44,
					1,
					math.sin(a) * 44
				)
			end
		end
		for _, x in { -9, 9 } do
			hill:Add(make.Shape.box(Vector3.new(4, 20, 4)):Paint(0xFF8FA6), x, 9, 48)
		end
		hill:Add(make.Shape.box(Vector3.new(26, 4, 5)):Paint(0xFFD45A), 0, 20, 48)
		hill:Add(make.Shape.box(Vector3.new(20, 18, 18)):Paint(0xFFF0CF), 8, 9, -8)
		hill:Add(
			make.Shape.lathe({ { 0, 14 }, { 17, 0 }, { 0, -1 } }, { sides = 4, colour = 0xFF6F61 }),
			8,
			18,
			-8
		)
		return { make.Craft.piece(hill, "SmoothPlastic") }
	end,
}
local kit, sum = {}, 0
for name in used do
	local recipe = all[name]
	if not recipe then
		print("no recipe " .. name)
		continue
	end
	local entry = {
		name = name,
		world = string.match(name, "^[^/]+"),
		make = if type(recipe) == "table" then recipe.make else recipe,
		landmark = type(recipe) == "table" and recipe.landmark == true,
	}
	local start = os.clock()
	local made = Recipes.compute(entry)
	local took = (os.clock() - start) * 1000
	local pieces = {}
	for _, one in made.pieces do
		local m = one.mesh
		table.insert(pieces, {
			v = m.vertices,
			n = m.normals,
			c = m.colours,
			f = m.face,
			fn = m.faceNormal,
			fc = m.faceColour,
			at = m.centre,
			glow = one.light or one.material == "Neon" or nil,
		})
	end
	kit[name] = pieces
	sum += made.triangles
	if string.find(name, "umble") then
		local bad = Recipes.judge(made)
		print(
			string.format(
				"%-26s %5d triangles %d pieces %4.0f ms  %s",
				name,
				made.triangles,
				#made.pieces,
				took,
				table.concat(bad, "; ")
			)
		)
	end
end
fs.writeFile(out, serde.encode("json", { views = views, kit = kit }))
