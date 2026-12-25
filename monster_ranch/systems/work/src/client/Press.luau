--[[
	Press, client: what one sees and does with what comes out of the press (server/Press.luau, shared/Press.luau).

	  medals    hang on the chest of whoever wears one: ridden, running along or at work; near one, a touch shows its picture
	  offers    the medal at the washing line onto the one I ride; the dominoes on my own ranch, where I stand; the bridge when
	            something in front of her wants one
	  stone     at my own press while somebody is at it: the first touch shows what a stone costs, the second buys it. When the stars
	            are for the next step, the worker holds them back and points at the giant's eye
	  spring    who steps into a giant spring is thrown up, on every ranch she can see
	  bridge    a laid bridge is drawn, and walked on as ground of its own (Mount:Frames): from underneath one passes it

		local press = Press.new(ctx, ranches = fn() -> { { user, yard, crew } }, line = fn() -> my Line | nil)
		press:Look(at)      four times a second: medals, springs, bridges, what could be done here
		press:Step(dt)      every frame: the spring, and stepping off a bridge     press:Destroy()

		Press.bodies(ctx, ranches, fn(critter, body key))      every monster in sight: ridden, running along, at work (Dye too)
		Press.hang(ctx, critter, recipe, anchor, scale, at) -> off()      a made thing worn by one
]]
local replicated = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Big = require(replicated.Content.Big)
local Calendar = require(replicated.Content.Calendar)
local HomeConfig = require(replicated.Systems.Home.Config)
local Memories = require(replicated.Content.Memories)
local Mounting = require(replicated.Systems.Mount.Config)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Press)
local Cloud = require(script.Parent.Cloud)

local Press = {}
Press.__index = Press

local MEDAL, SPAN, PAW = "toon/made_medal", "toon/made_bridge_span", "toon/made_bridge_paw"
local SPANS, THICK = 12, 1.4 -- pieces of a bridge; how high its deck lies over the foot of a piece
local PEG, STILL = 14, 2 -- studs from the washing line; seconds she stands before the dominoes look out by themselves
local SHOWN = 4 -- seconds the picture of a medal is held up
local SURE = 4 -- seconds after the price was shown in which a second touch buys

function Press.new(ctx: any, ranches: () -> { any }, line: () -> any): any
	local self = setmetatable({
		ctx = ctx,
		ranches = ranches,
		line = line,
		hung = {}, -- [critter] = { off, high }
		bridges = {}, -- [u<id>] = { key, frame, things, row, place, room }
		springs = {},
		clock = 0,
		flung = 0,
		still = 0,
	}, Press)
	ctx.Net:On("Waved", function(news)
		self:_waved(news.user)
	end)
	return self
end

function Press:_me(): CFrame?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Place()
end

-- ─── Medals ──────────────────────────────────────────────────────────────────────────

-- A critter looks along -z, a made thing along +z: `at` turns it round.
function Press.hang(
	ctx: any,
	critter: any,
	recipe: string,
	anchor: string,
	scale: number,
	at: CFrame
): () -> ()
	local Kit = ctx.World.Kit
	local thing = Kit:Put(recipe, critter.place, { scale = scale, parent = critter.model, shadow = false })
	local letGo = critter:Attach(thing, anchor, at)
	-- The real one has other parts than the plain one that stood in for it.
	local stop = Kit:Watch(thing, function(over)
		if not over and not critter.gone then
			letGo()
			thing:PivotTo(critter.place)
			letGo = critter:Attach(thing, anchor, at)
		end
	end)
	return function()
		stop()
		if not critter.gone then
			letGo()
			Kit:Drop(thing)
		end
	end
end

-- keys: those that may also be running along somewhere, { [body key] = anything }
function Press.bodies(ctx: any, ranches: () -> { any }, keys: { [string]: any }, fn: (any, string) -> ())
	local Mount, Friends = ctx:Get("Mount"), ctx:Get("Friends")
	local function add(critter: any, key: string)
		if critter and not critter.gone then
			fn(critter, key)
		end
	end
	for _, rider in ctx.Store:Get("global.Mount.riders") or {} do
		add(Mount and Mount:Body(rider.user), rider.key)
	end
	for key in keys do
		add(Friends and Friends:Body(key), key)
	end
	for _, one in ranches() do
		for _, worker in if one.crew then one.crew.workers else {} do
			add(worker.critter, "m_" .. one.user .. "_" .. string.sub(worker.row.id, 2))
		end
	end
