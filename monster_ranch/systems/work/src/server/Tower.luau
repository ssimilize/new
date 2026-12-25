--[[
	Tower, server: what comes out of the call tower is used (design/wild/home/WORK.md 2). The rules: shared/Tower, the numbers:
	Config.TOWER.

	  shell       at the washing line, riding: she picks one of three pictures, and the monster she rides dreams of it for a game day.
	              Everybody sees the thought over it. A dream takes the wish when system dreams offers Dreams:Wish
	  fanfares    near a wild one: her next fight (within a minute) goes to her own song, heard and seen by everybody. It is spent only
	              when a fight really begins. The beat is a quarter second longer when system ring offers Ring:Slow
	  dinnerbell  the great bell in her yard: every friend on this server hears it once and is shown the way to her gate. Then it is
	              small again and whoever made it gets up
	  horn        the great horn in her yard: the next Hill to wake is the one of her own land nearest her gate (Hills:Want; in front
	              of the gate itself when system hills offers Hills:Come). Then it is small again

		local tower = Tower.new(ctx, { Mount, Friends, Home, Big, Wild = fn(), Ring = fn(), Hills = fn(), Dreams = fn() -> system | nil,
			Have = fn(player, id) -> boolean, Use = fn(player, id) -> boolean })
		tower:Do(player, what, key?) -> ok, news | why       news = { n } | { n, till }
		tower:Fresh(player, work)      a new bell or horn stands in the yard: day says so
		tower:Fight(player)  tower:Over(player)      a fight of hers has begun, has ended
		tower:Come(player)        tower:Step() once a second        tower:Go(player)

	Save      lullaby = nil | { id = monster id, wish, till }, bell, horn = nil | "fresh" (it can be used) | "laid" (it has to become small)
	Global    lullabies = { [u<id>] = { key = body key, wish, till } }, songs = { [u<id>] = { till } }
	Events    Rung { user, x, z }: to her friends here        Blown { user }: to everybody

	The laziest cheats: a shell or fanfare without one on the line, a picture that is not one of the three, somebody else's monster,
	fanfares with no wild one near or in a fight already, a bell with no friend here (it is not spent), a bell or horn twice, from afar
	or somebody else's, a horn while a Hill is awake (it is not spent).
]]
local replicated = game:GetService("ReplicatedStorage")
local Lands = require(replicated.Content.Lands)
local HillsConfig = require(replicated.Systems.Hills.Config)
local HomeConfig = require(replicated.Systems.Home.Config)
local HomeRules = require(replicated.Systems.Home.Rules)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Tower)

local Tower = {}
Tower.__index = Tower

local BELL, HORN = "made_dinnerbell", "made_horn"
local GREAT = { bell = BELL, horn = HORN }
local FRESH = { dinnerbell = "bell", horn = "horn" } -- what day says is new, and its place in the save

function Tower.new(ctx: any, tools: any): any
	local global = ctx:Global()
	global.lullabies, global.songs = {}, {}
	return setmetatable({ ctx = ctx, tools = tools, armed = {} }, Tower)
end

function Tower:_tell(kind: string, player: any, row: any)
	local name = "u" .. player.UserId
	self.ctx:Global()[kind][name] = row
	self.ctx:DirtyGlobal(kind, name)
end

-- The one of her own she rides or walks with, by its id.
function Tower:_lead(player: any): string?
	local key = self.tools.Mount:Lead(player)
	if not key then
		return nil
	end
	local user, id = self.tools.Friends:Of(key)
	return if user == player.UserId and self.tools.Friends:Get(player, id) then id else nil
end

function Tower:_hears(player: any, lullaby: any)
	self:_tell("lullabies", player, lullaby and {
		key = self.tools.Friends:Key(player, lullaby.id),
		wish = lullaby.wish,
		till = lullaby.till,
	})
end

