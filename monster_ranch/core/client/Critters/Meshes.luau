--[[
	Meshes: where the meshes come from. Everything else asks here and does not know if a body is one of the old ones or a
	new, hand-made one. Each mesh is fetched once, kept as a template and cloned.

		meshes:Get(form, light, fn?, dress?, critter?, slices?)   -> template or nil; nil starts loading, fn runs when it is there
		meshes:Forget(critter)         she is gone: nothing here holds her any more
		meshes:Drop(key)               lets go of one (Stuffs/Bath, whose slices nobody needs a second time)
		meshes:Has(form, light, dress?) -> boolean
		meshes:Kept(template)          the kept pictures of a body, to lay a coat over (Skins); nil for the old ones
		meshes:Clone(template, k)      -> MeshPart, { Bone }   k = studs for one body height
		meshes:Tidy(critters, limits)  lets go of workshop bodies that none of these wears and nobody asked for lately; at once
		                               when all together weigh more than limits.mb
		meshes:Mine({ { form, dress? } })   these are the player's own: they come before all others and are never let go of
		meshes:Weight() -> MB, count   what the workshop bodies here weigh, computed: triangles and pictures
		meshes:Destroy()

	For a body from the workshop the template is what Shapes gives, and Puppet puts it on.
	dress = Stuffs.dress(line, stuff): the same body made of another stuff (Stuffs), a template of its own. She wears it instead of
	the plain one, so nobody is in memory twice. critter = who waits for it: the largest on the screen is served first, and what
	nobody waits for any more is not made at all.

	A mesh that does not come is tried again three times; until then its pets are soft eggs (Critter).
]]

local AssetService = game:GetService("AssetService")

local Cover = require(script.Parent.Parent.Cover)
local Rig = require(script.Parent.Rig)
local Shapes = require(script.Parent.Shapes)
local Stuffs = require(script.Parent.Stuffs)

local Meshes = {}
Meshes.__index = Meshes

local AT_ONCE = 4 -- fetching everything at the same time makes the first seconds of a game stutter
local TRIES = 3
local TRIANGLE = 0.09 / 1024 -- MB, measured (design/engine-facts.md)
local PIXEL = 4 * 4 / 3 / 1024 / 1024 -- MB with the smaller copies the engine makes of a picture
local SLICE, COVERED = 0.003, 0.012 -- seconds a frame for all bodies that are built here (Shapes), and behind the cover

function Meshes.new()
	return setmetatable(
		{
			ready = {},
			asked = {},
			waiting = {},
			jobs = {},
			queue = {},
			busy = 0,
			dead = false,
			mine = {},
			foe = {},
		},
		Meshes
	)
end

-- Lets a frame pass when this one has had its share.
local more: (() -> boolean)? = nil
local function rest()
	while not (more and more()) do
		task.wait()
		more = Cover.Work(SLICE, COVERED)
	end
end

-- While the cover sleeps one body after the other, in the order they were asked for: the first one is what it waits for.
local building = false
local function build(kit: any, light: boolean, slices: number?, mine: boolean): any
	while building and not mine and Cover.Share(0, 1) == 1 do
		task.wait()
	end
	building = true
	local ok, part = pcall(Shapes.make, kit.line, kit.stage, light, rest, slices)
	building = false
	return if ok then part else error(part, 0)
end

-- Bodies of a stuff are made one after the other: they take a second or two of these slices each, and four at once would all be late.
local sewing = false
local function sew(kit: any, light: boolean, dress: any, slices: number?, wanted: () -> boolean): any
	Shapes.fetch(kit.line, kit.stage, light) -- on its way while another one is made
	while sewing do
		task.wait()
	end
	if not wanted() then
		error(Meshes.NOBODY, 0)
	end
	sewing = true
	local ok, made = pcall(Stuffs.make, kit.line, kit.stage, dress, light, function()
		rest()
		if not wanted() then
			error(Meshes.NOBODY, 0)
		end
	end, slices)
	sewing = false
	return if ok then made else error(made, 0)
end

