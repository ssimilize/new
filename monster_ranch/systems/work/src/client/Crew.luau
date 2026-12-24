--[[
	Crew: those who work on one ranch, and what lies in front of their places. Everything is seen, nothing is listed: a small one
	carries what it needs from heap to heap, a large one has it thrown; when the heap is full they lie down beside it, when what they
	need is missing they sit and look at where it should come from.

		local crew = Crew.new(ctx, yard)          yard = systems/home client World/Yard; the crew is an Extra of it
		crew:Set(rows, heaps)                     global.Work.crews.u<id>, global.Work.heaps.u<id>
		crew:Slot(place) -> slot, spot            where the place stands
		crew:Heaps(fn(place, good, index, at))    what lies there, for whoever comes to fetch it
		crew:Empty(goods)                         the server gave these: they fly to the player
		crew:Hail(place)                          this one was just shown it: it nods first
		crew:Rhythm() -> { { place, at } }        who strikes now
		crew:Step(dt)    crew:Near(at, far, most) -> { worker }    crew:Take(worker, seconds) -> Guest    crew:Destroy()
]]

local replicated = game:GetService("ReplicatedStorage")
local Big = require(replicated.Content.Big)
local Guest = require(replicated.Systems.Decor.World.Guest)
local Config = require(replicated.Systems.Work.Config)
local Places = require(replicated.Systems.Work.Places)

local Crew = {}
Crew.__index = Crew

local SHOW = { 90, 200, 700, 4000 } -- studs from the player, by size: so far a worker is seen
local LEAVE = 1.15
local PERIOD = { 5, 4.4, 5.6, 7.5 } -- seconds from stroke to stroke, by size
local HEAP = 130 -- studs: so far the heaps are seen
local FLY = 0.7
local LOOK = 0.25
local RESTS = { "doze", "sleep", "lie", "sit" }

function Crew.new(ctx: any, yard: any): any
	return setmetatable({
		ctx = ctx,
		yard = yard,
		rows = {},
		heaps = {},
		workers = {}, -- [place] = worker
		goods = {}, -- [place] = { things on the heap }
		flying = {},
		clock = 0,
		look = 0,
	}, Crew)
end

local function good(place: string): string?
	return Config.ById[place].makes
end

function Crew:Slot(place: string): (string?, any)
	for slot, spot in self.yard.want do
		if spot.recipe == "work_" .. place then
			return slot, spot
		end
	end
	return nil, nil
end

function Crew:_piece(place: string): any
	local slot = self:Slot(place)
	return slot and self.yard.pieces[slot]
end

function Crew:_ground(cframe: CFrame): CFrame
	local Land = self.ctx:Get("Land")
	local at = cframe.Position
	return cframe.Rotation + Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else at.Y, at.Z)
end

function Crew:_heap(place: string, index: number): CFrame?
	local _, spot = self:Slot(place)
	if not spot then
		return nil
	end
	local offset = Places.HEAPS[index]
	local at = self:_ground(self.yard:Frame(spot) * CFrame.new(offset.X, 0, offset.Z))
	return at * CFrame.new(0, offset.Y, 0) * CFrame.Angles(0, index * 0.9, 0)
end

function Crew:Set(rows: any?, heaps: any?)
	self.rows, self.heaps = rows or {}, heaps or {}
	self.look = 0
end

-- ─── Heaps ───────────────────────────────────────────────────────────────────────────

function Crew:_clear(place: string, keep: number)
	local list = self.goods[place]
	while list and #list > keep do
		self.ctx.World.Kit:Drop(table.remove(list))
	end
end

