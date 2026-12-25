--[[
	Folk: who is on a ranch besides those at work. Friends who neither walk with their player nor work live here: they play with what
	stands around, run to meet whoever comes home, and sleep at night, a large one outside, seen from far away. And visitors: they
	come in through the gate, try what they like and carry a present on the head. An Extra of the yard (World/Yard).

		local folk = Folk.new(ctx, yard)      reads yard.guests = { [g<n>] = { line, stuff, slot, body, gift } }
		                                      and yard.pals = { [m<n>] = { line, stuff, coat, hat, size } }
		folk:Greet(name) -> ok, news          what the offer over a visitor does
		folk:Hold(name) -> one | nil          Pranks has it in a scene: it does nothing by itself till folk:Free(one)
		folk.cast = { [name] = true }         these come first
		folk.all[name] = { critter, row, studs, state }
]]

local replicated = game:GetService("ReplicatedStorage")
local Big = require(replicated.Content.Big)
local Guest = require(replicated.Systems.Decor.World.Guest)
local Config = require(replicated.Systems.Home.Config)
local Hill = replicated.Systems:FindFirstChild("Hills")
local Hills: any = if Hill then (require :: any)(Hill:FindFirstChild("Config")) else { ByKey = {} }

local Folk = {}
Folk.__index = Folk

local SHOW = { 150, 220, 640, 4000 } -- studs from the middle of the ranch, by size
local LEAVE = 1.18
local MOST = 9 -- on one ranch
local EVENING, MORNING = Config.SLEEP[1], Config.SLEEP[2]
local STUDS = 3.6 -- of a visitor: small enough to pet, large enough to see from the gate
local COME = 34 -- studs: it runs to meet the owner
local LOOK = 0.25
local MURMUR = 14 -- studs from her
local ABOARD = { "sit", "wave", "sit", "cheer", "doze" }

function Folk.new(ctx: any, yard: any): any
	return setmetatable({
		ctx = ctx,
		yard = yard,
		all = {},
		cast = {},
		clock = 0,
		look = 0,
		hush = 4,
		offer = nil,
		rng = Random.new(yard.site.x),
	}, Folk)
end

function Folk:_at(x: number, z: number): Vector3
	local at = (self.yard.plot * CFrame.new(x, 0, z)).Position
	if self.yard.walks then
		return at
	end
	local Land = self.ctx:Get("Land")
	return Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else 0, at.Z)
end

-- A friend is as large as it is, a visitor as large as it likes to travel.
local function large(row: any): number
	return row.size or row.body or 0
end

-- On its head.
function Folk:_present(one: any)
	one.present = self.ctx.World.Kit:Put("toon/home_present", one.critter.place, {
		parent = self.yard.folder,
		scale = math.clamp(one.studs / STUDS * 0.5, 0.6, 2.6),
	})
end

function Folk:_enter(name: string, row: any, index: number)
	local size = large(row)
	local studs = if row.size or size > 0 then Big.SIZES[size + 1].studs else STUDS
	local critter = self.ctx.Critters.New({
		line = row.line,
		form = size + 1,
		stuff = row.stuff,
		coat = row.coat or nil,
		outfit = row.hat and { hat = row.hat } or nil,
		size = studs,
		own = self.yard.own and row.size ~= nil,
		parent = self.yard.folder,
	})
	local gate = Config.GATE
	-- When one comes home it is here already; whoever arrives while one looks walks in.
	local first = if self.settled and size < 2 then gate.z + 12 else 0
	local spot = row.slot and self.yard.want[row.slot]
	local at
	if first > 0 then
		at = self:_at(gate.x + 3 * index - 6, first - 8)
	elseif spot then
		at = self:_at(spot.x + 6 * math.cos(index * 2), spot.z + 6 * math.sin(index * 2))
	else -- the large ones lie at the edge, so that one finds the way between them
		local out = if size >= 2 then 40 + 10 * size else 14 + 2 * index
		at = self:_at(out * math.cos(index * 2.4), out * math.sin(index * 2.4))
	end
	at = if self.yard.walks then at else self.yard:Room(name, at, studs)
	critter:Place(CFrame.new(at) * CFrame.Angles(0, index, 0))
	critter:Mood("happy")
	local one = {
		name = name,
		row = row,
		critter = critter,
		studs = studs,
		size = size,
		next = self.clock + 0.4 * index,
		new = first > 0 and row.gift, -- a visitor who has just come tries what it came for, also in the evening
		state = "looks",
	}
	if row.gift then
		self:_present(one)
	end
	self.all[name] = one
	self:_aboard(one, self.yard.plot)