end

-- Every body in sight that wears a medal: [critter] = { key, picture }
function Press:_wearers(): { [any]: any }
	local list = {}
	local medals = self.ctx.Store:Get("global.Work.medals")
	if medals and next(medals) ~= nil then
		Press.bodies(self.ctx, self.ranches, medals, function(critter, key)
			if medals[key] then
				list[critter] = { key = key, picture = medals[key] }
			end
		end)
	end
	return list
end

function Press:_medals(wearers: { [any]: any })
	if not self.ctx.World.Kit:Has(MEDAL) then
		return
	end
	for critter, one in table.clone(self.hung) do
		if not wearers[critter] or critter.gone or math.abs(critter.height - one.high) > 0.3 then
			one.off()
			self.hung[critter] = nil
		end
	end
	for critter in wearers do
		if not self.hung[critter] then
			-- on the chest: a little under the neck and in front of it
			local high = critter.height
			local scale = math.max(0.1, high * 0.12)
			local at = CFrame.new(0, -0.1 * high - scale, -0.36 * high) * CFrame.Angles(0, math.pi, 0)
			local off = Press.hang(self.ctx, critter, MEDAL, "neck", scale, at)
			self.hung[critter] = { off = off, high = high }
		end
	end
end

-- The picture: the medal large over the one who wears it, and the name of that day.
function Press:_picture(critter: any, picture: any)
	local ctx = self.ctx
	if self.card then
		self.card.cloud:Drop()
	end
	self.card = { cloud = Cloud.new(ctx, MEDAL), critter = critter, left = SHOWN }
	local memory = Memories.ById[picture.kind]
	if memory then
		ctx.UI.Toast({ Text = memory.name, Icon = "star" })
	end
	ctx.Stage.Sound:Play("proud", { at = critter.place.Position })
end

-- ─── What could be done here ─────────────────────────────────────────────────────────

function Press:_quiet()
	if self.offer then
		self.offer.stop()
		self.offer = nil
	end
end

function Press:_use(what: string)
	if self.busy then
		return
	end
	self.busy = true
	task.spawn(function()
		local ok, news = self.ctx.Net:Request("Use", { what = what })
		self.busy = false
		if not ok then
			self.ctx.UI.Toast({ Text = tostring(news), Icon = "hammer", Kind = "bad" })
			return
		end
		self.ctx.Stage.Buzz("medium")
		local me = self:_me()
		if me then
			self.ctx.Stage.Sound:Play(if what == "medal" then "proud" else "land", { at = me.Position })
			self.ctx.Stage.Fx:Burst("confetti", me.Position + Vector3.new(0, 5, 0), { size = 1.2 })
		end
	end)
end

function Press:_onRanch(at: Vector3, mine: boolean): boolean
	for _, one in self.ranches() do
		if (not mine or one.user == self.ctx.Player.UserId) and one.yard.plot then
			local off = (one.yard.plot.Position - at) * Vector3.new(1, 0, 1)
			if off.Magnitude < HomeConfig.FENCE then
				return true
			end
		end
	end
	return false
end

-- ─── Stones against stars ────────────────────────────────────────────────────────────

-- My press with somebody awake at it: the worker, and where the place stands.
function Press:_stamper(): (any, any, any)
	for _, one in self.ranches() do
		if one.user == self.ctx.Player.UserId and one.crew then
			local worker = one.crew.workers.press
			local slot = one.crew:Slot("press")
			local piece = slot and one.yard.pieces[slot]
			if worker and piece and not worker.row.on and (worker.row.done or 0) < 2 then
				return worker, piece, one.yard
			end
		end
	end
	return nil, nil, nil
end

