--[[
	Post, client: what one does and sees with what goes out of the post (server/Post.luau, shared/Post.luau).

	  invitation  at the washing line: two faces over her. Tapped, up to three of those she has met stand below; one tapped, it comes
	              to her gate, and a mark shows where
	  parcels     at the washing line with a friend here: a present over her, tapped one flies off and something comes back
	  chest       at the great one in her yard, or anywhere when her things are full: tapped, it comes down and flies beside her
	  camp        out in the land, standing still: a flag over her. Tapped, a house stands there; at her own camp a tap takes her home.
	              Friends here get a mark that shows the way

		local post = Post.new(ctx, ranches = fn() -> { { user, yard, crew } }, line = fn() -> my Line | nil)
		post:Look(at)      four times a second      post:Step(dt)      every frame      post:Destroy()
]]
local Players = game:GetService("Players")
local replicated = game:GetService("ReplicatedStorage")
local Lands = require(replicated.Content.Lands)
local Lines = require(replicated.Content.Lines)
local HomeConfig = require(replicated.Systems.Home.Config)
local Config = require(replicated.Systems.Work.Config)
local Places = require(replicated.Systems.Work.Places)
local Rules = require(replicated.Systems.Work.Post)
local Picture = require(script.Parent.Picture)

local Post = {}
Post.__index = Post

local CHEST, TENT = "made_chest", "toon/made_camp"
local SEEN = 400 -- studs: so far one sees a camp or a flying chest
local STILL = 2 -- seconds she stands before a flag or a chest is offered
local AGAIN = 60 -- seconds of quiet after a refused parcel

function Post.new(ctx: any, ranches: () -> { any }, line: () -> any): any
	local self = setmetatable({
		ctx = ctx,
		ranches = ranches,
		line = line,
		chests = {}, -- [u<id>] = { user, picture, scale }
		camps = {}, -- [u<id>] = { x, z, thing }
		sent = {}, -- [user id] = a parcel went to this friend
		marks = {}, -- [id] = { off, till, x, z }
		still = 0,
		rest = 0, -- own clock: no parcel is offered before
		guest = 0, -- own clock: somebody is on the way until
		turn = 0, -- which three faces stand there
		clock = 0,
	}, Post)
	ctx.Net:On("Parcel", function(news)
		self:_parcel(news)
	end)
	ctx.Net:On("Camped", function(news)
		self:_camped(news)
	end)
	return self
end

function Post:_me(): CFrame?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Place()
end

local function flat(a: Vector3, b: Vector3): number
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

local function user(name: string): number?
	return tonumber(string.sub(name, 2))
end

-- ─── Marks and news ──────────────────────────────────────────────────────────────────

function Post:_unmark(id: string)
	local mark = self.marks[id]
	self.marks[id] = nil
	if mark then
		mark.off()
	end
end

function Post:_mark(id: string, icon: string, x: number, z: number, seconds: number)
	local Hud = self.ctx:Get("Hud")
	self:_unmark(id)
	if Hud and Hud.Mark then
		self.marks[id] = {
			off = Hud:Mark(id, { icon = icon, x = x, z = z, when = "today" }),
			till = self.clock + seconds,
			x = x,
			z = z,
		}
	end
end

function Post:_parcel(news: any)
	local other = Players:GetPlayerByUserId(news.user)
	if other then
		self.ctx.UI.Toast({ Text = { "%s sent you a parcel.", other.DisplayName }, Icon = "gift" })
		self.ctx.Stage.Sound:Play("pop", { volume = 0.8 })
	end
end

function Post:_camped(news: any)
	local other = Players:GetPlayerByUserId(news.user)
	if other then
		self.ctx.UI.Toast({ Text = { "%s has set up camp.", other.DisplayName }, Icon = "flag" })
		self:_mark("work_camp", "flag", news.x, news.z, Config.POST.camp.mark)
	end
end

-- ─── The chest and the camps one sees ────────────────────────────────────────────────

function Post:_drop(name: string)
	local one = self.chests[name]
	self.chests[name] = nil
	if one then
		one.picture:Drop()
	end
end

function Post:_chests()
	local ctx = self.ctx
	local all = ctx.Store:Get("global.Work.chests") or {}
	for name in table.clone(self.chests) do
		if not all[name] then
			self:_drop(name)
		end
	end
	for name, row in all do
		if row and not self.chests[name] and ctx.World.Kit:Has(Places.recipe("chest")) then
			local picture = Picture.new(
				ctx.World.Kit,
				Places.picture("chest"),
				CFrame.new(0, -400, 0),
				{ scale = 0.5, shadow = false }
			)
			self.chests[name] = { user = user(name), picture = picture }
		end
	end
end

