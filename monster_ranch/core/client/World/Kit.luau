--[[
	Kit: the things of the worlds, made by the recipes in systems/<id>/src/shared/Kit. The server bakes and keeps them
	(core/server/Kit) and sends what is asked for here (system things); what it will not send is baked here, one at a time;
	what cannot be baked stays plain.

		Kit:Put(name, cframe, { scale, colour, parent, shadow }) -> instance
		      parent   default workspace, false = none        colour   multiplies what is painted on it (Color3)
		      shadow   default: only things bigger than SHADOW studs, smaller ones too where the level is high
		    A MeshPart, or a Model for several pieces: move it with PivotTo, its pivot is the origin of the recipe.
		    A thing that is not here yet comes as a Model that shows its plain version first and changes by itself;
		    nearer than 40 studs, or larger than 20, it shows nothing until then (a large one grows, unless somebody watches it). What stands nearest is asked for, baked and changed first.
		    name .. "@jelly": the same thing made of that stuff (content/Stuffs), baked here when somebody first wants it.
		Kit:Get(name) -> instance             the same, not placed and without a parent
		Kit:Drop(instance)                    gives it back; the next Put of that name uses it again
		Kit:Soon({ world })                   these are next, the nearest first: Stack says it. Loads them ahead
		Kit:Expect(names, seconds?) -> bool   these will be seen in a moment: asks for them, waits for nothing, and keeps them
		                                      so long (HOLD). As often as you like, also every frame; true = all are here
		Kit:Ready(names?, seconds?) -> bool   waits until these are here (without names: those of home, and all that is
		                                      placed); false = some are still plain
		Kit:Has(name)                         is there such a recipe?
		Kit:Names(world?) -> { string }       all recipes, or those of one world
		Kit:Lit(dark, now?)                   how dark the sky is, 0..1, about twice a second: pieces with `dusk` in their recipe (the
		                                      heart of deep jelly) shine at night, a few more with every call; now = all at once
		Kit:Watch(instance, fn) -> stop       fn() when a plain thing has become the real one (Life uses it)
		Kit:Plain(within?) -> count           how many placed things (so many studs around the eye) still wait for their real form
		Kit:Bare() -> count                   how many placed things near the camera still wait for their surface (pictures)
		Kit:Coat()                            every picture and surface at once, no time passes: scripts/scene before a shot
		Kit.Memory                            MemoryBudget with the tag Kit: megabytes of baked meshes
		Kit:Destroy()

	A baked thing is a MeshPart at the full detail of its recipe; clones share the mesh, so 100 trees cost one.
	Its craft's picture lies on it by itself: the smooth one everywhere, relief and shine only near the camera (Skins).

	What is here: everything of HOME for good; the worlds of Soon, as many as fit; what is placed or expected, always;
	anything else until nobody has used it for KEEP seconds, or until the room is needed: the longest unused goes first. The
	world just left goes last: it is still in sight below, and its things are put away and placed again while one looks at
	them. The things of the systems in ALONE belong to no journey, and those of MOMENTS are seen at home but not all the
	time: both are asked for one by one, when they are placed or when somebody expects them.
	Without a touch screen it is a PC or a console and has the room (Kit.Roomy): all worlds stay once they are here, every
	craft keeps its relief, and Stack asks for all of them while the player is still at home. With the room of a phone a PC
	flew past plain things and loaded the same worlds again in every flight, up to 1.5 s in one frame.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Packages = ReplicatedStorage.Packages

local Bake = require(Packages.Craft.Bake)
local Bin = require(Packages.Bin)
local Cover = require(script.Parent.Parent.Cover)
local Glow = require(Packages.Craft.Glow)
local Recipes = require(Packages.Craft.Recipes)
local Skins = require(script.Parent.Skins)

type Any = any

local Kit = {}
Kit.__index = Kit

local SLICE = 0.003 -- seconds of work a frame while things are missing
local CHANGE, COVERED = 0.002, 0.01 -- seconds a frame for plain things that become real, and behind the cover
local SHADOW = { 5, 5, 2.6 } -- by Prefs.Quality; at 1 the engine draws none (Stage/Light)
local SHADOWS = 48 -- so many things take or lose theirs in one look when the level has changed
local SHELF = 24 -- idle ones kept of each thing
local MEGABYTES = 64 -- of the 600 a small phone has: about 740,000 triangles
local ROOMY = 256 -- on a PC or a console: all worlds and what players put up
local SPARE = 2 -- of these stay free: room is made for what a thing was guessed to weigh, and it may weigh more
local AHEAD = 0.8 -- so much of it home takes before anybody asks; the rest is for what is really put up
local CRAFTS = 16 -- so many keep their relief there (Skins.LIVE on a phone)
local HOME = { toon = true, flight = true, birth = true } -- the ranch, everybody's flight, the night of the stars
local ALONE = { Decor = true, Toys = true, Shop = true }
local MOMENTS = { -- of these only what belongs to HOME: an egg of the Jelly Lagoon travels with its world
	Band = true,
	Eggs = true,
	HeroStudio = true,
	Milestones = true,
	Rides = true,
	Starbirth = true,
	Together = true,
}
local LATE = { Worlds = 100 } -- eggs and far shapes of each world: in flight nobody sees them, so they come after all worlds
local KEEP = 180 -- seconds without use until a thing goes
local HOLD = 60 -- seconds an expected thing counts as used
local CALM = 0.5 -- seconds nothing at home may be plain before Ready says so: it is built piece by piece
local VEILED = 40 -- studs: nearer than that nobody sees a plain thing; nothing is there until the real one is
local ORDER = 0.25 -- seconds until those that wait to change are put in order again, the nearest first
local AT_A_TIME = 32 -- things asked for ahead with one question
local AT_HAND, ASLEEP = 16, 64 -- so many that are seen or expected are on their way at a time; and while the cover lies over it
local LOOKS = 0.5 -- seconds until it looks again how large a thing is in the picture
local ON_THE_WAY = 20 -- no more is asked for ahead while so many have not arrived
local JUST_LEFT = 1.5 -- the world just left makes room for the things of this world, not for those of the next ones
local STILL_SEEN = 5 -- ... but only so many seconds after it was used: so long one sees it below and it may be placed again
local GUESS = 0.1 -- megabytes of a thing that is not here yet
local LOST = 40 -- seconds until something the server sent and that never came is baked here
local GREAT = 20 -- studs: a box for a hill is worse than no hill (the lead, 24 December 2026)
local RISE = 0.35 -- seconds in which such a one comes out of the ground. It never fades: skin and ink hull are one mesh, and half to be
-- seen through the inner side of the hull lies over the skin in black rags (bus 5)
local NEAR = 6 -- a thing wears its relief up to so many times its own size from its rim, ...
local NEAR_MIN, NEAR_MAX = 24, 90 -- ... but at least and at most so many studs
local NEAR_SPAN = 4 -- and no further than so many pictures of its tile: a live picture has no small ones, far fur turns to grit
local FAR = 1.2 -- and takes it off this much farther away
local COATS = 12 -- so many things change their coat in one look
local DUSK, DAWN = 0.55, 0.45 -- so dark the first hearts begin to shine, and so light the last ones stop
local KINDLE = 5 -- so many with every call of Lit
local THINNER = 0.4 -- of the skin over a heart that shines: thick, it would leave a light patch around the eyes, where it is drawn in
local AGAIN = 10 -- seconds until the server is asked once more for what it was still baking

function Kit.new(kernel: Any)
	local self = setmetatable({
		_kernel = kernel,
		_bin = Bin.new(),
		_entries = nil, -- [name] = { name, make, form, plain, open = { [model] = true }, wanted, failed }
		_order = {},
		_queue = {},
		-- [instance] = { entry, scale, colour, shadow, real, form, shown, near, changed }. Weak: whoever destroys a thing instead of
		-- dropping it leaves nothing behind.
		_put = setmetatable({}, { __mode = "k" }) :: Any,
		_shelf = {}, -- [name] = { instance }
		_lies = setmetatable({}, { __mode = "k" }) :: Any, -- [instance] = true: on the shelf
		_idle = Instance.new("Folder"), -- holds the plain forms; never in the world
		_away = Instance.new("Folder"), -- to try whether something can still have a parent; never in the world
		_half = {}, -- templates whose pieces have not all come over the network yet
		_rising = {} :: { [any]: number }, -- [large thing that has just become real] = since when
		_changing = {}, -- plain ones whose real form is here: a hundred trees do not change in one frame
		_more = nil :: any, -- this frame's share of the purse, and is it used up
		_full = false,
		_urgent = {}, -- placed, and not asked for yet
		_groups = {}, -- [world] = { entry }, what is loaded ahead of it; [""] = home
		_soon = {}, -- worlds, the nearest first
		_rank = {}, -- [world] = its place in that list
		_left = nil, -- the world that was the nearest before this one
		_back = {}, -- names the server may take away again
		_held = {}, -- [entry] = until when somebody expects it
		_hand = {}, -- [entry] = true: asked for because it is seen or expected, and not here yet
		_nears = 0, -- how many
		_due = {}, -- [entry] = asked for and not here
		_dues = 0,
		_megabytes = 0,
		_bare = 0,
		_lit = false, -- do the hearts shine now, and have some still to follow
		_kindling = false,
	}, Kit)
	self.Roomy = not UserInputService.TouchEnabled
	self._most = if self.Roomy then ROOMY else MEGABYTES
	self._keep = if self.Roomy then math.huge else KEEP
	self._skins = self._bin:Add(Skins.new(kernel, function(tile, picture)
		self:_laid(tile, picture)
	end, if self.Roomy then CRAFTS else nil))
	self._bin:Add(self._idle)
	self._bin:Add(self._away)
	self._memory = Bake.memory(self._most)
	self._most -= SPARE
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
			return not entry.form and self:_alone(entry)
		end,
		done = function(entry, template, problem)
			self:_done(entry, template, problem)
		end,
	}))
	local gui = kernel.Player:WaitForChild("PlayerGui")
	self._bin:Add(gui.ChildAdded:Connect(function(child)
		if child.Name == "Kit" then
			self:_listen(child)
		end
	end))
	local box = gui:FindFirstChild("Kit")
	if box then
		self:_listen(box)
	end
	self._job = self._bin:Add(kernel.Steps:Add(function()
		self:_tidy()
	end, { name = "World.Kit", hz = 0.5 }))
	self._bin:Add(kernel.Steps:Add(function()
		self._turn4 = (self._turn4 or 0) % 4 + 1
		self:_coats(nil, self._turn4)
		if self._turn4 % 2 == 0 then
			self:_shadows()
		else
			self:_veils()
		end
	end, { name = "World.Kit.Skins", hz = 8 }))
	self._change = self._bin:Add(kernel.Steps:Add(function()
		self._more, self._full = nil, false
		self:_order_changes()
		while #self._changing > 0 and self:_turn(self._changing[#self._changing]) do
			table.remove(self._changing)
		end
		self:_rise()
	end, { name = "World.Kit.Change" }))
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
			entry.used = -math.huge
			entry.single = ALONE[entry.system] or (MOMENTS[entry.system] and HOME[entry.world])
			self._entries[entry.name] = entry
			table.insert(self._order, entry.name)
			if not entry.single then
				local world = if HOME[entry.world] then "" else entry.world
				self._groups[world] = self._groups[world] or {}
				table.insert(self._groups[world], entry)
			end
		end
		local worlds = {}
		for world in self._groups do
			table.insert(worlds, world)
		end
		for _, world in worlds do -- in two parts: what one flies past, and what may wait. Home is one
			if world ~= "" then
				local first, late = {}, {}
				for _, entry in self._groups[world] do
					table.insert(if LATE[entry.system] then late else first, entry)
				end
				self._groups[world], self._groups[world .. "/late"] = first, late
			end
		end
	end
	return self._entries
