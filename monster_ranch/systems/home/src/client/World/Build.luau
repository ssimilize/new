--[[
	Build: the ranch from above, arranged with one thumb. There is nothing to confirm: a thing one touches is chosen, a finger
	on it pulls it along, it always sits on the free place nearest to the finger, and where it is let go, there it is.

		local build = Build.new(ctx)
		build:Open(yard, pieces?, step?)     looks down on this ranch
		build:Take(recipe, case?)            one out of the bag: it stands in front of you and is chosen
		build:Choose(slot?)                  nil = nothing
		build:Copy(slot)                     one more with all that is on and in it       build:Undo()   20 steps back
		build:Turn()  build:Away()  build:Size(0..3)          of the chosen one
		build:Close()    build:Step(dt)      build:Focus() -> Vector3?
		build.On, build.Chosen               Live: open; { recipe, size, cap, natural } or false

	What the player sees is always ahead of the server: a new thing stands there while its `Place` is on its way, a move is
	sent when the finger leaves, and only the last one counts. When the server says no, it goes back and a line says why.
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Home.Config)
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Home.Rules)
local Stack = require(replicated.Systems.Home.Stack)
local Things = require(replicated.Systems.Home.Things)

local Pad = require(script.Parent.Pad)

local Build = {}
Build.__index = Build

local LOST = "Connection problem"
local EYE = Vector3.new(0, 36, 33) -- from what it looks at, in the frame of the ranch, for things as large as a horse
local ZOOM = { 0.72, 1, 1.7, 3.3 } -- by the size of the chosen one
local AHEAD = 13 -- studs in front of the player a new thing appears
local TAP = 9 -- pixels of the thumb: less is a tap
-- What it looks at stands above the middle of the picture, so that the buttons below never cover its foot: studs at zoom 1, down in the picture.
local LOWER = Vector3.new(0, -3.4, 3.7)
local GRAB = 5 -- studs beside a thing that still take it, at zoom 1
local LIFT = 1.1
local TAIL, REACH = 46, 28 -- pixels: from the thing to its tail; around the tail for a thumb
local PAST = 20 -- steps back
local HOLD = 0.5 -- seconds of a still finger: a second one
local BEADS = 10 -- in one pull of the tail
local SHELF = 0.86 -- of the height of the screen: below that one lets go over the shelf

function Build.new(ctx: any)
	return setmetatable({
		ctx = ctx,
		On = Live.Value(false),
		Chosen = Live.Value(false),
		Past = Live.Value(false),
		Peeking = Live.Value(false), -- a house is open from above
		past = {},
		alias = {}, -- [slot that went away] = slot it came back as
		beads = {},
		clock = 0,
		look = Vector3.zero,
		seen = Vector3.zero,
		zoom = 1,
	}, Build)
end

-- ─── Open and close ──────────────────────────────────────────────────────────────────

local function inside(at: Vector3): Vector3
	return Vector3.new(math.clamp(at.X, -48, 48), 0, math.clamp(at.Z, -48, 48))
end

function Build:Open(yard: any, step: () -> number)
	if self.On() then
		return
	end
	local ctx, me = self.ctx, yard.me()
	if not me then
		return -- she fights, dreams or flies just now
	end
	yard.player:Free() -- off the swing first: what carries her gives her back
	local Mount = ctx:Get("Mount")
	if Mount and Mount:Take("home", function()
		self:Close(true)
	end) == false then
		return
	end
	self.yard, self.step = yard, step
	self.past, self.alias, self.beads = {}, {}, {}
	self.Past(false)
	local at = yard.plot:PointToObjectSpace(me)
	self.ground = yard:Ground()
	self.look = inside(Vector3.new(at.X, 0, at.Z - AHEAD))
	self.seen, self.zoom, self.tall = self.look, 1, 5
	self.On(true)
	yard:Quiet(true)
	ctx.UI.Hud:Only("home", { "home_bar" })
	self.camera = ctx.Stage.Camera:Take({
		name = "Home.Build",
		priority = 10,
		blend = 0.5,
		-- About the thing in her hand, or the piece of lawn. It looks down from above her ranch: what stands before it is hers to see.
		subject = function()
			local up = self.ground + 0.5 * self.tall
			return yard.plot:PointToWorldSpace(self.seen + Vector3.new(0, up, 0)), math.max(2, self.tall)
		end,
		through = function()
			return true
		end,
		step = function(dt: number)
			local chosen = self.Chosen()
			local soft = 1 - math.exp(-6 * dt)
			local far, tall = self:_far(chosen)
			self.zoom += (far - self.zoom) * soft
			self.seen = self.seen:Lerp(self.look, soft)
			self.tall += (tall - self.tall) * soft
			local target = self.seen + Vector3.new(0, self.ground + 0.3 * self.tall, 0)
			local aim = target + LOWER * self.zoom
			return yard.plot * CFrame.lookAt(aim + EYE * self.zoom, aim), 55
		end,
	})
	self.glass = ctx.UI.Glass({
		Down = function(finger)
			self:_down(finger)
		end,
		Move = function(finger)
			self:_move(finger)
		end,
		Up = function(finger)
			self:_up(finger)
		end,
	})
	self.pad = Pad.new(self)
	ctx.Cue:Publish("Placing", true)