local function make(
	form: string,
	light: boolean,
	dress: any,
	slices: number?,
	wanted: () -> boolean,
	mine: boolean
): any
	local rig = Rig.get(form)
	if rig.kit and dress then
		return sew(rig.kit, light, dress, slices, wanted)
	elseif rig.kit then
		return build(rig.kit, light, slices, mine)
	end
	local body = rig.body
	local id = if light then body.light or body.mesh else body.mesh
	local part = (AssetService :: any):CreateMeshPartAsync(
			Content.fromUri("rbxassetid://" .. id),
			{
				CollisionFidelity = Enum.CollisionFidelity.Box,
				RenderFidelity = Enum.RenderFidelity.Automatic,
			}
		) :: MeshPart
	part.Name = form
	part.TextureID = "rbxassetid://" .. body.texture
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Size = rig.size
	local bones = table.create(rig.n)
	for i, name in rig.names do
		local bone = Instance.new("Bone")
		bone.Name = name
		bone.CFrame = rig.rest[i]
		bone.Parent = if rig.parent[i] > 0 then bones[rig.parent[i]] else part
		bones[i] = bone
	end
	return part
end

-- How much somebody wants it: the pixels of the largest who waits for it, nil when nobody does any more.
local function wish(job: any): number?
	local best = if job.free then 0 else nil
	for critter in job.who do
		if not critter.gone and critter.level ~= "off" and critter:Wants(job.key) then
			best = math.max(best or 0, (critter.pixels or 0) * (if critter.own then 4 else 1))
		end
	end
	return best
end

-- The next one to make: her own, the one she is about to meet, plain bodies in the order they were asked for, then the others.
function Meshes:_pick(): any
	local best, most = nil, -1
	for i, job in self.queue do
		local much = if self.mine[job.key]
			then math.huge
			elseif self.foe[job.key] then 1e12
			elseif job.dress then wish(job)
			else 1e9
		if much and much > most then
			best, most = i, much
		end
	end
	return best and table.remove(self.queue, best)
end

-- Her own do not wait for a place in the line either.
function Meshes:_hers(): boolean
	for _, job in self.queue do
		if self.mine[job.key] then
			return true
		end
	end
	return false
end

function Meshes:_next()
	while (self.busy < AT_ONCE or self:_hers()) and #self.queue > 0 and not self.dead do
		local job = self:_pick()
		if not job then -- nobody waits for any of them now
			for _, one in self.queue do
				self.waiting[one.key], self.jobs[one.key] = nil, nil
			end
			table.clear(self.queue)
			return
		end
		self.busy += 1
		task.spawn(function()
			local ok, part
			for try = 1, TRIES do
				ok, part = pcall(make, job.form, job.light, job.dress, job.slices, function()
					return not self.dead and (self.mine[job.key] or self.foe[job.key] or wish(job) ~= nil)
				end, self.mine[job.key] == true)
				if ok or self.dead or part == Meshes.NOBODY then
					break
				end
				task.wait(2 * try)
			end
			self.busy -= 1
			local waiting = self.waiting[job.key]
			self.waiting[job.key], self.jobs[job.key] = nil, nil
			if self.dead then
				if ok then
					part:Destroy()
				end
				return
			end
			if ok and job.slices and wish(job) == nil then
				part:Destroy() -- the bath was cut short; nobody else ever wants a body in slices
				ok, part = false, Meshes.NOBODY
			end
			if ok then
				if typeof(part) == "table" then -- in slices it looks as it does in one piece
					part.key = Meshes.key(job.form, job.light, job.dress)
				end
				self.ready[job.key] = part
				for _, one in waiting or {} do
					one.fn(part)
				end
			elseif part ~= Meshes.NOBODY then
				warn("[Critters] the body of " .. job.key .. " did not load: " .. tostring(part))
			end
			self:_next()
		end)
	end
end

Meshes.NOBODY = "nobody waits for it any more"

-- One place in the line for each critter: who asks again, because she came nearer meanwhile, takes her own.
local function join(waiting: { any }, fn: (any) -> (), critter: any?)
	for _, one in waiting do
		if critter and one.critter == critter then
			one.fn = fn
			return
		end
	end
	table.insert(waiting, { fn = fn, critter = critter })
end

-- A body takes seconds; who waited for it and has left must not be kept that long.
function Meshes:Forget(critter: any)
	for key, job in self.jobs do
		if job.who[critter] then
			job.who[critter] = nil
			local waiting = self.waiting[key]
			for i = #waiting, 1, -1 do
				if waiting[i].critter == critter then
					table.remove(waiting, i)
				end
			end
		end
	end
end

function Meshes.key(form: string, light: boolean, dress: any?, slices: number?): string
	return (if dress then form .. "/" .. dress.key else form)
		.. (if light then "/light" else "")
		.. (if slices then "/slices" else "")
end

