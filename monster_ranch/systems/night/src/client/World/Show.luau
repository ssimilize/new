--[[
	Show: one night over one ranch, as one sees it from in there and from the next hill: the quilt of dark, the ways, the bell, what the giant
	lends, who comes, whose light flies where. It decides nothing: it draws what `Look` has said, then what each News says.

		local show = Show.new(ctx, row, seen)         row = global.Night.open[..], seen = the answer to Look
		show:News(news)      show:Crowd(list)         as they arrive
		show:Step(dt, me)                              me = where I am
		show:Dawn(won)                                 they all go home, the light comes back
		show.things[id] = { size, lights, coming, awake, by, hot, ready, act, natural, cap, x, z, recipe }
		show.hands[user] = lights                      show.asks = { sizes } | false      show.t = its clock
		show:Where(id) -> Vector3, radius, tall        show:Size(slot) -> size | nil        show:Nearest(x, z, reach) -> who | nil
		show:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local HomeRules = require(ReplicatedStorage.Systems.Home.Rules)
local Rules = require(ReplicatedStorage.Systems.Night.Rules)
local HomeThings = require(ReplicatedStorage.Systems.Home.Things)
local Piece = require(ReplicatedStorage.Systems.Decor.World.Piece)
local Table = require(ReplicatedStorage.Content.Big)
local Head = require(script.Parent.Head)

local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, exp, max, min, rad = math.sin, math.exp, math.max, math.min, math.rad
local rgb = Color3.fromRGB
local QUILT, GOLD, CREAM = rgb(34, 22, 74), rgb(255, 203, 74), rgb(255, 240, 210)
local STITCH = 4.2 -- studs from one stitch of a way to the next
local IN = 78 -- studs: so near the quilt is over me as well
local HILL = 120 -- so far they roll

local Show = {}
Show.__index = Show

local function part(parent: Instance, colour: Color3, size: Vector3, at: CFrame, shape: string?): Part
	local it = Instance.new("Part")
	it.Anchored, it.CanCollide, it.CanTouch, it.CanQuery, it.CastShadow = true, false, false, false, false
	it.Material, it.Color, it.Size, it.CFrame = Enum.Material.SmoothPlastic, colour, size, at
	if shape then
		it.Shape = (Enum.PartType :: any)[shape]
	end
	it.Parent = parent
	return it
end

function Show.new(ctx: any, row: any, seen: any): any
	local folder = Instance.new("Folder")
	folder.Name = "Night"
	folder.Parent = Workspace
	local self: any = setmetatable({
		ctx = ctx,
		row = row,
		user = row.user,
		folder = folder,
		frame = HomeRules.frame(row),
		bell = seen.bell,
		gates = seen.gates,
		ways = seen.ways,
		things = seen.things,
		hands = {},
		asks = seen.ask,
		t = seen.t,
		clock = 0,
		heads = {},
		lent = {},
		rings = {},
		kit = {},
		stitches = {},
		swing = 0,
		called = 0,
		acted = {},
	}, Show)
	for user, lights in seen.hands do
		self.hands[tonumber(string.sub(user, 2)) :: number] = lights
	end
	self:_ground()
	if seen.ask then
		-- She comes while it stands there and asks: it is there already, without a sound.
		self.machine = self:_put("night/machine", self:Machine(), 0, 1.15)
	end
	for _, one in seen.crowd do
		self:_come(one)
		self.heads[one.who]:Goal(
			self:World(one.x, one.z).X,
			self:World(one.x, one.z).Z,
			{ size = one.size, sack = 0 }
		)
	end
	return self
end

-- ─── Where things are ────────────────────────────────────────────────────────────────

function Show:World(x: number, z: number, up: number?): Vector3
	local at = self.frame:PointToWorldSpace(V(x, 0, z))
	return V(at.X, self.ctx:Get("Land"):Floor(at.X, at.Z) + (up or 0), at.Z)
end

function Show:Where(id: string): (Vector3, number, number)
	local thing = self.things[id]
	local lent = self.lent[id]
	local recipe = thing.recipe
	local yard = self.ctx:Get("Home"):Yard(self.user)
	if not lent and yard then
		recipe = yard.want[id] and yard.want[id].recipe
	end
	local row = recipe and HomeThings.get(recipe)
	if not row then
		return self:World(thing.x, thing.z), 3, 4
	end
	local scale = HomeThings.scale(row, thing.size)
	return self:World(thing.x, thing.z), row.radius * scale, row.height * scale
end

function Show:Size(slot: string): number?
	local thing = self.things[slot]
	return thing and not thing.recipe and thing.size or nil
end

function Show:Nearest(x: number, z: number, reach: number): number?
	local best, far = nil, math.huge
	for who, head in self.heads do
		if not head.rolls then
			local at = head:At()
			local d = math.sqrt((at.X - x) ^ 2 + (at.Z - z) ^ 2) - head.size * 2
			if d < reach and d < far then
				best, far = who, d
			end
		end
	end
	return best
end

function Show:Machine(): Vector3
	local gate = self.gates[1]
	return self:World(gate.x + Rules.MACHINE.x, gate.z + Rules.MACHINE.z)
end

-- ─── What stands there for one night ─────────────────────────────────────────────────

function Show:_put(name: string, at: Vector3, yaw: number, scale: number?): any
	local thing = self.ctx.World.Kit:Put(name, CF(at) * A(0, yaw, 0), { parent = self.folder, scale = scale })
	table.insert(self.kit, thing)
	return thing
end

function Show:_ground()
	local ctx, turn = self.ctx, select(2, self.frame:ToOrientation())
	self.bellAt = CF(self:World(self.bell.x, self.bell.z)) * A(0, turn, 0)
	self.bellThing = self:_put("night/bell", self.bellAt.Position, turn)
	for _, gate in self.gates do
		-- They look to the middle.
		self:_put("night/gap", self:World(gate.x, gate.z), turn + math.atan2(-gate.x, -gate.z), 1.2)
	end
	-- A way is a row of fat stitches in the grass; a light runs along them to the bell.
	for index, way in self.ways do
		local points, rest = way.small, 0
		local count = 0
		for i = 2, #points do
			local a, b = points[i - 1], points[i]
			local dx, dz = b[1] - a[1], b[2] - a[2] -- { x, z, studs to go } (shared/Yard)
			local long = math.sqrt(dx * dx + dz * dz)
			while rest < long do
				local x, z = a[1] + dx * rest / long, a[2] + dz * rest / long
				local at = self:World(x, z, 0.12)
				local ahead = self:World(x + dx / long, z + dz / long, 0.12)
				count += 1
				table.insert(self.stitches, {
					way = index,
					n = count,
					part = part(self.folder, CREAM, V(0.9, 0.35, 2.3), CF(at, ahead)),
				})
				rest += STITCH
			end
			rest -= long
		end
	end
	self.quilt = part(self.folder, QUILT, V(1, 1, 1) * 178, CF(self:World(0, 0, -24)), "Ball")
	self.quilt.Transparency = 1
	-- What the giant lends lay under his belly all day.
	local yard = ctx:Get("Home"):Yard(self.user)
	for id, thing in self.things do
		if thing.recipe and yard then
			self:_lend(id, thing, yard)
		end
	end
end

function Show:_lend(id: string, thing: any, yard: any)
	local row = HomeThings.get(thing.recipe)
	if not row then
		return
	end
	local at = self:World(thing.x, thing.z)
	local piece = Piece.new(
		yard,
		thing.recipe,
		CF(at) * self.frame.Rotation,
		{ scale = HomeThings.scale(row, thing.size) }
	)
	self.lent[id] = { piece = piece, size = thing.size, row = row }
	piece:Kick("all", "up", 5)
	piece:Burst("dust", Vector3.zero, { size = 1.5 })
end

-- ─── Who comes ───────────────────────────────────────────────────────────────────────

function Show:_come(news: any)
	local ctx = self.ctx
	if self.heads[news.who] then
		self.heads[news.who]:Destroy()
	end
	self.heads[news.who] = Head.new(ctx, ctx:Get("Folk"), self.folder, news.kind, {
		size = news.size,
		trick = news.trick,
		ground = function(x, z)
			return ctx:Get("Land"):Floor(x, z)
		end,
	})
end

function Show:Crowd(list: { any })
	for _, one in list do
		local head = self.heads[one.who]
		if head and not head.rolls then
			local at = self:World(one.x, one.z)
			head:Goal(at.X, at.Z, one)
		end
	end
end

-- Down the hill: away from the bell, out through the hedge.
function Show:_roll(who: number)
	local head = self.heads[who]
	if not head then
		return
	end
	local at = head:At()
	local out = (at - self.frame.Position) * V(1, 0, 1)
	out = if out.Magnitude < 2 then self.frame.LookVector * -1 else out.Unit
	head:Roll(self.frame.Position + out * (HILL + (who % 5) * 6))
end

-- ─── What has happened ───────────────────────────────────────────────────────────────

function Show:_user(user: number?): any
	return user or self.user
end

function Show:_act(id: string)
	local lent = self.lent[id]
	if lent then
		local yard = self.ctx:Get("Home"):Yard(self.user)
		if yard and lent.piece.busy <= lent.piece.clock then
			yard.pieces[id] = lent.piece -- it acts as one of the ranch
			yard:Act(id)
			yard.pieces[id] = nil
		end
	else
		self.ctx:Get("Home"):Act(self.user, id)
	end
end

local ONE: { [string]: (any, any) -> () } = {}

function ONE.come(self, news)
	self:_come(news)
end

function ONE.laugh(self, news)
	local head = self.heads[news.who]
	if head then
		head:Do("laugh", if news.double then 1.8 else 1.2)
		local at, tall = head:At()
		self.ctx.Stage.Sound:Play("giggle", { at = at, pitch = 1.3 / head.size ^ 0.45 })
		if news.double then
			self.ctx.Stage.Fx:Burst("stars", at + V(0, tall, 0), { size = head.size })
		end
	end
	if news.thing and self.acted[news.thing] ~= self.t then
		self.acted[news.thing] = self.t
		self:_act(news.thing)
		if news.hot then
			local at, _, tall = self:Where(news.thing)
			self.ctx.Stage.Fx:Burst("fever", at + V(0, tall * 0.6, 0), { size = max(1, tall / 5) })
			self.ctx.Stage.Camera:Shake(0.15, at)
		end
	end
end

function ONE.dull(self, news)
	-- They know that one: a yawn goes through all of them.
	local at, _, tall = self:Where(news.thing)
	self.ctx.Stage.Sound:Play("nope", { at = at, volume = 0.5 })
	self.ctx.Stage.Fx:Burst("dust", at + V(0, tall, 0), { size = 1 })
	for _, head in self.heads do
		if (head:At() - at).Magnitude < 30 then
			head:Do("sulk", 1.4)
		end
	end
end

function ONE.roll(self, news)
	local head = self.heads[news.who]
	if not head then
		return
	end
	local at, tall = head:At()
	if news.lights and news.lights > 0 then
		self.ctx
			:Get("Big")
			:Lights()
			:Fly({ from = at + V(0, tall * 0.7, 0), to = self:_user(news.user), count = news.lights })
		self.ctx.Stage.Sound:Play("light.fly", { count = news.lights, at = at })
	end
	self.ctx.Stage.Fx:Burst("poof", at + V(0, 1, 0), { size = head.size * 1.5 })
	self:_roll(news.who)
end

function ONE.suck(self, news)
	local head = self.heads[news.who]
	local at, _, tall = self:Where(news.thing)
	if head then
		head:Do("suck", 0.9)
		local to = head
		self.ctx:Get("Big"):Lights():Fly({
			from = at + V(0, tall * 0.7, 0),
			to = function()
				return to:At() + V(0, 2 * to.size, 0)
			end,
			count = news.lights,
		})
		self.ctx.Stage.Sound:Play("gulp", { at = at })
	end
end

function ONE.grab(self, news)
	local head = self.heads[news.who]
	if head then
		head:Do("suck", 0.9)
		self.ctx:Get("Big"):Lights():Fly({
			from = self:_user(news.user),
			to = function()
				return head:At() + V(0, 2 * head.size, 0)
			end,
			count = 1,
		})
		self.ctx.Stage.Sound:Play("gulp", { at = head:At() })
	end
end

function ONE.home(self, news)
	-- Out with a full sack: the machine swallows it.
	local head = self.heads[news.who]
	if head then
		if news.lights and news.lights > 0 then
			self.ctx
				:Get("Big")
				:Lights()
				:Fly({ from = head:At(), to = self:Machine() + V(0, 11, 0), count = news.lights })
		end
		head:Destroy()
		self.heads[news.who] = nil
	end
end

function ONE.polish(self, news)
	if self.heads[news.who] then
		self.heads[news.who]:Do("polish", 2)
	end
end

function ONE.umbrella(self, news)
	local head = self.heads[news.who]
	if head then
		self.ctx.Stage.Fx:Burst("confetti", head:At() + V(0, 7 * head.size, 0), { size = head.size })
		self.ctx.Stage.Sound:Play("pop", { at = head:At() })
		head:Bare()
	end
end
ONE.sheet = ONE.umbrella

function ONE.pillow(self, news)
	local at, _, tall = self:Where(news.thing)
	self.ctx.Stage.Fx:Burst("zzz", at + V(0, tall, 0), { size = 1.5 })
	self.ctx.Stage.Fx:Burst("feathers", at + V(0, tall, 0), { size = 1 })
	if self.heads[news.who] then
		self.heads[news.who]:Bare()
	end
end

function ONE.bowl(self, news)
	local head = self.heads[news.who]
	if head then
		self.ctx.Stage.Sound:Play("bang", { at = head:At() })
	end
end

function ONE.hot(self, news)
	local at, _, tall = self:Where(news.thing)
	self.ctx.Stage.Fx:Burst("sparkle", at + V(0, tall, 0), { size = max(1, tall / 6) })
end

function ONE.call(self, news)
	self.swing, self.called = 1, news.n
	self.ctx.Stage.Sound:Play("bell", { at = self.bellAt.Position + V(0, 7, 0) })
	self.ctx.Stage.Fx:Burst("ring", self.bellAt.Position + V(0, 7, 0), { size = 2 })
end

function ONE.ask(self, news)
	self.asks = news.sizes
	if not self.machine then
		self.machine = self:_put("night/machine", self:Machine(), 0, 1.15)
		self.ctx.Stage.Sound:Play("clank", { at = self:Machine() })
		self.ctx.Stage.Ground:Jolt(self:Machine(), 0.8)
	end
	self.eager = 1
end

function ONE.met(self, news)
	self.asks = false
	for _, id in news.things do
		self:_act(id)
	end
	self.tickled = 1.2
	self.ctx.Stage.Sound:Play("great", { at = self:Machine() })
end

-- A kitten under its belly: it did not see that coming.
function ONE.poke(self, news)
	self.ctx.Stage.Fx:Burst("hearts", self:Machine() + V(0, 9, 0), { size = 2 })
	self.ctx.Stage.Sound:Play("giggle", { at = self:Machine(), pitch = 0.5 })
	if news.user == self.ctx.Player.UserId then
		self.ctx.Stage.Buzz("medium")
	end
end

function ONE.trip(self, news)
	local head = self.heads[news.who]
	if head then
		self.ctx.Stage.Sound:Play("bump", { at = head:At() })
	end
end

function ONE.take(self, news)
	local at, _, tall = self:Where(news.thing)
	self.ctx
		:Get("Big")
		:Lights()
		:Fly({ from = at + V(0, tall, 0), to = self:Machine() + V(0, 11, 0), count = news.lights })
	self.ctx.Stage.Sound:Play("gulp", { at = at })
end

function ONE.tip(self, news)
	-- It laughs so that it falls over, and everything rolls home.
	self.asks, self.tipped = false, 0
	self.ctx
		:Get("Big")
		:Lights()
		:Fly({ from = self:Machine() + V(0, 8, 0), to = self:_user(news.user), count = news.lights })
	self.ctx.Stage.Fx:Confetti()
	self.ctx.Stage.Ground:Jolt(self:Machine(), 1)
end

function ONE.full(self)
	self.asks = false
end

function Show:News(news: any)
	self.t = news.t
	for id, now in news.things or {} do
		local thing = self.things[id]
		if thing then
			local was = thing.size
			for key, value in now do
				thing[key] = value
			end
			local lent = self.lent[id]
			if lent and was ~= thing.size then
				lent.piece:Resize(HomeThings.scale(lent.row, thing.size))
				local at = self:World(thing.x, thing.z)
				self.ctx.Stage.Sound:Play("size", { body = thing.size, was = was, at = at })
				self.ctx.Stage.Fx:Burst("dust", at, { size = max(1, Table.SIZES[thing.size + 1].studs / 7) })
			end
		end
	end
	if news.hands then
		table.clear(self.hands)
		for user, lights in news.hands do
			self.hands[tonumber(string.sub(user, 2)) :: number] = lights
		end
	end
	for _, one in news.list do
		local fn = ONE[one.what]
		if fn then
			fn(self, one)
		end
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- A ring of light around everything that is awake; hot is orange, out of breath is thin.
function Show:_ring(id: string, thing: any, dt: number)
	local ring = self.rings[id]
	local on = thing.awake or thing.lights > 0
	if not on then
		if ring then
			ring.part:Destroy()
			self.rings[id] = nil
			self.ctx:Get("Big"):Lights():Lay("night_" .. id, nil)
		end
		return
	end
	local at, r, tall = self:Where(id)
	if not ring then
		ring = { part = part(self.folder, GOLD, V(0.2, 1, 1), CF(at), "Cylinder"), r = 0 }
		ring.part.Material = Enum.Material.Neon
		self.rings[id] = ring
	end
	ring.r += (r + 1.6 - ring.r) * (1 - exp(-dt * 8))
	local pants = thing.ready > self.t
	local wide = ring.r * 2 * (1 + 0.03 * sin(self.clock * (if thing.hot then 14 else 3)))
	ring.part.Size = V(0.16, wide, wide)
	ring.part.CFrame = CF(at + V(0, 0.1, 0)) * A(0, 0, rad(90))
	ring.part.Color = if thing.hot then rgb(255, 122, 60) else GOLD
	ring.part.Transparency = if pants then 0.86 else 0.62
	if ring.lights ~= thing.lights or ring.size ~= thing.size then
		ring.lights, ring.size = thing.lights, thing.size
		self.ctx:Get("Big"):Lights():Lay("night_" .. id, thing.lights > 0 and {
			at = at + V(0, tall + 0.6, 0),
			count = min(thing.lights, 3),
			size = 0.5 + thing.size * 0.35,
		} or nil)
	end
end

function Show:Step(dt: number, me: Vector3)
	self.clock += dt
	self.t += dt
	local clock = self.clock
	-- Dark over it, seen from outside; from inside the whole sky is.
	local far = ((me - self.frame.Position) * V(1, 0, 1)).Magnitude
	local dusk = if self.done then 0 else 1
	self.dusk = (self.dusk or 0) + (dusk - (self.dusk or 0)) * (1 - exp(-dt * 1.8))
	self.quilt.Transparency = 1 - 0.42 * self.dusk * math.clamp((far - IN) / 40, 0, 1)
	local inside = far < IN + 10 and not self.done
	if inside and not self.sky then
		self.sky = self.ctx.Stage.Light:Push("night", {
			exposure = -0.75,
			colour = 0.12,
			vignette = 0.35,
			sunGlow = 0,
			wash = 0.5,
			high = QUILT,
			low = rgb(92, 62, 150),
		}, 1.4)
	elseif not inside and self.sky then
		self.sky:Release(2.5)
		self.sky = nil
	end

	self.swing *= exp(-dt * 0.9)
	self.bellThing:PivotTo(
		self.bellAt * A(rad(sin(clock * 7) * 9 * self.swing), 0, rad(sin(clock * 9) * 5 * self.swing))
	)
	-- Before a wave a light runs up the ways; while they are there it is quiet.
	local busy = next(self.heads) ~= nil
	for _, one in self.stitches do
		local run = (clock * 9 - one.n) % 22
		local lit = if busy then 0 else max(0, 1 - run / 5)
		one.part.Color = CREAM:Lerp(GOLD, lit)
		one.part.Material = if lit > 0.5 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	for id, thing in self.things do
		self:_ring(id, thing, dt)
	end
	local beat = self.ctx.Stage.Beat()
	local parts, places = {}, {}
	for _, lent in self.lent do
		lent.piece:Step(dt, beat, parts, places)
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
	for who, head in self.heads do
		if not head:Step(dt) then
			head:Destroy()
			self.heads[who] = nil
		end
	end
	if self.machine then
		self.eager = max(0, (self.eager or 0) - dt)
		self.tickled = max(0, (self.tickled or 0) - dt)
		local shake = self.tickled * sin(clock * 30) * 7
			+ self.eager * sin(clock * 18) * 4
			+ sin(clock * 5) * 1
		local over = 0
		if self.tipped then
			self.tipped += dt
			over = min(self.tipped / 0.7, 1) ^ 2 * 78 + sin(self.tipped * 20) * 5 * exp(-self.tipped * 2)
		end
		local at = self:Machine()
		local to = self.bellAt.Position - at
		self.machine:PivotTo(
			CF(at) * A(0, math.atan2(to.X, to.Z), 0) * A(rad(over * 0.2), 0, rad(shake + over))
		)
	end
end

function Show:Dawn(won: boolean)
	self.done, self.asks = true, false
	for who, head in self.heads do
		if not head.rolls then
			self:_roll(who)
		end
	end
	for _, one in self.stitches do
		one.part:Destroy()
	end
	table.clear(self.stitches)
	self.ctx.Stage.Sound:Play(if won then "fanfare" else "yawn", {})
	if won then
		self.ctx.Stage.Fx:Confetti()
	end
end

function Show:Destroy()
	if self.sky then
		self.sky:Release(1.5)
		self.sky = nil
	end
	local lights = self.ctx:Get("Big"):Lights()
	for id in self.rings do
		lights:Lay("night_" .. id, nil)
	end
	for _, head in self.heads do
		head:Destroy()
	end
	for _, lent in self.lent do
		lent.piece:Destroy()
	end
	for _, thing in self.kit do
		self.ctx.World.Kit:Drop(thing)
	end
	self.folder:Destroy()
end

return Show
