--[[
	Stack: the tower of worlds. It stands up the place somebody is in and, in slices, the one that comes next; all others
	are silhouettes. It knows no player and no flight. Get it as ctx.World.Stack; how a world pack is written: README.md.

		Stack:Add(pack)                a world gives itself in: { Id, Floor, Ceiling, Build, Step, Burst, Outline, Moments, Items }
		Stack:Show(z, t?)              every frame: the height (content/Sky.z), and the second on the way
		Stack:On(way?, down?)          the way of this climb (or dive): puts its moments there and says which places are
		                               passed too quickly to be built. nil = nobody flies any more
		Stack:Burst(place, cframe, up) the floor under `place` breaks here
		Stack:Lid(place)               that floor has a lid that shows its own breaking (Pack.Lid = true)
		Stack:Ready(place) -> bool     stands in full                Stack:Preload(place)   build it next, whoever flies where
		Stack:Items(place) -> { star, ring, glow, hazard, nest, cell, colour? }    Kit names, and the tint of a zone
		Stack:Wear(day?, highest?)     from now on some places wear the dream of that day (content/Dreams): between flights only
		Stack:Look(place) -> row       whose art stands there: its row of content/Worlds, or of the dream it wears
		Stack:Count() -> parts, bodies   what stands now             Stack.Stats            { slices, worst, over, built }
		Stack:Picture(place, parent) -> stop   the place once more, small and still, for a picture of it: what the pack
		                               draws with Picture(place), at most 16 parts, or else its silhouette
		Stack:Clear()                  takes everything down at once
	It tells the kit which worlds are next (Kit:Soon), so that their things are here before they are built.

	A place has layers, and each is built and taken down for itself, at most SLICE of work a frame:
		floor     what lies under it, seen from below as a ceiling and from above on the dive
		body      tower, islands, inhabitants: at most two bodies stand at a time
		moments   what lies on the way itself
		farFloor, farBody   the silhouette, at most 12 parts together
]]

local Content = game:GetService("ReplicatedStorage").Content

local Laws = require(Content.Laws)
local Worlds = require(Content.Worlds)

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Place = require(script.Place)
local Plain = require(script.Plain)

type Any = any

local SLICE = 0.0015 -- seconds of building and taking down a frame
local BEHIND = 70 -- studs past a floor until what lies behind it goes
local NEED = 1.4 -- seconds a place must be in sight to be worth its body, until the first were built and timed
local ABOVE, BELOW = 2, 4 -- silhouettes over and under the place here, once it is a zone of the Deep Sky

local Stack = {}
Stack.__index = Stack

function Stack.new(kernel: Any, world: Any)
	local self = setmetatable({
		_kernel = kernel,
		_world = world,
		_packs = {}, -- [world id] = pack
		_rows = {}, -- [place] = { place = Place, layers = { [kind] = layer } }
		_z = nil :: number?, -- nothing stands until the first Show
		_t = nil :: number?,
		_dir = 0,
		_way = nil :: Any,
		_down = false,
		_times = {}, -- [place] = { from, to }: seconds on the way
		_wanted = {}, -- [place] = true: Preload
		_day = nil :: number?, -- whose dream is worn, and up to where the player has been: Wear
		_highest = nil :: number?,
		_plan = nil :: Any, -- { { row, kind, up } }, the first is worked on
		_start = 0,
		_piece = 0, -- what one step of building costs, seconds
		_need = NEED,
		_clock = os.clock, -- specs put their own here
		_folder = nil :: Any,
		Eye = Vector3.zero, -- where the watcher is: things look there
		Stats = { slices = 0, worst = 0, over = 0, built = 0 },
	}, Stack)
	self._job = kernel.Steps:Add(function(dt)
		self:_step(dt)
	end, { name = "World.Stack" })
	return self
end

function Stack:Add(pack: Any)
	assert(type(pack) == "table" and Worlds.ById[pack.Id], "a world pack needs the Id of a world")
	self._packs[pack.Id] = pack
	self._plan = nil
end

function Stack:Destroy()
	self._job:Disconnect()
	self:Clear()
end