-- The stars stay where they are: they are for the next step, and there it is.
function Press:_keep()
	local worker, piece, yard = self:_stamper()
	if not worker then
		return
	end
	local place = yard.extras.place
	local eye = place and place.pieces.eye
	local to = if eye then eye.At.Position else yard.plot.Position
	worker.critter:Face(to)
	worker.critter:Do("shake")
	piece:After(0.6, function()
		worker.critter:Do("wave")
	end)
	local from = piece.At.Position + Vector3.new(0, 6, 0)
	for i = 1, 6 do
		piece:After(0.6 + 0.12 * i, function()
			self.ctx.Stage.Fx:Burst("sparkle", from:Lerp(to + Vector3.new(0, 4, 0), i / 6), { size = 1.2 })
		end)
	end
	self.ctx.Stage.Sound:Play("pop", { at = from, pitch = 0.7 })
end

function Press:_stone()
	if self.busy then
		return
	end
	local day = Calendar.day(workspace:GetServerTimeNow())
	local price = Rules.price(self.ctx.Store:Get("profile.Work.bought"), day)
	if price and self.clock > (self.sure or 0) then -- first what it costs
		self.sure = self.clock + SURE
		self.ctx.UI.Toast({ Text = tostring(price), Icon = "star" })
		return
	end
	self.sure, self.busy = 0, true
	task.spawn(function()
		local ok, news = self.ctx.Net:Request("Stone", {})
		self.busy = false
		if not ok then
			self.ctx.UI.Toast({ Text = tostring(news), Icon = "hammer", Kind = "bad" })
		elseif news.short or news.done then
			self:_keep()
		else
			local _, piece = self:_stamper()
			if piece then
				piece:Throw("toon/good_stone", {
					from = piece:Spot(0, 4, 3),
					to = piece:Spot(4, 1, 5),
					height = 4,
					seconds = 0.6,
					spin = 1,
				})
				piece:Sound("land", 0.9, 0.8)
			end
			self.ctx.Stage.Buzz("medium")
		end
	end)
end

-- The one I ride can wear a medal: none yet, and something to press.
function Press:_bare(): boolean
	local Mount, Friends = self.ctx:Get("Mount"), self.ctx:Get("Friends")
	local key = Mount and Mount:Lead()
	local medals = self.ctx.Store:Get("profile.Work.medals") or {}
	for _, id in if Friends and key then Friends:Team() else {} do
		if Friends:Key(id) == key then
			local monster = Friends:Get(id)
			return not medals[id] and monster ~= nil and Rules.picture(monster.memories or {}) ~= nil
		end
	end
	return false
end

-- what, where the picture floats, how far the thumb may be
function Press:_find(me: CFrame, wearers: { [any]: any }): (string?, (() -> Vector3)?, any)
	local ctx = self.ctx
	local at, look = me.Position, me.LookVector
	local have = ctx.Store:Get("profile.Work.line") or {}
	local Land, Home = ctx:Get("Land"), ctx:Get("Home")
	local function ahead(far: number, up: number): () -> Vector3
		return function()
			local now = self:_me() or me
			return now.Position + now.LookVector * Vector3.new(far, 0, far) + Vector3.new(0, up, 0)
		end
	end
	if ctx.Store:Get("profile.Work.bridge") == "fresh" and Land and not self:_onRanch(at, false) then
		local function ground(x: number, z: number): (number, number?)
			return Land:Height(x, z), Land.Water and Land:Water(x, z)
		end
		if Rules.gap(ground, at.X, at.Y, at.Z, math.atan2(-look.X, -look.Z)) then
			return "bridge", ahead(12, 8), nil
		end
	end
	local line = self.line()
	local atLine = line ~= nil and ((line:Middle() - at) * Vector3.new(1, 0, 1)).Magnitude < PEG
	if (have.medal or 0) > 0 and atLine and self:_bare() then
		return "medal", ahead(0, 9), nil
	end
	local placing = Home and Home:Placing()
	if
		(have.dominoes or 0) > 0
		and not placing
		and self:_onRanch(at, true)
		and (atLine or self.still > STILL)
	then
		return "dominoes", ahead(6, 5), nil
	end
	local _, piece = self:_stamper()
	if
		piece
		and not placing
		and ((piece.At.Position - at) * Vector3.new(1, 0, 1)).Magnitude < Config.NEAR
	then
		return "stone", function()
			return piece.At.Position + Vector3.new(0, 9, 0)
		end, nil
	end
	local mine = ctx:Get("Mount"):Body()
	for critter, one in wearers do
		if
			critter ~= mine
			and (critter.place.Position - at).Magnitude < Config.MEDAL.near + critter.height
		then
			return "picture",
				function()
					return critter.place.Position + Vector3.new(0, critter.height + 2, 0)
				end,
				{ critter = critter, picture = one.picture }
		end
	end
	return nil