function Post:_camps(me: CFrame?)
	local ctx = self.ctx
	local all = ctx.Store:Get("global.Work.camps") or {}
	local Kit, Land = ctx.World.Kit, ctx:Get("Land")
	local seen = {}
	for name, row in all do
		if row and me and flat(me.Position, Vector3.new(row.x, 0, row.z)) < SEEN and Kit:Has(TENT) then
			seen[name] = true
			local one = self.camps[name]
			if one and (one.x ~= row.x or one.z ~= row.z) then
				Kit:Drop(one.thing)
				one = nil
			end
			if not one then
				local y = if Land then Land:Height(row.x, row.z) else 0
				local at = CFrame.new(row.x, y, row.z)
				self.camps[name] =
					{ x = row.x, z = row.z, thing = Kit:Put(TENT, at, { scale = Config.POST.camp.scale }) }
				ctx.Stage.Fx:Burst("dust", at.Position, { size = 3 })
				ctx.Stage.Sound:Play("land", { at = at.Position })
			end
		end
	end
	for name, one in table.clone(self.camps) do
		if not seen[name] then
			Kit:Drop(one.thing)
			self.camps[name] = nil
		end
	end
end

-- ─── The faces ───────────────────────────────────────────────────────────────────────

-- Whom she has met: in her book, trusting her a little, or a guest at home just now.
function Post:_known(): { string }
	local Store, met = self.ctx.Store, {}
	for id in Store:Get("profile.Friends.book") or {} do
		local line = string.match(id, "^(.+)_[^_]+$")
		table.insert(met, line)
	end
	for line, hearts in Store:Get("profile.Friends.trust") or {} do
		if hearts > 0 then
			table.insert(met, line)
		end
	end
	for _, guest in Store:Get("profile.Home.guests") or {} do
		table.insert(met, guest.line)
	end
	return met
end

function Post:_faces(): { string }
	return Rules.faces(self:_known(), Lines.ById, Lands.open, Config.POST.invitation.faces, self.turn)
end

function Post:_close()
	if self.tray then
		self.tray()
		self.tray = nil
	end
end