end

-- "toon/barn@jelly": nobody has it lying ready, it is made here out of the recipe of toon/barn.
function Kit:_dressed(name: string): Any
	local plain, stuff = string.match(tostring(name), "^([^@]+)@(%a+)$")
	local from = plain and self:_all()[plain]
	local entry = from and Recipes.dressed(from, stuff)
	if entry then
		entry.open, entry.used, entry.single, entry.never = {}, -math.huge, true, true
		self._entries[name] = entry
		table.insert(self._order, name)
	end
	return entry
end

function Kit:_entry(name: string): Any
	local entry = self:_all()[name] or self:_dressed(name)
	if not entry then
		error(string.format("there is no recipe %q in any systems/<id>/src/shared/Kit", tostring(name)), 3)
	end
	return entry
end

function Kit:_listen(box: Instance)
	self._bin:Add(box.ChildAdded:Connect(function(child)
		self:_arrived(child)
	end))
	for _, child in box:GetChildren() do
		self:_arrived(child)
	end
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
	self:_landed(entry)
	entry.first = nil
	self:_real(entry, template)
	self:_ask()
end

-- Is nobody else going to bake?
function Kit:_alone(entry: Any): boolean
	return (self._nobody or entry.never) and game:IsLoaded()
end

-- early: nobody sees it yet, so it needs no plain version.
function Kit:_want(entry: Any, early: boolean?)
	entry.wanted = true
	if entry.form or entry.failed then
		return
	end
	if not self:_alone(entry) then
		-- What was asked for ahead is asked for once more: the server takes it out of the long line and bakes it now.
		if not entry.near and not entry.urgent then
			entry.urgent = true
			table.insert(self._urgent, entry)
			self:_ask()
		end
		if entry.plain or early then
			return
		end
	end
	if not entry.queued then
		entry.queued = true
		table.insert(self._queue, entry)
		self._line:Go()
	end
