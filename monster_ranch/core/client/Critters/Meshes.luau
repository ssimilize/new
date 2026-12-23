--[[
	Meshes: where the meshes come from. Everything else asks here and does not know if a body is one of the old ones or a
	new, hand-made one. Each mesh is fetched once, kept as a template and cloned.

		meshes:Get(form, light, fn?)   -> template or nil; nil starts loading, fn runs when it is there
		meshes:Has(form, light)        -> boolean
		meshes:Clone(template, k)      -> MeshPart, { Bone }   k = studs for one body height
		meshes:Tidy(critters)          lets go of workshop bodies that none of these wears and nobody asked for lately
		meshes:Destroy()

	For a body from the workshop the template is what Shapes gives, and Puppet puts it on.

	A mesh that does not come is tried again three times; until then its pets are soft eggs (Critter).
]]

local AssetService = game:GetService("AssetService")

local Cover = require(script.Parent.Parent.Cover)
local Rig = require(script.Parent.Rig)
local Shapes = require(script.Parent.Shapes)

local Meshes = {}
Meshes.__index = Meshes

local AT_ONCE = 4 -- fetching everything at the same time makes the first seconds of a game stutter
local TRIES = 3
local KEEP = 10 -- workshop bodies that stay although nobody wears them: a pet that comes back is there at once
local IDLE = 60 -- seconds before one more than that goes
local SLICE, COVERED = 0.003, 0.012 -- seconds a frame for all bodies that are built here (Shapes), and behind the cover

function Meshes.new()
	return setmetatable({ ready = {}, asked = {}, waiting = {}, queue = {}, busy = 0, dead = false }, Meshes)
end

-- Lets a frame pass when this one has had its share. Whoever wakes first in a frame starts its clock.
local started = 0
local function rest()
	while os.clock() - started > Cover.Share(SLICE, COVERED) do
		task.wait()
		if os.clock() - started > Cover.Share(0.007, 0.016) then
			started = os.clock()
		end
	end
end

-- While the cover sleeps one body after the other, in the order they were asked for: the first one is what it waits for.
local building = false
local function build(kit: any, light: boolean): any
	while building and Cover.Share(0, 1) == 1 do
		task.wait()
	end
	building = true
	local ok, part = pcall(Shapes.make, kit.line, kit.stage, light, rest)
	building = false
	return if ok then part else error(part, 0)
end

local function make(form: string, light: boolean): any
	local rig = Rig.get(form)
	if rig.kit then
		return build(rig.kit, light)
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

function Meshes:_next()
	while self.busy < AT_ONCE and #self.queue > 0 and not self.dead do
		local job = table.remove(self.queue, 1)
		self.busy += 1
		task.spawn(function()
			local ok, part
			for try = 1, TRIES do
				ok, part = pcall(make, job.form, job.light)
				if ok or self.dead then
					break
				end
				task.wait(2 * try)
			end
			self.busy -= 1
			local waiting = self.waiting[job.key]
			self.waiting[job.key] = nil
			if self.dead then
				if ok then
					part:Destroy()
				end
				return
			end
			if ok then
				self.ready[job.key] = part
				for _, fn in waiting or {} do
					fn(part)
				end
			else
				warn("[Critters] the body of " .. job.form .. " did not load: " .. tostring(part))
			end
			self:_next()
		end)
	end
end

function Meshes:Get(form: string, light: boolean, fn: ((any) -> ())?): any
	local key = if light then form .. "/light" else form
	self.asked[key] = os.clock()
	local part = self.ready[key]
	if part then
		return part
	end
	local waiting = self.waiting[key]
	if not waiting then
		waiting = {}
		self.waiting[key] = waiting
		table.insert(self.queue, { form = form, light = light, key = key })
		if fn then
			table.insert(waiting, fn)
		end
		self:_next()
		return self.ready[key] -- it may have been there at once
	end
	if fn then
		table.insert(waiting, fn)
	end
	return nil
end

function Meshes:Has(form: string, light: boolean): boolean
	return self.ready[if light then form .. "/light" else form] ~= nil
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

function Meshes:Tidy(critters: { any })
	local worn = {}
	for _, critter in critters do
		if critter.mesh then
			worn[if critter.light then critter.name .. "/light" else critter.name] = true
		end
	end
	local spare = {}
	for key, template in self.ready do
		if typeof(template) == "table" and template.parts and not worn[key] then
			table.insert(spare, key)
		end
	end
	table.sort(spare, function(a, b)
		return self.asked[a] > self.asked[b]
	end)
	local now = os.clock()
	for i = KEEP + 1, #spare do
		local key = spare[i]
		if now - self.asked[key] > IDLE then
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
	table.clear(self.queue)
end

return Meshes
