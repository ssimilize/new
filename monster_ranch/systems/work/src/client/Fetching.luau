--[[
	Fetching, client: what one does and sees with what the fetching post makes (server/Fetching.luau, shared/Fetching.luau).

	  cap      at the washing line, or standing still: onto the egg on her back; at her nests: onto one that lies there
	  cart     at the washing line, riding, or with her things full: hitched behind the one she rides. Everybody sees the carts of others
	  hammock  who runs or falls into a great one swings its net and is thrown on, on every ranch she can see

		local fetching = Fetching.new(ctx, ranches = fn() -> { { user, yard, crew } }, line = fn() -> my Line | nil)
		fetching:Look(at)      four times a second      fetching:Step(dt)      every frame      fetching:Destroy()
]]
local replicated = game:GetService("ReplicatedStorage")
local Mounting = require(replicated.Systems.Mount.Config)
local NestConfig = require(replicated.Systems.Nests.Config)
local NestRules = require(replicated.Systems.Nests.Rules)
local Things = require(replicated.Systems.Home.Things)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Fetching)
local Places = require(replicated.Systems.Work.Places)

local Fetching = {}
Fetching.__index = Fetching

local CART = "toon/made_cart"
local PEG, STILL = 14, 2 -- studs from the washing line; seconds she stands before the cap looks out by itself
local FULL = 12 -- so many things, and more of them would be welcome
local ICON = { cap = "heart", cart = "paw" }

function Fetching.new(ctx: any, ranches: () -> { any }, line: () -> any): any
	return setmetatable({
		ctx = ctx,
		ranches = ranches,
		line = line,
		carts = {}, -- [u<id>] = { thing, high }
		hammocks = {},
		clock = 0,
		flung = 0,
		still = 0,
	}, Fetching)
end

function Fetching:_me(): CFrame?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Place()
end

-- ─── What could be done here ─────────────────────────────────────────────────────────

local function flat(a: any, x: number, z: number): number
	return math.sqrt((a.X - x) ^ 2 + (a.Z - z) ^ 2)
end

-- The egg a cap would go onto here: true = the one on her back, its id = one that lies in the nests beside her, nil = none.
function Fetching:_egg(at: Vector3, settled: boolean): (any, any)
	local nests = self.ctx.Store:Get("profile.Nests")
	local eggs = nests and nests.eggs or {}
	local carried = nests and nests.carry and eggs[nests.carry]
	local place = self.ctx.Store:Get("session.Nests.place")
	local beside = place and flat(at, place.x, place.z) < NestConfig.NEAR
	if carried and NestRules.capped(carried) and (settled or beside) then
		return true, nil
	elseif not beside then
		return nil, nil
	end
	local lying = {}
	for id, egg in eggs do
		if id ~= nests.carry and id ~= nests.tail and NestRules.capped(egg) then
			table.insert(lying, id)
		end
	end
	table.sort(lying, function(a, b)
		return NestRules.order(a) < NestRules.order(b)
	end)
	return lying[1], place
end

-- what, where the picture floats, which egg
function Fetching:_find(me: CFrame): (string?, (() -> Vector3)?, string?)
	local ctx, at = self.ctx, me.Position
	local have = ctx.Store:Get("profile.Work.line") or {}
	local line = self.line()
	local atLine = line ~= nil and flat(line:Middle(), at.X, at.Z) < PEG
	local function over(up: number): () -> Vector3
		return function()
			local now = self:_me() or me
			return now.Position + Vector3.new(0, up, 0)
		end
	end
	if (have.cap or 0) > 0 then
		local egg, place = self:_egg(at, atLine or self.still > STILL)
		if egg == true then
			return "cap", over(8), nil
		elseif egg then
			return "cap", function()
				return Vector3.new(place.x, at.Y + 7, place.z)
			end, egg
		end
	end
	local Mount = ctx:Get("Mount")
	if
		(have.cart or 0) > 0
		and not ctx.Store:Get("global.Work.carts.u" .. ctx.Player.UserId)
		and Mount:Lead()
		and not (Mount.Afoot and Mount:Afoot())
	then
		local things = 0
		for _, n in ctx.Store:Get("profile.Bag.thing") or {} do
			things += n
		end
		if atLine or things >= FULL then
			return "cart", over(10), nil
		end
	end
	return nil, nil, nil
end

function Fetching:_quiet()
	if self.offer then
		self.offer.stop()
		self.offer = nil
	end
end

function Fetching:_use(what: string, egg: string?)
	if self.busy then
		return
	end
	self.busy = true
	task.spawn(function()
		local ok, news = self.ctx.Net:Request("Use", { what = what, key = egg })
		self.busy = false
		if not ok then
			self.ctx.UI.Toast({ Text = tostring(news), Icon = ICON[what], Kind = "bad" })
			return
		end
		self.ctx.Stage.Buzz("medium")
		local me = self:_me()
		if me then
			self.ctx.Stage.Sound:Play("proud", { at = me.Position })
			self.ctx.Stage.Fx:Burst("confetti", me.Position + Vector3.new(0, 5, 0), { size = 1.2 })
		end
	end)
