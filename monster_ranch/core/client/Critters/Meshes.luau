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
		meshes:Mine({ { form, dress? } }, whose?)   these are the player's own: they come before all others and are never let go of;
		                               whose = "foe": those of the one she meets, right after the size she is in
		meshes:Made() -> { text }      the last sixty: when asked for, how long they waited, how long they took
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
local LOG = 60
local TRIANGLE = 0.09 / 1024 -- MB, measured (design/engine-facts.md)
local PIXEL = 4 * 4 / 3 / 1024 / 1024 -- MB with the smaller copies the engine makes of a picture
local SLICE, COVERED = 0.003, 0.012 -- seconds a frame for all bodies that are built here (Shapes), and behind the cover
local NOW = 0.004 -- the same for a body she looks at and that is not there in any copy, also while frames are long

function Meshes.new()
	return setmetatable({
		ready = {},
		asked = {},
		waiting = {},
		jobs = {},
		queue = {},
		busy = 0,
		dead = false,
		mine = {},
		foe = {},
		soon = {}, -- mine, foe = the key of the small copy of the size it is in
		running = {},
		count = 0,
		log = {},
	}, Meshes)
end

-- The share of this frame, for all bodies together.
local more: (() -> boolean)? = nil

local function make(form: string, light: boolean, dress: any, slices: number?, rest: () -> ()): any
	local rig = Rig.get(form)
	local kit = rig.kit
	if kit then
		Shapes.fetch(kit.line, kit.stage, light) -- on its way while another one is made
		rest() -- when it is its turn
		return if dress
			then Stuffs.make(kit.line, kit.stage, dress, light, rest, slices)
			else Shapes.make(kit.line, kit.stage, light, rest, slices)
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

-- Who comes first (24 Dec 2026, bus 6: whoever she met was a sleeping bun from the first second to the last, because its body was sewn
-- behind those of a whole herd): 1 her own in the size she is, 2 the one she is about to meet or fights, small copies of all four first,
-- 3 her other sizes, 4 all others. Who has been told to change size and waits for it comes before all of them.
function Meshes:_rank(job: any): number
	local rank = self.mine[job.key] or self.foe[job.key] or 4
	for critter in job.who do
		if critter.next == job.form then -- she has been told to change and stands there in her old size
			return if critter.own then 0 else math.min(rank, 1.5)
		elseif critter.own then
			rank = math.min(rank, 3)
		end
	end
	return rank
end

-- Does somebody wait for this one who has no body at all, or stands there in the wrong size?
function Meshes:_now(job: any): boolean
	if not job.light then
		return false
	end
	return self.soon.mine == job.key or self.soon.foe == job.key or self:_rank(job) < 1
end

function Meshes:_wanted(job: any): boolean
	return not self.dead and (self.mine[job.key] ~= nil or self.foe[job.key] ~= nil or wish(job) ~= nil)
end

-- Of all that is asked for: by rank, then the largest on the screen; plain bodies nobody stands in for keep their order.
function Meshes:_pick(): any
	local best, first, most = nil, math.huge, -1
	for i, job in self.queue do
		local much = wish(job)
		if much or not job.dress or self.mine[job.key] or self.foe[job.key] then
			local rank = self:_rank(job)
			much = if rank < 4 then 0 elseif job.dress then much else 1e9
			if rank < first or rank == first and much > most then
				best, first, most = i, rank, much
			end
		end
	end
	return best and table.remove(self.queue, best)
end

-- Hers and the other one's do not wait for a place in the line either.
function Meshes:_hers(): boolean
	for _, job in self.queue do
		if self.mine[job.key] or self.foe[job.key] then
			return true
		end
	end
	return false
end

-- Is somebody at work who comes before this one? Who only waits for the engine (a bake) leaves the frame to the next.
function Meshes:_behind(job: any): boolean
	local rank = self:_rank(job)
	for other in self.running do
		if other ~= job and other.seen >= Cover.Count - 1 then
			local its = self:_rank(other)
			if its < rank or its == rank and other.started < job.started then
				return true
			end
		end
	end
	return false
end

