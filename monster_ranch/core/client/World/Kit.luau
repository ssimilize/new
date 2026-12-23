--[[
	Kit: the things of the worlds, made by the recipes in systems/<id>/src/shared/Kit. The server bakes them
	(core/server/Kit); what it does not deliver is baked here, one at a time; what cannot be baked stays plain.

		Kit:Put(name, cframe, { scale, colour, parent, shadow }) -> instance
		      parent   default workspace, false = none        colour   multiplies what is painted on it (Color3)
		      shadow   default: only things bigger than SHADOW studs, and none on weak phones
		    A MeshPart, or a Model for several pieces: move it with PivotTo, its pivot is the origin of the recipe.
		    A thing that is not baked yet comes as a Model that shows its plain version first and changes by itself.
		Kit:Get(name) -> instance             the same, not placed and without a parent
		Kit:Drop(instance)                    gives it back; the next Put of that name uses it again
		Kit:Ready(names?, seconds?) -> bool   waits until these (or all) are baked; false = some are still plain
		Kit:Has(name)                         is there such a recipe?
		Kit:Names(world?) -> { string }       all recipes, or those of one world
		Kit:Watch(instance, fn) -> stop       fn() when a plain thing has become the real one (Life uses it)
		Kit.Memory                            MemoryBudget with the tag Kit: megabytes of baked meshes
		Kit:Destroy()

	A baked thing is a MeshPart at the full detail of its recipe; clones share the mesh, so 100 trees cost one.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages

local Bake = require(Packages.Craft.Bake)
local Bin = require(Packages.Bin)
local Recipes = require(Packages.Craft.Recipes)

type Any = any

local Kit = {}
Kit.__index = Kit

local SLICE = 0.003 -- seconds of work a frame while things are missing
local SHADOW = 5
local SHELF = 24 -- idle ones kept of each thing
local MEGABYTES = 96 -- of the 600 a small phone has: about 1.1 million triangles, all worlds and the ranch together

function Kit.new(kernel: Any)
	local self = setmetatable({
		_kernel = kernel,
		_bin = Bin.new(),
		_entries = nil, -- [name] = { name, make, form, plain, open = { [model] = true }, wanted, failed }
		_order = {},
		_queue = {},
		-- [instance] = { entry, scale, colour, shadow, real, shown, changed }. Weak: whoever destroys a thing instead of
		-- dropping it leaves nothing behind.
		_put = setmetatable({}, { __mode = "k" }) :: Any,
		_shelf = {}, -- [name] = { instance }
		_idle = Instance.new("Folder"), -- holds the plain forms; never in the world
		_half = {}, -- templates whose pieces have not all come over the network yet
	}, Kit)
	self._bin:Add(self._idle)
	self._memory = Bake.memory(MEGABYTES)
	self.Memory = self._memory.Budget
	self._line = self._bin:Add(Bake.new({
		slice = SLICE,
		atOnce = 1,
		next = function()
			return self:_next()
		end,
		computed = function(entry, result)
			self:_computed(entry, result)
		end,
		wants = function(entry)
			return not entry.form and self:_alone()
		end,
		done = function(entry, template, problem)
			self:_done(entry, template, problem)
		end,
	}))
	local folder = ReplicatedStorage:FindFirstChild("Kit")
	if folder then
		self:_listen(folder)
	else
		self._bin:Add(ReplicatedStorage.ChildAdded:Connect(function(child)
			if child.Name == "Kit" then
				self:_listen(child)
			end
		end))
	end
	return self
end

-- ─── Where things come from ─────────────────────────────────────────────────────

function Kit:_all(): Any
	if not self._entries then
		self._entries = {}
		local list, problems = Recipes.collect(ReplicatedStorage.Systems)
		for _, problem in problems do
			warn("[Kit] " .. problem)
		end
		for _, entry in list :: { Any } do
			entry.open = {}
			self._entries[entry.name] = entry
			table.insert(self._order, entry.name)
		end
	end
	return self._entries
end

function Kit:_entry(name: string): Any
	local entry = self:_all()[name]
	if not entry then
		error(string.format("there is no recipe %q in any systems/<id>/src/shared/Kit", tostring(name)), 3)
	end
	return entry
end

function Kit:_listen(folder: Instance)
	self._folder = folder
	self._bin:Add(folder.ChildAdded:Connect(function(child)
		self:_arrived(child)
	end))
	for _, child in folder:GetChildren() do
		self:_arrived(child)
	end
	self._bin:Add(folder:GetAttributeChangedSignal("Done"):Connect(function()
		self:_missing()
	end))
end

-- A Model may come before its pieces do.
function Kit:_arrived(template: Any)
	local entry = self:_all()[template.Name]
	if not entry or entry.form then
		return
	end
	local pieces = template:GetAttribute("Pieces") or 1
	if template:IsA("Model") and #template:GetChildren() < pieces then
		if not self._half[template] then
			self._half[template] = self._bin:Add(template.ChildAdded:Connect(function()
				self:_arrived(template)
			end))
		end
		return
	end
	local waiting = self._half[template]
	if waiting then
		self._half[template] = nil
		self._bin:Remove(waiting)
		waiting:Disconnect()
	end
	self:_real(entry, template)
end

-- Is nobody else going to bake?
function Kit:_alone(): boolean
	local folder = self._folder
	if folder then
		return folder:GetAttribute("Done") == true
	end
	return game:IsLoaded()
end

-- The server is done: what somebody asked for and did not get is ours now.
function Kit:_missing()
	for _, name in self._order do
		local entry = self._entries[name]
		if entry.wanted and not entry.form and not entry.failed then
			self:_want(entry)
		end
	end
end

function Kit:_want(entry: Any)
	entry.wanted = true
	if entry.form or entry.failed or entry.queued or (entry.plain and not self:_alone()) then
		return
	end
	entry.queued = true
	table.insert(self._queue, entry)
	self._line:Go()
end

function Kit:_next(): Any
	local entry
	repeat
		entry = table.remove(self._queue, 1)
		if entry and entry.form then
			entry.queued = false
		end
	until not entry or not entry.form
	return entry
end

-- What a thing is made of, in numbers: for placing clones of it.
local function formOf(template: Any): Any
	local parts = {}
	local list = if template:IsA("Model") then template:GetChildren() else { template }
	if #list > 1 then
		table.sort(list, function(a, b)
			return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0)
		end)
	end
	local pivot = template:GetPivot():Inverse()
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for index, part in list do
		parts[index] = {
			template = part,
			size = part.Size,
			offset = pivot * part.CFrame,
			colour = part.Color,
			shadow = part.CastShadow,
		}
		local middle, half = parts[index].offset.Position, part.Size / 2
		low, high = low:Min(middle - half), high:Max(middle + half)
	end
	local size = high - low
	return { template = template, parts = parts, largest = math.max(size.X, size.Y, size.Z) }
end

function Kit:_computed(entry: Any, result: Any)
	if entry.plain or entry.form then
		return
	end
	local model = Instance.new("Model")
	model.Name = entry.name
	for index, part in Bake.plain(result.plain) do
		part.Name = tostring(index)
		part.Parent = model
	end
	model.WorldPivot = CFrame.identity
	model.Parent = self._idle
	entry.plain = formOf(model)
	for instance in entry.open do
		self:_fill(instance)
	end
end

function Kit:_real(entry: Any, template: Any)
	entry.form = formOf(template)
	self._memory.Add(template:GetAttribute("Triangles") or 0)
	local open = entry.open
	entry.open = {}
	for instance in open do
		self:_fill(instance)
	end
	if entry.plain then
		entry.plain.template:Destroy()
		entry.plain = nil
	end
end

function Kit:_done(entry: Any, template: Any, problem: string?)
	entry.queued = false
	if entry.form then
		if template then
			template:Destroy() -- the server was quicker
		end
	elseif template then
		self._bin:Add(template)
		self:_real(entry, template)
	elseif problem then
		entry.failed = true
		entry.open = {}
		warn(string.format("[Kit] %s stays plain: %s", entry.name, problem))
	elseif self:_alone() then
		self:_want(entry) -- the server finished while the numbers were made
	end
end

-- ─── Placing ────────────────────────────────────────────────────────────────────

-- Gives the parts of a clone their size, place and colour.
local function dress(
	form: Any,
	parts: { Any },
	cframe: CFrame,
	scale: number,
	colour: Color3?,
	shadow: boolean
)
	for index, one in form.parts do
		local part, offset = parts[index], one.offset
		part.Size = one.size * scale
		part.CFrame = cframe * (offset.Rotation + offset.Position * scale)
		local own = one.colour
		part.Color = if colour then Color3.new(own.R * colour.R, own.G * colour.G, own.B * colour.B) else own
		part.CastShadow = shadow and one.shadow
	end
end

local function pieces(instance: Any, form: Any): { Any }
	if not instance:IsA("Model") then
		return { instance }
	end
	local parts = {}
	for index in form.parts do
		parts[index] = instance:FindFirstChild(tostring(index))
	end
	return parts
end

function Kit:_shadow(form: Any, record: Any): boolean
	if record.shadow ~= nil then
		return record.shadow
	end
	return form.largest * record.scale > SHADOW and self._kernel.Prefs.Quality() > 1
end

-- Puts the pieces into a model that was handed out before they were there.
function Kit:_fill(model: Any)
	local record = self._put[model]
	if not record then
		return
	end
	local form = record.entry.form or record.entry.plain
	for _, part in record.shown or {} do
		part:Destroy()
	end
	local parts = {}
	for index, one in form.parts do
		local part = one.template:Clone()
		part.Name = tostring(index)
		parts[index] = part
	end
	dress(form, parts, model:GetPivot(), record.scale, record.colour, self:_shadow(form, record))
	for _, part in parts do
		part.Parent = model
	end
	record.shown = parts
	if record.changed then
		record.changed()
	end
end

function Kit:Put(name: string, cframe: CFrame, options: Any): Any
	options = options or {}
	local entry = self:_entry(name)
	local record =
		{ entry = entry, scale = options.scale or 1, colour = options.colour, shadow = options.shadow }
	local form = entry.form
	local instance
	if form then
		instance = table.remove(self._shelf[name] or {}) or form.template:Clone()
		local parts = pieces(instance, form)
		dress(form, parts, cframe, record.scale, record.colour, self:_shadow(form, record))
		if #parts == 1 and instance == parts[1] then
			local offset = form.parts[1].offset
			instance.PivotOffset = (offset.Rotation + offset.Position * record.scale):Inverse()
		else
			instance.WorldPivot = cframe
		end
		record.real = true
		self._put[instance] = record
	else
		instance = Instance.new("Model")
		instance.Name = name
		instance.WorldPivot = cframe
		self._put[instance] = record
		if not entry.failed then
			entry.open[instance] = true
		end
		if entry.plain then
			self:_fill(instance)
		end
		self:_want(entry)
	end
	if options.parent ~= false then
		instance.Parent = options.parent or workspace
	end
	return instance
end

function Kit:Get(name: string): Any
	return self:Put(name, CFrame.identity, { parent = false })
end

function Kit:Drop(instance: Any)
	local record = self._put[instance]
	if not record then
		instance:Destroy()
		return
	end
	self._put[instance] = nil
	record.entry.open[instance] = nil
	if record.changed then
		record.changed(true)
	end
	local name = record.entry.name
	local shelf = self._shelf[name]
	if not shelf then
		shelf = {}
		self._shelf[name] = shelf
	end
	if record.real and #shelf < SHELF then
		instance.Parent = nil
		table.insert(shelf, instance)
	else
		instance:Destroy()
	end
end

function Kit:Watch(instance: Any, fn: (gone: boolean?) -> ()): () -> ()
	local record = self._put[instance]
	if not record then
		return function() end
	end
	record.changed = fn
	return function()
		if record.changed == fn then
			record.changed = nil
		end
	end
end

function Kit:Has(name: string): boolean
	return self:_all()[name] ~= nil
end

function Kit:Names(world: string?): { string }
	local entries, out = self:_all(), {}
	for _, name in self._order do
		if not world or entries[name].world == world then
			table.insert(out, name)
		end
	end
	return out
end

function Kit:Ready(names: any, seconds: number?): boolean
	local list = {}
	for _, name in if type(names) == "string" then { names } else names or self:Names() do
		local entry = self:_entry(name)
		table.insert(list, entry)
		self:_want(entry)
	end
	local till = os.clock() + (seconds or 10)
	while true do
		local real, open = true, false
		for _, entry in list do
			if not entry.form then
				real = false
				open = open or not entry.failed
			end
		end
		if real or not open or os.clock() >= till then
			return real
		end
		task.wait(0.05)
	end
end

function Kit:Destroy()
	for _, shelf in self._shelf do
		for _, instance in shelf do
			instance:Destroy()
		end
	end
	self._shelf = {}
	self._bin:Destroy()
end

return Kit
