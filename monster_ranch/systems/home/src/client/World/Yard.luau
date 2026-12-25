--[[
	Yard: everything that stands on one ranch, alive and in its size: the own one and those of neighbours. It is also the
	`stage` that the acts of decor play on (decor/shared/World/Piece says what they may ask of it).

		local yard = Yard.new(ctx, site, { own })      site = row of Lands.SITES
		yard:Sync(pieces)                what stands: { [slot] = { recipe, x, z, turn } }. Only differences are touched
		yard:Size(slot, size, was?)      it has another size now: it springs there, and the ground feels it
		yard:Step(dt, beat, at)          at = where the player looks from, in the world
		yard.want[slot]                  { recipe, x, z, turn, size }        yard.pieces[slot]  Piece, when near enough to be built
		yard:Frame(spot) -> CFrame       where it stands in the world
		yard:Fresh(recipe, spot)         a piece of which the server does not know yet -> Piece
		yard:Arrived(piece, slot, spot)  now it does        yard:Forget(piece)   it said no
		yard:Quiet(on)                   while somebody builds nothing plays
		yard:Drawn(slot) -> size         as one sees it; yard.sizes = fn(user, slot) -> size | nil says another one for a while
		yard:Has(at) -> boolean          is that on this ranch, wherever it is just now?      yard:Far(at) -> studs from its middle, flat
		yard:Touchable(slot) -> thing    for a finger (Big:RegisterThings)
		yard:Place(cframe | nil)         the whole ranch stands there now        yard:Act(slot, guest?) -> seconds
		yard:Extra(name, thing | nil)    somebody who is moved in the same step: { Step(self, dt, beat, parts, places) }
		yard:Destroy()

	What is built goes by size: a kitten-sized thing from 60 studs, a hill from anywhere. How many are large is a matter of the
	lights of the home, so a far ranch is a handful of parts. Farther than 310 studs it dozes: a step every half second, with all the time
	in it, unless something there grows, plays or is carried.
]]

local replicated = game:GetService("ReplicatedStorage")
local Big = require(replicated.Content.Big)
local Piece = require(replicated.Systems.Decor.World.Piece)
local Body = require(replicated.Systems.Mount.Config)
local Config = require(replicated.Systems.Home.Config)
local Rules = require(replicated.Systems.Home.Rules)
local Solids = require(replicated.Systems.Mount.Solids)
local Stack = require(replicated.Systems.Home.Stack)
local Things = require(replicated.Systems.Home.Things)

local Me = require(script.Parent.Me)
local Rows = require(script.Parent.Rows)
local Towers = require(script.Parent.Towers)

local Yard = {}
Yard.__index = Yard

local SHOW = { 70, 170, 620, 4000 } -- studs, by size
local OWN = { 150, 320, 620, 4000 } -- of her own ranch: all of it, from its far edge as well
local LEAVE = 1.18 -- so much further it goes away again
local WAVE = { long = 1.5, wait = 1.2 } -- seconds: of a mood over the ranch; so long its sizes may take to arrive
local FULL, HALF = 50, 150 -- studs beyond its rim: every frame, every third frame; further only what is in the middle of something
local AWAY = 310 -- studs from its middle: nothing small is drawn any more, so it is asked twice a second how things are, no more
local DOZE = 0.5
local TOY = 1400 -- studs: from further away one sees the houses that are hills, and no toys
local HEAR = 130
local LOOK = 0.1
local REST = 1 -- seconds without a step, and he lies: a ranch like any other, only in another land
local AGAIN = 4 -- seconds before the same thing answers the same feet
local GOLD = Color3.fromRGB(255, 241, 190)