end

function Fetching:_offers(me: CFrame?)
	local Hud, Mount = self.ctx:Get("Hud"), self.ctx:Get("Mount")
	local what, over, egg = nil, nil, nil
	if me and Hud and Mount and not self.busy and not Mount:Busy() then
		what, over, egg = self:_find(me)
	end
	local key = what and (what .. (egg or ""))
	if (self.offer and self.offer.key) == key then
		return
	end
	self:_quiet()
	if what and over then
		self.offer = {
			key = key,
			stop = self.prompts:Offer(Hud, "work.fetching", {
				icon = ICON[what],
				at = over,
				reach = NestConfig.NEAR + 20,
				order = 1,
				fn = function()
					self:_use(what, egg)
				end,
			}),
		}
	end
end

-- ─── Carts ───────────────────────────────────────────────────────────────────────────

function Fetching:_take(name: string)
	self.ctx.World.Kit:Drop(self.carts[name].thing)
	self.carts[name] = nil
end

-- One behind every ridden monster that has one hitched, as large as fits it.
function Fetching:_carts()
	local all = self.ctx.Store:Get("global.Work.carts") or {}
	local Mount, Kit = self.ctx:Get("Mount"), self.ctx.World.Kit
	local seen = {}
	for name, row in all do
		local body = row and Mount and Mount:Body(tonumber(string.sub(name, 2)))
		if body and not body.gone and Kit:Has(CART) then
			seen[name] = true
			local one = self.carts[name]
			if one and (one.body ~= body or math.abs(body.height - one.high) > 0.3) then
				self:_take(name)
				one = nil
			end
			if not one then
				local scale = math.clamp(body.height / 4, 0.5, 9)
				self.carts[name] = {
					body = body,
					high = body.height,
					back = body.height * 0.45 + 3 * scale,
					thing = Kit:Put(CART, body.place, { scale = scale, shadow = false }),
				}
			end
		end
	end
	for name in table.clone(self.carts) do
		if not seen[name] then
			self:_take(name)
		end
	end
end

-- ─── Hammocks ────────────────────────────────────────────────────────────────────────

function Fetching:_findHammocks()
	local list, Land = {}, self.ctx:Get("Land")
	for _, one in self.ranches() do
		local yard = one.yard
		for slot, spot in yard.want or {} do
			if spot.recipe == "made_hammock" and yard:Drawn(slot) >= 2 then
				local frame = yard:Frame(spot)
				local at = frame.Position
				table.insert(list, {
					frame = frame.Rotation
						+ Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else at.Y, at.Z),
					scale = Things.scale(Things.get("made_hammock") :: any, yard:Drawn(slot)),
					piece = yard.pieces[slot],
				})
			end
		end
	end
	self.hammocks = list
end

function Fetching:_fling()
	local me = self:_me()
	if not me or self.clock < self.flung then
		return
	end
	local net, Mount = Config.HAMMOCK, self.ctx:Get("Mount")
	for _, one in self.hammocks do
		local p = one.frame:PointToObjectSpace(me.Position)
		if Rules.hammock(p.X, p.Y, p.Z, one.scale) and not Mount:Busy() then
			self.flung = self.clock + net.again
			-- as the spring does, and on the way she was going
			local way = me.LookVector
			Mount:Fling(math.sqrt(2.3 * Mounting.GRAVITY * net.throw), way.X * net.on, way.Z * net.on)
			if one.piece then
				Places.swing(one.piece)
			end
			self.ctx.Stage.Sound:Play("whoosh", { at = me.Position, pitch = 1.1 })
			self.ctx.Stage.Buzz("medium")
			return
		end
	end
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Fetching:Look(at: Vector3?)
	local me = at and self:_me()
	local moved = me and self.was and (me.Position - self.was).Magnitude > 1.5
	self.was = me and me.Position
	self.still = if moved or not me then 0 else self.still + 0.25
	self:_carts()
	self:_findHammocks()
	self:_offers(me)
end

function Fetching:Step(dt: number)
	self.clock += dt
	if #self.hammocks > 0 then
		self:_fling()
	end
	for _, one in self.carts do
		if not one.body.gone then
			-- it was made looking to +z, a critter looks to -z
			one.thing:PivotTo(one.body.place * CFrame.new(0, 0, one.back) * CFrame.Angles(0, math.pi, 0))
		end
	end
end

function Fetching:Destroy()
	self:_quiet()
	for name in table.clone(self.carts) do
		self:_take(name)
	end
end

return Fetching