-- ─── Places ─────────────────────────────────────────────────────────────────────

-- A dream whose pack is not here (switched off, broken) is not worn.
function Stack:Look(place: number): Any
	local look = Laws.look(place, self._day, self._highest)
	return if self._packs[look.id] then look else Worlds.List[Laws.art(place)]
end

-- What wears something else now is taken down at once and built anew.
function Stack:Wear(day: number?, highest: number?)
	if self._day == day and self._highest == highest then
		return
	end
	self._day, self._highest = day, highest
	self:_tell()
	for place, row in table.clone(self._rows) do
		if row.place.World ~= self:Look(place) then
			for kind in table.clone(row.layers) do
				self:_strip(row, kind)
			end
			self._plan = nil
		end
	end
end

function Stack:_pack(place: number): Any
	return self._packs[self:Look(place).id] or Plain
end

-- Who makes the floor under a place: its own world, or the one below when that one brings a ceiling.
function Stack:_floorPack(place: number): Any
	local own = self._packs[self:Look(place).id]
	if own and own.Floor then
		return own
	end
	local below = place > 1 and self._packs[self:Look(place - 1).id]
	return if below and below.Ceiling then below else Plain
end

function Stack:_row(place: number): Any
	local row = self._rows[place]
	if not row then
		if not self._folder then
			self._folder = Instance.new("Folder")
			self._folder.Name = "Stack"
			self._folder.Parent = workspace
		end
		row = { place = Place.new(self, place, self:Look(place)), layers = {} }
		self._rows[place] = row
		self:_turn(row) -- a place that is first seen in the middle of a climb: a zone of the Deep Sky
	end
	return row
end

-- ─── What should stand ──────────────────────────────────────────────────────────

function Stack:Show(z: number, t: number?)
	z = math.clamp(z, 0, Laws.LAST_PLACE)
	local before = self._z
	self._t = t
	if before == z then
		return
	end
	self._z = z
	local place = math.floor(z) + 1
	if before then
		self._dir = if z > before then 1 else -1
	end
	if place ~= self._place then
		self._place = place
		self._plan = nil
		self:_tell()
	elseif self._edge and math.abs(Laws.studs(z) - self._edge) > BEHIND then
		self._edge = nil
		self._plan = nil
	elseif before == 0 or z == 0 then
		self._plan = nil
	end
end

function Stack:On(way: Any, down: boolean?)
	self:_drop("moments")
	self._way, self._down = way, down == true
	self._times = {}
	self._plan = nil
	if not way then
		self:_tell()
		return
	end
	self._dir = if down then -1 else 1
	-- From when to when is each place around the flyer?
	local last = if down then way.Dive else way.Climb + 6 -- the rings, the nests: time to look around
	local function crossing(place: number): number?
		if down then
			return way:Falling(place)
		end
		return way:Crossing(place)
	end
	for place = 1, math.floor(way.Peak or way.Top) + 2 do
		local low, high = crossing(place), crossing(place + 1)
		if down then
			if high or place == math.floor(way.Peak) + 1 then
				self._times[place] = { high or 0, low or last }
			end
		elseif low or place == 1 then
			self._times[place] = { low or 0, high or last }
		end
	end
	self:_tell()
	for _, row in self._rows do
		self:_turn(row)
	end
end

-- The floor turns a little, so that the way goes through the middle of one of its tiles.
function Stack:_turn(row: Any)
	local place, way = row.place, self._way
	local t = way and self._times[place.Place]
	if not t then
		return
	end
	local at = if self._down then way:Falling(place.Place) else way:Crossing(place.Place)
	if at then
		place.Gate = (if self._down then way:Down(at) else way:Up(at)).Position
		local pack = self:_floorPack(place.Place)
		if pack.Gate and row.layers.floor then
			self:_call(row, "floor", pack.Gate, place, place.Gate)
		end
	end
end

-- Is somebody there long enough to see more than its floor and its silhouette?
function Stack:_worth(place: number): boolean
	if not self._way then
		return true
	end
	local t = self._times[place]
	if not t then
		return false
	end
	return place == 1 or t[2] - t[1] >= self._need
