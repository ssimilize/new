--[[
	Troupe: all pieces of one ranch, alive: the own one and the ones of neighbours. It is also the `stage` the acts play on.

		local troupe = Troupe.new(ctx, plot, { own = true, most = 40 })
		troupe:Sync(placed)              what stands now: { [slot] = { id, x, z, turn } }. Only differences are touched
		troupe:Step(dt, beat, at)        at = where the player is, in the world; nil while flying
		troupe.pieces[slot]              Piece
		troupe:Settle()                  the shop corner moves in
		troupe:Expect(piece, spot)       this piece, already drawn, becomes the new slot with that spot
		troupe:Forget(piece)             it will not come after all
		troupe:Arrived(piece, slot, spot)   the server said where
		troupe:Planned() -> placed       what stands and what is on its way
		troupe:Quiet(on)                 while the player arranges: nothing plays, nothing can be touched
		troupe:Destroy()

	What acts may ask of a stage:
		ctx folder act(id) away() pose(act?, seconds) much() near(piece) say(text, where, options) wear(recipe, seconds)
		head(scale, seconds) later(seconds, fn) played(piece, how) gather(piece, far, seconds, fn(guest, index)) -> count
		star(piece, far) -> Vector3? me() -> Vector3? time() -> os.date table
]]

local replicated = game:GetService("ReplicatedStorage")
local Acts = replicated.Systems.Decor.Acts
local Rules = require(replicated.Systems.Decor.Rules)
local Decor = require(replicated.Content.Decor)
local Config = require(replicated.Systems.Decor.Config)
local Rig = require(replicated.Systems.Decor.Rig)

local Cast = require(script.Parent.Cast)
local Guest = require(replicated.Systems.Decor.World.Guest)
local Piece = require(replicated.Systems.Decor.World.Piece)

local Troupe = {}
Troupe.__index = Troupe

local LOOK = 0.1 -- seconds between looks at where the player walks
local AGAIN = 4 -- seconds before the same piece answers the same feet
local FULL, HALF = 42, 130 -- studs: every frame, every third frame; beyond that only what is in the middle of something
local HEAR = 130
local GOLD = Color3.fromRGB(255, 241, 190)

