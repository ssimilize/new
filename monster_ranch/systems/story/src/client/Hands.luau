--[[
	Hands: how the story asks for something at a place: a prompt of the hud with a picture, and the body it wants with the same tap.

		local hands = Hands.new(ctx)
		hands:Offer(id, on, fn() -> offer)       there while `on`; the offer is made once (Hud:Offer)
		hands:Do(id, size?, after?(ok))          she becomes that size first; then the server is asked (action Do)
		hands:Busy() -> boolean                  hands:Clear()
]]

local Hands = {}
Hands.__index = Hands

function Hands.new(ctx: any): any
	return setmetatable({ ctx = ctx, offers = {}, asks = false }, Hands)
end

function Hands:Busy(): boolean
	return self.asks
end

function Hands:Offer(id: string, on: boolean, offer: () -> any)
	local Hud = self.ctx:Get("Hud")
	if on and not self.offers[id] and Hud then
		self.offers[id] = Hud:Offer("story." .. id, offer())
	elseif not on and self.offers[id] then
		self.offers[id]()
		self.offers[id] = nil
	end
end

function Hands:Do(id: string, size: number?, after: ((boolean) -> ())?)
	if self.asks then
		return
	end
	self.asks = true
	task.spawn(function()
		local Big, Mount, Hud = self.ctx:Get("Big"), self.ctx:Get("Mount"), self.ctx:Get("Hud")
		if size and Mount and Big and Mount:Size() ~= size then
			Big:Tap(size)
			for _ = 1, 12 do
				task.wait(0.1)
				if Mount:Size() == size then
					task.wait(0.25) -- the server hears of it as well
					break
				end
			end
		end
		local ok, why = false, nil
		if not size or not Mount or Mount:Size() == size then
			ok, why = self.ctx.Net:Request("Do", { id = id })
		end
		self.asks = false
		if not ok and why and Hud then
			Hud:Toast({ Text = tostring(why) })
		end
		if after then
			after(ok == true)
		end
	end)
end

function Hands:Clear()
	for _, stop in self.offers do
		stop()
	end
	table.clear(self.offers)
end

return Hands
