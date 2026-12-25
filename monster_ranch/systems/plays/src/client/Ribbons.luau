--[[
	Ribbons: whoever was the best wears a rosette in the fur of her monster until the next sunrise, wherever she goes.
		ribbons:Step(global.Plays.ribbons, now)      ribbons:Destroy()
]]
local Thing = require(script.Parent.Thing)

local Ribbons = {}
Ribbons.__index = Ribbons

function Ribbons.new(ctx: any): any
	local self = setmetatable({ ctx = ctx, all = {} }, Ribbons)
	self.stop = ctx:OnStep(function()
		self:_place()
	end, { name = "PlaysRibbons" })
	return self
end

function Ribbons:Step(worn: any, now: number)
	for key, row in worn do
		if not self.all[key] and row.till > now then
			self.all[key] =
				{ user = tonumber(string.sub(key, 2)), thing = Thing.new(self.ctx, "plays/rosette") }
		end
	end
	for key, one in self.all do
		if not worn[key] or worn[key].till <= now then
			one.thing:Destroy()
			self.all[key] = nil
		end
	end
end

function Ribbons:_place()
	local Mount = self.ctx:Get("Mount")
	for _, one in self.all do
		local critter = Mount:Body(one.user)
		if critter and critter.place then
			local tall = critter.height
			one.thing:Put(
				critter.place
					* critter:Local("head")
					* CFrame.new(tall * 0.2, tall * 0.1, -tall * 0.1)
					* CFrame.Angles(0, math.pi, 0),
				tall * 0.26
			)
		else
			one.thing:Hide()
		end
	end
end

function Ribbons:Destroy()
	for _, one in self.all do
		one.thing:Destroy()
	end
	table.clear(self.all)
	if type(self.stop) == "function" then
		self.stop()
	end
end

return Ribbons