end

function Stack:Preload(place: number)
	self._wanted = { [place] = true }
	self._plan = nil
	self:_tell()
end

-- The kit loads the things of the worlds that are next: here and the two above, then what this climb stays in for long,
-- then what it only shoots through. On the way home what still lies below. How much of it fits, the kit knows.
function Stack:_tell()
	local here = self._place or 1
	local list = {}
	local function add(place: number)
		if place >= 1 and place <= Laws.LAST_PLACE then
			table.insert(list, self:Look(place).id)
		end
	end
	for place in self._wanted do
		add(place)
	end
	if self._way and self._down then
		for place = here, 1, -1 do
			add(place)
		end
	else
		for place = here, here + 2 do
			add(place)
		end
		local top = if self._way then math.floor(self._way.Top) + 2 else 0 -- the floor over the highest is seen, too
		if self._world.Kit.Roomy then
			top = math.max(top, Laws.WORLDS) -- there is room for all: no flight has to wait for its worlds
		end
		for _, worth in { true, false } do
			for place = here + 3, top do
				if self:_worth(place) == worth then
					add(place)
				end
			end
		end
	end
	self._world.Kit:Soon(list)
end

-- [place] = { [kind] = true }, and the order in which to build.
function Stack:_wants(): (Any, Any)
	local here = self._place
	local want, order = {}, {}
	local function add(place: number, kind: string)
		if place >= 1 then
			want[place] = want[place] or {}
			if not want[place][kind] then
				want[place][kind] = true
				table.insert(order, { place = place, kind = kind })
			end
		end
	end
	local up = self._dir >= 0
	if up and self._way and not self._times[here + 1] and here > 1 then
		up = false -- the last place of this climb: from here it goes home, and what is needed then has time now
	end

	local moving = self._z > 0 or self._way ~= nil
	local flying = self._way ~= nil

	-- The floor below is also the way home; the one above is what one looks at for longest.
	add(here, "floor")
	add(here + 1, "floor")
	if flying and up then
		add(here + 2, "floor") -- worlds pass in three seconds, and two of them are for looking at the next floor
	end
	if flying then
		add(here, "moments")
	end
	local bodies = 0
	local function body(place: number)
		if place >= 1 and bodies < 2 and not (want[place] and want[place].body) then
			add(place, "body")
			bodies += 1
		end
	end
	local built = self._rows[here] and self._rows[here].layers.body
	if self:_worth(here) or (built and built.state == "full") then
		body(here)
	end
	for place in self._wanted do
		add(place, "floor")
		body(place)
	end
	-- What lies behind stays until the camera is through as well.
	if self._edge then
		body(if up then here - 1 else here + 1)
	end
	if moving then
		local step = if up then 1 else -1
		add(here + step, "floor")
		local place = here + step
		while place >= 1 and place <= Laws.LAST_PLACE do
			if self:_worth(place) then
				if not flying or self._times[place] then
					if flying then
						add(place, "moments")
					end
					body(place)
				end
				break
			elseif flying and not self._times[place] then
				break
			end
			place += step
		end
	end
	local low, high = 1, Laws.WORLDS
	if here > Laws.WORLDS - ABOVE then
		high = here + ABOVE
	end
	if here > Laws.WORLDS then
		low = here - BELOW
	end
	for place = low, high do
		if not (want[place] and want[place].floor) then
			add(place, "farFloor")
		end
		local row = self._rows[place]
		local full = row and row.layers.body and row.layers.body.state == "full"
		if not (want[place] and want[place].body and full) then
			add(place, "farBody")
		end
	end
	return want, order
end

local FIRST = { floor = 1, moments = 2, body = 3, farFloor = 4, farBody = 5 }

