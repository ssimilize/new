--[[
	Dye, server: what comes out of the dye tub is used (design/wild/home/WORK.md 2). All of it is looks: nothing is earned and no
	collection counts it. The rules: shared/Dye, the numbers: Config.DYE.

	  dye         at the washing line, onto the one she rides: it wears a colour for a game day
	  paint       war paint, near a wild one: the one she rides wears stripes and the wild one starts
	  fountain    a great one that stays: who runs through it, on any ranch, wears its colours for a game day and leaves a trail
	  hillcolour  at the great one in her yard: her ranch grows the new colour, and it stays until the next. The great one becomes
	              small and whoever made it gets up

		local dye = Dye.new(ctx, { Mount, Friends, Home, Big, Wild = fn() -> system | nil, Have = fn(player, id) -> boolean,
			Use = fn(player, id) -> boolean })
		dye:Do(player, what) -> ok, news | why       news = { n } | { n, till, coat? } | { n, key }
		dye:Fresh(player)       a new colour for the hill stands in the yard: day says so
		dye:Come(player)        dye:Step() once a second        dye:Go(player)

	Save      dye = nil | { id = monster id | false, coat, till, trail }, pots = pots used so far, tint = nil | index of the hill's colour,
	          hill = nil | "fresh" (it can be poured) | "laid" (the great one has to become small)
	Global    dyes = { [u<id>] = { key = body key | false, coat, till, trail } }, faces = { [u<id>] = { wild, till } },
	          hills = { [u<id>] = index }

	The laziest cheats: a use without one on the line, somebody else's monster, a pot from afar or onto one that wears one, war paint
	with no wild one near or while the face is still on, a fountain that does not stand there or from afar, a hill's colour twice, from
	afar or by somebody else. Where she is is the server's (Mount), never sent.
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local HomeRules = require(replicated.Systems.Home.Rules)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Dye)

local Dye = {}
Dye.__index = Dye

local HILL, FOUNTAIN = "made_hillcolour", "made_fountain"

function Dye.new(ctx: any, tools: any): any
	local global = ctx:Global()
	global.dyes, global.faces, global.hills = {}, {}, {}
	return setmetatable({ ctx = ctx, tools = tools }, Dye)
end

function Dye:_tell(kind: string, player: any, row: any)
	local name = "u" .. player.UserId
	self.ctx:Global()[kind][name] = row
	self.ctx:DirtyGlobal(kind, name)
end

function Dye:_show(player: any, dye: any)
	self:_tell("dyes", player, dye and {
		key = dye.id and self.tools.Friends:Key(player, dye.id) or false,
		coat = dye.coat,
		till = dye.till,
		trail = dye.trail or false,
	})
end

-- The one of her own she rides or walks with, by its id.
function Dye:_lead(player: any): (string?, any)
	local key = self.tools.Mount:Lead(player)
	if not key then
		return nil, nil
	end
	local user, id = self.tools.Friends:Of(key)
	local monster = user == player.UserId and self.tools.Friends:Get(player, id)
	if not monster then
		return nil, nil
	end
	return id, monster
end

function Dye:_wear(player: any, dye: any): (boolean, any)
	local save = self.ctx:Section(player)
	save.dye = dye
	self:_show(player, dye)
	self.ctx:RequestSave(player)
	return true, { n = 1, till = dye.till, coat = dye.coat }
end

function Dye:_pot(player: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	local id, monster = self:_lead(player)
	if not id or tools.Mount:Busy(player) then
		return false, "Ride the one who will wear it."
	end
	local x, z = tools.Home:Spot(player, Config.LINE.x, Config.LINE.z)
	if not x or not tools.Mount:Near(player, x, z, Config.LINE.near) then
		return false, "It is too far away."
	end
	local old, now = save.dye, self.ctx:Exact()
	if Rules.on(old, now) and old.id == id and not old.trail then
		return false, "It wears one already."
	elseif not tools.Use(player, "dye") then
		return false, "Not just now."
	end
	local coat = Rules.coat(save.pots or 0, monster.coat)
	save.pots = (save.pots or 0) + 1
	return self:_wear(player, { id = id, coat = coat, till = now + Config.DYE.seconds })
end

-- The nearest wild one that takes notice of her.
function Dye:_wild(player: any): any
	local Wild, at = self.tools.Wild(), self.tools.Mount:Where(player)
	for _, row in if Wild and at then Wild:Near(at.x, at.z, Config.DYE.face.near) else {} do
		if not row.held and (not row.only or row.only == player.UserId) then
			return row
		end
	end
	return nil
end

function Dye:_paint(player: any): (boolean, any)
	local tools = self.tools
	local face = self.ctx:Global().faces["u" .. player.UserId]
	if not tools.Have(player, "paint") or Rules.on(face, self.ctx:Exact()) then
		return false, "Not just now."
	elseif not self:_lead(player) or tools.Mount:Afoot(player) or tools.Mount:Busy(player) then
		return false, "Ride the one who will wear it."
	end
	local wild = self:_wild(player)
	if not wild then
		return false, "It is too far away."
	elseif not tools.Use(player, "paint") then
		return false, "Not just now."
	end
	self:_tell("faces", player, { wild = wild.key, till = self.ctx:Exact() + Config.DYE.face.seconds })
	return true, { n = 1, key = wild.key }
end

-- The great one that stands on the ranch she is on, whoever's it is.
function Dye:_fountain(player: any): (boolean, any)
	local tools = self.tools
	local at = tools.Mount:Where(player)
	if not at or tools.Mount:Busy(player) then
		return false, "Not just now."
	end
	local owner = tools.Home:Owner(at.x, at.z, at.y)
	local piece = nil
	if owner then
		_, piece = tools.Home:Find(owner, FOUNTAIN)
	end
	if not piece or piece.size < 2 then
		return false, "There is no such place here."
	end
	local x, z = tools.Home:Spot(owner, piece.x, piece.z)
	if not tools.Mount:Near(player, x, z, HomeConfig.ROUND[piece.size + 1] + Config.DYE.fountain.beyond) then
		return false, "It is too far away."
	end
	local id = self:_lead(player)
	return self:_wear(player, {
		id = id or false,
		coat = Config.DYE.fountain.coat,
		till = self.ctx:Exact() + Config.DYE.seconds,
		trail = true,
	})
end

-- As the bridge of the press does: the great one in the yard becomes small. Not possible just now = tried again.
function Dye:_shrink(player: any)
	local save = self.ctx:Section(player)
	local slot, piece = self.tools.Home:Find(player, HILL)
	if
		not slot
		or piece.size == 0
		or self.tools.Big:SetSize(player, HomeRules.key(player.UserId, slot), 0)
	then
		save.hill = nil
		self.ctx:Dirty(player, "hill")
	end
end

function Dye:_hill(player: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	local _, piece = tools.Home:Find(player, HILL)
	if save.hill ~= "fresh" or not piece or piece.size < 2 or tools.Mount:Busy(player) then
		return false, "Not just now."
	end
	local x, z = tools.Home:Spot(player, piece.x, piece.z)
	if
		not x or not tools.Mount:Near(player, x, z, HomeConfig.ROUND[piece.size + 1] + Config.DYE.hill.beyond)
	then
		return false, "It is too far away."
	end
	save.tint, save.hill = Rules.hill(save.tint), "laid"
	self.ctx:Dirty(player, "hill")
	self:_tell("hills", player, save.tint)
	self.ctx:RequestSave(player)
	self:_shrink(player)
	return true, { n = 1 }
end

local DO = { dye = Dye._pot, paint = Dye._paint, fountain = Dye._fountain, hillcolour = Dye._hill }

function Dye:Do(player: any, what: string): (boolean, any)
	return DO[what](self, player)
end

function Dye:Fresh(player: any)
	self.ctx:Section(player).hill = "fresh"
	self.ctx:Dirty(player, "hill")
end

function Dye:Come(player: any)
	local save = self.ctx:Section(player)
	local dye = save.dye
	if Rules.on(dye, self.ctx:Exact()) and (not dye.id or self.tools.Friends:Get(player, dye.id)) then
		self:_show(player, dye)
	else
		save.dye = nil
	end
	if save.tint then
		self:_tell("hills", player, save.tint)
	end
end

function Dye:Step()
	local now = self.ctx:Exact()
	for _, player in self.ctx:Players() do
		local save = self.ctx:Section(player)
		if save.dye and not Rules.on(save.dye, now) then
			save.dye = nil
			self:_show(player, nil)
		end
		local face = self.ctx:Global().faces["u" .. player.UserId]
		if face and not Rules.on(face, now) then
			self:_tell("faces", player, nil)
		end
		if save.hill == "laid" then
			self:_shrink(player)
		end
	end
end

function Dye:Go(player: any)
	local name = "u" .. player.UserId
	for _, kind in { "dyes", "faces", "hills" } do
		if self.ctx:Global()[kind][name] then
			self:_tell(kind, player, nil)
		end
	end
end

return Dye