-- The faces, in the lower middle.
function Post:_choose()
	local ctx = self.ctx
	local Make, Hud = ctx.UI.Make, ctx:Get("Hud")
	local faces = self:_faces()
	if self.tray or #faces == 0 or not Hud or not Hud.Put then
		return
	end
	self.turn += 1 -- the next time others, if she has met more
	self.tray = Hud:Put("tray", function()
		local children: { any } = {}
		for n, line in faces do
			children[n] = Hud.Kit.Button({
				Name = "WorkFace_" .. n,
				Size = 64,
				Position = UDim2.fromOffset((n - 1) * 74, 0),
				Do = function()
					self:_close()
					self:_use("invitation", line)
				end,
				Children = {
					Hud.Kit.Picture({
						Line = line,
						Stuff = Lands.ById[Lines.ById[line].world].stuff,
						Size = 54,
						Bare = true,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
					}),
				},
			})
		end
		return Make("Frame", {
			Name = "WorkFaces",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(#faces * 74, 66),
			Children = children,
		})
	end, {
		Back = function()
			self:_close()
		end,
	})
end

-- ─── What could be done here ─────────────────────────────────────────────────────────

-- The great one in my yard, if she is beside it: where it stands.
function Post:_beside(recipe: string, size: number, at: Vector3, beyond: number): Vector3?
	for _, one in self.ranches() do
		if one.user == self.ctx.Player.UserId then
			local yard = one.yard
			for slot, spot in yard.want or {} do
				local drawn = spot.recipe == recipe and yard:Drawn(slot) or 0
				if drawn >= size then
					local there = yard:Frame(spot).Position
					if flat(there, at) < HomeConfig.ROUND[drawn + 1] + beyond then
						return there
					end
				end
			end
		end
	end
	return nil
end

function Post:_home(at: Vector3): boolean
	for _, one in self.ranches() do
		local plot = one.yard.plot
		if plot and flat(plot.Position, at) < HomeConfig.FENCE then
			return true
		end
	end
	return false
end

function Post:_pal(): boolean
	local Hud = self.ctx:Get("Hud")
	for _, pal in if Hud and Hud.Pals then Hud:Pals() else {} do
		if not self.sent[pal.user] then
			return true
		end
	end
	return false
end

-- what, where the picture floats
function Post:_find(me: CFrame): (string?, (() -> Vector3)?)
	local ctx, at = self.ctx, me.Position
	local Store = ctx.Store
	local me_ = "u" .. ctx.Player.UserId
	local function over(): Vector3
		local now = self:_me() or me
		return now.Position + Vector3.new(0, 11, 0)
	end
	local camp = Store:Get("global.Work.camps." .. me_)
	if camp and flat(at, Vector3.new(camp.x, 0, camp.z)) < Config.POST.camp.near then
		return "door", over
	end
	local down = Store:Get("global.Work.chests." .. me_)
	if not down then
		local there = self:_beside(CHEST, 2, at, Config.POST.chest.beyond)
		if there then
			return "chest", function()
				return there + Vector3.new(0, 11, 0)
			end
		end
	end
	local have = Store:Get("profile.Work.line") or {}
	local line = self.line()
	if line and flat(line:Middle(), at) < Config.LINE.near then
		if (have.invitation or 0) > 0 and self.clock >= self.guest and #self:_faces() > 0 then
			return "invitation", over
		elseif (have.parcels or 0) > 0 and self.clock >= self.rest and self:_pal() then
			return "parcels", over
		end
	end
	if self.still < STILL or self:_home(at) then
		return nil, nil
	end
	if Store:Get("profile.Work.camp") == "fresh" then
		return "camp", over
	end
	local things = 0
	for _, n in Store:Get("profile.Bag.thing") or {} do
		things += n
	end
	-- Her great chest is far away: it is whistled for only when something more would be welcome.
	if not down and things >= Config.POST.chest.full and self:_has(CHEST, 2) then
		return "chest", over
	end
	return nil, nil
end

function Post:_has(recipe: string, size: number): boolean
	for _, piece in self.ctx.Store:Get("profile.Home.pieces") or {} do
		if piece.recipe == recipe and piece.size >= size then
			return true
		end
	end
	return false
end

local ICON = { invitation = "friends", parcels = "gift", chest = "bag", camp = "flag", door = "home" }
local ORDER = { invitation = 1.3, parcels = 1.1, chest = 1.5, camp = 1.6, door = 1.7 }

function Post:_quiet()
	if self.offer then
		self.offer.stop()
		self.offer = nil
	end
end

function Post:_use(what: string, key: string?)
	if self.busy then
		return
	end
	self.busy = true
	task.spawn(function()
		local ok, news = self.ctx.Net:Request("Use", { what = what, key = key })
		self.busy = false
		if not ok then
			if what == "parcels" then
				self.rest = self.clock + AGAIN
			end
			self.ctx.UI.Toast({ Text = tostring(news), Icon = ICON[what], Kind = "bad" })
			return
		end
		self.ctx.Stage.Buzz("medium")
		if what == "parcels" then
			self.sent[news.user] = true
		elseif what == "invitation" then
			self.guest = self.clock + Config.POST.invitation.seconds
			if news.x then
				self:_mark("work_guest", "friends", news.x, news.z, Config.POST.invitation.mark)
			end
		end
		local me = self:_me()
		if me then
			self.ctx.Stage.Sound:Play(if what == "chest" then "charge" else "pop", { at = me.Position })
			self.ctx.Stage.Fx:Burst("confetti", me.Position + Vector3.new(0, 5, 0), { size = 1.2 })
		end
	end)
end

function Post:_offers(me: CFrame?)
	local Hud, Mount = self.ctx:Get("Hud"), self.ctx:Get("Mount")
	local what, over = nil, nil
	if me and Hud and Mount and not self.busy and not Mount:Busy() then
		what, over = self:_find(me)
	end
	if self.tray and what ~= "invitation" then
		self:_close()
	end
	if self.tray then
		what, over = nil, nil -- the faces are up: nothing to tap over her
	end
	if (self.offer and self.offer.key) == what then
		return
	end
	self:_quiet()
	if what and over then
		self.offer = {
			key = what,
			stop = self.prompts:Offer(Hud, "work.post", {
				icon = ICON[what],
				at = over,
				reach = HomeConfig.ROUND[4] + Config.POST.chest.beyond,
				order = ORDER[what],
				fn = function()
					if what == "invitation" then
						self:_choose()
					elseif what == "door" then
						task.spawn(function()
							self.ctx:Get("Home"):Go()
						end)
					else
						self:_use(what)
					end
				end,
			}),
		}
	end
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Post:Look(at: Vector3?)
	local me = self:_me()
	local moved = me and self.was and (me.Position - self.was).Magnitude > 1.5
	self.was = me and me.Position
	self.still = if moved or not me then 0 else self.still + 0.25
	self:_chests()
	self:_camps(me)
	self:_offers(at and me)
	-- a mark is gone when its time is over, or when she has come there
	for id, mark in table.clone(self.marks) do
		if
			self.clock >= mark.till
			or me and flat(me.Position, Vector3.new(mark.x, 0, mark.z)) < HomeConfig.NEAR
		then
			self:_unmark(id)
		end
	end
end

function Post:Step(dt: number)
	self.clock += dt
	if next(self.chests) == nil then
		return
	end
	local Mount = self.ctx:Get("Mount")
	local me = self:_me()
	for _, one in self.chests do
		local body = Mount and Mount:Body(one.user)
		if body and not body.gone and me and flat(body.place.Position, me.Position) < SEEN then
			local scale = math.clamp(body.height / 14, 0.35, 0.9)
			local bob = 0.6 * math.sin(self.clock * 2)
			one.picture:Scale(scale)
			one.picture:PivotTo(
				body.place * CFrame.new(body.height * 0.6 + 4 * scale, body.height * 0.4 + bob, 2),
				self.clock
			)
		end
	end
end

function Post:Destroy()
	self:_quiet()
	self:_close()
	for id in table.clone(self.marks) do
		self:_unmark(id)
	end
	for name in table.clone(self.chests) do
		self:_drop(name)
	end
	for name, one in table.clone(self.camps) do
		self.ctx.World.Kit:Drop(one.thing)
		self.camps[name] = nil
	end
end

return Post