function Yard.new(ctx: any, site: any, options: any?)
	local o = options or {}
	local folder = Instance.new("Folder")
	folder.Name = if o.own then "Home" else "HomeOf"
	folder.Parent = workspace
	local self = setmetatable({
		ctx = ctx,
		site = site,
		own = o.own == true,
		plot = Rules.frame(site),
		walks = false, -- the ground under it moves just now
		deck = nil, -- the name of that ground, as long as it is away from its hill, walking or lying somewhere else
		moved = 0,
		folder = folder,
		want = {},
		spots = {}, -- who stands where on the lawn: Room
		pieces = {},
		coming = {},
		timers = {},
		inside = {},
		since = {},
		walls = {}, -- [slot] = { from, to, t }: what grows takes its walls with it
		touches = {},
		extras = {},
		parts = {},
		places = {},
		clock = 0,
		look = 0,
		frame = 0,
		dozed = 0, -- seconds that are still owed to it
		quiet = false,
		rests = false, -- of somebody else, who has the hammer out or a night on: nothing here plays with guests
		settled = false,
	}, Yard)
	self:_stage()
	self.player = Me.new(self)
	self.towers = Towers.new(ctx, self)
	return self
end

-- ─── The stage ───────────────────────────────────────────────────────────────────────

local function root(self: any): any
	local character = self.ctx.Player.Character
	return character and character.PrimaryPart
end

function Yard:_stage()
	local ctx = self.ctx
	function self.act(id: string): any
		local row = Rows.get(id)
		return row and row.act
	end
	function self.away(): boolean
		local Mount = ctx:Get("Mount")
		local why = Mount and Mount:Busy()
		return ctx.UI.Hud.Now() ~= "ranch" or (why ~= nil and why ~= "home")
	end
	function self.posing(): boolean -- she only takes a picture: she is still where she was
		local Mount = ctx:Get("Mount")
		return Mount ~= nil and Mount:Busy() == "photo"
	end
	function self.me(): Vector3?
		local body = root(self)
		return if body and not self.away() then body.Position else nil
	end
	function self.much(): number
		return if ctx.Prefs.Motion() then 1 else 0.3
	end
	function self.near(piece: any): boolean
		return self.at ~= nil and (piece.At.Position - self.at).Magnitude < HEAR + piece.Size * piece.Scale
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
		for _, extra in self.extras do
			if extra.Played then
				extra:Played(piece, how)
			end
		end
	end
	-- Whoever is at home and free: those who work or visit there say so (Extra with Near and Take).
	function self.gather(piece: any, far: number, seconds: number, fn: (any, number) -> ()): number
		local count = 0
		for _, extra in self.extras do
			if extra.Near and not self.quiet then
				for _, who in extra:Near(piece.At.Position, far, 6 - count) do
					local guest = extra:Take(who, seconds)
					if guest then
						count += 1
						guest.piece = piece
						fn(guest, count)
					end
				end
			end
		end
		return count
	end
	function self.star(piece: any, far: number): Vector3?
		local me = self.me()
		return if me and (me - piece.At.Position).Magnitude < far then me else nil
	end
	function self.time(): any
		return os.date("*t")
	end
end

function Yard:_tall(): (number, number)
	local Mount = self.ctx:Get("Mount")
	local size = if Mount then Mount:Size() else 0
	return if size > 0 then Big.SIZES[size + 1].studs else 5, size
end

-- ─── What stands ─────────────────────────────────────────────────────────────────────

function Yard:Frame(spot: any): CFrame
	local turn = CFrame.Angles(0, math.rad(spot.turn * 45), 0)
	local carrier = spot.on and self.want[spot.on]
	if carrier then
		-- On or in another: wherever that is drawn just now, growing, hopping or in a hand.
		local piece = self.pieces[spot.on]
		if piece and (spot.at or "top") == "top" then
			local x, y, z = Stack.hold(spot, carrier, 1)
			local foot, bend = piece:Carry(x, y, z), self.bends[spot.on]
			if bend then -- the tower sways (Towers)
				foot *= CFrame.fromAxisAngle(foot:VectorToObjectSpace(bend.axis), bend.angle)
			end
			return foot * turn
		end
		local scale = if piece
			then piece.Scale
			else Things.scale(Things.get(carrier.recipe) :: any, carrier.size)
		local x, y, z = Stack.hold(spot, carrier, scale)
		return (if piece then piece.At else self:Frame(carrier)) * CFrame.new(x, y, z) * turn
	end
	if self.walks then
		return self.plot * CFrame.new(spot.x, 0, spot.z) * turn
	end
	local at = self.plot * CFrame.new(spot.x, 0, spot.z)
	local Land = self.ctx:Get("Land")
	local y = if Land then Land:Height(at.X, at.Z) else 0
	return at * turn + Vector3.new(0, y - at.Y, 0)
