--[[
	Post, server: what goes out of the post is used (design/wild/home/WORK.md 2). The rules: shared/Post, the numbers: Config.POST.

	  invitation  at the washing line, one of the faces she has met: that one is the next to come. System home takes it in when it offers
	              Home:Expect; until then it waits outside her gate, for her eyes only, for a game day
	  parcels     at the washing line: a friend on this server who has had none today gets one treat out of her bag, and one of another
	              kind comes back. Nothing goes when there is no treat, no friend or no room over there
	  chest       the great one in her yard (it stays): whistled down, it comes beside her and so many things more find room, for a game
	              day. Whistled from the yard or from anywhere
	  camp        the great one in her yard: out in the land, one of her houses comes down where she stands and stays a game day. Friends
	              here are shown the way. Then the great one is small again and its maker gets up

		local post = Post.new(ctx, { Mount, Friends, Home, Bag, Big, Wild = fn() -> system | nil,
			Have = fn(player, id) -> boolean, Use = fn(player, id) -> boolean })
		post:Do(player, what, key?) -> ok, news | why       news = { n } | { n, till } | { n, x, z } | { n, id, user }
		post:Room(player, kind) -> more            for Bag:RegisterRoom
		post:Fresh(player, work)      a new camp stands in the yard: day says so
		post:Come(player)      post:Step() once a second      post:Go(player)

	Save      chest = nil | till, camp = nil | "fresh" (it can be used) | "laid" (it has to become small),
	          tent = nil | { x, z, till }, sent = { [u<id>] = day of the last parcel }
	Global    chests = { [u<id>] = { till } }, camps = { [u<id>] = { x, z, till } }
	Events    Parcel { user, id }: to the friend who got it      Camped { user, x, z }: to her friends here

	The laziest cheats: an invitation or parcel without one on the line, a face she has never met or a legend, a second guest, a parcel
	with an empty basket, to nobody, to a stranger, twice a day to one friend or into a full basket (none is spent), a chest or camp
	without the great one, twice, a camp over somebody's home.
]]
local replicated = game:GetService("ReplicatedStorage")
local Calendar = require(replicated.Content.Calendar)
local Foods = require(replicated.Content.Foods)
local Lands = require(replicated.Content.Lands)
local Lines = require(replicated.Content.Lines)
local HomeRules = require(replicated.Systems.Home.Rules)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Post)

local Post = {}
Post.__index = Post

local CHEST, CAMP = "made_chest", "made_camp"

function Post.new(ctx: any, tools: any): any
	local global = ctx:Global()
	global.chests, global.camps = {}, {}
	return setmetatable({ ctx = ctx, tools = tools, guests = {} }, Post)
end

function Post:_tell(kind: string, player: any, row: any)
	local name = "u" .. player.UserId
	self.ctx:Global()[kind][name] = row
	self.ctx:DirtyGlobal(kind, name)
end

local function on(till: number?, now: number): boolean
	return till ~= nil and now < till
end

function Post:_atLine(player: any): boolean
	local x, z = self.tools.Home:Spot(player, Config.LINE.x, Config.LINE.z)
	return x ~= nil and self.tools.Mount:Near(player, x, z, Config.LINE.near)
end

-- Is the great one of hers there and large enough to do it?
function Post:_great(player: any, recipe: string, size: number): boolean
	local _, piece = self.tools.Home:Find(player, recipe)
	return piece ~= nil and piece.size >= size
end

-- ─── The invitation ──────────────────────────────────────────────────────────────────

function Post:_met(player: any, line: string): boolean
	local tools = self.tools
	if tools.Friends:Has(player, line) or (tools.Friends:Trust(player, line, 0)) > 0 then
		return true
	end
	for _, guest in tools.Home:Guests(player) do
		if guest.line == line then
			return true
		end
	end
	return false
end

function Post:_invitation(player: any, line: any): (boolean, any)
	local tools = self.tools
	if not tools.Have(player, "invitation") or not Rules.invitable(line, Lines.ById, Lands.open) then
		return false, "Not just now."
	elseif not self:_atLine(player) then
		return false, "It is too far away."
	elseif not self:_met(player, line) then
		return false, "You have not met that one."
	end
	local Wild, waiting = tools.Wild(), self.guests[player]
	if waiting and Wild and Wild:Get(waiting) then
		return false, "Somebody is coming already."
	end
	local stuff = Lands.ById[Lines.ById[line].world].stuff
	if tools.Home.Expect then
		if not tools.Home:Expect(player, line, stuff) then
			return false, "Not just now."
		end
		tools.Use(player, "invitation")
		return true, { n = 1 }
	end
	local x, z = tools.Home:Spot(player, 0, Config.POST.invitation.out)
	local key = x
		and Wild
		and Wild:Spawn({
			line = line,
			stuff = stuff,
			size = 0,
			x = x,
			z = z,
			only = player.UserId,
			life = Config.POST.invitation.seconds,
		})
	if not key then
		return false, "Not just now."
	end
	self.guests[player] = key
	tools.Use(player, "invitation")
	return true, { n = 1, x = x, z = z }
end

-- ─── Parcels ─────────────────────────────────────────────────────────────────────────