local books: { [string]: any } = {}
local function act(id: string): any
	local row = Rig.Row(id)
	if books[row.world] == nil then
		local module = Acts:FindFirstChild(row.world)
		books[row.world] = if module then require(module) :: any else {}
	end
	return books[row.world][string.sub(id, #row.world + 2)]
end

function Troupe.new(ctx: any, plot: CFrame, options: any?)
	local o = options or {}
	local folder = Instance.new("Folder")
	folder.Name = if o.own then "Decor" else "DecorOf"
	folder.Parent = workspace
	local self = setmetatable({
		ctx = ctx,
		plot = plot,
		own = o.own == true,
		most = o.most or 40,
		folder = folder,
		pieces = {},
		corner = {},
		want = {},
		queue = {},
		coming = {},
		timers = {},
		touches = {},
		inside = {},
		since = {},
		parts = {},
		places = {},
		clock = 0,
		look = 0,
		frame = 0,
		quiet = false,
		settled = false,
	}, Troupe)
	self:_stage()
	self.player = Guest.player(self)
	self.cast = if self.own then Cast.new(ctx, self) else nil
	return self
end

-- ─── The stage ───────────────────────────────────────────────────────────────────────

function Troupe:_stage()
	local ctx = self.ctx
	self.act = act
	function self.away(): boolean
		local Flight = ctx:Get("Flight")
		return ctx.UI.Hud.Now() ~= "ranch" or Flight ~= nil and Flight:Busy()
	end
	function self.me(): Vector3?
		local character = ctx.Player.Character
		local root = character and character.PrimaryPart
		return if root and not self.away() then root.Position else nil
	end
	function self.much(): number
		return if ctx.Prefs.Motion() then 1 else 0.3
	end
	function self.near(piece: any): boolean
		return self.at ~= nil and (piece.At.Position - self.at).Magnitude < HEAR
	end
	local function wardrobe(name: string, ...: any)
		local Wardrobe = ctx:Get("Wardrobe")
		if Wardrobe and Wardrobe[name] then
			Wardrobe[name](Wardrobe, ...)
		end
	end
	function self.pose(what: string?, seconds: number?)
		wardrobe("Act", what, seconds)
	end
	function self.wear(recipe: string, seconds: number)
		wardrobe("Try", recipe, seconds)
	end
	function self.head(scale: number, seconds: number)
		wardrobe("Head", scale, seconds)
	end
	function self.say(text: string, where: any, options: any?)
		local o = options or {}
		local long = o.long or #text > 12
		ctx.Stage.Fx:Pop(if tonumber(text) then text else ctx.UI.Say(text), where, {
			colour = o.colour or GOLD,
			size = if long then 1 else 1.4,
			life = if long then 2.2 else 1.2,
		})
	end
	function self.later(seconds: number, fn: () -> ())
		table.insert(self.timers, { at = self.clock + seconds, fn = fn })
	end
	function self.played(piece: any, how: string)
		if self.own then
			ctx.Cue:Publish("Played", piece.Id, how)
		end
	end
	function self.gather(piece: any, far: number, seconds: number, fn: (any, number) -> ()): number
		if not self.cast or self.away() then
			return 0
		end
		local count = 0
		for _, line in self.cast:Near(piece.At.Position, far, 6) do
			local guest = self.cast:Take(line, seconds)
			if guest then
				count += 1
				guest.piece = piece
				fn(guest, count)
			end
		end
		return count
	end
	function self.star(piece: any, far: number): Vector3?
		local seen = piece.State.seen
		if not seen or seen.till < self.clock then
			seen = { till = self.clock + 0.7 }
			piece.State.seen = seen
			local me = self.me()
			if me and (me - piece.At.Position).Magnitude < far then
				seen.me = true
			elseif self.cast then
				local best = far
				for _, body in self.cast:Bodies() do
					local off = (body.place.Position - piece.At.Position).Magnitude
					if off < best then
						best, seen.body = off, body
					end
				end
			end
		end
		if seen.me then
			return self.me()
		elseif seen.body and not seen.body.gone then
			return seen.body.place.Position + Vector3.new(0, seen.body.height * 0.7, 0)
		end
		return nil
	end
	function self.time(): any
		return os.date("*t")
	end
end

-- ─── What stands ─────────────────────────────────────────────────────────────────────

function Troupe:Frame(spot: any): CFrame
	return self.plot * Rules.cframe(spot)
end

local function same(a: any, b: any): boolean
	return a.id == b.id and a.x == b.x and a.z == b.z and a.turn == b.turn
end

function Troupe:_drop(slot: string)
	local piece = self.pieces[slot]
	if not piece then
		return
	end
	self.pieces[slot] = nil
	self.inside[slot], self.since[slot] = nil, nil
	if self.touches[slot] then
		self.touches[slot]()
		self.touches[slot] = nil
	end
	if self.player.piece == piece then
		self.player:Free()
		self.player.piece = nil
	end
	for _, guest in if self.cast then table.clone(self.cast.guests) else {} do
		if guest.piece == piece then
			guest.Give()
		end
	end
	piece.still()
	piece:Destroy()
end

function Troupe:_touch(slot: string)
	local piece = self.pieces[slot]
	self.touches[slot] = self.ctx.UI.Touch({
		Name = "Decor_" .. slot,
		At = function()
			return piece:Spot(0, math.min(3, piece.Size * 0.5), 0)
		end,
		Size = piece.Size * 1.5,
		Order = -1,
		Far = 90,
		Near = piece.Size + 4,
		Icon = "hand",
		On = function()
			return not self.quiet
		end,
		Press = function(on)
			if on then
				piece:Kick("all", "fat", -0.08)
			end
		end,
		Do = function()
			piece:Touch(self.player, "tap")
			self.since[slot] = self.clock
		end,
	})
end

function Troupe:_add(slot: string, spot: any, piece: any?)
	local new = piece == nil
	piece = piece or Piece.new(self, spot.id, self:Frame(spot))
	self.pieces[slot] = piece
	piece.Slot = slot
	piece.still = self.ctx.Stage.Ground:Add(function(rise, tilt)
		piece:Hop(rise, tilt)
	end)
	self:_touch(slot)
	if self.settled and new then
		self:Pop(piece)
	end
end

-- A new thing is there: it lands, and everybody hears it.
function Troupe:Pop(piece: any)
	piece:Kick("all", "fat", 0.5)
	piece:Kick("all", "up", 1.5)
	piece:Burst("dust", Vector3.new(0, 0.3, 0), { size = piece.Size / 3 })
	piece:Sound("land", 1.2, 0.6)
	piece:Sound("pop", 0.9)
end

function Troupe:Expect(piece: any, spot: any)
	table.insert(self.coming, { piece = piece, spot = spot })
end

function Troupe:Forget(piece: any)
	for index, one in self.coming do
		if one.piece == piece then
			table.remove(self.coming, index)
			return
		end
	end
end

-- The server gave it this slot. The save usually said so first; after a lost answer it may not have.
function Troupe:Arrived(piece: any, slot: string, spot: any)
	for _, one in self.coming do
		if one.piece == piece then
			self:Forget(piece)
			if self.pieces[slot] then
				piece:Destroy()
			else
				self.want[slot] = spot
				self:_add(slot, spot, piece)
			end
			return
		end
	end
end

function Troupe:Planned(): any
	local out = table.clone(self.want)
	for index, one in self.coming do
		out["new" .. index] = one.spot
	end
	return out
end

function Troupe:Sync(placed: any?)
	local want, count = {}, 0
	for slot, spot in placed or {} do
		if count < self.most and Decor.ById[spot.id] then
			want[slot] = spot
			count += 1
		end
	end
	self.want = want
	for slot, piece in table.clone(self.pieces) do
		if self.corner[slot] then
			continue
		end
		local spot = want[slot]
		if not spot or spot.id ~= piece.Id then
			self:_drop(slot)
		elseif not piece.held then
			local cframe = self:Frame(spot)
			if piece.At ~= cframe then
				piece:Move(cframe)
			end
		end
	end
	self.queue = {}
	for slot, spot in want do
		if not self.pieces[slot] then
			local known
			for _, one in self.coming do
				if same(one.spot, spot) then
					known = one.piece
					break
				end
			end
			if known then
				self:Forget(known)
				self:_add(slot, spot, known)
			else
				table.insert(self.queue, slot)
			end
		end
	end
	table.sort(self.queue)
end

-- Those who live on every ranch: Hermann, the chest, the mirror. No Sync touches them, nobody can move them.
function Troupe:Settle()
	for id, spot in Config.CORNER do
		self.corner[id] = true
		self:_add(
			id,
			{ id = id },
			Piece.new(
				self,
				id,
				self.plot * CFrame.new(spot.x, 0, spot.z) * CFrame.Angles(0, math.rad(spot.turn), 0)
			)
		)
	end
end

function Troupe:Quiet(on: boolean)
	self.quiet = on
	if on then
		self.player:Free()
		if self.cast then
			self.cast:Clear()
		end
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- Whoever walks into a thing plays with it.
function Troupe:_walk(at: Vector3)
	for slot, piece in self.pieces do
		local way = (at - piece.At.Position) * Vector3.new(1, 0, 1)
		local far = way.Magnitude
		if self.inside[slot] then
			if far > piece.Size + 4.5 then
				self.inside[slot] = nil
			end
		elseif far < piece.Size + 0.5 and not self.player.ride then
			self.inside[slot] = true
			if self.clock - (self.since[slot] or -99) > AGAIN then
				self.since[slot] = self.clock
				piece:Touch(self.player, "touch")
				return
			end
		end
	end
end

function Troupe:Step(dt: number, beat: number, at: Vector3?)
	self.clock += dt
	self.frame += 1
	self.at = at
	if #self.queue > 0 then
		local slot = table.remove(self.queue, 1)
		if self.want[slot] and not self.pieces[slot] then
			self:_add(slot, self.want[slot])
		end
	elseif not self.settled then
		self.settled = true
	end
	local index = 1
	while index <= #self.timers do
		if self.timers[index].at <= self.clock then
			table.remove(self.timers, index).fn()
		else
			index += 1
		end
	end
	if self.cast then
		self.cast:Step(dt)
	end
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		local me = self.me()
		if me and not self.quiet then
			self:_walk(me)
		end
	end
	table.clear(self.parts)
	table.clear(self.places)
	local turn = 0
	for _, piece in self.pieces do
		turn += 1
		local far = if at then (piece.At.Position - at).Magnitude else math.huge
		piece.owed = (piece.owed or 0) + dt
		if
			far < FULL
			or piece:Playing()
			or piece.all.moved
			or far < HALF and (self.frame + turn) % 3 == 0
		then
			local owed = math.min(piece.owed, 0.1)
			piece.owed = 0
			piece:Step(owed, beat, self.parts, self.places)
		end
	end
	if self.loose then -- the one in the hand of whoever arranges
		self.loose:Step(dt, beat, self.parts, self.places)
	end
	for _, one in self.coming do
		one.piece:Step(dt, beat, self.parts, self.places)
	end
	if #self.parts > 0 then
		workspace:BulkMoveTo(self.parts, self.places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- The seesaw called: everybody goes at once.
function Troupe:Clear()
	self.player:Free()
	if self.cast then
		self.cast:Clear()
	end
end

function Troupe:Destroy()
	self:Clear()
	for slot in table.clone(self.pieces) do
		self:_drop(slot)
	end
	for _, timer in self.timers do
		timer.fn() -- hats come off
	end
	for _, one in self.coming do
		one.piece:Destroy()
	end
	self.timers, self.queue, self.coming = {}, {}, {}
	self.folder:Destroy()
end

return Troupe