end

-- In a closed house: nobody sees it, so it is not there.
function Yard:_hidden(spot: any): boolean
	for _ = 1, 40 do
		local carrier = spot.on and self.want[spot.on]
		if not carrier then
			return false
		elseif (spot.at or "top") ~= "top" and self.open ~= spot.on then
			return true
		end
		spot = carrier
	end
	return true
end

function Yard:_sizeOf(slot: string, recipe: string): number
	local thing = Things.get(recipe) :: any
	local system = self.ctx:Get("Big")
	if not system or not self.user then
		return thing.natural
	end
	return system:Size(Rules.key(self.user, slot), thing.natural)
end

function Yard:Sync(pieces: any?)
	local want = {}
	for slot, spot in pieces or {} do
		-- No recipe: an answer got lost and only its size has come; the rest is on its way (core Store).
		if spot.recipe and Rows.get(spot.recipe) then
			want[slot] = {
				recipe = spot.recipe,
				x = spot.x,
				z = spot.z,
				turn = spot.turn,
				by = spot.by,
				on = spot.on,
				at = spot.at,
				n = spot.n,
				size = self:_sizeOf(slot, spot.recipe),
			}
		end
	end
	for slot, piece in table.clone(self.pieces) do
		local spot = want[slot]
		if not spot or spot.recipe ~= piece.Id then
			self:_drop(slot, spot == nil)
		elseif piece.held then
			-- It is in a hand, which holds this very spot: where it stands the hand knows better, its size the server.
			local mine = self.want[slot]
			want[slot], mine.by = mine, spot.by
			if spot.size ~= mine.size then
				local was = mine.size
				mine.size = spot.size
				self:_grow(piece, mine, was)
			end
		else
			local cframe = self:Frame(spot)
			if piece.At ~= cframe then
				piece:Move(cframe)
			end
			if spot.size ~= self.want[slot].size then
				self:_grow(piece, spot, self.want[slot].size)
			end
		end
	end
	self.want = want
	for slot, piece in table.clone(self.pieces) do
		if not piece.held and self:_hidden(want[slot]) then
			self:_drop(slot)
		end
	end
	self.look = 0
end

function Yard:_drop(slot: string, seen: boolean?)
	local piece = self.pieces[slot]
	if not piece then
		return
	end
	self.pieces[slot], self.touches[slot] = nil, nil
	self.inside[slot], self.since[slot] = nil, nil
	if self.room then
		self.room:Let(piece)
	end
	if self.extras.glass then
		self.extras.glass:Let(piece)
	end
	if self.player.piece == piece then
		self.player:Free()
		self.player.piece = nil
	end
	if seen and self.settled then
		piece:Burst("smoke", nil, { size = piece.Size / 3 })
	end
	self:_solid(slot, nil)
	self.walls[slot] = nil
	piece.still()
	piece:Destroy()
end

