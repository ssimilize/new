--[[
	Press, server: what comes out of the press is used (design/wild/home/WORK.md 2). The spring needs nothing from here: it throws whoever
	steps on it on her own screen, and nothing has a value.

	  medal      pinned on the monster she rides, for ever: the newest first time it has lived is the picture
	  dominoes   on her own ranch: twelve bricks in a row, in front of her, the way she looks (home's bricks; system chain makes them fall)
	  bridge     laid from her feet the way she looks, for a game day; the great one in the yard becomes small and whoever made it gets up.
	             Everybody walks on it, and each new one who passes the middle stone waves to her
	  stone      pressed against stars, one that no step asked for: only while her stars hold the whole price of the home's next step
	             and this stone's on top; so many a real day, dearer and dearer (Config.BUY)

		local press = Press.new(ctx, { Mount, Friends, Home, Big, Bag, Height = fn(x, z) -> y | nil, Use = fn(player, id) -> boolean,
			Stamping = fn(player) -> boolean (somebody awake is at the press), Stack = fn(player, n) (stones into the wall) })
		press:Do(player, what) -> ok, news | why        news = { n } | { n, till }
		press:Stone(player) -> ok, news | why           news = { n, price } | { short = true } | { done = true }
		press:Fresh(player)      a new bridge stands in the yard: day says so
		press:Come(player)       press:Step() once a second       press:Go(player)

	Save      medals = { [monster id] = { kind, land, size, day } }, bridge = nil | "fresh" (it can be laid) | "laid" (it has to become small),
	          span = nil | { x, y, z, yaw, rise, till, met = { [u<id>] = true } }, bought = nil | { day, n }: stones against stars today
	Global    medals = { [body key] = { kind, land, size } }        bridges = { [u<id>] = { x, y, z, yaw, rise, till } }
	Events    Waved { user }: to the owner of a bridge

	The laziest cheats: using what is not on the line, a second medal for the same one, bricks on somebody else's ranch or on a full one,
	a bridge twice (one bridge, one laying), a bridge over a home, a stone from afar, with the stars of the next step, or past the day's
	last. Where she is and where she looks is the server's (Mount), never sent.
]]
local replicated = game:GetService("ReplicatedStorage")
local Calendar = require(replicated.Content.Calendar)
local HomeConfig = require(replicated.Systems.Home.Config)
local HomeRules = require(replicated.Systems.Home.Rules)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Press)

local Press = {}
Press.__index = Press

local BRIDGE = "made_bridge"
local BRICK = "home_brick"

function Press.new(ctx: any, tools: any): any
	ctx:Global().medals, ctx:Global().bridges = {}, {}
	return setmetatable({ ctx = ctx, tools = tools, keys = {} }, Press)
end

local function name(player: any): string
	return "u" .. player.UserId
end

function Press:_hang(player: any, id: string, picture: any)
	local key = self.tools.Friends:Key(player, id)
	self.keys[player] = self.keys[player] or {}
	self.keys[player][key] = true
	self.ctx:Global().medals[key] = { kind = picture.kind, land = picture.land, size = picture.size }
	self.ctx:DirtyGlobal("medals", key)
end

