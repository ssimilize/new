--!strict
--[[
	Recipes: from the recipe files of all systems to finished numbers. Pure, shared by the server's kit, the
	client's kit, the specs and scripts/kit.luau.

		Recipes.collect(ReplicatedStorage.Systems) -> list, problems      every system's module or folder `Kit`
		    list = { { name, world, make, landmark, order } } in the order they are baked
		Recipes.Index = { [system] = { [module] = { [name] = is it a landmark } } }      with it a file is only read when the first
		    thing of it is made. In a built place it lies beside this file (scripts/kits writes it there, 253 files less at
		    the start of a phone); in the working tree there is none, so a new recipe is never missing
		Recipes.dressed(entry, stuff) -> entry | nil      the same thing made of another stuff (an id of content/Stuffs), "toon/barn@jelly"
		Recipes.compute(entry) -> { name, landmark, pieces, plain, triangles }
		    pieces = { { mesh = numbers for an EditableMesh, material, transparency, reflectance, light, blink, tile, span } }
		    plain = { { kind, cframe-ready numbers, size, colour, material, ... } } at most Recipes.PLAIN
		Recipes.judge(result) -> { "what is wrong", ... }

	A recipe is a function(make) -> pieces, or { make = function, landmark = true } for the big things (island, house).
	One that needs more triangles than that says how many in its own file, { make = function, most = 8000 }, never above MOST,
	and has a reason: every 10,000 of them cost a phone 0.9 of its 64 MB (Bake.megabytes).
	make = { Shape, Craft, name, world = its row of content/Worlds, colours = its colours as numbers, random = Rng }.
	The word before the first slash is the world; any other word ("ranch/fence") gets the look of Toon Meadows.
]]

local Packages = script.Parent.Parent
local Content = Packages.Parent.Content

local Craft = require(script.Parent)
local Rng = require(Packages.Rng)
local Shape = require(Packages.Shape)
local Shelf = require(Packages.Shelf)
local Stuffs = require(Content.Stuffs)
local Worlds = require(Content.Worlds)

type Any = any

local Recipes = {}

local built = script.Parent:FindFirstChild("Index")
Recipes.Index = (if built then (require :: any)(built) else nil) :: Any

Recipes.TRIANGLES = 2500
Recipes.LANDMARK = 6000
Recipes.MOST = 10000
Recipes.WORLD = 60000
-- Exceptions, by the world's name: its giants have carved faces (Craft.Faces.carve), 2500 triangles each where a flat one has
-- 700. In return fewer things stand there: never more than 80,000 of them in one picture, 45,000 on average (tests/crowd.spec of each).
Recipes.CARVED = {
	clay = 80000,
	plush = 72000,
	foil = 75000,
	fluff = 72000,
	painted = 75000,
	jelly = 70000,
	film = 72000,
	moon = 75000,
	toon = 80000, -- the meadows of the open world stand on it as well
}
-- Not one place but the ground of nine whole lands, of which a phone has what stands around her: 160,000 are 14 of its 64 MB.
Recipes.LAND = 160000
Recipes.PLAIN = 12

-- What one system may make for one world.
function Recipes.most(world: string, system: string): number
	return if system == "World" .. string.upper(string.sub(world, 1, 1)) .. string.sub(world, 2)
		then Recipes.CARVED[world] or Recipes.WORLD
		elseif system == "Land" then Recipes.LAND
		else Recipes.WORLD
end

local function rank(world: string): number
	for i, row in Worlds.List :: { Any } do
		if row.id == world then
			return if i == 1 then 0 else i + 1
		end
	end
	return 1 -- the ranch and everything else that is on the ground: straight after Toon Meadows
end

-- The recipes of a file nobody has read yet: the first thing that is made of it reads it, and gets it from its shelf when it lies on one.
local function later(folder: Any, file: string, names: { [string]: boolean }): { [string]: Any }
	local out = {}
	for name, landmark in names do
		out[name] = {
			landmark = landmark,
			make = function(...)
				local all = Shelf.load(folder, file)
				if not all then
					error(name .. ": its recipe did not come", 0)
				end
				local recipe = all[name]
				return (if type(recipe) == "table" then recipe.make else recipe)(...)
			end,
		}
	end
	return out
end

function Recipes.collect(systems: Any): ({ Any }, { string })
	local list, problems, seen = {}, {}, {}
	for _, system in systems:GetChildren() do
		local kit = system:FindFirstChild("Kit")
		local files = {} -- { its folder, its name }: some lie on a shelf
		if if kit then kit:IsA("ModuleScript") else Shelf.has(system, "Kit") then
			table.insert(files, { system, "Kit" })
		end
		for _, name in if kit then Shelf.names(kit) else {} do
			local child = kit:FindFirstChild(name)
			if not child or child:IsA("ModuleScript") then
				table.insert(files, { kit, name })
			end
		end
		local known = Recipes.Index and Recipes.Index[system.Name]
		for _, file in files do
			local folder: Any, called: string = file[1], file[2]
			local ok, recipes = true, known and known[called] :: Any
			if recipes then
				recipes = later(folder, called, recipes)
			else
				ok, recipes = pcall(Shelf.load, folder, called)
			end
			if not ok or type(recipes) ~= "table" then
				table.insert(
					problems,
					string.format("%s: %s does not load: %s", system.Name, called, tostring(recipes))
				)
				continue
			end
			for name, recipe in recipes :: { [string]: Any } do
				local make = if type(recipe) == "table" then recipe.make else recipe
				if type(make) ~= "function" then
					table.insert(problems, string.format("%s: %s is not a recipe", system.Name, name))
				elseif seen[name] then
					table.insert(
						problems,
						string.format("%s is made twice: in %s and in %s", name, seen[name], system.Name)
					)
				else
					seen[name] = system.Name
					local world = string.match(name, "^[^/]+") or name
					table.insert(list, {
						name = name,
						system = system.Name,
						world = world,
						make = make,
						landmark = type(recipe) == "table" and recipe.landmark == true,
						most = type(recipe) == "table" and recipe.most or nil,
						order = rank(world),
					})
				end
			end
		end
	end
	table.sort(list, function(a, b)
		return if a.order ~= b.order then a.order < b.order else a.name < b.name
	end)
	return list, problems