-- What one can stand on and bump into is told to whoever moves the bodies.
function Yard:_solid(slot: string, piece: any?)
	local Mount = self.ctx:Get("Mount")
	local solids = Mount and Mount.Solids and Mount:Solids()
	if not solids then
		return
	end
	if piece then
		piece.put = self:_local(piece.At)
	end
	local key = "home" .. (self.user or 0) .. slot
	local thing = piece and Things.get(piece.Id) :: any
	if not thing then
		solids:Drop(key)
		if self.deck then
			Mount:Solid(key, nil, nil, nil, nil, self.deck)
		end
		return
	end
	-- Toys are walked into: their acts carry the player. Things of the lands and workplaces are as solid as out there.
	local recipe = if thing.kind == "land"
		then piece.Id
		elseif
			thing.kind == "work" or thing.kind == "grown"
		then piece.Row.parts[1].recipe -- of the grown those mount has a shape for
		else nil
	local shape = recipe and Solids.Shape(recipe)
	if shape then
		local wall = self.walls[slot]
		local scale = if wall then wall.now else piece.grown.Goal
		local put = piece.put
		local at, _, yaw = put.Position, put:ToOrientation()
		local y = at.Y + (thing.lift + shape.foot) * scale
		if self.deck then -- in the numbers of the back that carries it
			local there = CFrame.new(at.X, y, at.Z) * CFrame.Angles(0, yaw, 0)
			Mount:Solid(key, recipe, there, scale, piece.order[1].thing, self.deck)
			return
		end
		-- The key: nobody shrinks what somebody else stands on (mount asks for it).
		-- The root: the camera may see through it.
		local tag = {
			home = self.user,
			key = Rules.key(self.user or 0, slot),
			root = piece.order[1] and piece.order[1].thing,
		}
		solids:Set(key, recipe, at.X, y, at.Z, yaw, scale, tag)
	end
end

function Yard:_make(recipe: string, spot: any, size: number): any
	local thing = Things.get(recipe) :: any
	local row = Rows.get(recipe)
	return Piece.new(self, recipe, self:Frame(spot), {
		row = row,
		act = row.act,
		scale = Things.scale(thing, size),
	})
end

function Yard:_add(slot: string, spot: any, piece: any?)
	local new = piece == nil
	local size = self:Drawn(slot)
	local it = piece or self:_make(spot.recipe, spot, size)
	it.drawn = if new and size ~= spot.size then size else nil
	self.pieces[slot] = it
	it.Slot = slot
	it.still = self.ctx.Stage.Ground:Add(function(rise, tilt)
		local now = self.want[slot]
		if not (now and now.on) then -- what is carried hops with its carrier
			it:Hop(rise, tilt)
		end
	end)
	self:_solid(slot, it)
	if self.settled and new and spot.fresh then
		self:Pop(it, slot)
	end
	spot.fresh = nil
end

function Yard:Pop(piece: any, slot: string?)
	piece:Kick("all", "fat", 0.5)
	piece:Kick("all", "up", piece.Size * 0.3)
	piece:Burst("dust", Vector3.new(0, 0.3, 0), { size = piece.Size / 3 })
	local spot = slot and self.want[slot]
	self.ctx.Stage.Sound:Play(
		"home.place",
		{ body = if spot then spot.size or 0 else 0, at = piece.At.Position }
	)
end

-- ─── Sizes ───────────────────────────────────────────────────────────────────────────

-- For the next moment sizes change in a wave from the gate to the far edge, like an organ: a mood.
function Yard:Wave()
	self.wave = self.clock
end

function Yard:_grow(piece: any, spot: any, was: number)
	if self.wave and self.clock < self.wave + WAVE.wait and not piece.held then
		local gate = Config.GATE
		local slot, share = piece.Slot, math.clamp((gate.z - spot.z) / (2 * gate.z), 0, 1)
		table.insert(self.timers, {
			at = math.max(self.clock, self.wave + WAVE.long * share),
			fn = function()
				local now = self.want[slot]
				if now and self.pieces[slot] == piece and not piece.gone then
					self:_pop(piece, now, was)
				end
			end,
		})
		return
	end
	self:_pop(piece, spot, was)
end

function Yard:_pop(piece: any, spot: any, was: number)
	local size = spot.size
	local thing, before = Things.get(spot.recipe) :: any, piece.grown.Goal
	piece:Resize(Things.scale(thing, size))
	self.walls[piece.Slot] = { from = before, to = piece.grown.Goal, now = before, t = 0 }
	self:_aside(piece, thing, was, size)
	local ctx, at = self.ctx, piece.At.Position
	ctx.Stage.Sound:Play("size", { body = size, was = was, at = at })
	local studs = Big.SIZES[size + 1].studs
	ctx.Stage.Fx:Burst("dust", at + Vector3.new(0, 0.4, 0), { size = math.max(1, studs / 7) })
	if size > was then
		if size >= 2 then
			ctx.Stage.Ground:Jolt(at, (size - 1) / 2)
			ctx.Stage.Camera:Shake(0.12 * size, at)
		end
	end
