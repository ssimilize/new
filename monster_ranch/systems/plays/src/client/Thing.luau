--[[
	Thing: a thing of the Kit whose size changes while one looks: Kit gives it one size for good.
		local thing = Thing.new(ctx, "plays/ball", { colour? })      thing:Put(cframe, scale)      thing:Hide()      thing:Destroy()
]]
local Thing = {}
Thing.__index = Thing

local AWAY = CFrame.new(0, -3000, 0)

function Thing.new(ctx: any, name: string, options: any?): any
	return setmetatable({ ctx = ctx, name = name, options = options or {}, scale = 1 }, Thing)
end

function Thing:Put(at: CFrame, scale: number)
	local thing = self.thing
	if not thing then
		thing = self.ctx.World.Kit:Put(self.name, at, { scale = 1, colour = self.options.colour })
		self.thing = thing
		if not thing:IsA("Model") then
			self.natural, self.offset = thing.Size, thing.PivotOffset
		end
		self.scale = 1
	end
	if math.abs(scale - self.scale) > self.scale * 0.004 then
		self.scale = scale
		if self.natural then
			thing.Size = self.natural * scale
			thing.PivotOffset = self.offset.Rotation + self.offset.Position * scale
		else
			thing:ScaleTo(scale)
		end
	end
	thing:PivotTo(at)
	self.hidden = false
end

function Thing:Hide()
	if self.thing and not self.hidden then
		self.hidden = true
		self.thing:PivotTo(AWAY)
	end
end

function Thing:Destroy()
	if self.thing then
		self:Put(AWAY, 1) -- the next who gets it from the Kit wants it as it was
		self.ctx.World.Kit:Drop(self.thing)
		self.thing = nil
	end
end

return Thing