end

function Press:_offers(me: CFrame?, wearers: { [any]: any })
	local Hud, Mount = self.ctx:Get("Hud"), self.ctx:Get("Mount")
	local what, over, more = nil, nil, nil
	if me and Hud and not self.busy and not (Mount and Mount:Busy()) then
		what, over, more = self:_find(me, wearers)
	end
	local key = what and (what .. tostring(more and more.critter or ""))
	if (self.offer and self.offer.key) == key then
		return
	end
	self:_quiet()
	if what and over then
		local icons =
			{ medal = "star", dominoes = "hammer", bridge = "hammer", picture = "star", stone = "hammer" }
		self.offer = {
			key = key,
			stop = self.prompts:Offer(Hud, "work.press", {
				icon = icons[what],
				at = over,
				reach = Config.MEDAL.near + 20,
				-- the highest wins: showing a place (3) goes before all of these
				order = if what == "picture" then 0 elseif what == "stone" then 1 else 2,
				fn = function()
					if what == "picture" then
						self:_picture(more.critter, more.picture)
					elseif what == "stone" then
						self:_stone()
					else
						self:_use(what)
					end
				end,
			}),
		}
	end
end

-- ─── Springs ─────────────────────────────────────────────────────────────────────────

function Press:_findSprings()
	local list, Land = {}, self.ctx:Get("Land")
	for _, one in self.ranches() do
		local yard = one.yard
		for slot, spot in yard.want or {} do
			if spot.recipe == "made_spring" and yard:Drawn(slot) >= 2 then
				local at = yard:Frame(spot).Position
				table.insert(list, {
					x = at.X,
					y = if Land then Land:Height(at.X, at.Z) else at.Y,
					z = at.Z,
					tall = Big.SIZES[yard:Drawn(slot) + 1].studs,
					piece = yard.pieces[slot],
				})
			end
		end
	end
	self.springs = list
end

function Press:_bounce()
	local me = self:_me()
	local Mount = self.ctx:Get("Mount")
	if not me or self.clock < self.flung or not Mount or Mount:Busy() then
		return
	end
	local at = me.Position
	for _, spring in self.springs do
		if Rules.spring(at.X - spring.x, at.Z - spring.z, at.Y - spring.y, spring.tall) then
			self.flung = self.clock + Config.SPRING.again
			-- A little more than the height asks for: who does not hold jump is pulled down harder at the end.
			Mount:Fling(math.sqrt(2.3 * Mounting.GRAVITY * Config.SPRING.high))
			if spring.piece then
				spring.piece:Kick("body", "fat", -0.45)
				spring.piece:Burst("dust", Vector3.new(0, 1, 0), { size = 1.6 })
				spring.piece:Sound("pop", 0.6, 0.9)
			end
			self.ctx.Stage.Sound:Play("whoosh", { at = at, pitch = 1.2 })
			self.ctx.Stage.Buzz("medium")
			return
		end
	end
end

-- ─── Bridges ─────────────────────────────────────────────────────────────────────────

function Press:_board(one: any)
	local Mount, row = self.ctx:Get("Mount"), one.row
	local function where()
		return one.place
	end
	Mount:Frames(one.frame, where, {
		half = Config.BRIDGE.long / 2,
		low = math.min(0, row.rise) - 6,
		high = math.max(0, row.rise) + 120,
		ground = function(x: number, z: number): number?
			local high = Rules.deck(x, z, row.rise)
			-- From underneath one passes it: only feet that are not far below the deck find it.
			if high and Mount:Deck() ~= one.frame and Mount:Place().Position.Y < row.y + high - 3 then
				return nil
			end
			return high
		end,
	})
	one.off = false
