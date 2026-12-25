--[[
	Bake: from the numbers of a recipe to instances, a little per frame. Used by the server's kit and the client's kit.

		local line = Bake.new({ slice = 0.004, atOnce = 5, next = fn, done = fn })
		    next() -> entry or nil          the next recipe to make (see Recipes.collect)
		    computed(entry, result)         optional: its numbers are there, the plain version can be shown
		    wants(entry) -> boolean         optional: false = the numbers were enough, do not bake
		    done(entry, instance, problem)  the finished template, or nil and why not
		line:Go()       takes work until next() gives nothing; call it again when there is more
		line:Destroy()

		Bake.template(name, parts) -> MeshPart or Model    several pieces become one Model
		Bake.plain(plain) -> { Part }                      the plain version of a recipe, placed around the origin
		Bake.memory(limit) -> { Add(triangles), Budget }   how many MB the baked things take, through MemoryBudget
		Bake.megabytes(triangles) -> number                what so many triangles weigh

	An EditableMesh lives only from its first vertex to the end of its bake. All work of a line together stays under
	`slice` seconds a frame (or a function that says it): long computations stop in Shape.Rest, long lists are handed over in chunks.
]]

local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")

local MemoryBudget = require(script.Parent.Parent.MemoryBudget)
local Glow = require(script.Parent.Glow)
local Recipes = require(script.Parent.Recipes)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Bake = {}
Bake.__index = Bake

local CHUNK = 900 -- vertices or triangles handed over at a time: about a millisecond

function Bake.new(options: Any)
	return setmetatable({
		_options = options,
		_busy = 0,
		_waiting = {},
		_threads = {},
		_meshes = {}, -- the EditableMeshes that are open right now
		_started = 0,
		_connection = nil,
	}, Bake)
end

function Bake:_slice(): number
	local slice = self._options.slice
	return if type(slice) == "function" then slice() else slice
end

-- Lets a frame pass when this one has had its share.
function Bake:_rest(always: boolean?)
	if self.dead then
		coroutine.yield() -- for good: the line is gone
	end
	if always or os.clock() - self._started > self:_slice() then
		table.insert(self._waiting, coroutine.running())
		coroutine.yield()
	end
end

function Bake:_frame()
	self._started = os.clock()
	local waiting = self._waiting
	-- Those who stop again wait for the next frame, so a snapshot of the count is enough.
	for _ = 1, #waiting do
		if os.clock() - self._started > self:_slice() then
			return
		end
		task.spawn(table.remove(waiting, 1))
	end
end

local function vectors(numbers: { number }, from: number, to: number): { Vector3 }
	local out = table.create(to - from + 1)
	for i = from, to do
		out[i - from + 1] = Vector3.new(numbers[i * 3 - 2], numbers[i * 3 - 1], numbers[i * 3])
	end
	return out
end

-- Hands over `count` things in chunks and gives all their ids.
function Bake:_add(count: number, add: (number, number) -> { number }): { number }
	local ids = table.create(count)
	for from = 1, count, CHUNK do
		table.move(add(from, math.min(from + CHUNK - 1, count)), 1, CHUNK, from, ids)
		self:_rest()
	end
	return ids
end

function Bake:_fill(mesh: Any, data: Any)
	local Attribute = Enum.MeshAttribute
	local vertices = self:_add(#data.vertices // 3, function(a, b)
		return mesh:BatchAdd(Attribute.Vertex, vectors(data.vertices, a, b))
	end)
	local normals = self:_add(#data.normals // 3, function(a, b)
		return mesh:BatchAdd(Attribute.Normal, vectors(data.normals, a, b))
	end)
	local uvs = self:_add(#data.uvs // 2, function(a, b)
		local out = table.create(b - a + 1)
		for i = a, b do
			out[i - a + 1] = Vector2.new(data.uvs[i * 2 - 1], data.uvs[i * 2])
		end
		return mesh:BatchAdd(Attribute.UV, out)
	end)
	local colours = self:_add(#data.colours, function(a, b)
		local out, solid = table.create(b - a + 1), table.create(b - a + 1, 1)
		for i = a, b do
			out[i - a + 1] = Shape.Colour.color3(data.colours[i])
		end
		return mesh:BatchAdd(Attribute.Color, out, solid)
	end)
	local function corners(ids: { number }, of: { number }, a: number, b: number)
		local out = table.create(b - a + 1)
		for t = a, b do
			out[t - a + 1] = { ids[of[t * 3 - 2]], ids[of[t * 3 - 1]], ids[of[t * 3]] }
		end
		return out
	end
	self:_add(data.triangles, function(a, b)
		local faces = mesh:BatchAdd(Attribute.Face, corners(vertices, data.face, a, b))
		mesh:BatchSetFaceAttributes(faces, corners(normals, data.faceNormal, a, b))
		mesh:BatchSetFaceAttributes(faces, corners(uvs, data.faceUv, a, b))
		mesh:BatchSetFaceAttributes(faces, corners(colours, data.faceColour, a, b))
		return faces
	end)
end

local function settle(part: BasePart)
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
end