end

-- How far back the camera goes and how high what it looks at reaches: head and feet of the chosen thing are in the picture, and
-- nothing large stands between them and the lens.
function Build:_far(chosen: any): (number, number)
	local yard, it = self.yard, self.it
	local far, tall = if chosen then ZOOM[chosen.size + 1] else 1, 5
	local function fit(thing: any, scale: number, base: number)
		local high = base + thing.height * scale
		far = math.max(far, (0.68 * high + 1.46 * thing.radius * scale) * 1.35 / EYE.Magnitude)
		tall = math.max(tall, high)
	end
	if chosen and it then
		local foot = yard:Frame(it.spot).Position.Y - yard:Frame({ x = 0, z = 0, turn = 0 }).Position.Y
		fit(
			Things.get(it.recipe),
			Things.scale(Things.get(it.recipe) :: any, it.spot.size),
			math.max(0, foot)
		)
	end
	local eye = self.look + EYE * far
	for _, spot in yard.want do
		if spot.size >= 2 and not spot.on and not (it and it.spot == spot) then
			local thing = Things.get(spot.recipe) :: any
			local scale = Things.scale(thing, spot.size)
			local wide = thing.radius * scale + 6
			local near = (self.look.X - spot.x) ^ 2 + (self.look.Z - spot.z) ^ 2 < wide * wide
			local inside = (eye.X - spot.x) ^ 2 + (eye.Z - spot.z) ^ 2 < wide * wide
				and thing.height * scale > eye.Y - 8
			if near and not chosen or inside then
				fit(thing, scale, 0)
			end
		end
	end
	return far, tall
end

-- lost: somebody else has her already
function Build:Close(lost: boolean?)
	if not self.On() then
		return
	end
	self.pad:Destroy()
	self.pad = nil
	self:_unbead(0)
	self:Choose(nil)
	self.glass()
	self.camera:Release(0.5)
	self.camera, self.glass, self.finger = nil, nil, nil
	self.On(false)
	self.yard:Quiet(false)
	local Mount = self.ctx:Get("Mount")
	if Mount and not lost then
		Mount:Give("home")
	end
	self.ctx.UI.Hud:Only("home", nil)
	self.ctx.Cue:Publish("Placing", false)
end

function Build:Focus(): Vector3?
	return if self.On()
		then (self.yard.plot * CFrame.new(self.seen.X, self.ground, self.seen.Z)).Position
		else nil
end

-- ─── Asking ──────────────────────────────────────────────────────────────────────────

function Build:_say(why: any)
	self.ctx.UI.Toast({ Text = tostring(why), Icon = "hand", Kind = "bad" })
end

local ONCE = { Place = true, Copy = true, Row = true, Away = true }