function Post:_parcels(player: any): (boolean, any)
	local tools, ctx = self.tools, self.ctx
	if not tools.Have(player, "parcels") then
		return false, "Not just now."
	elseif not self:_atLine(player) then
		return false, "It is too far away."
	end
	local save, today = ctx:Section(player), Calendar.day(ctx:Now())
	local friends, waiting, roomy = 0, 0, nil
	for _, other in ctx:Players() do
		if other ~= player and ctx:IsReady(other) and tools.Mount:Friendly(player, other) then
			friends += 1
			if (save.sent or {})["u" .. other.UserId] ~= today then
				waiting += 1
				if not roomy and tools.Bag:Room(other, "treat") >= 1 then
					roomy = other
				end
			end
		end
	end
	local have = {}
	for _, food in Foods.List do
		have[food.id] = tools.Bag:Count(player, "treat", food.id)
	end
	local given = Rules.treat(have)
	if friends == 0 then
		return false, "No friend is here to get it."
	elseif waiting == 0 then
		return false, "Every friend here has one already."
	elseif not roomy then
		return false, "Their baskets are full."
	elseif not given then
		return false, "Your basket is empty."
	elseif not tools.Bag:Take(player, "treat", given, 1, "parcel") then
		return false, "Your basket is empty."
	end
	tools.Use(player, "parcels")
	tools.Bag:Add(roomy, "treat", given, 1, "parcel")
	local open = {}
	for _, food in Foods.List do
		if Lands.open(food.world) then
			table.insert(open, food.id)
		end
	end
	local back = Rules.back(open, given, today + roomy.UserId)
	tools.Bag:Add(player, "treat", back, 1, "parcel")
	save.sent = save.sent or {}
	for name, day in save.sent do
		if day ~= today then
			save.sent[name] = nil
		end
	end
	save.sent["u" .. roomy.UserId] = today
	ctx.Net:Fire(roomy, "Parcel", { user = player.UserId, id = given })
	ctx:RequestSave(player)
	ctx:RequestSave(roomy)
	return true, { n = 1, id = back, user = roomy.UserId }
end

-- ─── The flying chest ────────────────────────────────────────────────────────────────

function Post:_chest(player: any): (boolean, any)
	local save, now = self.ctx:Section(player), self.ctx:Exact()
	if not self:_great(player, CHEST, 2) or not self.tools.Mount:Where(player) then
		return false, "Not just now."
	elseif on(save.chest, now) then
		return false, "It is down already."
	end
	save.chest = now + Config.POST.chest.seconds
	self:_tell("chests", player, { till = save.chest })
	self.ctx:RequestSave(player)
	return true, { n = 1, till = save.chest }
end

function Post:Room(player: any, kind: string): number
	if kind ~= "thing" or not self.ctx:IsReady(player) then
		return 0
	end
	return if on(self.ctx:Section(player).chest, self.ctx:Exact()) then Config.POST.chest.room else 0
end

-- ─── The camp in the air ─────────────────────────────────────────────────────────────

-- As the great bell does it: it becomes small and its maker gets up. Not possible just now = tried again.
function Post:_shrink(player: any)
	local save = self.ctx:Section(player)
	local slot, piece = self.tools.Home:Find(player, CAMP)
	if
		not slot
		or piece.size == 0
		or self.tools.Big:SetSize(player, HomeRules.key(player.UserId, slot), 0)
	then
		save.camp = nil
		self.ctx:Dirty(player, "camp")
	end
end

function Post:_camp(player: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	local at = tools.Mount:Where(player)
	if save.camp ~= "fresh" or not self:_great(player, CAMP, 3) or not at or tools.Mount:Busy(player) then
		return false, "Not just now."
	elseif tools.Home:Owner(at.x, at.z) then
		return false, "Not over a home."
	end
	save.tent = { x = at.x, z = at.z, till = self.ctx:Exact() + Config.POST.camp.seconds }
	save.camp = "laid"
	self.ctx:Dirty(player, "camp")
	self:_tell("camps", player, table.clone(save.tent))
	self:_shrink(player)
	for _, other in self.ctx:Players() do
		if other ~= player and tools.Mount:Friendly(player, other) then
			self.ctx.Net:Fire(other, "Camped", { user = player.UserId, x = at.x, z = at.z })
		end
	end
	self.ctx:RequestSave(player)
	return true, { n = 1, till = save.tent.till }
end

function Post:Do(player: any, what: string, key: string?): (boolean, any)
	if what == "invitation" then
		return self:_invitation(player, key)
	elseif what == "parcels" then
		return self:_parcels(player)
	elseif what == "chest" then
		return self:_chest(player)
	end
	return self:_camp(player)
end

function Post:Fresh(player: any, work: string)
	if work == "camp" then
		self.ctx:Section(player).camp = "fresh"
		self.ctx:Dirty(player, "camp")
	end
end

function Post:Come(player: any)
	local save, now = self.ctx:Section(player), self.ctx:Exact()
	if on(save.chest, now) then
		self:_tell("chests", player, { till = save.chest })
	else
		save.chest = nil
	end
	if save.tent and on(save.tent.till, now) then
		self:_tell("camps", player, table.clone(save.tent))
	else
		save.tent = nil
	end
end

function Post:Step()
	local now = self.ctx:Exact()
	for _, player in self.ctx:Players() do
		local save = self.ctx:Section(player)
		if save.chest and now >= save.chest then
			save.chest = nil
			self:_tell("chests", player, nil)
		end
		if save.tent and now >= save.tent.till then
			save.tent = nil
			self:_tell("camps", player, nil)
		end
		if save.camp == "laid" then
			self:_shrink(player)
		end
		if save.camp == "fresh" or (save.line.parcels or 0) > 0 then
			-- Roblox takes its time to say who is a friend: asked before it matters
			for _, other in self.ctx:Players() do
				if other ~= player then
					self.tools.Mount:Friendly(player, other)
				end
			end
		end
	end
end

function Post:Go(player: any)
	local key, Wild = self.guests[player], self.tools.Wild()
	self.guests[player] = nil
	if key and Wild and Wild:Get(key) then
		Wild:Remove(key, "gone")
	end
	local name = "u" .. player.UserId
	for _, kind in { "chests", "camps" } do
		if self.ctx:Global()[kind][name] then
			self:_tell(kind, player, nil)
		end
	end
end

return Post