end

-- The walls grow as fast as those of the things out there.
function Yard:_walls(dt: number)
	for slot, wall in self.walls do
		local piece = self.pieces[slot]
		wall.t += dt
		local share = math.min(1, wall.t / Body.CHANGE)
		wall.now = wall.from + (wall.to - wall.from) * (1 - (1 - share) ^ 3)
		if piece then
			self:_solid(slot, piece)
		end
		if share >= 1 or not piece then
			self.walls[slot] = nil
		end
	end
end

-- Nobody is swallowed: who stands where it grows is thrown up and out, softly; who stands on it goes up like in an elevator, and when
-- it shrinks it leaves from under her. The same throws as from the things out there.
function Yard:_aside(piece: any, thing: any, was: number, size: number)
	local Mount = self.ctx:Get("Mount")
	if not Mount or not root(self) or self.away() then
		return
	end
	local at = Mount:Place().Position
	local way = (at - piece.At.Position) * Vector3.new(1, 0, 1)
	local before, wide = Things.wide(thing, was), Things.wide(thing, size)
	local high = at.Y - piece.At.Position.Y
	local tall = thing.height * Things.scale(thing, was)
	if way.Magnitude < before and high > tall * 0.4 and high < tall * 1.2 + 1 then
		Mount:Fling(Body.FLING * (if size > was then (size - was) * 0.8 else was - size))
	elseif size > was and way.Magnitude < wide + 2 and high < tall + 4 then
		local out = if way.Magnitude > 0.3 then way.Unit else piece.At.LookVector * -1
		out *= math.min(90, (wide + 3 - way.Magnitude) * 2.4 + 10)
		Mount:Fling(55, out.X, out.Z)
	end
end

-- How large it is drawn just now: its own size, or what somebody else says for a while (a night, a row that falls).
function Yard:Drawn(slot: string): number
	local spot = self.want[slot]
	local size = spot.size
	if self.sizes then
		local other = self.sizes(self.user, slot)
		size = if other then math.clamp(other, 0, 3) else size
	end
	return size
end

function Yard:_draw()
	for slot, piece in self.pieces do
		local spot = self.want[slot]
		local size = self:Drawn(slot)
		if size ~= (piece.drawn or spot.size) then
			local was = piece.drawn or spot.size
			piece.drawn = if size ~= spot.size then size else nil
			self:_grow(piece, { recipe = spot.recipe, size = size }, was)
		end
	end
end

-- The whole ranch stands somewhere else for this frame: the giant below it walks, or lies in another land. nil = back on its hill. Its
-- solids lie still in the numbers of the ranch then: Mount:Frames("h_<user>_0") is who moves them.
function Yard:Place(cframe: CFrame?)
	local walks = cframe ~= nil and cframe ~= self.plot
	if walks then
		self.moved = self.clock
	elseif
		cframe == nil and self.deck == nil
		or cframe ~= nil and (not self.walks or self.clock - self.moved < REST)
	then
		return
	end
	local begins, before = walks ~= self.walks or (cframe ~= nil) ~= (self.deck ~= nil), self.plot
	if begins then
		for slot in self.pieces do
			self:_solid(slot, nil)
		end
	end
	self.walks = walks
	self.deck = if cframe then Rules.key(self.user or 0, "p0") else nil
	self.plot = cframe or Rules.frame(self.site)
	local done = {}
	local function move(slot: string)
		if done[slot] then
			return
		end
		done[slot] = true
		local spot, piece = self.want[slot], self.pieces[slot]
		if spot.on and self.want[spot.on] then
			move(spot.on) -- what carries it first
		end
		if piece and not piece.held then
			piece:Move(self:Frame(spot))
			if begins then
				self:_solid(slot, piece)
			end
		end
	end
	for slot in self.want do
		move(slot)
	end
	for _, extra in self.extras do
		if extra.Moved then
			extra:Moved(begins, before)
		end
	end