-- Every answer may get lost once or twice on a train.
function Build:_ask(action: string, args: any): (boolean, any)
	local ok, data
	if ONCE[action] then
		self.asks = (self.asks or 0) + 1
		args.ask = self.asks -- asked again it is the same question: one thing, not two
	end
	args.user = self.yard.user -- whose ranch I mean, also when I am elsewhere by the time it arrives
	for try = 1, 3 do
		ok, data = self.ctx.Net:Request(action, args)
		if ok or string.sub(tostring(data), 1, #LOST) ~= LOST then
			break
		end
		task.wait(0.4 * try)
	end
	return ok, data
end

-- Where a thing stands, as one value: ground or carrier.
local function state(spot: any): any
	return { x = spot.x, z = spot.z, turn = spot.turn, on = spot.on, at = spot.at, n = spot.n }
end

local function apply(spot: any, now: any)
	spot.x, spot.z, spot.turn, spot.on, spot.at, spot.n = now.x, now.z, now.turn, now.on, now.at, now.n
end

local function same(a: any, b: any): boolean
	return a.x == b.x and a.z == b.z and a.turn == b.turn and a.on == b.on and a.at == b.at and a.n == b.n
end

local function with(now: any, more: any): any
	for key, value in now do
		more[key] = value
	end
	return more
end

-- Sends where the thing stands now; while one is on its way the newest waits.
function Build:_send(it: any)
	if not it.slot or it.sending or it.gone or same(it.spot, it.sent) then
		return
	end
	local now = state(it.spot)
	it.sending = true
	task.spawn(function()
		local ok, why = self:_ask("Move", with(now, { slot = it.slot }))
		it.sending = false
		if ok then
			it.sent = now
		elseif same(it.spot, now) then -- back to where the server has it
			apply(it.spot, it.sent)
			if not it.piece.held and not it.piece.gone then
				it.piece:Move(self.yard:Frame(it.spot))
			end
			self:_say(why)
		end
		self:_send(it)
	end)
end

-- ─── Back ────────────────────────────────────────────────────────────────────────────

-- What was done, the newest last: { kind, it = { slot }, .. }. Going back sends ordinary actions, so the server knows no undo.
function Build:_note(entry: any)
	table.insert(self.past, entry)
	if #self.past > PAST then
		table.remove(self.past, 1)
	end
	self.Past(true)
end

function Build:_now(slot: string?): string?
	while slot and self.alias[slot] do
		slot = self.alias[slot]
	end
	return slot
end

function Build:_slot(it: any): string?
	return self:_now(it.slot)
end

-- Where it stood, with the name its carrier has now: that may have come back out of the bag since.
function Build:_stood(was: any): any
	local now = table.clone(was)
	now.on = self:_now(was.on)
	return now
end

local BACK: { [string]: (any, any) -> boolean } = {}

function BACK.move(self: any, one: any): boolean
	return (self:_ask("Move", with(self:_stood(one.was), { slot = self:_slot(one.it) })))
end

function BACK.size(self: any, one: any): boolean
	self:_resize({ slot = self:_slot(one.it) }, one.was)
	return true
end

function BACK.place(self: any, one: any): boolean
	local all = false
	for _, it in one.list do
		local slot = self:_slot(it)
		if slot and self.yard.want[slot] then
			all = self:_ask("Away", { slot = slot }) or all
		end
	end
	return all
end

function BACK.away(self: any, one: any): boolean
	while one.busy do
		task.wait()
	end
	local ok, answer =
		self:_ask("Place", with(self:_stood(one.was), { recipe = one.recipe, case = one.case }))
	if ok then
		self.alias[self:_slot(one.it) :: string] = answer.slot
		if not one.case and one.size ~= (Things.get(one.recipe) :: any).natural then -- a suitcase keeps its sizes itself
			self:_resize({ slot = answer.slot }, one.size)
		end
	end
	return ok
end

function Build:Undo()
	local one = self.past[#self.past]
	if not one or self.undoing or one.it and not one.it.slot then
		return
	end
	table.remove(self.past)
	self.Past(#self.past > 0)
	self:Choose(nil)
	self.undoing = true
	self.ctx.Stage.Sound:Play("whoosh", { pitch = 0.7, volume = 0.5 })
	task.spawn(function()
		local ok = BACK[one.kind](self, one)
		self.undoing = false
		if not ok then
			self.ctx.Stage.Sound:Play("size.no", { body = 0 })
		end
	end)
end

-- ─── The chosen one ──────────────────────────────────────────────────────────────────

function Build:_ring(it: any)
	local ring = Instance.new("Part")
	ring.Name = "HomeRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored, ring.CanCollide, ring.CanQuery, ring.CanTouch, ring.CastShadow =
		true, false, false, false, false
	ring.Material = Enum.Material.SmoothPlastic
	ring.Color, ring.Transparency = Color3.fromRGB(255, 226, 120), 0.45
	ring.Parent = self.yard.folder
	it.ring = ring
	local thing = Things.get(it.recipe) :: any
	if thing.kind ~= "work" and self:_more(it.recipe) > 0 then
		-- The tail: pulled, more of the same come out of it.
		local tail = ring:Clone()
		tail.Name, tail.Shape, tail.Transparency = "HomeTail", Enum.PartType.Ball, 0
		tail.Parent = self.yard.folder
		it.tail = tail
	end
end

function Build:_unring(it: any)
	it.ring:Destroy()
	if it.tail then
		it.tail:Destroy()
		it.tail = nil
	end
end

-- How many more of it there could be: those in the bag, and what stars and stuff are good for.
function Build:_more(recipe: string): number
	local Store = self.ctx.Store
	local kind, id = Things.bag(recipe)
	local count = Store:Get("profile.Bag." .. kind .. "." .. id) or 0
	local stars, stuff, n = Rules.again(recipe)
	if stars then
		local more = (Store:Get("profile.Bag.star.all") or 0) // stars
		if n ~= 0 then
			more = math.min(more, (Store:Get("profile.Bag.stuff." .. stuff) or 0) // (n :: number))
		end
		count += more
	end
	return math.min(count, Config.STEPS[self.step()].pieces - Rules.count(self.yard:Planned()))
end

function Build:_tell()
	local it = self.it
	if not it then
		self.Chosen(false)
		return
	end
	local thing = Things.get(it.recipe) :: any
	self.Chosen({
		recipe = it.recipe,
		size = it.spot.size,
		cap = thing.cap,
		natural = thing.natural,
		work = thing.kind == "work",
		room = it.slot ~= nil and it.spot.size >= 1 and Stack.hollow(it.recipe),
	})
end

function Build:_lift(it: any)
	self:_letGo()
	self.it = it
	it.piece.held = true
	it.piece:Goal("all", "up", LIFT / it.piece.Scale)
	it.piece:Kick("all", "fat", 0.2)
	it.piece:Sound("pick")
	self:_ring(it)
	self:_tell()
end

function Build:_letGo()
	local it = self.it
	if not it then
		return
	end
	local finger = self.finger
	if finger and finger.what == it and finger.moved and finger.pulls and not same(it.spot, finger.was) then
		self:_note({ kind = "move", it = it, was = finger.was }) -- taken out of a finger that was still pulling it
	end
	self:_unbead(0)
	self.it = nil
	self:_unring(it)
	it.piece.held = nil
	if not it.piece.gone then
		self:_inside(it)
		it.piece:Goal("all", "up", 0)
		it.piece:Kick("all", "fat", -0.12)
		it.piece:Sound("land", 1.2, 0.5)
	end
	self:_send(it)
end

-- Into a house: gulp.
function Build:_inside(it: any)
	local spot = it.spot
	if spot.on and spot.at ~= "top" and self.yard:_hidden(spot) then
		local shell = self.yard.pieces[spot.on]
		if shell then
			shell:Kick("all", "fat", -0.25)
			shell:Kick("all", "up", 0.6)
			shell:Sound("pop", 0.7)
		end
		if it.slot then
			self.yard:_drop(it.slot)
		end
	end
end

function Build:Choose(slot: string?)
	local yard = self.yard
	if slot == nil then
		self:_letGo()
		self:_shut(nil)
		self:_tell()
		return
	end
	self:_shut(slot)
	local piece, spot = yard.pieces[slot], yard.want[slot]
	if not piece or not spot or self.it and self.it.slot == slot then
		return
	end
	self:_lift({
		slot = slot,
		recipe = spot.recipe,
		piece = piece,
		spot = spot,
		sent = state(spot),
	})
	self.look = self:_foot(piece)
end

-- Where it stands, on the grass of the ranch.
function Build:_foot(piece: any): Vector3
	return inside(self.yard.plot:PointToObjectSpace(piece.At.Position))
end

function Build:Take(recipe: string, case: string?)
	if not self.On() then
		return -- the hammer is away by now: it stays in the bag
	end
	local yard, thing = self.yard, Things.get(recipe) :: any
	self:_letGo()
	local planned, step = yard:Planned(), self.step()
	if Rules.count(planned) >= Config.STEPS[step].pieces then
		self:_tell()
		self:_say("The hill is full. Put something away first.")
		return
	end
	local x, z = Rules.near(planned, step, recipe, self.look.X, self.look.Z, thing.natural)
	if not x or not z then
		x, z = Rules.near(planned, step, recipe, 0, 0, thing.natural)
	end
	if not x or not z then
		self:_tell()
		self:_say("The hill is full. Put something away first.")
		return
	end
	local spot = { recipe = recipe, x = x, z = z, turn = 0, size = thing.natural }
	local piece = yard:Fresh(recipe, spot)
	local it: any = { recipe = recipe, piece = piece, spot = spot, sent = state(spot) }
	self:_lift(it)
	self:_note({ kind = "place", it = it, list = { it } })
	self.look = inside(Vector3.new(x, 0, z))
	self.ctx.Stage.Buzz("medium")
	task.spawn(function()
		local ok, answer = self:_ask("Place", { recipe = recipe, case = case, x = x, z = z, turn = 0 })
		if ok then
			yard:Arrived(piece, answer.slot, spot)
			it.slot = answer.slot
			if it.away then
				self:_remove(it)
			else
				if it.size then
					self:_resize(it, it.size)
				end
				if self.it ~= it then
					self:_send(it)
				end
			end
		else
			if self.it == it then
				self:_letGo()
				self:_tell()
			end
			yard:Forget(piece)
			for index = #self.past, 1, -1 do -- and whatever was done with it meanwhile
				if self.past[index].it == it then
					table.remove(self.past, index)
				end
			end
			self.Past(#self.past > 0)
			self:_say(answer)
		end
	end)
end

-- Into the chosen house from above, and out again.
function Build:Peek()
	local rooms, it = self.yard.room, self.it
	if rooms and it and it.slot then
		local open = rooms.slot == it.slot
		rooms:Look(if open then nil else it.slot)
		it.piece:Goal("all", "up", if open then LIFT / it.piece.Scale else 0)
		self.Peeking(not open)
	end
end

-- Whoever is chosen now: is it the open house, or something in it? Else its door shuts.
function Build:_shut(slot: string?)
	local rooms = self.yard.room
	if rooms and rooms.slot and not rooms.here then
		local at = slot
		while at and at ~= rooms.slot do
			at = self.yard.want[at] and self.yard.want[at].on
		end
		if not at then
			rooms:Look(nil)
			self.Peeking(false)
		end
	end
end

function Build:Turn()
	local it = self.it
	if it then
		self:_note({ kind = "move", it = it, was = state(it.spot) })
		it.spot.turn = (it.spot.turn + 1) % 8
		it.piece:Kick("all", "fat", 0.15)
		self.ctx.Stage.Sound:Play("whoosh", { pitch = 1.5, volume = 0.4 })
		self:_send(it)
	end
end

function Build:_resize(it: any, size: number)
	local system = self.ctx:Get("Big")
	if system then
		task.spawn(function()
			system:Wish(Rules.key(self.yard.user, it.slot), size)
		end)
	end
end

-- Lights there are for it: those of the home, and for a while those in my own hand.
function Build:Lights(): number
	local system = self.ctx:Get("Big")
	return (self.ctx.Store:Get("session.Home.free") or 0) + (if system then math.max(0, system:Free()) else 0)
end

-- Any of the four, if the lights reach.
function Build:Size(size: number)
	local it = self.it
	local thing = it and Things.get(it.recipe) :: any
	if not it or it.spot.size == size or thing.kind == "work" or size > thing.cap then
		return
	end
	if self.yard.own and Rules.need(thing.natural, it.spot.size, size) > self:Lights() then
		self.ctx.Stage.Sound:Play("size.no", { body = size })
		it.piece:Kick("all", "roll", 6)
		return
	end
	self:_note({ kind = "size", it = it, was = it.spot.size })
	if it.slot then
		self:_resize(it, size)
	else
		it.size = size -- as soon as the server knows it
	end
end

-- The size of something changed, here or by somebody else.
function Build:Sized(slot: string)
	local it = self.it
	if it and it.slot == slot then
		it.piece:Goal("all", "up", LIFT / it.piece.grown.Goal)
		self:_tell()
	end
end

function Build:_remove(it: any, entry: any?)
	it.gone = true
	task.spawn(function()
		local ok, why = self:_ask("Away", { slot = it.slot })
		if entry then
			entry.busy = false
			entry.case = if ok then why.case else nil
		end
		if not ok and not it.piece.gone then
			it.gone = false
			it.piece:Goal("all", "fat", 0)
			self:_say(why)
		end
	end)
end

-- Into the bag again. Nothing is ever lost.
function Build:Away()
	local it = self.it
	if not it or (Things.get(it.recipe) :: any).kind == "work" then
		return
	end
	local entry = {
		kind = "away",
		it = it,
		recipe = it.recipe,
		was = state(it.spot),
		size = it.spot.size,
		busy = true,
	}
	self:_note(entry)
	self.it = nil
	self:_unring(it)
	it.piece.held = nil
	it.piece:Goal("all", "up", 0)
	it.piece:Goal("all", "fat", -0.9)
	it.piece:Burst("smoke", nil, { size = it.piece.Size / 3 })
	self.ctx.Stage.Sound:Play("home.pocket", { body = 0, at = it.piece.At.Position })
	self:_tell()
	if it.slot then
		self:_remove(it, entry)
	else
		it.away, entry.busy = true, false
	end
end

-- ─── More of the same ────────────────────────────────────────────────────────────────

-- It sneezes a second one out beside it, with all that is on and in it.
function Build:Copy(slot: string)
	local yard = self.yard
	local piece, spot = yard.pieces[slot], yard.want[slot]
	if not piece or (Things.get(spot.recipe) :: any).kind == "work" then
		return
	end
	piece:Kick("all", "fat", 0.45)
	piece:Kick("all", "tilt", 25)
	piece:Sound("pop", 1.4)
	self.ctx.Stage.Buzz("medium")
	task.spawn(function()
		local ok, answer = self:_ask("Copy", { slot = slot })
		if not ok then
			self:_say(answer)
			return
		end
		piece:Burst("feathers", nil, { size = piece.Size / 3 })
		self:_note({ kind = "place", list = { { slot = answer.slot } } })
		for _ = 1, 60 do -- the answer may be quicker than the save
			if not self.On() or yard.pieces[answer.slot] then
				break
			end
			task.wait(0.05)
		end
		if self.On() and self.yard == yard and not self.finger then
			self:Choose(answer.slot)
		end
	end)
end

-- Takes beads off the string until so many are left.
function Build:_unbead(left: number)
	while #self.beads > left do
		self.yard:Forget(table.remove(self.beads).piece)
	end
end

-- The thumb pulls the tail: every width of the thing one more comes out, along the way the thumb goes; back again, and they
-- slip in.
function Build:_string(X: number, Z: number)
	local it, beads = self.it, self.beads
	local spot = it.spot
	local thing = Things.get(it.recipe) :: any
	local gap = 2 * Things.wide(thing, spot.size) + 0.5
	for _ = 1, BEADS do
		local last = if #beads > 0 then beads[#beads].spot else spot
		local before = if #beads > 1 then beads[#beads - 1].spot else spot
		local far = math.sqrt((X - last.x) ^ 2 + (Z - last.z) ^ 2)
		if #beads > 0 and (X - before.x) ^ 2 + (Z - before.z) ^ 2 < (gap * 0.6) ^ 2 then
			self:_unbead(#beads - 1)
			self.ctx.Stage.Sound:Play("tick", { pitch = 0.9, volume = 0.4 })
			continue
		elseif far < gap or #beads >= BEADS then
			return
		elseif #beads >= self.most then
			if not self.told then
				self.told = true
				self.ctx.Stage.Sound:Play("size.no", { body = spot.size })
			end
			return
		end
		local toX, toZ = last.x + (X - last.x) / far * gap, last.z + (Z - last.z) / far * gap
		local x, z = Rules.near(self.yard:Planned(), self.step(), it.recipe, toX, toZ, spot.size)
		if not x or not z or (x - toX) ^ 2 + (z - toZ) ^ 2 > gap * gap then
			return
		end
		local bead = { recipe = it.recipe, x = x, z = z, turn = spot.turn, size = spot.size }
		table.insert(beads, { piece = self.yard:Fresh(it.recipe, bead), spot = bead })
		self.ctx.Stage.Buzz("light")
		self.ctx.Stage.Sound:Play("tick", { pitch = 1 + 0.08 * #beads, volume = 0.5 })
	end
end

function Build:_strung()
	local it, beads, yard = self.it, self.beads, self.yard
	self.beads = {}
	if #beads == 0 or not it.slot then
		for _, bead in beads do
			yard:Forget(bead.piece)
		end
		return
	end
	local to = {}
	for index, bead in beads do
		to[index] = { x = bead.spot.x, z = bead.spot.z, turn = bead.spot.turn }
	end
	task.spawn(function()
		local ok, answer = self:_ask("Row", { slot = it.slot, to = to })
		local list = {}
		for index, bead in beads do
			local slot = ok and answer.slots[index]
			if slot then
				yard:Arrived(bead.piece, slot, bead.spot)
				list[index] = { slot = slot }
			else
				yard:Forget(bead.piece)
			end
		end
		if ok then
			self:_note({ kind = "place", list = list })
		else
			self:_say(answer)
		end
	end)
end

-- ─── Fingers ─────────────────────────────────────────────────────────────────────────

-- Where on the grass a point of the screen lies, in the frame of the ranch.
function Build:_grass(at: Vector2, up: number?): Vector3?
	local ray = workspace.CurrentCamera:ScreenPointToRay(at.X, at.Y)
	local from = self.yard.plot:PointToObjectSpace(ray.Origin)
	local way = self.yard.plot:VectorToObjectSpace(ray.Direction)
	if way.Y > -0.05 then
		return nil
	end
	return from + way * (-(from.Y - self.ground - (up or 0)) / way.Y)
end

-- The free place nearest to a point; the thing stays where it is when there is none.
function Build:_aim(X: number, Z: number)
	local it = self.it
	local spot = it.spot
	local x, z = Rules.near(self:_others(it), self.step(), it.recipe, X, Z, spot.size)
	if x and z and (spot.x ~= x or spot.z ~= z or spot.on) then
		spot.x, spot.z, spot.on, spot.at, spot.n = x, z, nil, nil, nil
		self.ctx.Stage.Sound:Play("tick", { pitch = 1.1 + 0.02 * ((x + z) % 5), volume = 0.4 })
		self.ctx.Stage.Buzz("light")
	end
end

function Build:_others(it: any): any
	local all = self.yard:Planned()
	for slot, spot in all do
		if spot == it.spot then
			all[slot] = nil
		end
	end
	return all
end

-- Onto the upper half of another it hops up, at the lower half of a hollow one it goes in. false = neither.
function Build:_onto(at: Vector2): boolean
	local it, yard = self.it, self.yard
	local spot = it.spot
	local slot, share = self:_under(at, it.slot)
	local carrier = slot and yard.want[slot]
	if not carrier or not it.slot and it.away then
		return false
	end
	local all, where = self:_others(it), nil
	if it.slot then
		all[it.slot] = spot
	end
	if share > 0.45 then
		-- The cell of its top that lies nearest to the finger, else the next free one.
		local piece = yard.pieces[slot]
		local high, wide = Stack.top(carrier.recipe)
		local grass = self:_grass(at, piece.At.Position.Y + high * piece.Scale - self.ground)
		local way = grass
			and piece.At:VectorToObjectSpace(yard.plot:PointToWorldSpace(grass) - piece.At.Position)
		local cell = wide * piece.Scale * 0.75 / Stack.EDGE
		if way then
			local x, z =
				math.clamp(math.round(way.X / cell), -Stack.EDGE, Stack.EDGE),
				math.clamp(math.round(way.Z / cell), -Stack.EDGE, Stack.EDGE)
			local one = { on = slot :: string, at = "top", x = x, z = z }
			where = if Stack.may(all, it.slot, it.recipe, spot.size, one) then one else nil
		end
		if not where and not (spot.on == slot and spot.at == "top") then
			where = Stack.free(all, it.recipe, spot.size, slot :: string, "top", it.slot)
		end
	elseif Stack.hollow(carrier.recipe) and not (spot.on == slot and spot.at ~= "top") then
		where = Stack.free(all, it.recipe, spot.size, slot :: string, "heart", it.slot)
			or Stack.free(all, it.recipe, spot.size, slot :: string, "shelf", it.slot)
			or Stack.free(all, it.recipe, spot.size, slot :: string, "corner", it.slot)
		if not where then
			return false
		end
	end
	if not where then
		return spot.on == slot -- it stays where it is, up there
	end
	local now =
		{ x = where.x or 0, z = where.z or 0, turn = spot.turn, on = slot, at = where.at, n = where.n }
	if not same(now, spot) then
		if spot.on ~= slot then
			yard.pieces[slot]:Kick("all", "fat", -0.18)
		end
		apply(spot, now)
		it.piece:Sound(if now.at == "top" then "land" else "pop", 1.3, 0.6)
		self.ctx.Stage.Buzz("light")
	end
	return true
end

-- What lies under a finger: the picture of a tall thing hides the ground behind it, so the whole body counts.
-- And how high on it: 0 its feet, 1 its head. `skip` and what stands on it do not count.
function Build:_under(at: Vector2, skip: string?): (string?, number)
	local camera, best, slot, share = workspace.CurrentCamera, math.huge, nil, 0
	local mine = {}
	for _, key in if skip then Stack.all(self.yard.want, skip) else {} do
		mine[key] = true
	end
	for key, spot in self.yard.want do
		local piece = self.yard.pieces[key]
		if piece and not mine[key] then
			local thing = Things.get(spot.recipe) :: any
			local scale = piece.Scale
			local foot, seen = camera:WorldToScreenPoint(piece.At.Position)
			local head =
				camera:WorldToScreenPoint(piece.At.Position + Vector3.new(0, thing.height * scale, 0))
			local side = camera:WorldToScreenPoint(
				piece.At.Position
					+ camera.CFrame.RightVector * (thing.radius * scale + GRAB * self.zoom * 0.4)
			)
			if seen then
				local wide = math.max(22, math.abs(side.X - foot.X))
				local low, high = math.max(foot.Y, head.Y) + wide * 0.5, math.min(foot.Y, head.Y) - 6
				if math.abs(at.X - foot.X) < wide and at.Y < low and at.Y > high then
					-- The one in front, and among those the smaller one: it would never be reached otherwise.
					local off = math.abs(at.X - foot.X) / wide + scale * thing.radius * 0.05
					if off < best then
						best, slot = off, key
						share = math.clamp((foot.Y - at.Y) / math.max(8, foot.Y - head.Y), 0, 1)
					end
				end
			end
		end
	end
	return slot, share
end

local function pixels(at: Vector3): Vector2
	local seen = workspace.CurrentCamera:WorldToScreenPoint(at)
	return Vector2.new(seen.X, seen.Y)
end

function Build:_down(finger: any)
	if self.finger or finger.Key then
		return
	end
	local grass = self:_grass(finger.At)
	if not grass then
		return
	end
	local it = self.it
	local pulls, tail, foot = false, false, nil
	if it then
		foot = self:_foot(it.piece)
		-- The tail only when the finger is nearer to it than to the thing itself.
		local off = if it.tail then (pixels(it.tail.Position) - finger.At).Magnitude else math.huge
		tail = off < REACH and off < (pixels(it.piece.At.Position) - finger.At).Magnitude
		local reach = Things.wide(Things.get(it.recipe) :: any, it.spot.size) + GRAB * self.zoom
		pulls = (grass.X - foot.X) ^ 2 + (grass.Z - foot.Z) ^ 2 < reach * reach
			or it.slot ~= nil and self:_under(finger.At) == it.slot
	end
	self.finger = {
		it = finger,
		what = it, -- it pulls this one, whatever is chosen meanwhile
		from = grass,
		pulls = pulls and not tail,
		tail = tail,
		since = self.clock,
		was = if it then state(it.spot) else nil,
		off = if it then pixels(it.piece.At.Position) - finger.At else nil,
		X = if pulls then foot.X else self.look.X,
		Z = if pulls then foot.Z else self.look.Z,
	}
	self.told = false
	self.most = if tail then self:_more(it.recipe) else 0
end

function Build:_move(finger: any)
	local mine = self.finger
	if not mine or mine.it ~= finger or mine.done or finger.Moved.Magnitude < TAP then
		return
	end
	local grass = self:_grass(finger.At)
	if not grass then
		return
	end
	mine.moved = true
	local way = grass - mine.from
	if (mine.tail or mine.pulls) and self.it ~= mine.what then
		return
	elseif mine.tail and self.it then
		self:_string(grass.X, grass.Z)
	elseif mine.pulls and self.it then
		if (Things.get(self.it.recipe) :: any).kind ~= "work" and self:_onto(finger.At + mine.off) then
			return
		end
		self:_aim(
			math.clamp(mine.X + way.X, -Rules.EDGE, Rules.EDGE),
			math.clamp(mine.Z + way.Z, -Rules.EDGE, Rules.EDGE)
		)
	else
		self.look = inside(self.look - way * 0.5) -- the grass is pulled along
		mine.from = self:_grass(finger.At) or mine.from
	end
end

function Build:_up(finger: any)
	local mine = self.finger
	if not mine or mine.it ~= finger then
		return
	end
	self.finger = nil
	if mine.done then
		return
	elseif (mine.tail or mine.pulls and finger.Moved.Magnitude >= TAP) and self.it ~= mine.what then
		return
	elseif mine.tail and self.it then
		self:_strung()
	elseif finger.Moved.Magnitude < TAP then
		local slot = self:_under(finger.At)
		if slot and self.it and self.it.slot == slot then
			self:Turn() -- the chosen one again: an eighth further
		elseif slot then
			self:Choose(slot)
		elseif not slot and not mine.pulls then
			self:Choose(nil)
		end
	elseif mine.pulls and self.it then
		local it = self.it
		if
			finger.At.Y > workspace.CurrentCamera.ViewportSize.Y * SHELF
			and (Things.get(it.recipe) :: any).kind ~= "work"
		then
			apply(it.spot, mine.was) -- it goes back there if one changes one's mind
			self:Away()
			return
		end
		self:_moved(mine.was)
	end
end

-- The chosen one stands somewhere else now than it did.
function Build:_moved(was: any)
	local it = self.it
	if not same(it.spot, was) then
		self:_note({ kind = "move", it = it, was = was })
	end
	self:_send(it)
	it.piece:Kick("all", "fat", -0.1)
	self.look = inside(self.yard.plot:PointToObjectSpace(self.yard:Frame(it.spot).Position))
end

function Build:_state(): any
	return state(self.it.spot)
end

function Build:_pan(by: Vector3)
	self.look = inside(self.look + by)
end

function Build:Step(dt: number)
	if not self.On() then
		return
	elseif self.yard.away() or not self.yard.may then -- or the invitation has been taken back
		self:Close()
		return
	end
	self.clock += dt
	self.pad:Step(dt)
	self.ground = self.yard:Ground() -- he may get up or lie down meanwhile
	local finger = self.finger
	if
		finger
		and not finger.moved
		and not finger.done
		and not finger.tail
		and self.clock - finger.since > HOLD
	then
		local slot = self:_under(finger.it.At)
		finger.done = true
		if slot then
			self:Copy(slot)
		end
	end
	local it = self.it
	if not it then
		return
	elseif it.piece.gone then -- somebody else put it away
		self:_unbead(0)
		self:_unring(it)
		self.it = nil
		self:_tell()
		return
	end
	local goal, now = self.yard:Frame(it.spot), it.piece.At
	if (now.Position - goal.Position).Magnitude > 0.02 or now.LookVector:Dot(goal.LookVector) < 0.9999 then
		it.piece:Move(now:Lerp(goal, 1 - math.exp(-16 * dt)))
	end
	local wide = 2 * math.max(1, (Things.get(it.recipe) :: any).radius * it.piece.Scale + 0.6)
	it.ring.Size = Vector3.new(0.12, wide, wide)
	it.ring.CFrame = goal * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, 0, math.pi / 2)
	if it.tail then
		local right = workspace.CurrentCamera.CFrame.RightVector
		local size = 1.7 * self.zoom * (1 + 0.12 * math.sin(self.clock * 5))
		it.tail.Size = Vector3.one * size
		-- Never closer to the thing than a thumb is wide, however small that is.
		local stud = (pixels(goal.Position + right) - pixels(goal.Position)).Magnitude
		local off = math.max(wide / 2 + size * 0.8, TAIL / math.max(stud, 1))
		it.tail.CFrame = CFrame.new(goal.Position + right * off + Vector3.new(0, size / 2, 0))
	end
end

return Build
