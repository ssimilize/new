--[[
	Dynamo, server: what comes out of the dynamo (design/wild/home/WORK.md 2). The rules: shared/Dynamo, the numbers: Config.DYNAMO.
	The big wheel needs nothing from here: one rides it on the screen (client/Dynamo).

	  glowworm  at the washing line: for a game day a lamp goes with her wherever she is deep under the ground
	  lamps     at the washing line: for a game day twelve lamps are strung round her yard, seen by everybody
	  thunder   the great one in her yard: every workplace works four times as quickly for ten minutes (not while she is away).
	            Then it is small again and its maker gets up

		local dynamo = Dynamo.new(ctx, { great, Friends, Again = fn(player), Have = fn(player, id) -> boolean, Use = fn(player, id) -> boolean })
		dynamo:Do(player, what) -> ok, news | why          news = { n } | { n, till }
		dynamo:Boost(player, place) -> times               for the day's speeds
		dynamo:Fresh(player, work)      dynamo:Come(player)      dynamo:Step() once a second      dynamo:Go(player)

	Save      worm = nil | till, lamps = nil | till, storm = nil | till, thunder = nil | "fresh" | "laid"
	Session   worm = nil | true, storm = nil | true
	Global    lamps = { [u<id>] = { till } }

	The laziest cheats: a jar or string one does not have, twice, a storm with nobody at work (it is not spent), from afar or without
	the great one.
]]
local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Work.Config)

local Dynamo = {}
Dynamo.__index = Dynamo

local THUNDER = "made_thunder"

local function on(till: number?, now: number): boolean
	return till ~= nil and now < till
end

function Dynamo.new(ctx: any, tools: any): any
	ctx:Global().lamps = {}
	return setmetatable({ ctx = ctx, tools = tools }, Dynamo)
end

function Dynamo:_on(player: any, name: string): boolean
	return on(self.ctx:Section(player)[name], self.ctx:Exact())
end

-- One that lasts: in the save until its hour, and in the session so that she sees it.
function Dynamo:_set(player: any, name: string, till: number?)
	self.ctx:Section(player)[name] = till
	self.ctx:Session(player)[name] = if till then true else nil
	self.ctx:DirtySession(player, name)
end

-- Something off the washing line that lasts: till when, or why not.
function Dynamo:_lasting(
	player: any,
	work: string,
	save: string,
	seconds: number,
	again: string
): (number?, string?)
	local tools = self.tools
	if not tools.Have(player, work) then
		return nil, "Not just now."
	elseif not tools.great:atLine(player) then
		return nil, "It is too far away."
	elseif self:_on(player, save) then
		return nil, again
	end
	tools.Use(player, work)
	self.ctx:RequestSave(player)
	return self.ctx:Exact() + seconds, nil
end

function Dynamo:_glowworm(player: any): (boolean, any)
	local till, why =
		self:_lasting(player, "glowworm", "worm", Config.DYNAMO.worm.seconds, "It is glowing already.")
	if not till then
		return false, why
	end
	self:_set(player, "worm", till)
	return true, { n = 1, till = till }
end

function Dynamo:_lamps(player: any): (boolean, any)
	local till, why =
		self:_lasting(player, "lamps", "lamps", Config.DYNAMO.lamps.seconds, "The lamps are up already.")
	if not till then
		return false, why
	end
	self.ctx:Section(player).lamps = till
	self.tools.great:tell("lamps", player, { till = till })
	return true, { n = 1, till = till }
end

function Dynamo:_shrink(player: any)
	local save = self.ctx:Section(player)
	if save.thunder == "laid" and self.tools.great:shrink(player, THUNDER) then
		save.thunder = nil
		self.ctx:Dirty(player, "thunder")
	end
end

-- Is somebody at a workplace just now?
function Dynamo:_busy(player: any): boolean
	local team = self.tools.Friends:Team(player)
	for _, row in self.ctx:Section(player).places do
		if not table.find(team, row.id) then
			return true
		end
	end
	return false
end

function Dynamo:_thunder(player: any): (boolean, any)
	local save = self.ctx:Section(player)
	if save.thunder ~= "fresh" then
		return false, "Not just now."
	end
	local why = self.tools.great:near(player, THUNDER, 2, Config.DYNAMO.thunder.beyond)
	if why then
		return false, why
	elseif not self:_busy(player) then
		return false, "Nobody is at work."
	end
	save.thunder = "laid"
	self.ctx:Dirty(player, "thunder")
	self:_set(player, "storm", self.ctx:Exact() + Config.DYNAMO.thunder.seconds)
	self:_shrink(player)
	self.tools.Again(player)
	self.ctx:RequestSave(player)
	return true, { n = 1, till = save.storm }
end

function Dynamo:Do(player: any, what: string): (boolean, any)
	if what == "glowworm" then
		return self:_glowworm(player)
	elseif what == "lamps" then
		return self:_lamps(player)
	end
	return self:_thunder(player)
end

function Dynamo:Boost(player: any, _place: string): number
	return if self:_on(player, "storm") then Config.DYNAMO.thunder.times else 1
end

function Dynamo:Fresh(player: any, work: string)
	if work == "thunder" then
		self.ctx:Section(player).thunder = "fresh"
		self.ctx:Dirty(player, "thunder")
	end
end

function Dynamo:Come(player: any)
	local save = self.ctx:Section(player)
	for _, name in { "worm", "storm" } do
		self:_set(player, name, if self:_on(player, name) then save[name] else nil)
	end
	if self:_on(player, "lamps") then
		self.tools.great:tell("lamps", player, { till = save.lamps })
	else
		save.lamps = nil
	end
end

function Dynamo:Step()
	for _, player in self.ctx:Players() do
		local save = self.ctx:Section(player)
		if save.worm and not self:_on(player, "worm") then
			self:_set(player, "worm", nil)
		end
		if save.storm and not self:_on(player, "storm") then
			self:_set(player, "storm", nil)
			self.tools.Again(player) -- what the storm has made is counted, then it goes as before
		end
		if save.lamps and not self:_on(player, "lamps") then
			save.lamps = nil
			self.tools.great:tell("lamps", player, nil)
		end
		self:_shrink(player)
	end
end

function Dynamo:Go(player: any)
	self.tools.great:tell("lamps", player, nil)
end

return Dynamo