end

function Recipes.dressed(entry: Any, stuff: string): Any
	local row = Stuffs.ById[stuff]
	if not row then
		return nil
	end
	return {
		name = entry.name .. "@" .. stuff,
		system = entry.system,
		world = entry.world,
		make = entry.make,
		landmark = entry.landmark,
		order = entry.order,
		craft = row.land,
	}
end

local function kitchen(entry: Any): Any
	local world: Any = Worlds.ById[entry.world] or Worlds.ById.toon
	local colours = {}
	for key, value in world.colours :: Any do
		colours[key] = Shape.Colour.of(value)
	end
	return {
		Shape = Shape,
		Craft = if entry.craft then Craft.as(entry.craft) else Craft,
		name = entry.name,
		world = world,
		colours = colours,
		random = Rng.new(Rng.hash((string.gsub(entry.name, "@.*$", "")))), -- the same on every server and in every test
	}
end

-- A big body that stands and is mostly air: an arch, the frame of a picture. The box around it is a wall that hides whatever is
-- behind it (the rainbow over the gate did, until it was baked), so the plain version goes without it.
local function airy(part: Any): boolean
	local x, y, z = part.sx, part.sy, part.sz
	local thin = math.min(x, y, z)
	return part.kind == "box"
		and y > thin
		and x + y + z - thin - math.max(x, y, z) >= 8
		and part.area < 0.42 * 2 * (x * y + y * z + x * z)
end

local function plainly(entry: Any): Any
	local own = table.clone(entry)
	own.craft = nil
	return own
end

function Recipes.compute(entry: Any): Any
	local pieces
	if entry.craft then
		-- A few recipes reach into the pieces their own craft gives; those cannot be made of anything else and stay what they are.
		local ok, made = pcall(entry.make, kitchen(entry))
		pieces = if ok then made else entry.make(kitchen(plainly(entry)))
	else
		pieces = entry.make(kitchen(entry))
	end
	if type(pieces) == "table" and pieces.shape then
		pieces = { pieces }
	end
	if type(pieces) ~= "table" or #pieces == 0 then
		error(entry.name .. " gave no pieces", 0)
	end
	local out = {
		name = entry.name,
		landmark = entry.landmark,
		most = entry.most,
		pieces = {},
		plain = {},
		triangles = 0,
		bad = {},
	}
	local plain, walls = {}, {}
	for _, one in pieces :: { Any } do
		for _, part in one.shape:Fit() do
			-- Thinner than this is a detail nobody misses.
			if math.min(part.sx, part.sy, part.sz) > 0.02 then
				table.insert(if airy(part) then walls else plain, {
					kind = part.kind,
					position = { part.x, part.y, part.z },
					size = { part.sx, part.sy, part.sz },
					r = part.r,
					colour = part.colour,
					volume = part.volume,
					material = if one.light then "Neon" else "SmoothPlastic",
					transparency = one.transparency,
				})
			end
		end
		local span = if one.tile then Craft.Tiles.span(one) else nil
		local mesh = one.shape:Finish(span)
		if mesh.triangles == 0 then
			continue -- an empty mesh (a second material that nothing took): the engine refuses to bake it, and the whole thing with it
		end
		out.triangles += mesh.triangles
		table.insert(out.pieces, {
			mesh = mesh,
			material = one.material,
			transparency = one.transparency or 0,
			reflectance = one.reflectance or 0,
			light = one.light,
			blink = one.blink,
			dusk = one.dusk,
			tile = one.tile or nil,
			span = span, -- studs, one picture of it
			problems = nil,
			shape = one.shape,
		})
	end
	if #plain == 0 then -- nothing else is there: better a wall than nothing
		plain = walls
	end
	table.sort(plain, function(a, b)
		return a.volume > b.volume
	end)
	for i = 1, math.min(#plain, Recipes.PLAIN) do
		out.plain[i] = plain[i]
	end
	return out
end

-- For the specs and scripts/kit.luau; costs more than the recipe itself.
function Recipes.judge(result: Any): { string }
	local problems = {}
	local limit = math.min(
		result.most or (if result.landmark then Recipes.LANDMARK else Recipes.TRIANGLES),
		Recipes.MOST
	)
	if result.triangles > limit then
		table.insert(problems, string.format("%d triangles, at most %d", result.triangles, limit))
	end
	for i, piece in result.pieces do
		local bad = piece.shape:Problems()
		if bad.inside > 0 then
			table.insert(problems, string.format("piece %d: %d bodies inside out", i, bad.inside))
		end
	end
	return problems
end

return Recipes
