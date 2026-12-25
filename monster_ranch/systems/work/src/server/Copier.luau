--[[
	Copier, server: what comes out of the copier (design/wild/home/WORK.md 2). The rules: shared/Copier, the numbers: Config.COPIER.
	Nothing it makes is worth stars or can be sold, and nothing it has made is made again.

	  paper    out in the land with wild ones near: a paper one of her monster stands where she is, and they all walk up to look at it
	  triple   at the washing line, three times: one more brick in her bag each time
	  mirror   the great one in her yard (it stays): her own team steps out, a fight against herself with her own habits. Once a game day
	  globe    the great one in her yard (it stays), shaken with a friend here: it snows over her ranch for everybody, and every friend
	           here is shown the way to her gate. Once a game day

		local copier = Copier.new(ctx, { great, Friends, Home, Mount, Bag, Big, Wild = fn(), Ring = fn(),
			Have = fn(player, id) -> boolean, Use = fn(player, id) -> boolean })
		copier:Do(player, what) -> ok, news | why          news = { n } | { n, till }
		copier:Come(player)      copier:Step() once a second      copier:Go(player)

	Save      mirror = nil | till, globe = nil | till (not again before)
	Session   mirror = nil | true, globe = nil | true
	Global    papers = { [u<id>] = { x, z, till, line, stuff } }, snows = { [u<id>] = { till } }
	Events    Shaken { user, x, z }: to her friends here

	The laziest cheats: paper or bricks one does not have, a paper one with nobody to look (not spent) or a second one, a brick into a
	full bag, the mirror or the globe from afar, twice a day or in a fight, the globe with no friend here.
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Copier)

local Copier = {}
Copier.__index = Copier

local MIRROR, GLOBE, BRICK = "made_mirror", "made_globe", "home_brick"

local function on(till: number?, now: number): boolean
	return till ~= nil and now < till
end

function Copier.new(ctx: any, tools: any): any
	local global = ctx:Global()
	global.papers, global.snows = {}, {}
	return setmetatable({ ctx = ctx, tools = tools }, Copier)
end

-- Not again for so long: in the save, and in the session so that she is not asked.
function Copier:_rest(player: any, name: string, till: number?)
	self.ctx:Section(player)[name] = till
	self.ctx:Session(player)[name] = if till then true else nil
	self.ctx:DirtySession(player, name)
end

function Copier:_resting(player: any, name: string): boolean
	return on(self.ctx:Section(player)[name], self.ctx:Exact())
end

function Copier:_paper(player: any): (boolean, any)
	local tools, C = self.tools, Config.COPIER.paper
	local at, lead = tools.Mount:Where(player), tools.Mount:Lead(player)
	if not tools.Have(player, "paper") or not at or not lead or tools.Mount:Busy(player) then
		return false, "Not just now."
	elseif self.ctx:Global().papers["u" .. player.UserId] then
		return false, "It stands already."
	end
	local _, id = tools.Friends:Of(lead)
	local monster = id and tools.Friends:Get(player, id)
	local Wild, near = tools.Wild(), {}
	for _, row in if Wild then Wild:Near(at.x, at.z, C.near) else {} do
		if not row.way and not row.held and (not row.only or row.only == player.UserId) then
			table.insert(near, row)
		end
	end
	if not monster or #near == 0 then
		return false, "Nobody is here to look."
	end
	tools.Use(player, "paper")
	local n = math.min(#near, C.herd)
	for index, spot in Rules.round(at.x, at.z, n, C.round) do
		Wild:Tell(near[index].key, "wow", C.seconds, spot.x, spot.z)
	end
	tools.great:tell("papers", player, {
		x = at.x,
		z = at.z,
		till = self.ctx:Exact() + C.seconds,
		line = monster.line,
		stuff = monster.stuff,
	})
	return true, { n = n }
end

function Copier:_triple(player: any): (boolean, any)
	local tools = self.tools
	if not tools.Have(player, "triple") then
		return false, "Not just now."
	elseif not tools.great:atLine(player) then
		return false, "It is too far away."
	elseif tools.Bag:Room(player, "thing") < 1 then
		return false, "Your bag is full."
	end
	tools.Use(player, "triple")
	tools.Bag:Add(player, "thing", BRICK, 1, "copier")
	self.ctx:RequestSave(player)
	return true, { n = 1 }
end

function Copier:_mirror(player: any): (boolean, any)
	local tools = self.tools
	local why = tools.great:near(player, MIRROR, 2, Config.COPIER.mirror.beyond)
	if why then
		return false, why
	elseif self:_resting(player, "mirror") then
		return false, "It is tired of looking. Come back tomorrow."
	end
	local Ring = tools.Ring()
	if not Ring or not Ring.Start then
		return false, "Not just now."
	end
	local team, first = {}, nil
	for _, id in tools.Friends:Team(player) do
		local monster = tools.Friends:Get(player, id)
		if monster then
			first = first or id
			table.insert(team, monster)
		end
	end
	local size = if first then tools.Big:Size(tools.Friends:Key(player, first)) else 0
	local foe = Rules.foe(team, size, Ring.Habit and Ring:Habit(player))
	if not foe then
		return false, "Not just now."
	end
	local fight, no = Ring:Start({ player }, foe)
	if not fight then
		return false, no or "Not just now."
	end
	self:_rest(player, "mirror", self.ctx:Exact() + Config.COPIER.mirror.seconds)
	self.ctx:RequestSave(player)
	return true, { n = 1 }
end

function Copier:_globe(player: any): (boolean, any)
	local tools, ctx = self.tools, self.ctx
	local why = tools.great:near(player, GLOBE, 3, Config.COPIER.globe.beyond)
	if why then
		return false, why
	elseif self:_resting(player, "globe") then
		return false, "The snow has to settle first."
	end
	local friends = {}
	for _, other in ctx:Players() do
		if other ~= player and ctx:IsReady(other) and tools.Mount:Friendly(player, other) then
			table.insert(friends, other)
		end
	end
	local x, z = tools.Home:Spot(player, 0, HomeConfig.GATE.z)
	if #friends == 0 or not x then
		return false, "No friend is here to see it."
	end
	self:_rest(player, "globe", ctx:Exact() + Config.COPIER.globe.seconds)
	tools.great:tell("snows", player, { till = ctx:Exact() + Config.COPIER.globe.snow })
	for _, other in friends do
		ctx.Net:Fire(other, "Shaken", { user = player.UserId, x = x, z = z })
	end
	ctx:RequestSave(player)
	return true, { n = #friends }
end

function Copier:Do(player: any, what: string): (boolean, any)
	if what == "paper" then
		return self:_paper(player)
	elseif what == "triple" then
		return self:_triple(player)
	elseif what == "mirror" then
		return self:_mirror(player)
	end
	return self:_globe(player)
end

function Copier:Come(player: any)
	local save = self.ctx:Section(player)
	for _, name in { "mirror", "globe" } do
		self:_rest(player, name, if self:_resting(player, name) then save[name] else nil)
	end
end

function Copier:Step()
	local now, global = self.ctx:Exact(), self.ctx:Global()
	for _, player in self.ctx:Players() do
		for _, name in { "mirror", "globe" } do
			if self.ctx:Section(player)[name] and not self:_resting(player, name) then
				self:_rest(player, name, nil)
			end
		end
		for _, kind in { "papers", "snows" } do
			local row = global[kind]["u" .. player.UserId]
			if row and now >= row.till then
				self.tools.great:tell(kind, player, nil)
			end
		end
	end
end

function Copier:Go(player: any)
	self.tools.great:tell("papers", player, nil)
	self.tools.great:tell("snows", player, nil)
end

return Copier
