--[[
	Party: the candles of the party cake are lit. Five minutes everybody at home dances around it, tomorrow's visitors come now, and who
	is still there at the end likes it here a little more. Then only the last small piece of the cake is left, and whose light was in it
	gets up and bakes the next one.

		local party = Party.new(ctx, { Home, Mount, Big })
		party:Fresh(player)      a new one stands in the yard: day says so
		party:Light(player) -> ok, news | why       news = { till }
		party:Step()             once a second        party:Go(player)

	Save      cake = "fresh" (nobody has had any of it) | "eaten" (lit once: it has to become small, also when she left in the middle)
	Global    party = { [u<id>] = { till, slot } }, seen by everybody

	The laziest cheats: lighting it from afar (Mount), lighting it twice, and making an eaten one large again by hand: one cake, one party.
	A bus topic Work.Partied tells who was there: { owner, till }.
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeRules = require(replicated.Systems.Home.Rules)
local Config = require(replicated.Systems.Work.Config)

local Party = {}
Party.__index = Party

local CAKE = "made_party"

function Party.new(ctx: any, tools: any): any
	ctx:Global().party = {}
	return setmetatable({ ctx = ctx, tools = tools }, Party)
end

local function name(player: any): string
	return "u" .. player.UserId
end

function Party:_set(player: any, cake: string?)
	self.ctx:Section(player).cake = cake
	self.ctx:Dirty(player, "cake")
end

function Party:Fresh(player: any)
	self:_set(player, "fresh")
end

function Party:_on(player: any, row: any?)
	self.ctx:Global().party[name(player)] = row
	self.ctx:DirtyGlobal("party", name(player))
end

function Party:_near(owner: any, player: any): boolean
	local _, piece = self.tools.Home:Find(owner, CAKE)
	if not piece then
		return false
	end
	local x, z = self.tools.Home:Spot(owner, piece.x, piece.z)
	return x ~= nil and self.tools.Mount:Near(player, x, z, Config.PARTY.near)
end

function Party:Light(player: any): (boolean, any)
	local on = self.ctx:Global().party[name(player)]
	if on then
		return true, { till = on.till } -- the answer got lost
	end
	local slot, piece = self.tools.Home:Find(player, CAKE)
	if not slot or piece.size < 2 or self.ctx:Section(player).cake ~= "fresh" then
		return false, "Not just now."
	elseif not self:_near(player, player) then
		return false, "It is too far away."
	end
	self:_set(player, "eaten")
	self.ctx:RequestSave(player)
	local till = self.ctx:Exact() + Config.PARTY.seconds
	self:_on(player, { till = till, slot = slot })
	self.tools.Home:Call(player)
	return true, { till = till }
end

-- What is left of it. false = it could not be made small just now, tried again.
function Party:_eaten(player: any)
	local slot, piece = self.tools.Home:Find(player, CAKE)
	if
		not slot
		or piece.size == 0
		or self.tools.Big:SetSize(player, HomeRules.key(player.UserId, slot), 0)
	then
		self:_set(player, nil)
	end
end

function Party:Step()
	local all, now = self.ctx:Global().party, self.ctx:Exact()
	for _, player in self.ctx:Players() do
		local on = all[name(player)]
		if on then
			local _, piece = self.tools.Home:Find(player, CAKE)
			if now >= on.till then
				for _, one in self.ctx:Players() do
					if self:_near(player, one) then
						self.ctx.Bus:Publish("Partied", one, { owner = player.UserId, till = on.till })
					end
				end
				if self:_near(player, player) then
					for guest in self.tools.Home:Guests(player) do
						self.tools.Home:Like(player, guest)
					end
				end
				self:_on(player, nil)
				self:_eaten(player)
			elseif not piece or piece.size < 2 then -- somebody made it small, or put it away: that was it
				self:_on(player, nil)
				self:_eaten(player)
			end
		elseif self.ctx:Section(player).cake == "eaten" then
			self:_eaten(player)
		end
	end
end

function Party:Go(player: any)
	self:_on(player, nil)
end

return Party