function Crew:_stock(at: Vector3)
	local near = (self.yard.plot.Position * Vector3.new(1, 0, 1) - at * Vector3.new(1, 0, 1)).Magnitude < HEAP
	for _, row in Config.List do
		local place = row.id
		local slot, spot = self:Slot(place)
		if row.makes then
			local level = if near and slot then self.heaps[row.makes] or 0 else 0
			local list = self.goods[place] or {}
			self.goods[place] = list
			self:_clear(place, level)
			for index = #list + 1, level do
				local where = self:_heap(place, index)
				if where then
					list[index] = self.ctx.World.Kit:Put(
						"toon/good_" .. row.makes,
						where,
						{ parent = self.yard.folder }
					)
				end
			end
			-- The place was moved: its heap goes along.
			local key = spot and (spot.x .. " " .. spot.z .. " " .. spot.turn)
			if list.key ~= key then
				list.key = key
				for index, thing in list do
					local where = type(index) == "number" and self:_heap(place, index)
					if where then
						thing:PivotTo(where)
					end
				end
			end
		end
	end
end

function Crew:Heaps(fn: (string, string, number, Vector3) -> ())
	for place, list in self.goods do
		for index, thing in ipairs(list) do
			fn(place, good(place) :: string, index, thing:GetPivot().Position)
		end
	end
end

function Crew:Empty(goods: { [string]: number })
	local count = 0
	for place, list in self.goods do
		if goods[good(place) :: string] then
			for _, thing in ipairs(list) do
				count += 1
				table.insert(self.flying, { thing = thing, from = thing:GetPivot(), t = -0.07 * count })
			end
			table.clear(list)
		end
	end
end