function Meshes:Get(
	form: string,
	light: boolean,
	fn: ((any) -> ())?,
	dress: any?,
	critter: any?,
	slices: number?
): any
	local key = Meshes.key(form, light, dress, slices)
	self.asked[key] = os.clock()
	local part = self.ready[key]
	if part then
		return part
	end
	local waiting = self.waiting[key]
	if not waiting then
		waiting = {}
		self.waiting[key] = waiting
		local job = {
			form = form,
			light = light,
			key = key,
			dress = dress,
			who = {},
			free = critter == nil,
			slices = slices,
		}
		self.jobs[key] = job
		if critter then
			job.who[critter] = true
		end
		table.insert(self.queue, job)
		if fn then
			join(waiting, fn, critter)
		end
		self:_next()
		return self.ready[key] -- it may have been there at once
	end
	local job = self.jobs[key]
	if critter then
		job.who[critter] = true
	else
		job.free = true
	end
	if fn then
		join(waiting, fn, critter)
	end
	return nil
end

-- list = { { form, dress } }: the small copy of the first one is there soonest, then the four as they are. whose = "mine" | "foe": the
-- second ones wait for the first, and nobody else.
function Meshes:Mine(list: { any }, whose: string?)
	local set: { [string]: boolean } = {}
	local before = self[whose or "mine"]
	self[whose or "mine"] = set
	for _, one in list do
		for _, light in { true, false } do
			local key = Meshes.key(one[1], light, one[2])
			set[key] = true
			if before[key] == nil and not self.ready[key] and self.jobs[key] then
				self.jobs[key].free = true
			end
		end
	end
	if list[1] then
		self:Get(list[1][1], true, nil, list[1][2])
	end
	for _, one in list do
		self:Get(one[1], false, nil, one[2])
	end
	self:_next()
end

-- Lets go of one at once; who wears it keeps it.
function Meshes:Drop(key: string)
	local template = self.ready[key]
	if template then
		template:Destroy()
		self.ready[key], self.asked[key] = nil, nil
	end
end

function Meshes:Has(form: string, light: boolean, dress: any?): boolean
	return self.ready[Meshes.key(form, light, dress)] ~= nil
end

function Meshes:Clone(template: MeshPart, form: string, k: number): (MeshPart, { Bone })
	local rig = Rig.get(form)
	local part = template:Clone()
	part.Size = rig.size * k
	local bones = table.create(rig.n)
	for i, name in rig.names do
		local parent = rig.parent[i]
		local bone = (if parent > 0 then bones[parent] else part):FindFirstChild(name) :: Bone
		local rest = rig.rest[i]
		bone.CFrame = rest.Rotation + rest.Position * k
		bones[i] = bone
	end
	return part, bones
end

function Meshes:Kept(template: any): { any }?
	local whole = self.ready[template.key]
	return template.kept or whole and whole.kept
end

-- frames: a body of film has more than one picture.
local function weigh(template: any): number
	local pictures = if template.frames then #template.frames else 1
	return (template.triangles or 0) * TRIANGLE + (template.side or 0) ^ 2 * PIXEL * pictures
end

function Meshes:Weight(): (number, number)
	local mb, count = 0, 0
	for _, template in self.ready do
		if typeof(template) == "table" and template.parts then
			mb += weigh(template)
			count += 1
		end
	end
	return mb, count
end

function Meshes:Tidy(critters: { any }, limits: any)
	local worn = {}
	for _, critter in critters do
		if critter.mesh then
			worn[Meshes.key(critter.name, critter.light == true, critter.worn)] = true
		end
	end
	local spare = {}
	for key, template in self.ready do
		if
			typeof(template) == "table"
			and template.parts
			and not worn[key]
			and not self.mine[key]
			and not self.foe[key]
		then
			table.insert(spare, key)
		end
	end
	table.sort(spare, function(a, b)
		return self.asked[a] > self.asked[b]
	end)
	local now = os.clock()
	local over = self:Weight() - limits.mb
	for i = #spare, 1, -1 do
		local key = spare[i]
		local idle = now - self.asked[key]
		-- A body fetched ahead gets a moment to be put on, also when it is tight.
		if i > limits.keep and idle > limits.idle or over > 0 and idle > 5 then
			over -= weigh(self.ready[key])
			self.ready[key]:Destroy()
			self.ready[key], self.asked[key] = nil, nil
		end
	end
end

function Meshes:Destroy()
	self.dead = true
	for _, part in self.ready do
		part:Destroy()
	end
	table.clear(self.ready)
	table.clear(self.waiting)
	table.clear(self.jobs)
	table.clear(self.queue)
end

return Meshes
