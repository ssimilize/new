--[[
	Collector, server: what comes out of the collector (design/wild/home/WORK.md 2). The rules: shared/Collector, the numbers:
	Config.COLLECTOR. The moon needs nothing from here: it hangs in the yard and the jumps are made on the screen (client/Collector).

	  button    at the washing line: a thread to the nearest open activity of her land that she has never done (Tasks:Open, Tasks:Ever)
	  stardust  at the washing line: for a minute she jumps three times as high. When system powers offers Powers:Refresh(player, seconds)
	            her trick is ready without the wait for that minute as well
	  net       the great one, thrown anywhere: everything finished on the tables at home comes in. Then it is small again

		local collector = Collector.new(ctx, { great, Home, Mount, Tasks = fn(), Powers = fn(), Fetch = fn(player) -> n,
			Have = fn(player, id) -> boolean, Use = fn(player, id) -> boolean })
		collector:Do(player, what) -> ok, news | why          news = { n } | { n, till } | { n, x, z }
		collector:Fresh(player, work)      a new great one stands in the yard: day says so
		collector:Come(player)      collector:Step() once a second

	Save      stars = nil | till, net = nil | "fresh" | "laid"
	Session   stars = nil | true

	The laziest cheats: a button or stardust one does not have, stardust twice, a net with nothing lying about (it is not spent), from
	afar or without the great one.
]]
local replicated = game:GetService("ReplicatedStorage")
local Lands = require(replicated.Content.Lands)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Collector)

local Collector = {}
Collector.__index = Collector

local NET = "made_net"

function Collector.new(ctx: any, tools: any): any
	return setmetatable({ ctx = ctx, tools = tools }, Collector)
end

function Collector:_stars(player: any, till: number?)
	self.ctx:Section(player).stars = till
	self.ctx:Session(player).stars = if till then true else nil
	self.ctx:DirtySession(player, "stars")
end

function Collector:_button(player: any): (boolean, any)
	local tools = self.tools
	local at = tools.Mount:Where(player)
	if not tools.Have(player, "button") or not at then
		return false, "Not just now."
	elseif not tools.great:atLine(player) then
		return false, "It is too far away."
	end
	local Tasks = tools.Tasks()
	if not Tasks or not Tasks.Open then
		return false, "Not just now."
	end
	local way = Rules.thread(Tasks:Open(Lands.at(at.x, at.z), player), at.x, at.z, function(kind)
		return Tasks.Ever ~= nil and Tasks:Ever(player, kind)
	end)
	if not way then
		return false, "Nothing is hidden just now."
	end
	tools.Use(player, "button")
	return true, { n = 1, x = way.x, z = way.z }
end

function Collector:_stardust(player: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	if not tools.Have(player, "stardust") then
		return false, "Not just now."
	elseif not tools.great:atLine(player) then
		return false, "It is too far away."
	elseif save.stars and self.ctx:Exact() < save.stars then
		return false, "Your stars are still on."
	end
	tools.Use(player, "stardust")
	local seconds = Config.COLLECTOR.stars.seconds
	self:_stars(player, self.ctx:Exact() + seconds)
	local Powers = tools.Powers()
	if Powers and Powers.Refresh then
		Powers:Refresh(player, seconds)
	end
	return true, { n = 1, till = save.stars }
end

function Collector:_shrink(player: any)
	local save = self.ctx:Section(player)
	if save.net == "laid" and self.tools.great:shrink(player, NET) then
		save.net = nil
		self.ctx:Dirty(player, "net")
	end
end

function Collector:_net(player: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	local _, piece = tools.Home:Find(player, NET)
	if save.net ~= "fresh" or not piece or piece.size < 2 or tools.Mount:Busy(player) then
		return false, "Not just now."
	end
	local n = tools.Fetch(player)
	if n == 0 then
		return false, "Nothing is lying about."
	end
	save.net = "laid"
	self.ctx:Dirty(player, "net")
	self:_shrink(player)
	self.ctx:RequestSave(player)
	return true, { n = n }
end

function Collector:Do(player: any, what: string): (boolean, any)
	if what == "button" then
		return self:_button(player)
	elseif what == "stardust" then
		return self:_stardust(player)
	end
	return self:_net(player)
end

function Collector:Fresh(player: any, work: string)
	if work == "net" then
		self.ctx:Section(player).net = "fresh"
		self.ctx:Dirty(player, "net")
	end
end

function Collector:Come(player: any)
	local till = self.ctx:Section(player).stars
	self:_stars(player, if till and self.ctx:Exact() < till then till else nil)
end

function Collector:Step()
	for _, player in self.ctx:Players() do
		local save = self.ctx:Section(player)
		if save.stars and self.ctx:Exact() >= save.stars then
			self:_stars(player, nil)
		end
		self:_shrink(player)
	end
end

return Collector