end

-- While the ranch walks everybody sits where they are, and is carried along; else they are on their own feet.
function Folk:_aboard(one: any, before: CFrame)
	local critter = one.critter
	if self.yard.walks and not one.deck then
		if one.guest then
			one.guest:Free()
			one.guest = nil
		end
		one.state, one.asleep = "looks", false
		local own = before:ToObjectSpace(critter.place)
		local _, yaw = own:ToOrientation()
		one.deck = CFrame.new(own.X, 0, own.Z) * CFrame.Angles(0, yaw, 0)
		one.next = self.clock + 0.2 * (own.X % 5)
		critter:Drive(0, 0)
	elseif not self.yard.walks and one.deck then
		local own = one.deck
		one.deck = nil
		critter:Drive(nil)
		critter:Place(self.yard.plot.Rotation * own.Rotation + self:_at(own.X, own.Z))
		one.next = self.clock + 1
	end
end

function Folk:Moved(begins: boolean, before: CFrame)
	for _, one in self.all do
		if begins then
			self:_aboard(one, before)
		end
		if one.deck then
			one.critter:Place(self.yard.plot * one.deck)
		end
	end
end

function Folk:_leave(name: string)
	local one = self.all[name]
	if one then
		self.all[name] = nil
		self.yard:Gone(name)
		if one.present then
			self.ctx.World.Kit:Drop(one.present)
		end
		if one.guest then
			one.guest:Free()
			one.guest.gone = true
		end
		one.critter:Destroy()
	end
	if self.offer and self.offer.name == name then
		self.offer.stop()
		self.offer = nil
	end
end

function Folk:_sync(at: Vector3)
	local far = ((self.yard.plot.Position - at) * Vector3.new(1, 0, 1)).Magnitude
	local rows, count = {}, 0
	for _, list in { self.yard.guests or {}, self.yard.pals or {} } do
		for name, row in list do
			local reach = SHOW[large(row) + 1]
			local first = self.all[name] or self.cast[name]
			if far < reach * (if self.all[name] then LEAVE else 1) and (count < MOST or first) then
				rows[name] = row
				count += 1
			end
		end
	end
	for name, one in table.clone(self.all) do
		local row = rows[name]
		if not row or row.line ~= one.row.line then
			self:_leave(name)
		else
			one.row = row
			if row.size and row.size ~= one.size then
				one.asleep = false
				one.size, one.studs = row.size, Big.SIZES[row.size + 1].studs
				if not one.held then
					one.critter:Resize(one.studs, 0.6)
				end
			end
			if not row.gift and not one.kept and one.present then
				self.ctx.World.Kit:Drop(one.present)
				one.present = nil
			end
		end
	end
	local index, entered = 0, false
	for name, row in rows do
		index += 1
		if not self.all[name] then
			self:_enter(name, row, index)
			entered = true
			break -- one at a time
		end
	end
	if far > SHOW[1] then
		self.settled = false
	elseif not entered then
		self.settled = true -- everybody who was here is here: the next one comes through the gate
	end
end

local HURRY = 14 -- studs a second, for who comes from the other end of the ranch: she has been away for days

local function run(one: any, to: Vector3, clock: number, done: () -> ())
	one.state, one.next = "walks", clock + 12
	one.critter:WalkTo(to, { speed = if one.called == "all" then HURRY else "run" }):Then(function(cut)
		if not cut and one.state == "walks" then
			done()
		end
	end)
end

function Folk:_play(one: any, slot: string)
	local yard, critter = self.yard, one.critter
	local piece = yard.pieces[slot]
	if not piece then
		return
	end
	critter:LookAt(piece.At.Position + Vector3.new(0, 3, 0))
	if piece.Scale * piece.Size < one.studs * 0.6 then
		one.new = false
		critter:Do("peek") -- a toy for its toys
		one.next = self.clock + 3
		return
	end
	one.new = false
	one.guest = Guest.pet(yard, critter)
	one.back = self.clock + 5
	one.next = self.clock + 6 + self.rng:NextNumber() * 4
	piece:Touch(one.guest, "pet")
