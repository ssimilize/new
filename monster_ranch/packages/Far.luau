--[[
	Far: whoever is far away is drawn by a light copy of himself. Most things of a world are at any time further away than one can tell,
	and one look down through a whole world showed 100,000 to 250,000 triangles (80,000 are allowed: systems/worlds/tests/Crowd).

	In a recipe file, last line:
		return Far.Recipes({ ["pirate/ship"] = ..., ... }, { "pirate/ship", "pirate/island" })
		                         adds "pirate/ship_far": the same thing, its skin off by at most ROUGH of its size (Shape.Thin).
		                         { "pirate/coin", 0.02 } in the list is another share for this one
		return Far.Recipes(recipes, {}, { ["pirate/mountain"] = 0.005 })
		                         nobody ever comes near: the thing itself is made light, by this share of its size
		return Far.Recipes(recipes, { "shrine/pond" }, { ["shrine/storey"] = 0.014 }, { ["shrine/pond"] = 0.03 })
		                         "shrine/pond_dim": for who is so far away that a line of ink is thinner than a point of the screen:
		                         lighter still, and without ink (which is half of a thing drawn like a comic). It needs no _far

	In a world:
		Far.Put(place, name, cframe, options) -> one, life      as place:Put, for what stands or moves by itself (live, Watch).
		                         one.instance = the thing as it is now: never keep it, it changes. `near` in the options: studs
		                         nearer than which it is itself, `dim`: studs beyond which it has no ink
		Far.Carry(place, one, cframe)      Far.Drop(place, one)      as place:Carry and place:Drop
		Far.Move(one, cframe)      for what the code moves in every frame and that has no `live`: only its pivot
		Far.Step(place, dt)      in the Step of the pack: whoever comes near gets his real form, whoever is left behind his light one

	A giant whom the code moves frame by frame and who is never far away is made of light pieces from the start (the third table).
]]

local Thin = require(script.Parent.Shape.Thin)

type Any = any

local ROUGH = 0.014 -- of the size of the thing
local NEAR = { 90, 120, 150 } -- studs, by quality: nearer than this it is itself, and so much more ...
local SIZE = 35 -- ... for every 1 of its scale
local DIM = { 260, 330, 400 } -- the same for the copy without ink
local INK = -1 -- who owns the triangles of a line (Craft)
local SLACK = 30 -- studs one has to be further away before it changes back
local RATE = 150 -- changes a second

local Far = {}
Far.Name = "_far"
Far.Dim = "_dim"

local function bare(shape: Any)
	local f, c, k, g, o = {}, {}, {}, {}, {}
	for t = 1, #shape.k do
		if shape.o[t] ~= INK then
			table.insert(k, shape.k[t])
			table.insert(g, shape.g[t])
			table.insert(o, shape.o[t])
			for i = t * 3 - 2, t * 3 do
				table.insert(f, shape.f[i])
				table.insert(c, shape.c[i])
			end
		end
	end
	shape.f, shape.c, shape.k, shape.g, shape.o = f, c, k, g, o
end

local function light(recipe: Any, rough: number, options: Any, inkless: boolean?): Any
	local make = if type(recipe) == "table" then recipe.make else recipe
	local copy = function(kitchen: Any): Any
		local pieces = make(kitchen)
		for _, piece in if pieces.shape then { pieces } else pieces do
			local ax, ay, az, bx, by, bz = piece.shape:Bounds()
			if inkless then
				bare(piece.shape)
			end
			Thin.Shape(piece.shape, math.max(bx - ax, by - ay, bz - az) * rough, options)
		end
		return pieces
	end
	return if type(recipe) == "table" then { landmark = recipe.landmark, make = copy } else copy
end

function Far.Recipes(
	recipes: { [string]: Any },
	names: { any },
	only: { [string]: number }?,
	dim: { [string]: number }?
): { [string]: Any }
	for name, rough in dim or {} do
		recipes[name .. Far.Dim] = light(recipes[name], rough, { colour = 48, turn = 50 }, true)
	end
	for _, value in names do
		local name, rough = value, ROUGH
		if type(value) == "table" then
			name, rough = value[1], value[2]
		end
		recipes[name .. Far.Name] = light(recipes[name], rough, { colour = 48, turn = 50 })
	end
	for name, rough in only or {} do
		recipes[name] = light(recipes[name], rough, { colour = 36, turn = 42 })
	end
	return recipes
end

-- 1 the thing itself, 2 its light copy, 3 the one without ink; `level` is what it is now.
local function choose(far: Any, away: number, level: number): number
	if far.names[3] and away > far.dim + (if level == 3 then 0 else SLACK) then
		return 3
	end
	return if far.names[2] and away > far.near + (if level >= 2 then 0 else SLACK) then 2 else 1
end

function Far.Put(place: Any, name: string, cframe: CFrame, options: Any): (Any, Any)
	local o = options or {}
	-- A picture has one look, from anywhere: everything is itself. And some things have no light copy.
	local all = if place.Still then {} else place.Kit:_all()
	local far: Any = {
		names = {
			name,
			all[name .. Far.Name] and name .. Far.Name or false,
			all[name .. Far.Dim] and name .. Far.Dim or false,
		},
		near = o.near or NEAR[place.Quality] + SIZE * (o.scale or 1),
		dim = o.dim or DIM[place.Quality] + SIZE * (o.scale or 1),
		at = cframe.Position,
	}
	local many = far.names[2] or far.names[3]
	far.level = if many then choose(far, (far.at - place:Eye()).Magnitude, 3) else 1
	local thing, life = place:Put(far.names[far.level], cframe, options)
	local one = place:_record(thing)
	if many then
		one.far = far
		place.Data.far = place.Data.far or {}
		table.insert(place.Data.far, one)
	end
	return one, life
end

function Far.Carry(place: Any, one: Any, cframe: CFrame)
	if one.far then
		one.far.at = cframe.Position
	end
	place:Carry(one.instance, cframe)
end

function Far.Move(one: Any, cframe: CFrame)
	if one.far then
		one.far.at = cframe.Position
	end
	one.instance:PivotTo(cframe)
end

function Far.Drop(place: Any, one: Any)
	place:Drop(one.instance)
end

function Far.Step(place: Any, dt: number)
	local list, eye = place.Data.far, place:Eye()
	if not list then
		return
	end
	place.Data.changes = math.min((place.Data.changes or 0) + dt * RATE, 20)
	for index = #list, 1, -1 do
		local one = list[index]
		local far = one.far
		if one.lost then
			table.remove(list, index)
		elseif place.Data.changes >= 1 then
			local level = choose(far, (far.at - eye).Magnitude, far.level)
			if level ~= far.level then
				place.Data.changes -= 1
				far.level = level
				place:_change(one, far.names[level])
			end
		end
	end
end

return Far