function Tower:_shell(player: any, wish: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	if not Rules.wish(wish) or not tools.Have(player, "shell") then
		return false, "Not just now."
	end
	local id = self:_lead(player)
	if not id or tools.Mount:Afoot(player) or tools.Mount:Busy(player) then
		return false, "Ride the one who shall dream."
	end
	local x, z = tools.Home:Spot(player, Config.LINE.x, Config.LINE.z)
	if not x or not tools.Mount:Near(player, x, z, Config.LINE.near) then
		return false, "It is too far away."
	end
	local old, now = save.lullaby, self.ctx:Exact()
	if Rules.dreams(old, now) and old.id == id and old.wish == wish then
		return false, "It dreams of that already."
	elseif not tools.Use(player, "shell") then
		return false, "Not just now."
	end
	save.lullaby = { id = id, wish = wish, till = now + Config.TOWER.shell.seconds }
	self:_hears(player, save.lullaby)
	local Dreams = tools.Dreams()
	if Dreams and Dreams.Wish then
		Dreams:Wish(player, id, wish)
	end
	self.ctx:RequestSave(player)
	return true, { n = 1, till = save.lullaby.till }
end

-- Armed only: nothing is spent until a fight of hers begins.
function Tower:_fanfares(player: any): (boolean, any)
	local tools, now = self.tools, self.ctx:Exact()
	local Ring, Wild, at = tools.Ring(), tools.Wild(), tools.Mount:Where(player)
	if not Ring or not tools.Have(player, "fanfares") or Ring:Of(player) then
		return false, "Not just now."
	elseif self.armed[player] and now < self.armed[player] then
		return false, "Not just now."
	elseif not at or not Wild or not Wild:Near(at.x, at.z, Config.TOWER.song.near)[1] then
		return false, "It is too far away."
	end
	self.armed[player] = now + Config.TOWER.song.armed
	return true, { n = 0, till = self.armed[player] }
end

function Tower:Fight(player: any)
	local till = self.armed[player]
	self.armed[player] = nil
	local now = self.ctx:Exact()
	if not till or now >= till or not self.tools.Use(player, "fanfares") then
		return
	end
	self:_tell("songs", player, { till = now + Config.TOWER.song.long })
	local Ring = self.tools.Ring()
	if Ring and Ring.Slow then
		Ring:Slow(player, Config.TOWER.song.beat)
	end
end

function Tower:Over(player: any)
	if player and self.ctx:Global().songs["u" .. player.UserId] then
		self:_tell("songs", player, nil)
	end
end

-- The great one in the yard, fresh and near enough: or why not.
function Tower:_great(player: any, what: string, size: number): string?
	local tools, save = self.tools, self.ctx:Section(player)
	local _, piece = tools.Home:Find(player, GREAT[what])
	if save[what] ~= "fresh" or not piece or piece.size < size or tools.Mount:Busy(player) then
		return "Not just now."
	end
	local x, z = tools.Home:Spot(player, piece.x, piece.z)
	local reach = HomeConfig.ROUND[piece.size + 1] + Config.TOWER[what].beyond
	if not x or not tools.Mount:Near(player, x, z, reach) then
		return "It is too far away."
	end
	return nil
end

-- As the great one of the dye tub does it: it becomes small and its maker gets up. Not possible just now = tried again.
function Tower:_shrink(player: any, what: string)
	local save = self.ctx:Section(player)
	local slot, piece = self.tools.Home:Find(player, GREAT[what])
	if
		not slot
		or piece.size == 0
		or self.tools.Big:SetSize(player, HomeRules.key(player.UserId, slot), 0)
	then
		save[what] = nil
		self.ctx:Dirty(player, what)
	end
end

function Tower:_spend(player: any, what: string)
	self.ctx:Section(player)[what] = "laid"
	self.ctx:Dirty(player, what)
	self.ctx:RequestSave(player)
	self:_shrink(player, what)
end

function Tower:_gate(player: any): (number?, number?)
	return self.tools.Home:Spot(player, HomeConfig.GATE.x, HomeConfig.GATE.z)
end

function Tower:_bell(player: any): (boolean, any)
	local why = self:_great(player, "bell", 2)
	if why then
		return false, why
	end
	local friends = {}
	for _, other in self.ctx:Players() do
		if other ~= player and self.tools.Mount:Friendly(player, other) then
			table.insert(friends, other)
		end
	end
	local x, z = self:_gate(player)
	if #friends == 0 or not x then
		return false, "Nobody is here to hear it."
	end
	self:_spend(player, "bell")
	for _, other in friends do
		self.ctx.Net:Fire(other, "Rung", { user = player.UserId, x = x, z = z })
	end
	return true, { n = #friends }
end

function Tower:_horn(player: any): (boolean, any)
	local why = self:_great(player, "horn", 3)
	if why then
		return false, why
	end
	local Hills = self.tools.Hills()
	local x, z = self:_gate(player)
	if not Hills or not x then
		return false, "Not just now."
	elseif Hills:Awake() then
		return false, "One is awake already."
	end
	local land = Lands.at(x, z)
	local row = Rules.hill(HillsConfig.Rows, land, x, z)
	if not row then
		return false, "Not just now."
	elseif Hills.Come then
		if not Hills:Come(player, x, z) then
			return false, "Not just now."
		end
	else
		-- Any gong that is due becomes hers. Unless somebody else's is turning over already: then it is not spent.
		local at = Hills:Want(player, land, row.n, math.huge)
		local coming = Hills:Next()
		if coming.land ~= land or coming.at ~= at then
			return false, "Not just now."
		end
	end
	self:_spend(player, "horn")
	self.ctx.Net:FireAll("Blown", { user = player.UserId })
	return true, { n = 1 }
end

function Tower:Do(player: any, what: string, key: string?): (boolean, any)
	if what == "shell" then
		return self:_shell(player, key)
	elseif what == "fanfares" then
		return self:_fanfares(player)
	elseif what == "dinnerbell" then
		return self:_bell(player)
	end
	return self:_horn(player)
end

function Tower:Fresh(player: any, work: string)
	local what = FRESH[work]
	if what then
		self.ctx:Section(player)[what] = "fresh"
		self.ctx:Dirty(player, what)
	end
end

function Tower:Come(player: any)
	local save = self.ctx:Section(player)
	local lullaby = save.lullaby
	if Rules.dreams(lullaby, self.ctx:Exact()) and self.tools.Friends:Get(player, lullaby.id) then
		self:_hears(player, lullaby)
	else
		save.lullaby = nil
	end
end

function Tower:Step()
	local now = self.ctx:Exact()
	for _, player in self.ctx:Players() do
		local save = self.ctx:Section(player)
		if save.lullaby and not Rules.dreams(save.lullaby, now) then
			save.lullaby = nil
			self:_hears(player, nil)
		end
		local song = self.ctx:Global().songs["u" .. player.UserId]
		if song and now >= song.till then
			self:_tell("songs", player, nil)
		end
		for what in GREAT do
			if save[what] == "laid" then
				self:_shrink(player, what)
			end
		end
		if save.bell == "fresh" then -- Roblox takes its time to say who is a friend: asked before the bell is rung
			for _, other in self.ctx:Players() do
				if other ~= player then
					self.tools.Mount:Friendly(player, other)
				end
			end
		end
	end
end

function Tower:Go(player: any)
	self.armed[player] = nil
	local name = "u" .. player.UserId
	for _, kind in { "lullabies", "songs" } do
		if self.ctx:Global()[kind][name] then
			self:_tell(kind, player, nil)
		end
	end
end

return Tower