-- What lets a frame pass when this one has had its share, or while somebody more important is at work.
function Meshes:_rest(job: any): () -> ()
	return function()
		while true do
			if (job.dress or self.dead) and not self:_wanted(job) then
				error(Meshes.NOBODY, 0)
			end
			job.seen = Cover.Count
			if self:_behind(job) then
				task.wait()
			elseif more and more() then
				return
			else
				task.wait()
				-- Whoever makes the others wait takes the whole share: alone it had 1.4 of 2 ms, and the first body of the one she
				-- met came later than without any order (lane wild, 24 Dec 2026).
				more = if self:_now(job)
					then Cover.Now(NOW, COVERED)
					else Cover.Work(SLICE, COVERED, self:_rank(job) <= 2)
			end
		end
	end
end

-- The last ones made: when they were asked for, how long they waited and how long they took (Critters.Stats, for QABridge).
function Meshes:_note(job: any, ok: boolean)
	local now = os.clock()
	table.insert(self.log, {
		key = job.key,
		rank = self:_rank(job),
		at = job.at,
		waited = job.begun - job.at,
		took = now - job.begun,
		ok = ok,
	})
	if #self.log > LOG then
		table.remove(self.log, 1)
	end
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
		self.count += 1
		job.started, job.seen, job.begun = self.count, Cover.Count, os.clock()
		self.running[job] = true
		task.spawn(function()
			local ok, part
			local rest = self:_rest(job)
			for try = 1, TRIES do
				ok, part = pcall(make, job.form, job.light, job.dress, job.slices, rest)
				if ok or self.dead or part == Meshes.NOBODY then
					break
				end
				job.seen = -math.huge -- nobody stands behind it while it waits
				task.wait(2 * try)
			end
			self.running[job] = nil
			self.busy -= 1
			self:_note(job, ok)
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
			at = os.clock(),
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

-- list = { { form, dress } }: the small copy of the first one is there soonest, then the first as it is. whose = "foe": then small copies
-- of the other three, for it may change with every beat. At last the other three as they are.
function Meshes:Mine(list: { any }, whose: string?)
	whose = whose or "mine"
	local set: { [string]: number } = {}
	local before = self[whose]
	local order = {}
	self[whose] = set
	self.soon[whose] = if list[1] then Meshes.key(list[1][1], true, list[1][2]) else nil
	for _, light in { true, false } do
		for i, one in list do
			local key = Meshes.key(one[1], light, one[2])
			set[key] = if whose == "foe" then 2 elseif i == 1 then 1 else 3
			if before[key] == nil and not self.ready[key] and self.jobs[key] then
				self.jobs[key].free = true
			end
			if light and (i == 1 or whose == "foe") and not self:Has(one[1], false, one[2]) then
				table.insert(order, { one[1], true, one[2] })
			end
			if not light then
				table.insert(
					order,
					if i == 1 then math.min(2, #order + 1) else #order + 1,
					{ one[1], false, one[2] }
				)
			end
		end
	end
	for key in before do -- the one she has turned away from: what is not begun of it is not made for nobody
		local job = self.jobs[key]
		if set[key] == nil and job and job.set then
			job.free = false
		end
	end
	for _, one in order do
		local key = Meshes.key(one[1], one[2], one[3])
		local job = self.jobs[key]
		local only = not job or job.set -- nobody else has sent for it by name (Preload)
		self:Get(one[1], one[2], nil, one[3])
		if self.jobs[key] then
			self.jobs[key].set = only
		end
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

-- "18.2 s mochibun/2/ink/light rank 2, waited 0.1, took 1.3", the first one first.
function Meshes:Made(): { string }
	local lines = {}
	for i, one in self.log do
		lines[i] = string.format(
			"%.1f s %s rank %d, waited %.1f, took %.1f%s",
			one.at,
			one.key,
			one.rank,
			one.waited,
			one.took,
			if one.ok then "" else ", not made"
		)
	end
	return lines
end

function Meshes:Tidy(critters: { any }, limits: any)
	local worn = {}
	for _, critter in critters do
		if critter.mesh then
			worn[Meshes.key(critter.name, critter.light == true, critter.worn)] = true
		end
	end
	local kept = {} -- hers and the other one's; a small copy only until the whole body is there
	for _, set in { self.mine, self.foe } do
		for key in set do
			local whole = string.match(key, "^(.*)/light$")
			kept[key] = not whole or self.ready[whole] == nil
		end
	end
	local spare = {}
	for key, template in self.ready do
		if typeof(template) == "table" and template.parts and not worn[key] and not kept[key] then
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