-- One piece of a recipe -> a MeshPart whose pivot is the origin of the recipe.
function Bake:_piece(piece: Any): BasePart
	local mesh = (AssetService :: Any):CreateEditableMesh()
	if not mesh then
		error("no memory left for editable meshes", 0)
	end
	self._meshes[mesh] = true
	local fine, content = pcall(function()
		self:_fill(mesh, piece.mesh)
		local result, baked = (AssetService :: Any):CreateDataModelContentAsync(
			(Content :: Any).fromObject(mesh)
		)
		if result ~= (Enum :: Any).CreateContentResult.Success then
			error("the bake gave " .. tostring(result), 0)
		end
		return baked
	end)
	self._meshes[mesh] = nil
	mesh:Destroy()
	if not fine then
		error(content, 0)
	end
	self:_rest(true)
	local part = (AssetService :: Any):CreateMeshPartAsync(
		content,
		{ CollisionFidelity = Enum.CollisionFidelity.Box }
	)
	self:_rest(true)
	settle(part)
	-- The paint of the vertices is multiplied with it; new parts are grey.
	local share = Glow.of(piece.material, piece.light)
	part.Color = Color3.new(share, share, share)
	part.Material = (Enum.Material :: Any)[piece.material]
	part.Transparency, part.Reflectance = piece.transparency, piece.reflectance
	local size, centre = piece.mesh.size, piece.mesh.centre
	part.Size = Vector3.new(math.max(size[1], 0.05), math.max(size[2], 0.05), math.max(size[3], 0.05))
	local offset = CFrame.new(centre[1], centre[2], centre[3])
	part.PivotOffset = offset:Inverse()
	part.CFrame = offset
	if piece.light then
		part.CastShadow = false
	end
	if piece.blink then
		part:SetAttribute("Blink", piece.blink)
	end
	if piece.dusk then -- the heart of deep jelly: how strong it shines at night (core/client/World/Kit, Lit)
		part:SetAttribute("Dusk", piece.dusk)
	end
	if piece.tile then
		part:SetAttribute("Tile", piece.tile) -- the client lays the picture on (core/client/World/Skins)
		part:SetAttribute("Span", piece.span) -- how many studs one picture covers
	end
	return part
end

function Bake.template(name: string, parts: { BasePart }): PVInstance
	if #parts == 1 then
		parts[1].Name = name
		return parts[1]
	end
	local model = Instance.new("Model")
	model.Name = name
	for index, part in parts do
		part.Name = tostring(index)
		part.Parent = model
	end
	model.WorldPivot = CFrame.identity
	return model
end

local LYING = CFrame.Angles(0, 0, math.pi / 2) -- a cylinder of Roblox lies along x, a rod stands

function Bake.plain(plain: { Any }): { BasePart }
	local parts = {}
	for index, one in plain do
		local at, r, size = one.position, one.r, one.size
		local place = CFrame.new(at[1], at[2], at[3], r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9])
		local part = Instance.new("Part")
		settle(part)
		part.Material = (Enum.Material :: Any)[one.material]
		part.Transparency = one.transparency
		local colour = Shape.Colour.color3(one.colour)
		part.Color = if one.material == "Neon" then Glow.colour(colour, true) else colour
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if one.kind == "rod" then
			part.Shape = Enum.PartType.Cylinder
			local thick = (size[1] + size[3]) / 2
			part.Size = Vector3.new(size[2], thick, thick)
			place *= LYING
		else
			part.Size = Vector3.new(size[1], size[2], size[3])
			if one.kind == "ball" then
				local round = Instance.new("SpecialMesh")
				round.MeshType = Enum.MeshType.Sphere
				round.Parent = part
			end
		end
		part.CFrame = place
		parts[index] = part
	end
	return parts
end

local PER_TRIANGLE = 90 -- bytes, with three corners of its own at worst (engine-facts 1)

function Bake.megabytes(triangles: number): number
	return triangles * PER_TRIANGLE / 1048576
end

function Bake.memory(limit: number): Any
	local triangles = 0
	local budget = MemoryBudget.new({
		budgets = { tags = { Kit = limit } },
		sampler = function()
			return { tags = { Kit = Bake.megabytes(triangles) } }
		end,
	})
	return {
		Budget = budget,
		Megabytes = function(): number
			return Bake.megabytes(triangles)
		end,
		Add = function(count: number)
			triangles += count
			budget:SampleNow()
		end,
	}
end

function Bake:_make(entry: Any)
	local options = self._options
	local parts = {}
	local ok, result = pcall(function()
		local numbers = entry.result or Recipes.compute(entry)
		if options.computed then
			options.computed(entry, numbers)
		end
		if options.wants and not options.wants(entry) then
			return nil
		end
		for index, piece in numbers.pieces do
			self:_rest()
			parts[index] = self:_piece(piece)
		end
		local template = Bake.template(entry.name, parts)
		template:SetAttribute("Triangles", numbers.triangles)
		template:SetAttribute("Pieces", #parts)
		if entry.landmark then
			template:SetAttribute("Landmark", true)
		end
		return template
	end)
	if not ok then
		for _, part in parts do
			part:Destroy()
		end
	end
	options.done(entry, if ok then result else nil, if ok then nil else tostring(result))
end

function Bake:_run()
	self:_rest(true)
	while true do
		local entry = self._options.next()
		if not entry then
			break
		end
		self:_make(entry)
		self:_rest(true)
	end
	self._threads[coroutine.running()] = nil
	self._busy -= 1
	if self._busy == 0 and self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
end

function Bake:Go()
	if self.dead then
		return
	end
	if not self._connection then
		self._connection = RunService.Heartbeat:Connect(function()
			self:_frame()
		end)
	end
	local line = self
	local threads = self._threads
	Shape.Rest = function()
		if threads[coroutine.running()] then
			line:_rest()
		end
	end
	while self._busy < self._options.atOnce do
		self._busy += 1
		local thread = coroutine.create(function()
			self:_run()
		end)
		threads[thread] = true
		task.spawn(thread)
	end
end

function Bake:Destroy()
	self.dead = true
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	for mesh in self._meshes do
		mesh:Destroy()
	end
	table.clear(self._meshes)
	table.clear(self._waiting) -- nothing refers to those threads any more
	table.clear(self._threads)
end

return Bake