end

function Yard:_local(cframe: CFrame): CFrame
	return if self.deck then self.plot:ToObjectSpace(cframe) else cframe
end

-- How high the lawn is in the middle, in the numbers of the ranch.
function Yard:Ground(): number
	local Land = self.ctx:Get("Land")
	return if Land and not self.walks then Land:Height(self.plot.X, self.plot.Z) - self.plot.Y else 0
end

function Yard:Far(at: Vector3): number
	return ((self.plot.Position - at) * Vector3.new(1, 0, 1)).Magnitude
end

function Yard:Has(at: Vector3): boolean
	return self:Far(at) < Config.FENCE and not (self.walks and at.Y < self.plot.Y - Config.UNDER)
end

-- What a finger finds: the same slider as out there (big). The lights are those of the home.
-- What one can live in and has made oneself becomes a house with one tap, as soon as the lights of the home reach.
local LIVED = { made_cake = true, made_pumpkin = true }
function Yard:_blow(slot: string, thing: any): boolean
	local spot, system = self.want[slot], self.ctx:Get("Big")
	if not self.own or not LIVED[spot.recipe] or spot.size >= 2 or spot.on or not system then
		return false
	elseif (self.ctx.Store:Get("session.Home.free") or 0) < Rules.need(thing.natural, spot.size, 2) then
		return false
	end
	system:Wish(Rules.key(self.user, slot), 2)
	return true
end

function Yard:Touchable(slot: string): any
	local spot, piece = self.want[slot], self.pieces[slot]
	local thing = spot and Things.get(spot.recipe)
	if not piece or not thing or thing.kind == "work" or not self.user then
		return nil
	end
	local found = self.touches[slot]
	if not found or found.piece ~= piece then
		found = {
			piece = piece,
			key = Rules.key(self.user, slot),
			purse = "home",
			root = function()
				return if piece.gone then nil else piece.order[1].thing
			end,
			nod = function(how: string, much: number?)
				if piece.gone then
					return
				elseif how == "no" then
					piece:Kick("all", "roll", 6)
				elseif how == "hold" then
					piece:Kick("all", "fat", 0.12)
				elseif how == "soon" then
					piece:Kick("all", "roll", 1 + 2 * (much or 0))
				else
					piece:Kick("all", "up", piece.Size * 0.15)
				end
			end,
		}
		-- A tap plays with it, from afar as well: then it plays alone.
		found.tap = function()
			if self.rests or self:_blow(slot, thing) then
				return
			elseif not piece.gone and piece.busy <= piece.clock then
				self:Act(slot)
			end
		end
		self.touches[slot] = found
	end
	found.rim = self.may == true -- elsewhere a finger that slides looks around, and only one that rests asks
	found.natural = thing.natural
	found.tall = thing.height * piece.Scale
	found.wide = thing.radius * piece.Scale
	found.at = piece.At.Position + Vector3.new(0, found.tall / 2, 0)
	return found
end

function Yard:Size(slot: string, size: number)
	local spot = self.want[slot]
	if not spot or spot.size == size then
		return
	end
	local was, piece = spot.size, self.pieces[slot]
	spot.size = size
	if piece and not piece.drawn then
		self:_grow(piece, spot, was)
	end
	self.look = 0
end

-- ─── New ones ────────────────────────────────────────────────────────────────────────

function Yard:Fresh(recipe: string, spot: any): any
	local piece = self:_make(recipe, spot, spot.size)
	self.coming[piece] = spot
	self:Pop(piece)
	return piece
end

function Yard:Forget(piece: any)
	if self.coming[piece] then
		self.coming[piece] = nil
		if self.player.piece == piece then
			self.player:Free()
			self.player.piece = nil
		end
		piece:Burst("smoke", nil, { size = piece.Size / 3 })
		piece:Destroy()
	end
end