end

-- ─── Asking the server ──────────────────────────────────────────────────────────

function Kit:_landed(entry: Any)
	if self._due[entry] then
		self._due[entry] = nil
		self._dues -= 1
	end
	if self._hand[entry] then
		self._hand[entry] = nil
		self._nears -= 1
	end
end

-- The server will not send it: whoever needs it now gets it made here.
function Kit:_never(entry: Any)
	self:_landed(entry)
	entry.never = true
	if entry.wanted and not entry.form then
		self:_want(entry)
	end
end

-- How small the largest of those that wait for this thing looks to the eye: studs away for each stud of its size. A house right before
-- her comes before the clover at her feet.
function Kit:_farOf(entry: Any): number
	-- What somebody expects stands nowhere yet, or is parked at the end of the world: it came behind the whole meadow (the ring, bus 5).
	local now = os.clock()
	if (self._held[entry] or 0) > now then
		return 0
	elseif entry.far and now - entry.farAt < LOOKS then
		return entry.far
	end
	local eye, far = self:_eye(), math.huge
	for instance in entry.open do
		local record = self._put[instance]
		local size = if record and record.form then record.form.largest * record.scale else 1
		local away = (instance:GetPivot().Position - eye).Magnitude
		far = math.min(far, math.max(0.1, away - size / 2) / math.max(1, size))
	end
	entry.far, entry.farAt = far, now
	return far
