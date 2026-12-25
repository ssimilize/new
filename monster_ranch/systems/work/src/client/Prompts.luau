--[[
	Prompts: what can be used just now of the works (a drop, a shell, a camp). The hud shows one prompt at a time; when more than one
	waits here they go round, the newest first, so that none waits behind the others for ever.

		local prompts = Prompts.new()
		prompts:Offer(Hud, id, offer) -> stop()        as Hud:Offer
		prompts:Step(dt)        prompts:Destroy()
]]
local Prompts = {}
Prompts.__index = Prompts

Prompts.ROUND = 3.5 -- seconds each

function Prompts.new(): any
	return setmetatable({ list = {}, clock = 0 }, Prompts)
end

function Prompts:_show(entry: any)
	if self.shown == entry then
		return
	end
	if self.stop then
		self.stop()
		self.stop = nil
	end
	self.shown, self.clock = entry, 0
	if entry then
		self.stop = entry.hud:Offer(entry.id, entry.offer)
	end
end

function Prompts:Offer(hud: any, id: string, offer: any): () -> ()
	local entry = { hud = hud, id = id, offer = offer }
	table.insert(self.list, 1, entry)
	self:_show(entry)
	return function()
		local at = table.find(self.list, entry)
		if not at then
			return
		end
		table.remove(self.list, at)
		if self.shown == entry then
			self:_show(self.list[at] or self.list[1])
		end
	end
end

function Prompts:Step(dt: number)
	if #self.list < 2 then
		return
	end
	self.clock += dt
	if self.clock >= Prompts.ROUND then
		local at = table.find(self.list, self.shown) or 0
		self:_show(self.list[at % #self.list + 1])
	end
end

function Prompts:Destroy()
	table.clear(self.list)
	self:_show(nil)
end

return Prompts
