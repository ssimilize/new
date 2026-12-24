--[[
	Fetching, server: what comes out of the fetching post is used (design/wild/home/WORK.md 2). The hammock and the island are pieces of the
	home and need nothing from here.

	  cap     onto an egg: on her back, or one that lies in her nests while she stands there. Its next wish counts twice. System nests
	          says whether it goes on, and only a cap that went on is spent
	  cart    hitched behind the one she rides, for one ride (Config.CART): so many things more find room in her bag meanwhile

		local fetching = Fetching.new(ctx, { Mount, Nests = fn() -> system | nil, Have = fn(player, id) -> boolean,
			Use = fn(player, id) -> boolean })
		fetching:Do(player, what, key?) -> ok, news | why        news = { n } | { n, till }
		fetching:Room(player, kind) -> more            for Bag:RegisterRoom
		fetching:Come(player)       fetching:Step() once a second       fetching:Go(player)

	Save      cart = nil | till: the ride she is on
	Global    carts = { [u<id>] = { till } }: seen by everybody

	The laziest cheats: a cap without one on the line, on somebody else's egg (nests looks only among her own), on one that lies far away
	or wears one already (the cap stays), a second cart while one is hitched, a cart behind nobody.
]]
local Config = require(game:GetService("ReplicatedStorage").Systems.Work.Config)

local Fetching = {}
Fetching.__index = Fetching

function Fetching.new(ctx: any, tools: any): any
	ctx:Global().carts = {}
	return setmetatable({ ctx = ctx, tools = tools }, Fetching)
end

function Fetching:_show(player: any, till: number?)
	local name = "u" .. player.UserId
	self.ctx:Global().carts[name] = till and { till = till }
	self.ctx:DirtyGlobal("carts", name)
end

function Fetching:_cap(player: any, egg: string?): (boolean, any)
	local Nests = self.tools.Nests()
	if not Nests or not self.tools.Have(player, "cap") then
		return false, "Not just now."
	elseif not Nests:Cap(player, egg) then
		return false, "No egg can wear it just now."
	end
	self.tools.Use(player, "cap")
	return true, { n = 1 }
end

function Fetching:_cart(player: any): (boolean, any)
	local tools, save = self.tools, self.ctx:Section(player)
	local now = self.ctx:Exact()
	if save.cart and now < save.cart then
		return false, "It is already hitched."
	elseif not tools.Mount:Lead(player) or tools.Mount:Afoot(player) or tools.Mount:Busy(player) then
		return false, "Ride the one who shall pull it."
	elseif not tools.Use(player, "cart") then
		return false, "Not just now."
	end
	save.cart = now + Config.CART.seconds
	self:_show(player, save.cart)
	self.ctx:RequestSave(player)
	return true, { n = 1, till = save.cart }
end

function Fetching:Do(player: any, what: string, key: string?): (boolean, any)
	if what == "cap" then
		return self:_cap(player, key)
	end
	return self:_cart(player)
end

function Fetching:Room(player: any, kind: string): number
	if kind ~= "thing" or not self.ctx:IsReady(player) then
		return 0
	end
	local till = self.ctx:Section(player).cart
	return if till and self.ctx:Exact() < till then Config.CART.room else 0
end

function Fetching:Come(player: any)
	local save = self.ctx:Section(player)
	if save.cart and self.ctx:Exact() < save.cart then
		self:_show(player, save.cart)
	else
		save.cart = nil
	end
end

function Fetching:Step()
	local now = self.ctx:Exact()
	for _, player in self.ctx:Players() do
		local save = self.ctx:Section(player)
		if save.cart and now >= save.cart then
			save.cart = nil
			self:_show(player, nil)
		end
	end
end

function Fetching:Go(player: any)
	if self.ctx:Global().carts["u" .. player.UserId] then
		self:_show(player, nil)
	end
end

return Fetching