end

function Kit:_eye(): Vector3
	local camera = workspace.CurrentCamera
	return if camera then camera.CFrame.Position else Vector3.zero
end

-- They change from the end of the list: the nearest stand there.
function Kit:_order_changes()
	local now = os.clock()
	if #self._changing < 2 or now - (self._ordered or 0) < ORDER then
		return
	end
	self._ordered = now
	local eye, far = self:_eye(), {}
	for _, instance in self._changing do
		far[instance] = (instance:GetPivot().Position - eye).Magnitude
	end
	table.sort(self._changing, function(a, b)
		return far[a] > far[b]
	end)
end

function Kit:_batch(): ({ any }, boolean?)
	local list = {}
	if #self._urgent > 1 then -- what stands before her eyes first: the server bakes in this order
		local far = {}
		for _, entry in self._urgent do
			far[entry] = self:_farOf(entry)
		end
		table.sort(self._urgent, function(a, b)
			if far[a] ~= far[b] then
				return far[a] < far[b]
			end
			return a.name < b.name
		end)
	end
	-- Only so many at a time: the server makes them in the order they were asked for, and what she turns to next must not stand behind
	-- everything she has seen before.
	local hand = if Cover.Closed() then ASLEEP else AT_HAND
	while #self._urgent > 0 and #list < hand - self._nears do
		local entry = table.remove(self._urgent, 1)
		entry.urgent = nil
		if not entry.form and not entry.near and not entry.never then
			entry.near = true
			table.insert(list, entry)
		end
	end
	if #list > 0 or #self._urgent > 0 or self._dues > ON_THE_WAY then
		return list, #list > 0
	end
	local checked
	local most = AT_A_TIME
	local count = #self._soon
	for step = 0, 2 * count do -- home, the worlds, and then what of them may wait
		local late = step > count
		local rank = if late then step - count + LATE.Worlds else step
		local world = if step == 0
			then ""
			elseif late then self._soon[step - count] .. "/late"
			else self._soon[step]
		for _, entry in self._groups[world] or {} do
			if entry.form or entry.asked or entry.never or entry.failed then
				continue
			end
			if rank ~= checked then
				checked, most = rank, AT_A_TIME
				if rank == 0 then
					most = math.min(most, (self._most * AHEAD - self._megabytes) // GUESS - self._dues)
				elseif not self:_room((self._dues + AT_A_TIME) * GUESS, rank) then
					most = (self._most - self._megabytes) // GUESS - self._dues -- the half of a world is better than none
				end
			end
			if #list >= most then
				if rank == 0 and most < AT_A_TIME then
					break -- home has its share: the lands around it get the rest
				end
				return list
			end
			table.insert(list, entry)
		end
	end
	return list
end

-- One question at a time, as long as there is something to ask.
function Kit:_ask()
	if self._asking or self._nobody or self._dead then
		return
	end
	self._asking = true
	task.defer(function() -- all that is placed in this frame goes into one question
		local failures = 0
		while not self._dead do
			local list, near = self:_batch()
			local back = {}
			table.move(self._back, 1, math.min(#self._back, 256), 1, back)
			if #list == 0 and #back == 0 then
				break
			end
			local names = {}
			for index, entry in list do
				names[index] = entry.name
				entry.asked = os.clock()
				if not self._due[entry] then
					self._due[entry] = true
					self._dues += 1
				end
				if near and not self._hand[entry] then
					self._hand[entry] = true
					self._nears += 1
				end
			end
			local ok, answer =
				self._kernel.Net:Request("Things.Get", { names = names, back = back, near = near or nil })
			if ok then
				failures = 0
				self._baked = answer.done
				table.move(self._back, #back + 1, #self._back + #back, 1)
				for _, name in answer.never do
					self:_never(self._entries[name])
				end
				continue
			end
			for index = #list, 1, -1 do
				local entry = list[index]
				self:_landed(entry)
				entry.asked, entry.near = nil, nil
				if not entry.form then
					entry.urgent = true
					table.insert(self._urgent, 1, entry)
				end
			end
			failures += 1
			if
				answer == "UnknownAction"
				or answer == "NotAvailable"
				or answer == "BadRequest"
				or failures > 20
			then
				self._nobody = true
				table.clear(self._urgent)
				for _, name in self._order do
					local entry = self._entries[name]
					entry.urgent = nil
					if entry.wanted and not entry.form then
						self:_want(entry)
					end
				end
				break
			end
			task.wait(0.25)
		end
		self._asking = false
	end)
end

function Kit:Soon(worlds: { string })
	self:_all()
	local before = self._soon[1]
	self._soon, self._rank = {}, {}
	for _, world in worlds do
		if not HOME[world] and not self._rank[world] then
			table.insert(self._soon, world)
			self._rank[world] = #self._soon
		end
	end
	if before and not self._rank[before] then
		self._left = before
	elseif self._left and self._rank[self._left] then
		self._left = nil
	end
	self:_ask()
end

-- ─── Letting go ─────────────────────────────────────────────────────────────────

-- Marks what stands somewhere, or will in a moment, as used now.
function Kit:_look(): number
	local now = os.clock()
	for _, record in self._put do
		record.entry.used = now
	end
	for entry, till in self._held do
		if till > now then
			entry.used = now
		else
			self._held[entry] = nil
		end
	end
	return now
end

function Kit:_forget(entry: Any)
	local template = entry.form.template
	entry.form = nil
	entry.wanted, entry.asked, entry.near = nil, nil, nil
	for _, instance in self._shelf[entry.name] or {} do
		instance:Destroy()
	end
	self._shelf[entry.name] = nil
	if entry.own then
		entry.own = nil
		self._bin:Remove(template)
	else
		table.insert(self._back, entry.name)
	end
	template:Destroy()
	self:_weigh(-entry.triangles)
end

function Kit:_weigh(triangles: number)
	self._megabytes += Bake.megabytes(triangles)
	self._memory.Add(triangles)
end

-- Makes room for so many megabytes: the longest unused goes first, then the farthest of the worlds that are next, but
-- none that comes before `rank`; home comes last. Nothing that stands somewhere. False = there is not enough.
function Kit:_room(megabytes: number, rank: number): boolean
	if self._megabytes + megabytes <= self._most then
		return true
	end
	local now = self:_look()
	local list = {}
	for _, name in self._order do
		local entry = self._entries[name]
		if entry.form and entry.used < now then
			local alone = entry.single
			local own = if alone then nil else self._rank[entry.world]
			if own and LATE[entry.system] then
				own += LATE[entry.system]
			end
			if not alone and entry.world == self._left and entry.used > now - STILL_SEEN then
				own = JUST_LEFT
			end
			if not alone and HOME[entry.world] then
				own = 0.5 -- home goes last, and only for what is put up now: more belongs to Toon than a phone can hold
			end
			if alone or not own or own > rank then
				table.insert(list, { entry = entry, rank = own or math.huge })
			end
		end
	end
	table.sort(list, function(a, b)
		if a.rank ~= b.rank then
			return a.rank > b.rank
		elseif a.entry.used ~= b.entry.used then
			return a.entry.used < b.entry.used
		end
		return a.entry.name < b.entry.name
	end)
	for _, one in list do
		self:_forget(one.entry)
		if self._megabytes + megabytes <= self._most then
			return true
		end
	end
	return false
end

function Kit:_tidy()
	if not self._entries then
		return
	end
	local now = self:_look()
	for _, name in self._order do
		local entry = self._entries[name]
		if entry.form then
			local ahead = not entry.single and (HOME[entry.world] or self._rank[entry.world])
			if not ahead and now - entry.used > self._keep then
				self:_forget(entry)
			end
		elseif entry.asked and not entry.never and now - entry.asked > AGAIN then
			-- Still being baked there, or lost on the way.
			entry.first = entry.first or entry.asked
			entry.asked, entry.near = nil, nil
			self:_landed(entry)
			if self._baked and now - entry.first > LOST then
				self:_never(entry)
			elseif entry.wanted then
				self:_want(entry)
			end
		end
	end
	self:_ask()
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
	local span, dusk = math.huge, false
	for index, part in list do
		parts[index] = {
			template = part,
			size = part.Size,
			offset = pivot * part.CFrame,
			colour = part.Color,
			shadow = part.CastShadow,
			tile = part:GetAttribute("Tile"),
			dusk = part:GetAttribute("Dusk"),
		}
		dusk = dusk or parts[index].dusk ~= nil
		span = math.min(span, part:GetAttribute("Span") or math.huge)
		local middle, half = parts[index].offset.Position, part.Size / 2
		low, high = low:Min(middle - half), high:Max(middle + half)
	end
	local size = high - low
	return {
		template = template,
		parts = parts,
		largest = math.max(size.X, size.Y, size.Z),
		span = span,
		dusk = dusk,
	}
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

-- Gives a thing its real form, if this frame still has time for it.
function Kit:_turn(instance: Any): boolean
	self._more = self._more or Cover.Work(CHANGE, COVERED)
	if self._full or not self._more() then
		self._full = true
		return false
	end
	self:_fill(instance)
	return true
end

function Kit:_real(entry: Any, template: Any)
	entry.triangles = template:GetAttribute("Triangles") or 0
	entry.used = os.clock()
	self:_room(Bake.megabytes(entry.triangles), 0)
	entry.form = formOf(template)
	for _, one in entry.form.parts do
		if one.tile then
			entry.form.tiled = true
			local picture = self._skins:Base(one.tile)
			if picture then
				one.template.TextureContent = picture
			end
		end
	end
	self:_weigh(entry.triangles)
	local open = entry.open
	entry.open = {}
	for instance in open do
		if #self._changing > 0 or not self:_turn(instance) then
			table.insert(self._changing, instance)
		end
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
		entry.own = true
		self:_real(entry, template)
	elseif problem then
		entry.failed = true
		entry.open = {}
		warn(string.format("[Kit] %s stays plain: %s", entry.name, problem))
	elseif self:_alone(entry) then
		self:_want(entry) -- the server said no while the numbers were made
	end
end

-- ─── Placing ────────────────────────────────────────────────────────────────────

local BARE = (Content :: any).none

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
		if one.tile then
			-- The engine ignores the colour of a part under such a picture, so a tinted thing goes without.
			part.TextureContent = if colour then BARE else one.template.TextureContent
		end
		if form.dusk then -- from the shelf it may come as it was at night
			part.Material, part.Transparency = one.template.Material, one.template.Transparency
		end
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
	local level = self._kernel.Prefs.Quality()
	record.level = level
	if record.shadow == nil then
		record.casts = form.largest * record.scale > SHADOW[level]
	else
		record.casts = record.shadow
	end
	return record.casts
end

-- The heart of deep jelly turns into light and its skin gets thinner, or back.
function Kit:_kindle(instance: any, record: any)
	record.lit = self._lit
	for index, part in pieces(instance, record.form) do
		local one = record.form.parts[index]
		local template = one.template
		if one.dusk then
			local share = if self._lit then Glow.PAINT * one.dusk else 1
			local own, colour = one.colour, record.colour or Color3.new(1, 1, 1)
			part.Color =
				Color3.new(own.R * colour.R * share, own.G * colour.G * share, own.B * colour.B * share)
			part.Material = if self._lit then Enum.Material.Neon else template.Material
		elseif template.Transparency > 0.3 then
			part.Transparency = if self._lit
				then 1 - (1 - template.Transparency) * THINNER
				else template.Transparency
		end
	end
end

function Kit:Lit(dark: number, now: boolean?)
	local lit = dark > (if self._lit then DAWN else DUSK)
	if lit ~= self._lit then
		self._lit, self._kindling = lit, true
	end
	if not self._kindling then
		return
	end
	local left = if now then math.huge else KINDLE
	for instance, record in self._put do
		if record.form and record.form.dusk and (record.lit or false) ~= lit then
			self:_kindle(instance, record)
			left -= 1
			if left <= 0 then
				return
			end
		end
	end
	self._kindling = false
end

-- Those that wait, while the camera comes nearer or goes.
function Kit:_veils()
	for _, name in self._order do
		local entry = self._entries[name]
		if entry.wanted and not entry.form then
			for instance in entry.open do
				self:_veil(instance, self._put[instance])
			end
		end
	end
end

-- The level moves while the game runs (Stage/Quality), and what stands already follows it. It was asked only once, when a
-- thing was placed: one slow second at the start, and the whole ranch stood without shadows for good.
function Kit:_shadows()
	local level = self._kernel.Prefs.Quality()
	if self._shaded == level then
		return
	end
	local left = SHADOWS
	for instance, record in self._put do
		local form = record.form
		if form and record.level ~= level and record.casts ~= self:_shadow(form, record) then
			for index, part in pieces(instance, form) do
				part.CastShadow = record.casts and form.parts[index].shadow
			end
			left -= 1
			if left == 0 then
				return
			end
		end
	end
	self._shaded = level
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
	record.form = form
	if form.dusk and self._lit then
		self:_kindle(model, record)
	end
	record.near = nil
	-- Whoever watches it sets its size himself, from what he reads now: a crumb would stay one.
	if form == record.entry.form and form.largest * record.scale > GREAT and not record.changed then
		self._rising[model] = os.clock()
		self:_grown(model, record, 0.02)
	end
	record.veiled = nil
	self:_veil(model, record)
	if record.changed then
		record.changed()
	end
end

-- ─── Pictures ───────────────────────────────────────────────────────────────────

-- The base of a craft is painted: onto the templates and all that was made from them before.
function Kit:_laid(tile: string, picture: any)
	for _, name in self._order do
		local entry = self._entries[name]
		local form = entry.form
		if form and form.tiled then
			for _, one in form.parts do
				if one.tile == tile then
					one.template.TextureContent = picture
				end
			end
			for _, instance in self._shelf[name] or {} do
				for index, part in pieces(instance, form) do
					if form.parts[index].tile == tile then
						part.TextureContent = picture
					end
				end
			end
		end
	end
	for instance, record in self._put do
		local form = record.form -- what it shows: one that is still plain has other pieces, and those take no picture
		if form and form.tiled and not record.colour then
			for index, part in pieces(instance, form) do
				if form.parts[index].tile == tile and part:IsA("MeshPart") then
					part.TextureContent = picture
				end
			end
		end
	end
end

-- A plain thing close by is a green tube before the lens (bus 3): rather nothing, until the real one comes.
function Kit:_veil(instance: any, record: any)
	if record.entry.form or record.entry.failed or not record.shown then
		return
	end
	local veiled = record.form.largest * record.scale > GREAT
		or (instance:GetPivot().Position - self:_eye()).Magnitude < VEILED
	if veiled ~= (record.veiled or false) then
		record.veiled = veiled
		for _, part in record.shown do
			part.LocalTransparencyModifier = if veiled then 1 else 0
		end
	end
end

-- The large ones that have just become real.
function Kit:_rise()
	for instance, since in self._rising do
		local record = self._put[instance]
		local left = math.max(0, 1 - (os.clock() - since) / RISE)
		if not record or left == 0 then
			self._rising[instance] = nil
		end
		if record then
			self:_grown(instance, record, 1 - left ^ 3)
		end
	end
end

-- So much of its height and width, standing where it stands.
function Kit:_grown(model: any, record: any, much: number)
	local pivot, scale = model:GetPivot(), record.scale * much
	for index, part in record.shown do
		local one = record.form.parts[index]
		part.Size = one.size * scale
		part.CFrame = pivot * (one.offset.Rotation + one.offset.Position * scale)
	end
end

function Kit:_strip(instance: any, record: any)
	record.near = nil
	for _, part in pieces(instance, record.form) do
		local skin = part:FindFirstChild("Skin")
		if skin then
			skin:Destroy()
		end
	end
end

-- Relief and shine for what is near, and off again.
-- turn = 1 to 4: only every fourth thing, so that thousands are not asked in one frame.
function Kit:_coats(most: number?, turn: number?)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	local allowed = self._kernel.Prefs.Quality() > 1
	if not allowed and self._none then
		return -- the lowest level: they were all taken off, and nobody gets one
	end
	local skins, left, bare = self._skins, most or COATS, 0
	local n = 0
	for instance, record in self._put do
		n += 1
		if turn and allowed and n % 4 ~= turn - 1 then
			continue
		end
		local form = record.form
		if not form or not form.tiled or instance.Parent == nil then
			continue
		end
		local size = form.largest * record.scale
		local most = math.clamp(form.span * record.scale * NEAR_SPAN, NEAR_MIN, NEAR_MAX)
		local reach = math.clamp(size * NEAR, NEAR_MIN, most)
		local far = (instance:GetPivot().Position - eye).Magnitude - size / 2
		if record.near then
			if not allowed or far > reach * FAR then
				self:_strip(instance, record)
			else
				for _, one in form.parts do
					if one.tile then
						skins:Used(one.tile)
					end
				end
			end
		elseif allowed and far < reach then
			local all = true
			for _, one in form.parts do
				all = (not one.tile or skins:Surface(one.tile) ~= nil) and all
			end
			if all and left > 0 then
				left -= 1
				record.near = true
				for index, part in pieces(instance, form) do
					local tile = form.parts[index].tile
					if tile then
						skins:Used(tile)
						skins:Surface(tile):Clone().Parent = part
					end
				end
			else
				bare += 1
			end
		end
	end
	self._none = not allowed
	if turn and allowed then
		self._bares = self._bares or {}
		self._bares[turn] = bare
		bare = 0
		for _, count in self._bares do
			bare += count
		end
	end
	self._bare = bare
end

function Kit:Coat()
	local skins = self._skins
	skins.Now = true
	for _, entry in self._entries or {} do
		if entry.form and entry.form.tiled then
			for _, one in entry.form.parts do
				if one.tile then
					skins:Base(one.tile)
				end
			end
		end
	end
	self:_coats(math.huge)
	self:_coats(math.huge)
	skins.Now = nil
end

function Kit:Bare(): number
	return self._bare
end

-- ─── In and out ─────────────────────────────────────────────────────────────────

function Kit:Put(name: string, cframe: CFrame, options: Any): Any
	options = options or {}
	local entry = self:_entry(name)
	local record =
		{ entry = entry, scale = options.scale or 1, colour = options.colour, shadow = options.shadow }
	local form = entry.form
	local instance
	if form then
		instance = table.remove(self._shelf[name] or {}) or form.template:Clone()
		self._lies[instance] = nil
		local parts = pieces(instance, form)
		dress(form, parts, cframe, record.scale, record.colour, self:_shadow(form, record))
		if #parts == 1 and instance == parts[1] then
			local offset = form.parts[1].offset
			instance.PivotOffset = (offset.Rotation + offset.Position * record.scale):Inverse()
		else
			instance.WorldPivot = cframe
		end
		record.real = true
		record.form = form
		self._put[instance] = record
		if form.dusk and self._lit then
			self:_kindle(instance, record)
		end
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

-- Is it only out of the world, or destroyed, because the folder in which it lay went first? A destroyed one can never come back into
-- the world: on the shelf it broke whoever asked for the next of its kind (the land's stream, first play in Studio, 11 times).
local function alive(instance: Any, away: Instance): boolean
	return instance.Parent ~= nil or pcall(function()
		instance.Parent = away
	end)
end

function Kit:Drop(instance: Any)
	local record = self._put[instance]
	if not record then
		if not self._lies[instance] then -- else somebody has given it back twice: it is on the shelf, whole, for the next one
			instance:Destroy()
		end
		return
	end
	if record.near then
		self:_strip(instance, record)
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
	if record.real and #shelf < SHELF and alive(instance, self._away) then
		instance.Parent = nil
		self._lies[instance] = true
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
	return self:_all()[name] ~= nil or self:_dressed(name) ~= nil
end

function Kit:Names(world: string?): { string }
	local entries, out = self:_all(), {}
	for _, name in self._order do
		if (not world or entries[name].world == world) and not entries[name].craft then
			table.insert(out, name)
		end
	end
	return out
end

-- within = only those so many studs from the eye
function Kit:Plain(within: number?): number
	local count, eye = 0, self:_eye()
	for instance, record in self._put do
		if
			not record.entry.form
			and not record.entry.failed
			and (not within or (instance:GetPivot().Position - eye).Magnitude < within)
		then
			count += 1
		end
	end
	return count
end

function Kit:Expect(names: any, seconds: number?): boolean
	local till, here = os.clock() + (seconds or HOLD), true
	for _, name in if type(names) == "string" then { names } else names do
		local entry = self:_entry(name)
		self._held[entry] = math.max(self._held[entry] or 0, till)
		if not entry.form then
			self:_want(entry, true)
			here = false
		end
	end
	return here
end

function Kit:Ready(names: any, seconds: number?): boolean
	local list = {}
	if names then
		for _, name in if type(names) == "string" then { names } else names do
			table.insert(list, self:_entry(name))
		end
	else
		self:_all()
		list = table.clone(self._groups[""] or {})
	end
	for _, entry in list do
		self:_want(entry)
	end
	local till, since = os.clock() + (seconds or 10), os.clock()
	local calm = if names then 0 else CALM
	while true do
		local real, open = true, false
		for _, entry in list do
			entry.used = os.clock() -- the first does not go again while the last is on its way
			if not entry.form then
				real = false
				open = open or not entry.failed
			end
		end
		for _, record in if names then {} else self._put do -- also what was placed while this waits
			if not record.entry.form then
				real = false
				open = open or not record.entry.failed
			end
		end
		local now = os.clock()
		if not real then
			since = now
			if not open or now >= till then
				return false
			end
		elseif now - since >= calm or now >= till then
			return true
		end
		task.wait(0.05)
	end
end

function Kit:Destroy()
	self._dead = true
	for instance, record in self._put do
		if record.near then
			self:_strip(instance, record)
		end
	end
	for _, shelf in self._shelf do
		for _, instance in shelf do
			instance:Destroy()
		end
	end
	self._shelf = {}
	self._bin:Destroy()
end

return Kit