-- What comes first: the floors, for everybody looks at them; then what has to go; then moments, bodies, silhouettes.
-- Everything that goes is gone before a body is begun, so there are never three, not for one frame.
function Stack:_replan()
	local want, order = self:_wants()
	local floors, gone, rest = {}, {}, {}
	for place, row in self._rows do
		for kind, layer in row.layers do
			local wanted = want[place] and want[place][kind]
			if not wanted or layer.state == "leaving" then
				layer.thread = nil
				layer.state = "leaving"
				-- Wanted again while it goes: it goes, and is built anew.
				table.insert(if wanted and kind == "floor" then floors else gone, {
					row = row,
					kind = kind,
					down = true,
					first = FIRST[kind],
				})
			end
		end
	end
	table.sort(gone, function(a, b)
		return if a.first ~= b.first then a.first < b.first else a.row.place.Place < b.row.place.Place
	end)
	for _, one in order do
		local row = self._rows[one.place]
		local layer = row and row.layers[one.kind]
		if not layer or layer.state ~= "full" then
			table.insert(if one.kind == "floor" then floors else rest, { place = one.place, kind = one.kind })
		end
	end
	for _, list in { gone, rest } do
		table.move(list, 1, #list, #floors + 1, floors)
	end
	self._plan = floors
end

-- ─── Work, a slice a frame ──────────────────────────────────────────────────────

-- Called by a pack between two things: enough for this frame?
function Stack:_breathe()
	local now = self._clock()
	self._piece = math.max(self._piece * 0.97, now - self._stamp)
	self._stamp = now
	if self._building and now - self._start + self._piece > SLICE then
		coroutine.yield()
		self._stamp = self._clock()
	end
end

function Stack:_builder(row: Any, kind: string): () -> ()
	local place = row.place
	local number = place.Place
	if kind == "floor" then
		local pack = self:_floorPack(number)
		return function()
			if pack == self._packs[place.Id] then
				pack.Floor(place)
			else
				(pack.Ceiling or pack.Floor)(place)
			end
			if place.Gate and pack.Gate then
				pack.Gate(place, place.Gate)
			end
		end
	elseif kind == "body" then
		local pack = self:_pack(number)
		return function()
			(pack.Build or Plain.Build)(place) -- a pack that is being made: items first, the rest is plain
		end
	elseif kind == "moments" then
		return function()
			self:_moments(row)
		end
	end
	local pack = self:_pack(number)
	local what = if kind == "farFloor" then "floor" else "body"
	return function()
		(pack.Outline or Plain.Outline)(place, what)
	end
end

function Stack:_run(row: Any, layer: Any): boolean
	row.place._layer = layer
	row.place.Rng = layer.rng
	self._building = true
	self._stamp = self._clock()
	local ok, problem = coroutine.resume(layer.thread)
	self._building = false
	if not ok then
		warn(string.format("[Stack] %s of place %d: %s", layer.kind, row.place.Place, tostring(problem)))
		layer.thread = nil
	elseif coroutine.status(layer.thread) == "dead" then
		layer.thread = nil
	end
	return layer.thread == nil
end

function Stack:_work()
	if not self._plan then
		self:_replan()
	end
	if #self._plan == 0 then
		return
	end
	local clock = self._clock
	-- One slow thing (a hiccup of the phone) counts for this frame only, or next to nothing would be built for seconds.
	self._piece = math.min(self._piece, SLICE / 2)
	self._start = clock()
	local started = self._start
	repeat
		if not self._plan then
			self:_replan() -- a body stands: its silhouette can go
		end
		local job = self._plan[1]
		if not job then
			break
		end
		if job.down then
			local layer = job.row.layers[job.kind]
			if not layer or self:_takeDown(job.row, layer) then
				table.remove(self._plan, 1)
			end
		else
			local row = self:_row(job.place)
			local layer = row.layers[job.kind]
			if not layer then
				layer = { kind = job.kind, state = "building", things = {}, began = clock(), work = 0 }
				layer.rng = Rng.new(job.place * 7919 + FIRST[job.kind])
				layer.thread = coroutine.create(self:_builder(row, job.kind))
				row.layers[job.kind] = layer
			end
			local before = clock()
			local done = self:_run(row, layer)
			layer.work += clock() - before
			layer.frames = (layer.frames or 0) + 1
			if done then
				layer.state = "full"
				table.remove(self._plan, 1)
				self:_built(layer)
				if job.kind == "body" then
					row.place:_room()
				end
			end
		end
	until clock() - self._start + self._piece > SLICE
	local spent = clock() - started
	local stats = self.Stats
	stats.slices += 1
	stats.worst = math.max(stats.worst, spent)
	if spent > SLICE then
		stats.over += 1
	end
end

function Stack:_built(layer: Any)
	if layer.kind ~= "body" then
		return
	end
	self.Stats.built += 1
	-- A phone that needs longer builds fewer places: its frames are longer, or it needs more of them.
	local rate = self._rate or 60
	self._need = math.clamp((self._need * 2 + layer.frames / rate * 1.5) / 3, 0.6, 5)
	self._plan = nil -- its silhouette can go
end

-- True when nothing is left of it.
function Stack:_takeDown(row: Any, layer: Any): boolean
	local clock = self._clock
	local things = layer.things
	while #things > 0 do
		local stamp = clock()
		row.place:_away(table.remove(things))
		self._piece = math.max(self._piece * 0.97, clock() - stamp)
		if #things > 0 and clock() - self._start + self._piece > SLICE then
			return false
		end
	end
	self:_forget(row, layer.kind)
	return true
end

function Stack:_forget(row: Any, kind: string)
	row.layers[kind] = nil
	if next(row.layers) == nil then
		row.place:_destroy()
		self._rows[row.place.Place] = nil
		if next(self._rows) == nil and self._folder then
			self._folder:Destroy()
			self._folder = nil
		end
	end
end

-- Takes one kind of layer down at once: only for the few things on a way that is over.
function Stack:_drop(kind: string)
	for _, row in table.clone(self._rows) do
		if row.layers[kind] then
			self:_strip(row, kind)
		end
	end
end

function Stack:_strip(row: Any, kind: string)
	local things = row.layers[kind].things
	for _, thing in things do
		row.place:_away(thing)
	end
	table.clear(things)
	self:_forget(row, kind)
end

function Stack:Clear()
	for kind in FIRST do
		self:_drop(kind)
	end
	self._plan, self._z, self._place, self._edge, self._way, self._dir = nil, nil, nil, nil, nil, 0
	self._times, self._wanted = {}, {}
end

-- ─── Moments ────────────────────────────────────────────────────────────────────

function Stack:_moments(row: Any)
	local place, way = row.place, self._way
	local list = {}
	row.moments = list
	if not way or not self:_worth(place.Place) then
		return
	end
	for _, moment in self:_pack(place.Place).Moments or {} do
		if (moment.down == true) ~= self._down then
			continue
		end
		local share = if type(moment.at) == "function" then moment.at(way) else moment.at -- it may depend on the flight
		local z = place.Place - 1 + (share or 0.5)
		if z > (if self._down then way.Peak else way.Top) - 0.02 then
			continue
		end
		-- The second in which the way is at that height.
		local low, high = 0, if self._down then way.Dive else way.Climb
		for _ = 1, 20 do
			local middle = (low + high) / 2
			local there = if self._down then way:DownZ(middle) else way:UpZ(middle)
			if (there < z) ~= self._down then
				low = middle
			else
				high = middle
			end
		end
		local at = {
			t = high,
			z = z,
			down = self._down,
			cframe = if self._down then way:Down(high) else way:Up(high),
			data = {},
		}
		local one = { moment = moment, at = at, built = false }
		table.insert(list, one)
		moment.build(place, way, at)
		one.built = true -- not before: building may take several frames, and a step needs all of it
		place:Breathe()
	end
end

-- ─── Every frame ────────────────────────────────────────────────────────────────

-- Calls a function of a pack; what it makes belongs to that layer. A mistake there ends nothing else.
function Stack:_call(row: Any, kind: string, fn: Any, ...: any)
	local layer = row.layers[kind] or row.layers.body or row.layers.floor
	if not layer then
		return
	end
	local before = row.place._layer
	row.place._layer = layer
	local ok, problem = pcall(fn, ...)
	row.place._layer = before
	if not ok then
		if not self._told then
			self._told = true
			warn(string.format("[Stack] place %d: %s", row.place.Place, tostring(problem)))
		end
	end
end

function Stack:_step(dt: number)
	if not self._z then
		return
	end
	if dt > 0 then
		self._rate = (self._rate or 60) * 0.95 + 0.05 / dt
	end
	-- The edge that was crossed last: what is behind it waits a moment.
	if self._place ~= self._last then
		if self._last and math.abs(self._place - self._last) == 1 then
			self._edge = Laws.floorStuds(math.max(self._place, self._last))
			self._plan = nil
		end
		self._last = self._place
	end
	self:_work()

	local camera = workspace.CurrentCamera
	if camera then
		self.Eye = camera.CFrame.Position + camera.CFrame.LookVector * 16
	end
	local stage = self._kernel.Core.Stage
	local beat = if stage and stage.Beat then stage.Beat() else os.clock() * 2
	local slow = dt * (if stage and stage.Time then stage.Time() else 1)
	for number, row in self._rows do
		if math.abs(number - self._place) > 1 then
			continue
		end
		local place = row.place
		if row.layers.body then
			local pack = self:_pack(number)
			if pack.Step then
				self:_call(row, "body", pack.Step, place, beat, slow)
			end
		end
		if row.layers.floor then
			local pack = self:_floorPack(number)
			if pack.FloorStep then
				self:_call(row, "floor", pack.FloorStep, place, beat, slow)
			end
		end
		if row.layers.moments and self._t and row.moments then
			for _, one in row.moments do
				if one.built and one.moment.step then
					self:_call(row, "moments", one.moment.step, place, one.at, self._t - one.at.t, beat, slow)
				end
			end
		end
		place:_tick(slow, beat)
	end
end

-- ─── Asked from outside ─────────────────────────────────────────────────────────

function Stack:Burst(place: number, cframe: CFrame, up: boolean)
	local row = self._rows[place]
	local pack = self:_floorPack(place)
	if row and row.layers.floor and pack.Burst then
		self:_call(row, "floor", pack.Burst, row.place, cframe, up)
	end
end

function Stack:Lid(place: number): boolean
	return self:_floorPack(place).Lid == true
end

function Stack:Picture(number: number, parent: Instance): () -> ()
	local place = Place.new(self, number, self:Look(number))
	place.Folder.Parent = parent
	place.Still, place.Rng = true, Rng.new(Rng.hash("picture " .. number))
	local layer = { kind = "picture", things = {} }
	place._layer = layer
	local ok, problem = pcall(function()
		if number > 1 then -- under the first there is the meadow, too wide for a picture
			(self:_floorPack(number).Outline or Plain.Outline)(place, "floor")
		end
		local pack = self:_pack(number)
		if pack.Picture then
			pack.Picture(place)
		else
			(pack.Outline or Plain.Outline)(place, "body")
		end
	end)
	if not ok then
		warn(string.format("[Stack] picture of place %d: %s", number, tostring(problem)))
	end
	return function()
		for _, record in layer.things do
			place:_away(record)
		end
		table.clear(layer.things)
		place:_destroy()
	end
end

function Stack:Ready(place: number): boolean
	local row = self._rows[place]
	local layers = row and row.layers
	return layers ~= nil
		and layers.body ~= nil
		and layers.body.state == "full"
		and layers.floor ~= nil
		and layers.floor.state == "full"
end

function Stack:Items(place: number): Any
	local toon = self._packs.toon
	local own = self:_pack(place).Items or (toon and toon.Items) or {}
	local items = table.clone(own)
	-- What gets in the way behaves as on the floor underneath; a dream may have a costume for each kind of it.
	items.hazard = own.hazards and own.hazards[Worlds.List[Laws.art(place)].hazard] or own.hazard
	items.hazards = nil
	items.colour = Place.tint(place)
	return items
end

function Stack:Count(): (number, number)
	local parts, bodies = 0, 0
	for _, row in self._rows do
		for kind, layer in row.layers do
			for _, thing in layer.things do
				if thing.parts then
					parts += thing.parts()
				end
			end
			if kind == "body" then
				bodies += 1
			end
		end
	end
	return parts, bodies
end

return Stack