end

function Press:_lay(row: any): any
	local Kit = self.ctx.World.Kit
	local place = CFrame.new(row.x, row.y, row.z) * CFrame.Angles(0, row.yaw, 0)
	local one = { row = row, place = place, things = {} }
	local long = Config.BRIDGE.long
	local each = long / SPANS
	for index = 1, SPANS do
		local z = long / 2 - (index - 0.5) * each
		local from, to = Rules.deck(0, z + each / 2, row.rise), Rules.deck(0, z - each / 2, row.rise)
		local recipe = if index == SPANS // 2 then PAW else SPAN
		if Kit:Has(recipe) and from and to then
			local at = place
				* CFrame.new(0, (from + to) / 2 - THICK, z)
				* CFrame.Angles(math.atan2(to - from, each), 0, 0)
			table.insert(one.things, Kit:Put(recipe, at))
		end
	end
	return one
end

function Press:_take(name: string)
	local one = self.bridges[name]
	self.bridges[name] = nil
	self.ctx:Get("Mount"):Frames(one.frame, nil)
	for _, thing in one.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

function Press:_bridges()
	local all = self.ctx.Store:Get("global.Work.bridges") or {}
	if not self.ctx:Get("Mount") then
		return
	end
	for name, one in table.clone(self.bridges) do
		local row = all[name]
		if not row or row.till .. " " .. row.x ~= one.key then
			self:_take(name)
		end
	end
	for name, row in all do
		if row and not self.bridges[name] then
			local one = self:_lay(row)
			one.key, one.frame = row.till .. " " .. row.x, "work_bridge_" .. name
			self.bridges[name] = one
			self:_board(one)
			self.ctx.Stage.Fx:Burst("dust", one.place.Position, { size = 3 })
			self.ctx.Stage.Sound:Play("land", { at = one.place.Position, pitch = 0.7 })
		end
	end
end

-- Who walks off its side or its end is in the world again: taken away for one frame, and put back.
function Press:_off()
	local Mount = self.ctx:Get("Mount")
	for _, one in self.bridges do
		if one.off then
			self:_board(one)
		elseif Mount:Deck() == one.frame then
			local at = one.place:PointToObjectSpace(Mount:Place().Position)
			if not Rules.deck(at.X, at.Z, one.row.rise) then
				Mount:Frames(one.frame, nil)
				one.off = true
			end
		end
	end
end

function Press:_waved(user: number)
	local other = Players:GetPlayerByUserId(user)
	if not other then
		return
	end
	self.ctx.UI.Toast({ Text = { "%s waves from your bridge.", other.DisplayName }, Icon = "paw" })
	self.ctx.Stage.Sound:Play("proud", {})
	local body = self.ctx:Get("Mount") and self.ctx:Get("Mount"):Body(user)
	if body then
		body:Do("wave")
	end
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Press:Look(at: Vector3?)
	local me = at and self:_me()
	local moved = me and self.was and (me.Position - self.was).Magnitude > 1.5
	self.was = me and me.Position
	self.still = if moved or not me then 0 else self.still + 0.25
	local wearers = self:_wearers()
	self:_medals(wearers)
	self:_findSprings()
	self:_bridges()
	self:_offers(me, wearers)
end

function Press:Step(dt: number)
	self.clock += dt
	if #self.springs > 0 then
		self:_bounce()
	end
	if next(self.bridges) then
		self:_off()
	end
	local card = self.card
	if card then
		card.left -= dt
		if card.left <= 0 or card.critter.gone then
			card.cloud:Drop()
			self.card = nil
		else
			local scale = math.clamp(card.critter.height * 0.2, 1, 4)
			card.cloud:Show(
				card.critter.place.Position + Vector3.new(0, card.critter.height + 3 * scale, 0),
				scale,
				dt
			)
		end
	end
end

function Press:Destroy()
	self:_quiet()
	for critter, one in table.clone(self.hung) do
		one.off()
		self.hung[critter] = nil
	end
	for name in table.clone(self.bridges) do
		self:_take(name)
	end
	if self.card then
		self.card.cloud:Drop()
		self.card = nil
	end
end

return Press