function Crew:_fly(dt: number)
	local body = self.ctx.Player.Character
	local root = body and body.PrimaryPart
	for index = #self.flying, 1, -1 do
		local one = self.flying[index]
		one.t += dt / FLY
		if one.t >= 1 or not root then
			self.ctx.World.Kit:Drop(one.thing)
			table.remove(self.flying, index)
			self.ctx.Stage.Sound:Play("pick", { pitch = 1 + 0.04 * (#self.flying % 8), volume = 0.5 })
		elseif one.t > 0 then
			local share = one.t ^ 1.6
			local at = one.from.Position:Lerp(root.Position, share)
				+ Vector3.new(0, 14 * share * (1 - share), 0)
			one.thing:PivotTo(CFrame.new(at) * CFrame.Angles(share * 5, share * 3, 0))
		end
	end
end

-- ─── Workers ─────────────────────────────────────────────────────────────────────────

function Crew:_stand(place: string, size: number): CFrame?
	local _, spot = self:Slot(place)
	if not spot then
		return nil
	end
	local x, z, turn = Places.stand(size)
	local at = self:_ground(self.yard:Frame(spot) * CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(turn), 0))
	return at.Rotation + self.yard:Room("work_" .. place, at.Position, Big.SIZES[size + 1].studs)
end

local function same(a: any, b: any): boolean
	return a.id == b.id and a.line == b.line and a.stuff == b.stuff and a.coat == b.coat and a.hat == b.hat
end

function Crew:_hire(place: string, row: any)
	local stand = self:_stand(place, row.size)
	if not stand then
		return
	end
	local critter = self.ctx.Critters.New({
		line = row.line,
		form = row.size + 1,
		stuff = row.stuff,
		coat = row.coat or nil,
		outfit = row.hat and { hat = row.hat } or nil,
		size = Big.SIZES[row.size + 1].studs,
		own = self.yard.own,
		parent = self.yard.folder,
	})
	critter:Place(stand)
	self.workers[place] = {
		place = place,
		row = row,
		critter = critter,
		next = self.clock + 0.6 + 0.35 * (#place % 5),
		state = "idle",
	}
end

function Crew:_fire(place: string)
	local worker = self.workers[place]
	if worker then
		self.workers[place] = nil
		self.yard:Gone("work_" .. place)
		self.yard:Gone("fetch_" .. place)
		if worker.load then
			worker.load()
		end
		if worker.guest then
			worker.guest:Free()
			worker.guest.gone = true
		end
		worker.critter:Destroy()
		local piece = self:_piece(place)
		if piece then
			piece.State.pace = 0
		end
	end
end

function Crew:_staff(at: Vector3)
	for place, worker in table.clone(self.workers) do
		local row = self.rows[place]
		if not row or row.away or not same(row, worker.row) or not self:Slot(place) then
			self:_fire(place)
		elseif row.size ~= worker.row.size then
			-- Somebody gave it another size: it springs there and takes its new place.
			worker.row = row
			worker.critter:Resize(Big.SIZES[row.size + 1].studs, 0.6)
			worker.state, worker.next = "idle", self.clock + 1.2
			worker.moved = true
		end
	end
	for place, row in self.rows do
		if not row.away then
			local stand = self:_stand(place, row.size)
			local worker = self.workers[place]
			local far = if stand
				then ((stand.Position - at) * Vector3.new(1, 0, 1)).Magnitude / SHOW[row.size + 1]
				else math.huge
			if worker and far > LEAVE then
				self:_fire(place)
			elseif not worker and far < 1 then
				self:_hire(place, row)
			elseif worker and stand and worker.state == "idle" and not worker.guest then
				if (worker.critter.place.Position - stand.Position).Magnitude > 2 or worker.moved then
					worker.moved = nil
					if row.size <= 1 then
						worker.critter:WalkTo(stand.Position)
					else
						worker.critter:Place(stand)
					end
				end
			end
		end
	end
end

-- Where what it needs lies: the place, or nil when there is none; second: does it need anything at all?
function Crew:_source(place: string): (string?, boolean)
	local takes = Config.ById[place].takes
	if not takes then
		return nil, false
	end
	for _, what in takes do
		if (self.heaps[what] or 0) > 0 then
			for _, row in Config.List do
				if row.makes == what and self:Slot(row.id) then
					return row.id, true
				end
			end
		end
	end
	return nil, true
end

-- Who strikes now, for the ears (Stage.Works): not those who rest, sit or are not here.
function Crew:Rhythm(): { any }
	local list = {}
	for place in self.workers do
		local piece = self:_piece(place)
		if piece and (piece.State.pace or 0) > 0 then
			table.insert(list, { place = place, at = piece.At.Position })
		end
	end
	table.sort(list, function(a, b)
		return a.place < b.place
	end)
	return list
end

function Crew:Hail(place: string)
	self.hail = place
end

function Crew:_stroke(worker: any)
	local place = worker.place
	local piece, size = self:_piece(place), worker.row.size
	local how = Places.of[place]
	worker.state, worker.next = "idle", self.clock + PERIOD[size + 1]
	worker.critter:Do(how.move)
	if not piece then
		return
	end
	piece.State.pace = size + 1
	piece:After(0.35, function()
		how.strike(piece, size)
	end)
	local makes = good(place)
	if makes then
		-- What was made jumps onto the heap.
		piece:After(1, function()
			local level = math.clamp((self.heaps[makes] or 0) + 1, 1, #Places.HEAPS)
			local to = self:_heap(place, level)
			if to then
				piece:Throw("toon/good_" .. makes, {
					from = piece:Spot(0, 4, 3),
					to = piece:In(to.Position),
					height = 3,
					seconds = 0.55,
					spin = 1,
					scale = 0.8,
				})
			end
		end)
	end
end

-- Beside a heap, on its own side of it: two who fetch from the same one do not stand in each other.
function Crew:_beside(worker: any, heap: Vector3, stand: Vector3): Vector3
	local studs = Big.SIZES[worker.row.size + 1].studs
	return self.yard:Room("fetch_" .. worker.place, heap + (stand - heap).Unit * (1 + studs * 0.4), studs)
end

function Crew:_carry(worker: any, from: string)
	local heap, stand = self:_heap(from, 1), self:_stand(worker.place, worker.row.size)
	if not heap or not stand then
		self:_stroke(worker)
		return
	end
	local what = "toon/good_" .. (good(from) :: string)
	local critter, Kit = worker.critter, self.ctx.World.Kit
	if worker.row.size >= 2 then
		local piece = self:_piece(worker.place)
		if piece then
			piece:Throw(what, {
				from = piece:In(heap.Position),
				to = piece:Spot(0, 4, 0),
				height = 5,
				seconds = 0.8,
				spin = 1.5,
			})
		end
		worker.state, worker.next = "waits", self.clock + 0.9
		return
	end
	worker.state, worker.next = "walks", self.clock + 14
	critter:WalkTo(self:_beside(worker, heap.Position, stand.Position), { speed = "run" }):Then(function(cut)
		if cut or self.workers[worker.place] ~= worker or worker.state ~= "walks" then
			return
		end
		local thing = Kit:Put(
			what,
			critter.place,
			{ parent = self.yard.folder, scale = if worker.row.size == 0 then 0.55 else 0.9 }
		)
		worker.load = function()
			worker.load, worker.thing = nil, nil
			Kit:Drop(thing)
		end
		worker.thing = thing
		self.yard:Gone("fetch_" .. worker.place)
		critter:WalkTo(stand.Position):Then(function()
			if worker.load then
				worker.load()
			end
			if worker.state == "walks" then
				worker.state, worker.next = "waits", self.clock + 0.15
			end
		end)
	end)
end

function Crew:_work(worker: any)
	local place, critter = worker.place, worker.critter
	if worker.guest then
		return
	end
	if worker.thing then -- it carries it over its head
		local top = critter.place * CFrame.new(0, critter.height * 1.02, 0)
		worker.thing:PivotTo(top)
	end
	if self.clock < worker.next then
		return
	end
	if self.hail == place then
		self.hail = nil
		critter:Do("proud")
		critter:Mood("happy")
		worker.next = self.clock + 1.6
		return
	end
	local makes = good(place)
	local piece = self:_piece(place)
	if worker.state == "waits" then
		self:_stroke(worker)
		return
	elseif worker.state == "walks" then -- it lost its way
		if worker.load then
			worker.load()
		end
		worker.state = "idle"
	end
	local full = makes and (self.heaps[makes] or 0) >= #Places.HEAPS
	local from, needs = self:_source(place)
	if full or (needs and not from) then
		if piece then
			piece.State.pace = 0
		end
		critter:Do(if full then RESTS[(#place + worker.row.size) % #RESTS + 1] else "sit", { seconds = 9 })
		worker.state, worker.next = "idle", self.clock + 9
	elseif from then
		self:_carry(worker, from)
	else
		self:_stroke(worker)
	end
end

-- ─── For the acts of toys: whoever works beside one plays along ──────────────────────

function Crew:Near(at: Vector3, far: number, most: number): { any }
	local list = {}
	for _, worker in self.workers do
		if #list < most and not worker.guest and worker.state == "idle" and worker.row.size <= 1 then
			if ((worker.critter.place.Position - at) * Vector3.new(1, 0, 1)).Magnitude < far then
				table.insert(list, worker)
			end
		end
	end
	return list
end

function Crew:Take(worker: any, seconds: number): any
	if worker.guest or self.workers[worker.place] ~= worker then
		return nil
	end
	worker.guest = Guest.pet(self.yard, worker.critter)
	worker.back = self.clock + seconds
	return worker.guest
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Crew:Step(dt: number)
	self.clock += dt
	self:_fly(dt)
	self.look -= dt
	local at = self.yard.at
	if at and self.look <= 0 then
		self.look = LOOK
		self:_stock(at)
		self:_staff(at)
	end
	for _, worker in self.workers do
		if worker.guest and self.clock > worker.back then
			worker.guest:Free()
			worker.guest, worker.next, worker.moved = nil, self.clock + 1, true
		end
		self:_work(worker)
	end
end

function Crew:Destroy()
	for place in table.clone(self.workers) do
		self:_fire(place)
	end
	for place in self.goods do
		self:_clear(place, 0)
	end
	for _, one in self.flying do
		self.ctx.World.Kit:Drop(one.thing)
	end
	self.goods, self.flying = {}, {}
end

return Crew