function Yard:Arrived(piece: any, slot: string, spot: any)
	if not self.coming[piece] then
		return
	end
	self.coming[piece] = nil
	if self.pieces[slot] then
		self:_drop(slot) -- the save said so first
	end
	self.want[slot] = spot
	self:_add(slot, spot, piece)
	local size = self:_sizeOf(slot, spot.recipe)
	if size ~= spot.size then
		self:Size(slot, size)
	end
end

-- What stands there and what is on its way, for the rules.
function Yard:Planned(): any
	local out = table.clone(self.want)
	local n = 0
	for _, spot in self.coming do
		n += 1
		out["new" .. n] = spot
	end
	return out
end

function Yard:Quiet(on: boolean)
	self.quiet = on
	if on then
		self.player:Free()
	end
end

-- It does its act, and nobody is thrown by it unless a guest is given.
local nobody = setmetatable({ Kind = "nobody", tall = 8, Studs = 8, close = true }, {
	__index = function()
		return function() end
	end,
})

function Yard:Act(slot: string, guest: any?): number
	local piece = self.pieces[slot]
	if not piece then
		return 0
	end
	local who = guest or table.clone(nobody)
	if not guest then
		setmetatable(who, getmetatable(nobody :: any))
	end
	piece:Touch(who, "touch")
	return math.max(0.3, piece.busy - piece.clock)
end

function Yard:Extra(name: string, extra: any?)
	self.extras[name] = extra
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- Whoever walks into a thing plays with it. A house on a mushroom of a kitten is a giant to it.
function Yard:_walk(at: Vector3)
	local tall, size = self:_tall()
	for slot, piece in self.pieces do
		local foot = piece.At.Position.Y
		local way = (at - piece.At.Position) * Vector3.new(1, 0, 1)
		if at.Y < foot - 1 or at.Y > foot + piece.Row.size * piece.Scale * 2 + tall + 6 then
			continue -- under a tower, or high over it
		end
		local far, rim = way.Magnitude, piece.Size * piece.Scale + tall * 0.25
		if self.inside[slot] then
			if far > rim + 4 then
				self.inside[slot] = nil
			end
		elseif far < rim + 0.5 and not self.player.ride then
			self.inside[slot] = true
			if self.clock - (self.since[slot] or -99) > AGAIN then
				self.since[slot] = self.clock
				self.player.tall = tall
				piece:Touch(self.player, if size - self.want[slot].size >= 2 then "giant" else "touch")
				return
			end
		end
	end
end

-- One thing a frame is built, the one that is most to be seen; what is far goes.
function Yard:_choose(at: Vector3)
	local best, first = 1, nil
	for slot, spot in self.want do
		local piece = self.pieces[slot]
		if not piece and self:_hidden(spot) then
			continue
		end
		local base = if spot.on then self.want[(Stack.root(self.want, slot))] else spot
		local there = (self.plot * Vector3.new(base.x, 0, base.z) - at) * Vector3.new(1, 0, 1)
		local seen = SHOW[spot.size + 1]
		if seen > TOY and not self.own and (Things.get(spot.recipe) :: any).kind ~= "land" then
			seen = TOY
		elseif self.own then
			seen = math.max(seen, OWN[spot.size + 1]) -- she grows and steps back: what is hers stays
		end
		local share = there.Magnitude / seen
		if piece then
			if share > LEAVE and not piece.held and not piece:Playing() then
				self:_drop(slot)
			end
		elseif share < best then
			best, first = share, slot
		end
	end
	if first then
		self:_add(first, self.want[first])
	end
	return first ~= nil
end

-- Does what carries this one move just now?
function Yard:_stirs(slot: string): boolean
	local piece = self.pieces[slot]
	return self.bends[slot] ~= nil
		or piece ~= nil
			and (piece.held or piece.growing or piece.all.moved or piece.all.awake or piece:Playing())
end

-- Nobody is near and nothing is in the middle of something: two looks a second are enough (previews/reports/frame.md 4).
function Yard:_dozes(at: Vector3?): boolean
	if
		not at
		or self:Far(at) < AWAY
		or self.walks
		or self.open ~= nil
		or next(self.coming)
		or next(self.walls)
	then
		return false
	end
	for _, piece in self.pieces do
		if piece.held or piece.growing or piece.all.moved or piece:Playing() then
			return false
		end
	end
	return true