function Press:_medal(player: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	local key = tools.Mount:Lead(player)
	local user, id
	if key then
		user, id = tools.Friends:Of(key)
	end
	local monster = user == player.UserId and tools.Friends:Get(player, id)
	if not monster then
		return false, "Ride the one who shall wear it."
	end
	local medals = save.medals or {}
	if medals[id] then
		return false, "It wears one already."
	end
	local picture = Rules.picture(monster.memories or {})
	if not picture then
		return false, "It has no picture yet."
	elseif not tools.Use(player, "medal") then
		return false, "Not just now."
	end
	medals[id], save.medals = picture, medals
	self.ctx:Dirty(player, "medals")
	self:_hang(player, id, picture)
	self.ctx:RequestSave(player)
	return true, { n = 1 }
end

function Press:_dominoes(player: any): (boolean, any)
	local tools = self.tools
	local at = tools.Mount:Where(player)
	if not at or tools.Home:Owner(at.x, at.z, at.y) ~= player then
		return false, "Only on your own ranch."
	end
	local pieces, step = tools.Home:Pieces(player), tools.Home:Step(player)
	if HomeRules.count(pieces) + Config.DOMINOES.n > HomeConfig.STEPS[step].pieces then
		return false, "The hill is full. Put something away first."
	end
	local frame = tools.Home:Frame(player)
	local here = frame:PointToObjectSpace(Vector3.new(at.x, frame.Position.Y, at.z))
	local way = frame:VectorToObjectSpace(Vector3.new(-math.sin(at.r), 0, -math.cos(at.r)))
	local row = Rules.row(function(x, z)
		return (HomeRules.fits(pieces, step, BRICK, x, z, 1))
	end, here.X, here.Z, way.X, way.Z)
	if not row then
		return false, "They want to stand in a row. Make some room."
	elseif not tools.Use(player, "dominoes") then
		return false, "Not just now."
	end
	for _, one in row do
		tools.Home:Add(player, BRICK, one.x, one.z, one.turn)
	end
	return true, { n = #row }
end

function Press:_show(player: any, span: any)
	self.ctx:Global().bridges[name(player)] = span
		and { x = span.x, y = span.y, z = span.z, yaw = span.yaw, rise = span.rise, till = span.till }
	self.ctx:DirtyGlobal("bridges", name(player))
end

-- The great one in the yard becomes the last small stone, and whose light was in it gets up. false = not just now, tried again.
function Press:_shrink(player: any)
	local save = self.ctx:Section(player)
	local slot, piece = self.tools.Home:Find(player, BRIDGE)
	if
		not slot
		or piece.size == 0
		or self.tools.Big:SetSize(player, HomeRules.key(player.UserId, slot), 0)
	then
		save.bridge = nil
		self.ctx:Dirty(player, "bridge")
	end
end

function Press:_bridge(player: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	local out = self.ctx:Global().bridges[name(player)]
	if out then
		return true, { n = 1, till = out.till } -- the answer got lost
	end
	local _, piece = tools.Home:Find(player, BRIDGE)
	local at = tools.Mount:Where(player)
	if save.bridge ~= "fresh" or not piece or piece.size < 3 or not at or tools.Mount:Busy(player) then
		return false, "Not just now."
	end
	local endX, endZ = Rules.ends(at.x, at.z, at.r)
	local span: any = Rules.span(at.x, at.y, at.z, at.r, tools.Height(endX, endZ) or at.y)
	for _, spot in { { at.x, at.z }, { span.x, span.z }, { endX, endZ } } do
		if tools.Home:Owner(spot[1], spot[2]) then
			return false, "Not over a home."
		end
	end
	span.till, span.met = self.ctx:Exact() + Config.BRIDGE.seconds, {}
	save.bridge, save.span = "laid", span
	self.ctx:Dirty(player, "bridge")
	self:_show(player, span)
	self.ctx:RequestSave(player)
	self:_shrink(player)
	return true, { n = 1, till = span.till }
end

function Press:Stone(player: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	local _, piece = tools.Home:Find(player, "work_press")
	if not piece then
		return false, "There is no such place here."
	end
	local x, z = tools.Home:Spot(player, piece.x, piece.z)
	if not tools.Mount:Near(player, x, z, Config.NEAR) then
		return false, "It is too far away."
	elseif not tools.Stamping(player) then
		return false, "Nobody is there just now."
	end
	local today = Calendar.day(self.ctx:Now())
	local price = Rules.price(save.bought, today)
	if not price then
		return true, { done = true }
	end
	local after = HomeConfig.STEPS[tools.Home:Step(player) + 1]
	if
		tools.Bag:Count(player, "star", "all") < price + (if after then after.stars else 0)
		or not tools.Bag:Take(player, "star", "all", price, "stone")
	then
		return true, { short = true }
	end
	local had = if save.bought and save.bought.day == today then save.bought.n else 0
	save.bought = { day = today, n = had + 1 }
	self.ctx:Dirty(player, "bought")
	tools.Stack(player, 1)
	self.ctx:RequestSave(player)
	return true, { n = 1, price = price }
end

function Press:Do(player: any, what: string): (boolean, any)
	if what == "medal" then
		return self:_medal(player)
	elseif what == "dominoes" then
		return self:_dominoes(player)
	end
	return self:_bridge(player)
end

function Press:Fresh(player: any)
	self.ctx:Section(player).bridge = "fresh"
	self.ctx:Dirty(player, "bridge")
end

function Press:Come(player: any)
	local save = self.ctx:Section(player)
	for id, picture in save.medals or {} do
		if self.tools.Friends:Get(player, id) then -- one may have gone to a friend for good
			self:_hang(player, id, picture)
		end
	end
	if save.span and save.span.till > self.ctx:Exact() then
		self:_show(player, save.span) -- the land is the same on every server
	end
end

function Press:Step()
	local now = self.ctx:Exact()
	for _, player in self.ctx:Players() do
		local save = self.ctx:Section(player)
		if save.bridge == "laid" then
			self:_shrink(player)
		end
		local span = save.span
		if span and now >= span.till then
			save.span = nil
			self:_show(player, nil)
		elseif span then
			for _, other in self.tools.Mount:Within(span.x, span.z, Config.BRIDGE.wave) do
				local at = self.tools.Mount:Where(other)
				if
					other ~= player
					and not span.met[name(other)]
					and at
					and Rules.on(span, at.x, at.y, at.z)
				then
					span.met[name(other)] = true
					self.ctx.Net:Fire(player, "Waved", { user = other.UserId })
				end
			end
		end
	end
end

function Press:Go(player: any)
	for key in self.keys[player] or {} do
		self.ctx:Global().medals[key] = nil
		self.ctx:DirtyGlobal("medals", key)
	end
	self.keys[player] = nil
	if self.ctx:Global().bridges[name(player)] then
		self:_show(player, nil)
	end
end

return Press