end

-- Where somebody stops who runs to her: on its own side of her, but never between her and the lens, or its head is all she sees.
-- The second answer: it stands right there now.
local function beside(at: Vector3, from: Vector3): (Vector3, boolean)
	local flat = Vector3.new(1, 0, 1)
	local way = (from - at) * flat
	way = if way.Magnitude > 0.1 then way.Unit else Vector3.xAxis
	local camera = workspace.CurrentCamera
	local lens = if camera then (camera.CFrame.Position - at) * flat else Vector3.zero
	if lens.Magnitude < 1 then
		return way, false
	end
	lens = lens.Unit
	if way:Dot(lens) < 0.1 then
		return way, false
	end
	local side = Vector3.new(lens.Z, 0, -lens.X)
	return (side * (if side:Dot(way) < 0 then -1 else 1) - lens * 0.35).Unit, way:Dot(lens) > 0.6
end

function Folk:_idle(one: any, at: Vector3)
	local yard, critter = self.yard, one.critter
	if one.cover then -- tucked in (Tuck): it sleeps until somebody takes the blanket off
		if not one.asleep then
			one.asleep = true
			critter:Do("sleep")
		end
		one.next = self.clock + 1
		return
	end
	local here = critter.place.Position
	local me = (at - here) * Vector3.new(1, 0, 1)
	-- A friend runs to meet its player once each time she comes home, a visitor as long as it holds its present.
	if me.Magnitude > 90 then
		one.met = false
	end
	local meets = one.called or one.row.gift or one.kept or one.row.size and not one.met
	local reach = if one.called == "all" or one.kept then 90 else COME
	if
		meets
		and yard.own
		and one.size < 2
		and me.Magnitude < reach
		and not self.ctx:Get("Home"):Placing()
	then
		one.asleep = false
		local side, before = beside(at, here)
		if me.Magnitude > 5 + one.studs or before then
			run(one, yard:Room(one.name, at + side * (2.5 + one.studs), one.studs), self.clock, function()
				one.state, one.next = "looks", self.clock + 1.5
				critter:Face(at)
				critter:Do("hop")
			end)
		else
			critter:Face(at)
			one.met, one.called = true, nil
			critter:Do(if one.row.size then "cheer" elseif self.rng:NextNumber() < 0.5 then "hop" else "wave")
			one.next = self.clock + 2.6
		end
		return
	end
	local Land = self.ctx:Get("Land")
	local hour = if Land and Land.Hour then Land:Hour() else 12
	if (hour >= EVENING or hour < MORNING) and not one.new then
		if not one.asleep then
			one.asleep = true
			critter:Do("sleep") -- until the morning, or until somebody comes home
		end
		one.next = self.clock + 5
		return
	elseif one.asleep then
		one.asleep = false
		critter:Stop()
		critter:Do("stretch")
		one.next = self.clock + 3
		return
	end
	-- What it likes most comes twice as often as the rest.
	local slot = one.row.slot
	if not one.new and self.rng:NextNumber() < 0.5 or not slot or not yard.want[slot] then
		local list = {}
		for other in yard.want do
			table.insert(list, other)
		end
		table.sort(list)
		slot = list[self.rng:NextInteger(1, math.max(1, #list))]
	end
	local spot = slot and yard.want[slot]
	if not spot or one.size >= 2 then -- a giant looks about, and naps
		critter:Do(if self.rng:NextNumber() < 0.5 then "doze" else "sit", { seconds = 11 })
		one.next = self.clock + 11
		return
	end
	local piece = yard.pieces[slot]
	local wide = if piece then piece.Size * piece.Scale else 4
	local to = self:_at(spot.x, spot.z)
	local way = (here - to) * Vector3.new(1, 0, 1)
	local out = if way.Magnitude > 0.5 then way.Unit else Vector3.new(0, 0, 1)
	run(one, yard:Room(one.name, to + out * (wide + one.studs * 0.3), one.studs), self.clock, function()
		one.state = "looks"
		one.next = self.clock + 2
		self:_play(one, slot)
	end)
end

-- Its present for me, or a treat of mine for it.
function Folk:Greet(name: string): (boolean, any)
	local one, ctx = self.all[name], self.ctx
	if not one or self.busy then
		return false, "Not just now."
	end
	self.busy = true
	local ok, news
	if one.kept then
		ok, news = ctx.Net:Request("Kept", {})
		news = if ok then { likes = 3, gift = news.gift } else news
	else
		ok, news = ctx.Net:Request(if one.row.gift then "Greet" else "Feed", { guest = name })
	end
	self.busy = false
	if not ok then
		ctx.UI.Toast({ Text = tostring(news), Icon = "gift", Kind = "bad" })
		return false, news
	end
	local at = one.critter.place.Position + Vector3.new(0, one.studs, 0)
	ctx.Stage.Fx:Burst("hearts", at, { size = 1 + 0.4 * news.likes })
	ctx.Stage.Sound:Play(if news.joined then "duet" elseif news.food then "gulp" else "unwrap", { at = at })
	if news.food then
		ctx.Stage.Fx:Fly({ from = self.near, to = at, count = 3, kind = "crumb", seconds = 0.5 })
	end
	ctx.Stage.Buzz("medium")
	if self.all[name] == one then
		one.critter:Do(if news.joined then "cheer" elseif news.food then "eat" else "proud")
		one.next = self.clock + 2.5
	end
	return true, news
end

function Folk:_treats(): boolean
	for _, n in self.ctx.Store:Get("profile.Bag.treat") or {} do
		if n > 0 then
			return true
		end
	end
	return false
end

-- One offer: over the nearest one that holds something.
function Folk:_ask(at: Vector3)
	local Hud = self.ctx:Get("Hud")
	if not Hud or not self.yard.own then
		return
	end
	local treats, best, found = self:_treats(), 11, nil
	for name, one in self.all do
		local far = ((one.critter.place.Position - at) * Vector3.new(1, 0, 1)).Magnitude - one.studs * 0.4
		local wants = one.row.gift or one.kept or treats and not one.row.size and not one.row.fed
		if wants and far < best then
			best, found = far, name
		end
	end
	local gives = found and (self.all[found].row.gift or self.all[found].kept)
	local icon = if gives then "gift" else "bowl"
	if (self.offer and self.offer.name) == found and (not found or self.offer.icon == icon) then
		return
	end
	if self.offer then
		self.offer.stop()
		self.offer = nil
	end
	if found then
		local one = self.all[found]
		self.offer = {
			name = found,
			icon = icon,
			stop = Hud:Offer("home.visitor", {
				icon = icon,
				at = function()
					return if one.critter.place
						then one.critter.place.Position + Vector3.new(0, one.studs + 2, 0)
						else nil
				end,
				x = one.critter.place.X,
				z = one.critter.place.Z,
				reach = 12 + one.studs * 0.4,
				order = 4,
				fn = function()
					task.spawn(function()
						self:Greet(found)
					end)
				end,
			}),
		}
	end
end

function Folk:Near(at: Vector3, far: number, most: number): { any }
	local list = {}
	for _, one in self.all do
		if #list < most and not one.guest and not one.held and not one.cover and one.state == "looks" then
			if
				one.size < 2
				and ((one.critter.place.Position - at) * Vector3.new(1, 0, 1)).Magnitude < far
			then
				table.insert(list, one)
			end
		end
	end
	return list
end

function Folk:Take(one: any, seconds: number): any
	if one.guest or one.held or one.cover or self.all[one.name] ~= one then
		return nil
	end
	one.guest, one.back = Guest.pet(self.yard, one.critter), self.clock + seconds
	return one.guest
end

function Folk:Hold(name: string): any
	local one = self.all[name]
	if not one or one.guest or one.deck or one.held or one.cover then
		return nil
	end
	one.held, one.asleep, one.state = true, false, "looks"
	one.critter:Stop()
	return one
end

function Folk:Free(one: any)
	if self.all[one.name] == one and one.held then
		one.held = nil
		one.critter:Drive(nil)
		one.critter:Stop()
		one.critter:Mood("happy")
		one.critter:Resize(one.studs, 0.6)
		one.met, one.next = true, self.clock + 1.5
	end
end

-- The bell at the gate: all who live here look up and come. all = from the whole ranch, and who is too large for it cheers.
function Folk:Called(all: boolean?)
	for _, one in self.all do
		if not one.guest and not one.deck and not one.held and not one.cover then
			one.called, one.next = if all then "all" else true, self.clock + self.rng:NextNumber() * 0.6
			if all and one.size >= 2 then
				one.called, one.next = nil, self.clock + 4
				one.asleep = false
				one.critter:Do("cheer")
			end
		end
	end
	if all and self.first and self.all[self.first] then
		self.all[self.first].next = self.clock -- who has the most memories with her is there first
	end
end

-- After weeks one of them has kept something for her (profile.Home.kept): who has the most memories with her. It carries it to her and
-- waits beside her.
function Folk:_keeps()
	local yard = self.yard
	local kept = yard.own and self.ctx.Store:Get("profile.Home.kept")
	local missed = yard.own and (self.ctx.Store:Get("session.Home.missed") or 0) > 0
	local Friends = self.ctx:Get("Friends")
	if (kept or missed) and not (self.first and self.all[self.first]) then
		local most = -1
		for name, one in self.all do
			if one.row.size and one.size < 2 and not one.cover then
				local row = Friends and Friends:Get(name)
				local n = 0
				for _ in row and row.memories or {} do
					n += 1
				end
				if n > most or n == most and name < self.first then
					most, self.first = n, name
				end
			end
		end
	end
	for name, one in self.all do
		local has = if kept and name == self.first and not one.held then kept else nil
		one.kept = has
		if has and not one.present then
			self:_present(one)
		elseif not has and one.present and not one.row.gift then
			self.ctx.World.Kit:Drop(one.present)
			one.present = nil
		end
	end
end

function Folk:Step(dt: number)
	self.clock += dt
	self.look -= dt
	local at = self.yard.at
	if at and self.look <= 0 then
		self.look = LOOK
		self:_sync(at)
		self:_keeps()
		self.near = at
		self:_ask(at)
		self:_murmur(at)
	end
	for _, one in self.all do
		if one.present then
			local critter = one.critter
			one.present:PivotTo(critter.place * CFrame.new(0, critter.height * 1.02, critter.height * 0.14)) -- on the back of the head
		end
		if one.guest and self.clock > one.back then
			one.guest:Free()
			one.guest = nil
		end
		if one.deck then
			if self.clock > one.next then -- they look about, wave to those below, nod off
				local act = if one.size >= 2 then "sit" else ABOARD[self.rng:NextInteger(1, #ABOARD)]
				one.critter:Do(act, { seconds = 5 })
				one.next = self.clock + 6 + self.rng:NextNumber() * 3
			end
		elseif at and not one.guest and not one.held and self.clock > one.next and not self.yard.quiet then
			self:_idle(one, at)
		end
	end
end

-- A Hill she has helped or beaten tells its family's young about her (NUMBERS 22.19): when she comes by one of them looks up, says
-- something small to the next, and that one looks up too.
function Folk:_murmur(at: Vector3)
	if self.clock < self.hush or not self.yard.own or self.yard.quiet or self.yard.walks then
		return
	end
	local ctx, known = self.ctx, {}
	for _, kind in { "helped", "beat" } do
		for key, n in ctx.Store:Get("profile.Hills." .. kind) or {} do
			local hill = n and n ~= 0 and Hills.ByKey[key]
			if hill then
				known[hill.line] = true
			end
		end
	end
	if not next(known) then
		self.hush = self.clock + 5
		return
	end
	local told = 0
	for _, one in self:Near(at, MURMUR, 9) do
		if known[one.row.line] and not one.asleep and told < 2 then
			told += 1
			self.yard.later((told - 1) * 0.9, function()
				if self.all[one.name] == one and not one.held and not one.guest then
					one.critter:LookAt(at + Vector3.new(0, 2, 0))
					local head = one.critter.place.Position + Vector3.new(0, one.critter.height + 0.6, 0)
					ctx.Stage.Sound:Voice(one.row.line, "happy", { kg = 8, volume = 0.3, at = head })
					ctx.Stage.Fx:Burst("hearts", head, { size = 0.5 })
				end
			end)
		end
	end
	self.hush = self.clock + (if told > 0 then 45 + self.rng:NextNumber() * 30 else 1)
end

function Folk:Destroy()
	for name in table.clone(self.all) do
		self:_leave(name)
	end
end

return Folk