end

function Yard:Step(real: number, beat: number, at: Vector3?)
	local dt = real + self.dozed
	if self:_dozes(at) and dt < DOZE then
		self.dozed = dt
		return
	end
	self.dozed = 0
	self.clock += dt
	self.frame += 1
	self.at = at
	local index = 1
	while index <= #self.timers do
		if self.timers[index].at <= self.clock then
			table.remove(self.timers, index).fn()
		else
			index += 1
		end
	end
	self.look -= dt
	if self.look <= 0 and at then
		if not self:_choose(at) then
			self.look, self.settled = LOOK, true
		end
		self:_draw()
		local me = self.me()
		if me and not self.quiet and not self.rests then
			self:_walk(me)
		end
	end
	self:_walls(dt)
	self.towers:Step(dt, beat)
	-- On a weak phone what only stands there takes turns: a third of it in each frame.
	local full = if self.ctx.Prefs.Quality() <= 1 then 0 else FULL
	local turn = 0
	for slot, piece in self.pieces do
		local spot = self.want[slot]
		turn += 1
		if
			spot.on
			and not piece.held
			and (full > 0 or (self.frame + turn) % 3 == 0 or self:_stirs(spot.on))
		then
			local cframe = self:Frame(spot)
			if
				(cframe.Position - piece.At.Position).Magnitude > 0.004
				or cframe.LookVector:Dot(piece.At.LookVector) < 0.99999
			then
				piece:Move(cframe)
			end
		end
		if
			piece.put
			and not piece.held
			and not self.loose[slot]
			and (piece.put.Position - self:_local(piece.At).Position).Magnitude > 0.3
		then
			self:_solid(slot, piece) -- one stands on it where it is now
		end
	end
	table.clear(self.parts)
	table.clear(self.places)
	turn = 0
	for _, piece in self.pieces do
		turn += 1
		local far = if at then (piece.At.Position - at).Magnitude - piece.Size * piece.Scale else math.huge
		piece.owed = (piece.owed or 0) + dt
		if
			far < full
			or piece.held
			or piece:Playing()
			or piece.all.moved
			or far < HALF and (self.frame + turn) % 3 == 0
		then
			local owed = math.min(piece.owed, 0.1)
			piece.owed = 0
			piece:Step(owed, beat, self.parts, self.places)
		end
	end
	for piece in self.coming do
		piece:Step(dt, beat, self.parts, self.places)
	end
	for _, extra in self.extras do
		if extra.Step then
			extra:Step(dt, beat, self.parts, self.places)
		end
	end
	if #self.parts > 0 then
		workspace:BulkMoveTo(self.parts, self.places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Yard:Destroy()
	self.player:Free()
	for slot in table.clone(self.pieces) do
		self:_drop(slot)
	end
	for _, timer in self.timers do
		timer.fn() -- hats come off
	end
	for piece in self.coming do
		piece:Destroy()
	end
	for _, extra in self.extras do
		if extra.Destroy then
			extra:Destroy()
		end
	end
	self.timers, self.coming, self.extras = {}, {}, {}
	self.folder:Destroy()
end

Yard.FENCE = Config.FENCE

-- A place on the lawn for somebody: `at`, or the nearest spot where nobody stands or is on the way to. It stays theirs until they
-- ask for another one or are Gone.
function Yard:Room(who: string, at: Vector3, studs: number): Vector3
	local mine = self.spots[who]
	local r = studs * 0.42
	if mine and mine.at == at and mine[3] == r then
		return Vector3.new(mine[1], at.Y, mine[2])
	end
	local x, z = Rules.room(self.spots, who, at.X, at.Z, r)
	-- selene: allow(mixed_table)
	self.spots[who] = { x, z, r, at = at }
	return Vector3.new(x, at.Y, z)
end

function Yard:Gone(who: string)
	self.spots[who] = nil
end

return Yard
